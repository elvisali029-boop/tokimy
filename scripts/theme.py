#!/usr/bin/env python3
"""Exporte et importe des thèmes (.tokimy).

Un thème est un simple fichier JSON de réglages. Il ne contient jamais de code :
tout ce qui n'est pas dans la liste ci-dessous est ignoré, et la ville n'est pas exportée.

theme.py exporter <config> <fichier.tokimy> [nom]
theme.py importer <config> <fichier.tokimy>
theme.py lire <fichier.tokimy>
theme.py lister <dossier>...
theme.py widgets <dossier>
theme.py partager <fichier.tokimy>   -> adresse GitHub pour proposer le thème à la galerie
"""
import json
import math
import os
import re
import sys
import unicodedata
import urllib.parse
from pathlib import Path

VISUALISEURS = {"montagnes", "aurore", "soie", "lucioles", "soleil", "reliefs",
                "fil", "traits", "perles", "echo"}
TYPES = {"verrou", "verre", "geante", "empilee", "analogique", "mots", "anneau", "kanji",
         "volets", "neon", "lcd", "led", "binaire", "terminal", "bauhaus", "contour", "editorial", "journee", "romaine", "orbites", "cote", "anime", "meteo", "systeme", "musique", "visualiseur", "agenda", "github", "texte",
         "hud-meteo", "hud-taches", "hud-agenda", "hud-systeme", "hud-github",
         "hud-musique", "hud-horloge", "hud-degrade",
         "verre-meteo", "verre-musique", "verre-calendrier", "verre-compte", "verre-texte",
         "verre-meteo-mini", "verre-musique-mini", "verre-jourj"}
# Propres à cet ordinateur : jamais exportés, jamais acceptés depuis un thème, gardés à l'import
LOCAUX = {"image", "commande", "conky", "perso"}
COULEUR = re.compile(r"auto|accent|fond[1-5]|shell[1-3]|blanc|noir|#[0-9a-fA-F]{6}")
ANCRE = re.compile(r"centre|haut|bas|gauche|droite|(haut|bas)-(gauche|droite)")
DEGRADE = re.compile(r"(gauche|droite)( \d{2,4} (0(\.\d+)?|1))?")
MATIERE = re.compile(r"clair|givre|sombre|teinte")
COMPTE = re.compile(r"(\d{4}-)?(0[1-9]|1[0-2])-(0[1-9]|[12]\d|3[01])( [^\n]{1,60})?")
NOM_QML = re.compile(r"[A-Za-z0-9][A-Za-z0-9_-]*\.qml")
DEPOT = "https://github.com/elvisali029-boop/tokimy"
MAX_OCTETS, MAX_WIDGETS = 256 * 1024, 40


class Invalide(Exception):
    pass


def nombre(v, bas, haut, defaut):
    if isinstance(v, bool) or not isinstance(v, (int, float)) or not math.isfinite(v):
        return defaut
    return min(haut, max(bas, v))


def booleen(v, defaut):
    return v if isinstance(v, bool) else defaut


def texte(v, maxi, defaut=""):
    if not isinstance(v, str):
        return defaut
    return "".join(c for c in v if c.isprintable())[:maxi]


def nettoyer(widgets):
    if not isinstance(widgets, list):
        raise Invalide("liste de widgets absente")
    if len(widgets) > MAX_WIDGETS:
        raise Invalide(f"plus de {MAX_WIDGETS} widgets")
    propres = []
    for w in widgets:
        if not isinstance(w, dict) or w.get("type") not in TYPES:
            continue
        c = w.get("couleur")
        propres.append({
            "id": f"w{len(propres) + 1}", "type": w["type"],
            "x": nombre(w.get("x"), 0, 1, 0.5), "y": nombre(w.get("y"), 0, 1, 0.5),
            "taille": nombre(w.get("taille"), 0.3, 4, 1),
            "opacite": nombre(w.get("opacite"), 0.1, 1, 1),
            "police": texte(w.get("police"), 100),
            "couleur": c if isinstance(c, str) and COULEUR.fullmatch(c) else "auto",
            "ombre": booleen(w.get("ombre"), True),
            "profondeur": booleen(w.get("profondeur"), False),
            "ancre": w["ancre"] if isinstance(w.get("ancre"), str) and ANCRE.fullmatch(w["ancre"]) else "centre"})
        if w["type"] == "hud-degrade":
            c = w.get("contenu")
            propres[-1]["contenu"] = c if isinstance(c, str) and DEGRADE.fullmatch(c) else "gauche"
        if w["type"] == "visualiseur":
            c = w.get("contenu")
            propres[-1]["contenu"] = c if isinstance(c, str) and c in VISUALISEURS else "soie"
        if w["type"].startswith("verre-"):
            m = w.get("matiere")
            propres[-1]["matiere"] = m if isinstance(m, str) and MATIERE.fullmatch(m) else "clair"
        if w["type"] in ("verre-compte", "verre-jourj"):
            c = w.get("contenu")
            propres[-1]["contenu"] = c if isinstance(c, str) and COMPTE.fullmatch(c) else "01-01"
        if w["type"] == "verre-texte" and isinstance(w.get("contenu"), str):
            propres[-1]["contenu"] = "\n".join(texte(l, 200) for l in w["contenu"].split("\n"))[:200]
        if w["type"] == "texte" and isinstance(w.get("contenu"), str):
            propres[-1]["contenu"] = "\n".join(texte(l, 4000) for l in w["contenu"].split("\n"))[:4000]
    return propres


def lire(chemin):
    p = Path(chemin)
    if p.stat().st_size > MAX_OCTETS:
        raise Invalide("fichier trop gros")
    try:
        d = json.loads(p.read_text(encoding="utf-8"))
    except (ValueError, RecursionError):
        raise Invalide("ce n'est pas un fichier de thème lisible")
    if not isinstance(d, dict):
        raise Invalide("ce n'est pas un thème")
    return d


def lire_theme(chemin):
    d = lire(chemin)
    if d.get("format") != "tokimy-theme" or d.get("version") != 1:
        raise Invalide("ce n'est pas un thème Tokimy (version 1)")
    w = nettoyer(d.get("widgets"))
    if not w:
        raise Invalide("aucun widget reconnu")
    return texte(d.get("nom"), 60, "") or Path(chemin).stem, w


def adresse_partage(chemin):
    """Page GitHub « nouveau fichier » déjà remplie. Rien n'est publié avant la validation sur le site."""
    nom, widgets = lire_theme(chemin)
    defauts = {"taille": 1, "opacite": 1, "police": "", "couleur": "auto", "ombre": True, "profondeur": False, "ancre": "centre"}
    courts = [{k: round(v, 3) if isinstance(v, float) else v for k, v in w.items() if k != "id" and defauts.get(k) != v} for w in widgets]
    lignes = ",\n".join("    " + json.dumps(w, ensure_ascii=False) for w in courts)
    contenu = ('{\n  "format": "tokimy-theme",\n  "version": 1,\n  "nom": %s,\n  "auteur": "",\n  "widgets": [\n%s\n  ]\n}\n'
               % (json.dumps(nom, ensure_ascii=False), lignes))
    ascii_ = unicodedata.normalize("NFKD", nom).encode("ascii", "ignore").decode().lower()
    fichier = re.sub(r"[^a-z0-9]+", "-", ascii_).strip("-")[:40] or "theme"
    url = f"{DEPOT}/new/main/galerie?" + urllib.parse.urlencode({"filename": f"{fichier}.tokimy", "value": contenu}, quote_via=urllib.parse.quote)
    if len(url) > 7500:
        raise Invalide("thème trop long pour être partagé d'un clic : ajoutez le fichier vous-même sur GitHub")
    return url


def ecrire(chemin, d):
    p = Path(chemin)
    p.parent.mkdir(parents=True, exist_ok=True)
    tmp = p.with_name(f".{p.name}.{os.getpid()}.tmp")
    tmp.write_text(json.dumps(d, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    os.replace(tmp, p)


def main():
    action = sys.argv[1]
    if action == "exporter":
        config, dest = sys.argv[2:4]
        nom = texte(sys.argv[4], 60) if len(sys.argv) > 4 else Path(dest).stem
        ecrire(dest, {"format": "tokimy-theme", "version": 1, "nom": nom, "widgets": nettoyer(lire(config).get("widgets"))})
        return {"ok": True, "fichier": dest, "nom": nom}
    if action == "importer":
        config, src = sys.argv[2:4]
        nom, widgets = lire_theme(src)
        actuel = lire(config) if Path(config).exists() else {"version": 1}
        gardes = [w for w in actuel.get("widgets") or [] if isinstance(w, dict) and w.get("type") in LOCAUX]
        for i, w in enumerate(gardes, len(widgets) + 1):
            w["id"] = f"w{i}"
        ecrire(config, actuel | {"widgets": widgets + gardes})
        return {"ok": True, "nom": nom, "widgets": widgets}
    if action == "lire":
        nom, widgets = lire_theme(sys.argv[2])
        return {"ok": True, "nom": nom, "widgets": widgets}
    if action == "partager":
        return {"ok": True, "url": adresse_partage(sys.argv[2])}
    if action == "lister":
        themes = []
        for dossier in sys.argv[2:]:
            for f in sorted(Path(dossier).glob("*.tokimy")):
                try:
                    nom, w = lire_theme(f)
                    themes.append({"nom": nom, "fichier": str(f), "nombre": len(w)})
                except (Invalide, OSError):
                    pass
        return {"ok": True, "themes": themes}
    if action == "widgets":
        dossier = Path(sys.argv[2])
        dossier.mkdir(parents=True, exist_ok=True)
        noms = sorted(f.name for f in dossier.glob("*.qml") if not f.name.startswith("."))
        bons = [n for n in noms if NOM_QML.fullmatch(n)]
        return {"ok": True, "widgets": bons, "refuses": [n for n in noms if n not in bons]}
    raise Invalide("action inconnue")


if __name__ == "__main__":
    try:
        print(json.dumps(main()))
    except (Invalide, OSError) as e:
        print(json.dumps({"ok": False, "erreur": str(e)}))
        sys.exit(1)
