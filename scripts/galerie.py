#!/usr/bin/env python3
"""Galerie de thèmes : le dossier galerie/ du dépôt, résumé dans galerie/index.json.

galerie.py lire       -> télécharge la galerie (sinon dernière copie, sinon celle fournie avec Tokimy)
galerie.py verifier   -> contrôle les fichiers de galerie/ (utilisé par GitHub pour les propositions)
galerie.py index      -> refait galerie/index.json

Comme pour un thème importé, tout est nettoyé par theme.py : des réglages, jamais de code.
"""
import json
import os
import re
import sys
import urllib.request
from pathlib import Path

import theme

DOSSIER = Path(__file__).resolve().parent.parent / "galerie"
CACHE = Path(os.environ.get("XDG_CACHE_HOME") or Path.home() / ".cache") / "tokimy" / "galerie.json"
ADRESSE = os.environ.get("TOKIMY_GALERIE") or "https://raw.githubusercontent.com/iro007dev/tokimy/main/galerie/index.json"
MAX_OCTETS, MAX_THEMES = 2 * 1024 * 1024, 300


def nettoyer(brut):
    d = json.loads(brut)
    if not isinstance(d, dict) or d.get("format") != "tokimy-galerie" or not isinstance(d.get("themes"), list):
        raise theme.Invalide("galerie illisible")
    propres = []
    for t in d["themes"][:MAX_THEMES]:
        try:
            widgets = theme.nettoyer(t.get("widgets"))
        except (theme.Invalide, AttributeError):
            continue
        nom = theme.texte(t.get("nom"), 60).strip()
        if widgets and nom:
            propres.append({"nom": nom, "auteur": theme.texte(t.get("auteur"), 40).strip(), "widgets": widgets})
    return propres


def telecharger():
    req = urllib.request.Request(ADRESSE, headers={"User-Agent": "tokimy-widgets"})
    with urllib.request.urlopen(req, timeout=10) as r:
        brut = r.read(MAX_OCTETS + 1)
    if len(brut) > MAX_OCTETS:
        raise theme.Invalide("galerie trop grosse")
    return brut


def lire():
    try:
        brut = telecharger()
        themes = nettoyer(brut)
        CACHE.parent.mkdir(parents=True, exist_ok=True)
        tmp = CACHE.with_name(f"galerie.{os.getpid()}.tmp")
        tmp.write_bytes(brut)
        os.replace(tmp, CACHE)
        return {"ok": True, "source": "ligne", "themes": themes}
    except (OSError, ValueError, RecursionError, theme.Invalide):
        pass
    for source in (CACHE, DOSSIER / "index.json"):
        try:
            return {"ok": True, "source": "copie", "themes": nettoyer(source.read_bytes())}
        except (OSError, ValueError, RecursionError, theme.Invalide):
            pass
    return {"ok": True, "source": "copie", "themes": []}


def rassembler():
    themes, erreurs, noms = [], [], {}
    for f in sorted(DOSSIER.iterdir()):
        if f.name in ("index.json", "README.md"):
            continue
        try:
            if not re.fullmatch(r"[a-z0-9][a-z0-9-]*\.tokimy", f.name) or f.is_symlink() or not f.is_file():
                raise theme.Invalide("nom de fichier : minuscules, chiffres et tirets, puis .tokimy")
            brut = theme.lire(f)
            nom, widgets = theme.lire_theme(f)
            if len(widgets) != len(brut["widgets"]):
                raise theme.Invalide("contient un widget qui ne se partage pas (image, commande, conky, personnel)")
            if nom.lower() in noms:
                raise theme.Invalide(f"même nom que {noms[nom.lower()]}")
            noms[nom.lower()] = f.name
            themes.append({"nom": nom, "auteur": theme.texte(brut.get("auteur"), 40).strip(), "widgets": widgets})
        except (theme.Invalide, OSError, UnicodeError) as e:
            erreurs.append(f"{f.name} : {e}")
    return themes, erreurs


def main():
    action = sys.argv[1] if len(sys.argv) > 1 else ""
    if action == "lire":
        print(json.dumps(lire()))
        return 0
    if action not in ("verifier", "index"):
        print(__doc__)
        return 1
    themes, erreurs = rassembler()
    for e in erreurs:
        print(e, file=sys.stderr)
    if erreurs:
        return 1
    if action == "index":
        lignes = ",\n".join(json.dumps(t, ensure_ascii=False) for t in themes)
        (DOSSIER / "index.json").write_text('{"format": "tokimy-galerie", "themes": [\n' + lignes + "\n]}\n", encoding="utf-8")
    print(f"{len(themes)} thèmes valides")
    return 0


if __name__ == "__main__":
    sys.exit(main())
