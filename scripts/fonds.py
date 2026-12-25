#!/usr/bin/env python3
"""Fonds d'écran : le catalogue de Wallhaven, et les fonds déjà sur l'ordinateur.

fonds.py chercher '<json>'     -> une page de résultats Wallhaven (texte, catégorie, tri, 4K, page, graine)
fonds.py telecharger <id>      -> enregistre le fond dans le dossier des fonds (une ligne JSON par étape)
fonds.py liste [<nombre>]      -> les fonds du dossier, du plus récent au plus ancien, avec leur miniature
fonds.py appliquer <chemin>    -> met ce fond sur le bureau (Caelestia, awww/swww ou hyprpaper)
fonds.py dossier               -> le dossier des fonds

Seuls le texte cherché et les filtres sont envoyés à wallhaven.cc, sans compte : les résultats
sont toujours tous publics (« SFW »). Le dossier est celui de Caelestia s'il est réglé, sinon
Images/Wallpapers : les fonds téléchargés apparaissent aussi dans le sélecteur du shell.
"""
import hashlib
import http.client
import json
import os
import re
import shutil
import signal
import subprocess
import sys
import time
import urllib.error
import urllib.parse
import urllib.request
from pathlib import Path

API = "https://wallhaven.cc/api/v1"
AGENT = {"User-Agent": "tokimy-widgets/0.1"}
ID = re.compile(r"[a-z0-9]{4,10}")
CACHE = Path(os.environ.get("XDG_CACHE_HOME") or Path.home() / ".cache") / "tokimy" / "miniatures"
IMAGES = {".jpg", ".jpeg", ".png", ".webp", ".gif"}
CATEGORIES = {"tout": "111", "general": "100", "anime": "010", "personnes": "001"}
TRIS = {"tendances": ("toplist", "1M"), "populaires": ("toplist", "1y"), "recents": ("date_added", None),
        "aleatoire": ("random", None), "vues": ("views", None)}
MAX_OCTETS = 80 * 1024 * 1024


def images_xdg():
    """Le dossier Images de l'utilisateur, d'après user-dirs.dirs (Images, Pictures…)."""
    maison = Path.home()
    conf = Path(os.environ.get("XDG_CONFIG_HOME") or maison / ".config") / "user-dirs.dirs"
    try:
        for ligne in conf.read_text().splitlines():
            m = re.match(r'\s*XDG_PICTURES_DIR="(.*)"', ligne)
            if m:
                return Path(m.group(1).replace("$HOME", str(maison)))
    except OSError:
        pass
    return maison / "Pictures"


def dossier():
    if os.environ.get("CAELESTIA_WALLPAPERS_DIR"):
        return Path(os.environ["CAELESTIA_WALLPAPERS_DIR"]).expanduser()
    shell = Path(os.environ.get("XDG_CONFIG_HOME") or Path.home() / ".config") / "caelestia" / "shell.json"
    try:
        reglage = json.loads(shell.read_text()).get("paths", {}).get("wallpaperDir")
        if isinstance(reglage, str) and reglage.strip():
            return Path(reglage.strip()).expanduser()
    except (OSError, ValueError, AttributeError):
        pass
    return images_xdg() / "Wallpapers"


def demander(chemin, params=None):
    url = f"{API}/{chemin}" + ("?" + urllib.parse.urlencode(params) if params else "")
    with urllib.request.urlopen(urllib.request.Request(url, headers=AGENT), timeout=15) as r:
        return json.load(r)


def deja(ident):
    """Le fond s'il est déjà téléchargé, sinon une chaîne vide."""
    d = dossier()
    return next((str(p) for ext in (".jpg", ".png") if (p := d / f"wallhaven-{ident}{ext}").exists()), "")


def chercher(params):
    categorie = CATEGORIES.get(params.get("categorie"), "111")
    tri, periode = TRIS.get(params.get("tri"), TRIS["tendances"])
    q = {"q": str(params.get("texte", ""))[:100], "categories": categorie, "purity": "100", "sorting": tri,
         "order": "desc", "page": max(1, min(int(params.get("page", 1) or 1), 200))}
    if periode:
        q["topRange"] = periode
    if params.get("k4", True):
        q["atleast"] = "3840x2160"
    if tri == "random" and re.fullmatch(r"[a-zA-Z0-9]{6}", str(params.get("graine", ""))):
        q["seed"] = params["graine"]
    d = demander("search", q)
    resultats = []
    for w in d.get("data", []):
        mini = w.get("thumbs", {}).get("large", "")
        if not (ID.fullmatch(str(w.get("id", ""))) and w.get("purity") == "sfw" and mini.startswith("https://th.wallhaven.cc/")):
            continue
        resultats.append({"id": w["id"], "miniature": mini, "resolution": w.get("resolution", ""),
                          "octets": w.get("file_size", 0), "categorie": w.get("category", ""),
                          "couleur": (w.get("colors") or ["#2c2e35"])[0], "chemin": deja(w["id"])})
    meta = d.get("meta", {})
    return {"resultats": resultats, "page": meta.get("current_page", 1), "derniere": meta.get("last_page", 1),
            "graine": meta.get("seed") or ""}


def telecharger(ident):
    if not ID.fullmatch(ident):
        return {"ok": False, "erreur": "id"}
    info = demander(f"w/{ident}").get("data", {})
    url, taille = info.get("path", ""), int(info.get("file_size") or 0)
    ext = Path(urllib.parse.urlparse(url).path).suffix.lower()
    if info.get("purity") != "sfw" or not url.startswith("https://w.wallhaven.cc/full/") or ext not in (".jpg", ".png"):
        return {"ok": False, "erreur": "refuse"}
    if taille > MAX_OCTETS:
        return {"ok": False, "erreur": "taille"}
    d = dossier()
    d.mkdir(parents=True, exist_ok=True)
    final = d / f"wallhaven-{ident}{ext}"
    if final.exists():
        return {"ok": True, "chemin": str(final), "deja": True}
    part = d / f".wallhaven-{ident}{ext}.part"
    dernier = 0.0
    try:
        with urllib.request.urlopen(urllib.request.Request(url, headers=AGENT), timeout=30) as r, open(part, "wb") as f:
            total = int(r.headers.get("Content-Length") or taille or 0)
            recu = 0
            for bloc in iter(lambda: r.read(1 << 16), b""):
                f.write(bloc)
                recu += len(bloc)
                if recu > MAX_OCTETS:
                    raise ValueError("trop gros")
                if time.monotonic() - dernier > 0.2:
                    dernier = time.monotonic()
                    print(json.dumps({"id": ident, "recu": recu, "total": total}), flush=True)
        if total and recu != total:
            raise ConnectionError("incomplet")
        os.replace(part, final)
    except (urllib.error.URLError, TimeoutError, ConnectionError, http.client.HTTPException):
        part.unlink(missing_ok=True)
        return {"ok": False, "erreur": "reseau"}
    except (OSError, ValueError):
        part.unlink(missing_ok=True)
        return {"ok": False, "erreur": "disque"}
    return {"ok": True, "chemin": str(final)}


def miniature(chemin):
    """Une petite image en cache, refaite si le fond change."""
    st = chemin.stat()
    cle = hashlib.sha256(f"{chemin}:{st.st_mtime_ns}:{st.st_size}".encode()).hexdigest()[:24]
    mini = CACHE / f"{cle}.jpg"
    if not mini.exists():
        from PIL import Image
        CACHE.mkdir(parents=True, exist_ok=True)
        with Image.open(chemin) as img:
            img.draft("RGB", (480, 300))  # JPEG : décodé directement en petit, bien plus vite
            img = img.convert("RGB")
            img.thumbnail((480, 300))
            tmp = CACHE / f"{cle}.{os.getpid()}.tmp.jpg"
            img.save(tmp, quality=82)
            os.replace(tmp, mini)
    return str(mini)


def liste(nombre):
    d = dossier()
    try:
        fichiers = [p for p in d.iterdir() if p.is_file() and p.suffix.lower() in IMAGES and not p.name.startswith(".")]
    except OSError:
        fichiers = []
    fichiers.sort(key=lambda p: p.stat().st_mtime, reverse=True)
    sortie = []
    for p in fichiers[:nombre]:
        try:
            sortie.append({"chemin": str(p), "nom": p.name, "miniature": miniature(p)})
        except Exception:  # image illisible : on la saute
            continue
    return {"dossier": str(d), "total": len(fichiers), "fonds": sortie}


def tourne(*commande):
    try:
        return subprocess.run(list(commande), capture_output=True, timeout=10).returncode == 0
    except (OSError, subprocess.TimeoutExpired):
        return False


def appliquer(chemin):
    p = Path(chemin)
    if not p.is_file() or p.suffix.lower() not in IMAGES:
        return {"ok": False, "erreur": "fichier"}
    import fondsanimes
    fondsanimes.arreter()  # sinon la vidéo resterait par-dessus la nouvelle image
    etat = Path(os.environ.get("XDG_STATE_HOME") or Path.home() / ".local/state") / "caelestia" / "wallpaper"
    if shutil.which("caelestia") and etat.is_dir():
        return {"ok": tourne("caelestia", "wallpaper", "-f", str(p)), "outil": "caelestia"}
    for outil in ("awww", "swww"):
        if shutil.which(outil) and tourne(outil, "query"):
            return {"ok": tourne(outil, "img", str(p), "--transition-type", "grow"), "outil": outil}
    if shutil.which("hyprctl") and tourne("hyprctl", "hyprpaper", "listloaded"):
        ok = tourne("hyprctl", "hyprpaper", "preload", str(p)) and tourne("hyprctl", "hyprpaper", "wallpaper", f",{p}")
        return {"ok": ok, "outil": "hyprpaper"}
    return {"ok": False, "erreur": "outil"}


def main():
    signal.signal(signal.SIGTERM, lambda *_: sys.exit(1))
    a = sys.argv[1:]
    try:
        if a[:1] == ["chercher"] and len(a) == 2:
            fin = chercher(json.loads(a[1]))
        elif a[:1] == ["telecharger"] and len(a) == 2:
            fin = telecharger(a[1])
        elif a[:1] == ["liste"] and len(a) <= 2:
            fin = liste(max(1, min(int(a[1]) if len(a) == 2 else 48, 2000)))
        elif a[:1] == ["appliquer"] and len(a) == 2:
            fin = appliquer(a[1])
        elif a == ["dossier"]:
            fin = {"dossier": str(dossier())}
        else:
            print(__doc__, file=sys.stderr)
            sys.exit(2)
    except (urllib.error.URLError, TimeoutError, ConnectionError, http.client.HTTPException, ValueError):
        fin = {"ok": False, "erreur": "reseau"}
    print(json.dumps(fin, ensure_ascii=False), flush=True)


if __name__ == "__main__":
    main()
