#!/usr/bin/env python3
"""Analyse un fond d'écran. Écrit une ou deux lignes JSON :
1. tout de suite : {"ratio", "gl", "gh", "luma": [...], "palette": ["#rrggbb", ...], "anime": bool,
   "video": bool, "image": "<image fixe du fond>"}
2. si la profondeur est installée : {"decoupe": "<png du sujet, ou vide>", "masque": [...]}
Un fond animé (GIF, WebP, vidéo) n'est pas détouré : un sujet figé resterait posé sur l'animation.
Pour une vidéo, couleurs et clarté viennent d'une de ses images (tirée par ffmpeg).
Le résultat ne dépend pas de l'écran : le cadrage est fait à l'affichage.
"""
import colorsys
import hashlib
import json
import os
import sys
from pathlib import Path

from PIL import Image

import fondsanimes
import modeles

CACHE = Path(os.environ.get("XDG_CACHE_HOME", Path.home() / ".cache")) / "tokimy"
GL, GH = 64, 36


def palette(img):
    """Jusqu'à 5 teintes bien distinctes, la plus présente d'abord (pondérées par la saturation)."""
    poids = [0.0] * 24
    somme = [[0.0, 0.0, 0.0] for _ in range(24)]
    octets = img.resize((64, 64)).convert("RGB").tobytes()
    for r, g, b in zip(octets[::3], octets[1::3], octets[2::3]):
        h, l, s = colorsys.rgb_to_hls(r / 255, g / 255, b / 255)
        p = s * (1 - abs(2 * l - 1))
        i = int(h * 24) % 24
        poids[i] += p
        for k, v in enumerate((r, g, b)):
            somme[i][k] += v * p
    choix = []
    for i in sorted(range(24), key=poids.__getitem__, reverse=True):
        if poids[i] < max(20 if not choix else 6, 0.02 * sum(poids)) or len(choix) == 5:
            break
        # au moins 30 degrés d'écart sur la roue des teintes
        if all(min((i - j) % 24, (j - i) % 24) >= 2 for j in choix):
            choix.append(i)
    return ["#%02x%02x%02x" % tuple(round(v / poids[i]) for v in somme[i]) for i in choix] or ["#b8c4d0"]


def detourer(img, m):
    import numpy as np
    import onnxruntime as ort
    from PIL import ImageDraw

    opts = ort.SessionOptions()
    opts.intra_op_num_threads = max(1, (os.cpu_count() or 2) // 2)
    sess = ort.InferenceSession(m["chemin"], opts, providers=["CPUExecutionProvider"])
    # Entrée et sortie propres à chaque modèle (voir modeles.py)
    x = np.asarray(img.resize((m["cote"], m["cote"]), Image.LANCZOS), dtype=np.float32)
    x = x / max(x.max(), 1e-6)
    x = ((x - np.array(m["moyenne"], dtype=np.float32)) / np.array(m["ecart"], dtype=np.float32)).transpose(2, 0, 1)[None]
    out = sess.run(None, {sess.get_inputs()[0].name: x.astype(np.float32)})[0][0, 0]
    if m.get("sigmoide"):
        out = 1 / (1 + np.exp(-out))
    out = (out - out.min()) / max(out.max() - out.min(), 1e-6)
    masque = Image.fromarray((out * 255).astype(np.uint8)).resize(img.size, Image.LANCZOS)
    alpha = np.clip((np.asarray(masque, dtype=np.float32) / 255 - 0.05) / 0.35, 0, 1)

    # Bouche les trous : zones transparentes non reliées aux bords haut, gauche ou droit
    petit = Image.fromarray((alpha <= 0.5).astype(np.uint8) * 255).resize((512, 512), Image.NEAREST)
    graines = [(i, 0) for i in range(0, 512, 8)] + [(b, i) for i in range(0, 512, 8) for b in (0, 511)]
    for g in graines:
        if petit.getpixel(g) == 255:
            ImageDraw.floodfill(petit, g, 128)
    trous = Image.fromarray((np.asarray(petit) == 255).astype(np.uint8) * 255).resize(img.size, Image.BILINEAR)
    alpha = np.maximum(alpha, np.asarray(trous, dtype=np.float32) / 255)

    # Ni sujet minuscule, ni image entière
    if not 0.02 <= float((alpha > 0.5).mean()) <= 0.65:
        return None
    return Image.fromarray(np.dstack([np.asarray(img), (alpha * 255).astype(np.uint8)]), "RGBA")


def main():
    src = Path(sys.argv[1]).resolve()
    video = src.suffix.lower() in fondsanimes.VIDEOS
    image = fondsanimes.image(src, 1920) if video else str(src)
    if not image:  # vidéo sans ffmpeg : des valeurs neutres, les widgets restent lisibles
        print(json.dumps({"ratio": 16 / 9, "gl": 1, "gh": 1, "palette": ["#b8c4d0"], "luma": [0.35],
                          "anime": True, "video": True, "image": ""}), flush=True)
        return
    img = Image.open(image)
    anime = video or bool(getattr(img, "is_animated", False))
    img = img.convert("RGB")
    ratio = img.width / img.height
    if max(img.size) > 2560:
        img.thumbnail((2560, 2560), Image.LANCZOS)
    print(json.dumps({"ratio": ratio, "gl": GL, "gh": GH, "palette": palette(img),
                      "luma": [round(v / 255, 2) for v in img.convert("L").resize((GL, GH), Image.BOX).tobytes()],
                      "anime": anime, "video": video, "image": image}), flush=True)

    m = modeles.actif()
    if m is None:
        return
    if anime:
        print(json.dumps({"decoupe": "", "masque": []}), flush=True)
        return
    st = src.stat()
    autre = "" if m["id"] == modeles.DEFAUT else f":{m['id']}"  # le modèle d'origine garde ses détourages en cache
    cle = hashlib.sha256(f"{src}:{st.st_mtime_ns}:{st.st_size}{autre}:v1".encode()).hexdigest()[:24]
    png, vide = CACHE / f"{cle}.png", CACHE / f"{cle}.vide"
    if not png.exists() and not vide.exists():
        CACHE.mkdir(parents=True, exist_ok=True)
        sujet = detourer(img, m)
        if sujet is None:
            vide.touch()
        else:
            tmp = CACHE / f"{cle}.{os.getpid()}.tmp.png"
            sujet.save(tmp, compress_level=3)
            os.replace(tmp, png)
    if not png.exists():
        print(json.dumps({"decoupe": "", "masque": []}), flush=True)
        return
    masque = Image.open(png).getchannel("A").resize((GL, GH), Image.BOX).tobytes()
    print(json.dumps({"decoupe": str(png), "masque": [round(v / 255, 2) for v in masque]}), flush=True)


if __name__ == "__main__":
    main()
