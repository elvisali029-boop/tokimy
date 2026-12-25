#!/usr/bin/env python3
"""Modèles de détourage de l'effet de profondeur : choisir, télécharger, supprimer.

modeles.py liste                 -> modèles connus, installés ou non, et celui qui sert
modeles.py choisir <id>          -> le modèle installé qui servira au détourage
modeles.py telecharger <id>      -> installe le moteur si besoin, puis le modèle (une ligne JSON par étape)
modeles.py supprimer <id>        -> efface le modèle (et un téléchargement interrompu)
modeles.py pret                  -> code 0 si l'effet de profondeur peut servir

Les modèles viennent des publications de rembg sur GitHub ; chacun est vérifié (taille et MD5)
avant de servir. Un téléchargement coupé reprend où il s'était arrêté.
"""
import hashlib
import http.client
import json
import os
import signal
import subprocess
import sys
import time
import urllib.error
import urllib.request
from pathlib import Path

DONNEES = Path(os.environ.get("XDG_DATA_HOME") or Path.home() / ".local/share") / "tokimy"
CHOIX = DONNEES / "modele.txt"
MOTEUR = DONNEES / "venv" / "bin" / "python"
SOURCE = "https://github.com/danielgatis/rembg/releases/download/v0.0.0/"
IMAGENET = ((0.485, 0.456, 0.406), (0.229, 0.224, 0.225))
DEFAUT = "isnet-general-use"

# Réglages repris des sessions de rembg (rembg/sessions/*.py) : entrée, normalisation, sortie.
MODELES = {
    "isnet-general-use": {"fichier": "isnet-general-use.onnx", "octets": 178648008, "md5": "fc16ebd8b0c10d971d3513d564d01e29",
                          "cote": 1024, "moyenne": (0.5, 0.5, 0.5), "ecart": (1.0, 1.0, 1.0)},
    # Celui d'anime-segmentation (SkyTNT) : il attend l'image entre 0 et 1, sans moyenne retirée. Avec la
    # moyenne d'ImageNet comme dans rembg, il trouve des taches au lieu des personnages.
    "isnet-anime": {"fichier": "isnet-anime.onnx", "octets": 176069933, "md5": "6f184e756bb3bd901c8849220a83e38e",
                    "cote": 1024, "moyenne": (0.0, 0.0, 0.0), "ecart": (1.0, 1.0, 1.0)},
    "birefnet-lite": {"fichier": "BiRefNet-general-bb_swin_v1_tiny-epoch_232.onnx", "octets": 224005088,
                      "md5": "4fab47adc4ff364be1713e97b7e66334", "cote": 1024, "moyenne": IMAGENET[0], "ecart": IMAGENET[1], "sigmoide": True},
    "birefnet": {"fichier": "BiRefNet-general-epoch_244.onnx", "octets": 972666916, "md5": "7a35a0141cbbc80de11d9c9a28f52697",
                 "cote": 1024, "moyenne": IMAGENET[0], "ecart": IMAGENET[1], "sigmoide": True},
    "u2net": {"fichier": "u2net.onnx", "octets": 175997641, "md5": "60024c5c889badc19c04ad937298a77b",
              "cote": 320, "moyenne": IMAGENET[0], "ecart": IMAGENET[1]},
    "silueta": {"fichier": "silueta.onnx", "octets": 44173029, "md5": "55e59e0d8062d2f5d013f4725ee84782",
                "cote": 320, "moyenne": IMAGENET[0], "ecart": IMAGENET[1]},
    "u2netp": {"fichier": "u2netp.onnx", "octets": 4574861, "md5": "8e83ca70e441ab06c318d82300c84806",
               "cote": 320, "moyenne": IMAGENET[0], "ecart": IMAGENET[1]},
}


def chemin(ident):
    return DONNEES / MODELES[ident]["fichier"]


def partiel(ident):
    return DONNEES / (MODELES[ident]["fichier"] + ".part")


def installe(ident):
    p = chemin(ident)
    return p.is_file() and p.stat().st_size == MODELES[ident]["octets"]


def choisi():
    """Le modèle demandé, s'il est installé ; sinon le premier installé (le choix d'origine d'abord)."""
    try:
        voulu = CHOIX.read_text().strip()
    except OSError:
        voulu = DEFAUT
    for ident in [voulu, DEFAUT, *MODELES]:
        if ident in MODELES and installe(ident):
            return ident
    return None


def actif():
    """Réglages du modèle qui sert, pour analyse.py, ou None si l'effet n'est pas prêt."""
    ident = choisi()
    if ident is None or not MOTEUR.exists():
        return None
    return MODELES[ident] | {"id": ident, "chemin": str(chemin(ident))}


def liste():
    ident = choisi()
    return {"moteur": MOTEUR.exists(), "actif": ident,
            "modeles": [{"id": i, "octets": m["octets"], "installe": installe(i),
                         "reprise": partiel(i).stat().st_size if partiel(i).is_file() else 0} for i, m in MODELES.items()]}


def choisir(ident):
    if ident not in MODELES or not installe(ident):
        return {"ok": False, "erreur": "absent"}
    DONNEES.mkdir(parents=True, exist_ok=True)
    CHOIX.write_text(ident + "\n")
    return {"ok": True, "actif": ident}


def supprimer(ident):
    if ident not in MODELES:
        return {"ok": False, "erreur": "inconnu"}
    for p in (chemin(ident), partiel(ident)):
        p.unlink(missing_ok=True)
    return {"ok": True, "actif": choisi()}


class Annonce:
    """Une ligne JSON par étape ; en mode terminal, une ligne lisible qui se réécrit."""

    def __init__(self, terminal):
        self.terminal = terminal
        self.dernier = 0.0

    def __call__(self, d, force=False):
        maintenant = time.monotonic()
        if not force and maintenant - self.dernier < 0.25:
            return
        self.dernier = maintenant
        if not self.terminal:
            print(json.dumps(d), flush=True)
        elif d.get("etape") == "moteur":
            print("Installation du moteur (onnxruntime, Pillow, NumPy)…", flush=True)
        elif d.get("etape") == "modele":
            mo = 1024 * 1024
            print(f"\rModèle : {d['recu'] / mo:.0f} Mo sur {d['total'] / mo:.0f} Mo ({100 * d['recu'] // d['total']} %)",
                  end="", flush=True)


def moteur(annonce):
    """Python à part pour onnxruntime : rien n'est installé dans le système."""
    if MOTEUR.exists() and subprocess.run([str(MOTEUR), "-c", "import onnxruntime, PIL, numpy"],
                                          capture_output=True).returncode == 0:
        return True
    annonce({"etape": "moteur"}, force=True)
    if not MOTEUR.exists() and subprocess.run([sys.executable, "-m", "venv", str(DONNEES / "venv")],
                                              capture_output=True).returncode != 0:
        return False
    return subprocess.run([str(MOTEUR), "-m", "pip", "install", "--quiet", "onnxruntime", "pillow", "numpy"],
                          capture_output=True).returncode == 0


def telecharger(ident, terminal=False):
    if ident not in MODELES:
        return {"ok": False, "erreur": "inconnu"}
    annonce = Annonce(terminal)
    DONNEES.mkdir(parents=True, exist_ok=True)
    if not moteur(annonce):
        return {"ok": False, "erreur": "moteur"}
    m, final, part = MODELES[ident], chemin(ident), partiel(ident)
    if not installe(ident):
        md5 = hashlib.md5()
        deja = part.stat().st_size if part.is_file() else 0
        if deja > m["octets"]:
            part.unlink()
            deja = 0
        if deja:  # reprise : l'empreinte doit couvrir le début déjà reçu
            with open(part, "rb") as f:
                for bloc in iter(lambda: f.read(1 << 20), b""):
                    md5.update(bloc)
        req = urllib.request.Request(SOURCE + m["fichier"], headers={"User-Agent": "tokimy-widgets/0.1"})
        if deja:
            req.add_header("Range", f"bytes={deja}-")
        try:
            with urllib.request.urlopen(req, timeout=30) as r:
                if deja and r.status != 206:  # le serveur repart de zéro
                    md5, deja = hashlib.md5(), 0
                with open(part, "ab" if deja else "wb") as f:
                    recu = deja
                    annonce({"etape": "modele", "recu": recu, "total": m["octets"]}, force=True)
                    for bloc in iter(lambda: r.read(1 << 16), b""):
                        f.write(bloc)
                        md5.update(bloc)
                        recu += len(bloc)
                        annonce({"etape": "modele", "recu": recu, "total": m["octets"]})
        except (urllib.error.URLError, TimeoutError, ConnectionError, http.client.HTTPException):
            return {"ok": False, "erreur": "reseau"}
        except OSError:
            return {"ok": False, "erreur": "disque"}
        annonce({"etape": "modele", "recu": m["octets"], "total": m["octets"]}, force=True)
        if terminal:
            print(flush=True)
        if part.stat().st_size != m["octets"] or md5.hexdigest() != m["md5"]:
            part.unlink(missing_ok=True)
            return {"ok": False, "erreur": "abime"}
        os.replace(part, final)
    choisir(ident)  # on télécharge un modèle pour s'en servir
    return {"ok": True, "actif": choisi()}


def main():
    # Arrêté depuis l'interface (« Annuler ») : on sort proprement, le fichier .part reste pour reprendre.
    signal.signal(signal.SIGTERM, lambda *_: sys.exit(1))
    args = [a for a in sys.argv[1:] if a != "--terminal"]
    terminal = "--terminal" in sys.argv
    if args == ["liste"]:
        print(json.dumps(liste()))
    elif args == ["pret"]:
        sys.exit(0 if actif() else 1)
    elif len(args) == 2 and args[0] in ("choisir", "supprimer", "telecharger"):
        if args[0] == "telecharger":
            fin = telecharger(args[1], terminal)
            if terminal:
                print("Profondeur prête." if fin["ok"] else f"Échec : {fin['erreur']}", file=sys.stdout if fin["ok"] else sys.stderr)
                sys.exit(0 if fin["ok"] else 1)
        else:
            fin = (choisir if args[0] == "choisir" else supprimer)(args[1])
        print(json.dumps(fin), flush=True)
    else:
        print(__doc__, file=sys.stderr)
        sys.exit(2)


if __name__ == "__main__":
    main()
