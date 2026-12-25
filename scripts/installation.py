#!/usr/bin/env python3
"""Mises à jour et modèle de détourage, pour l'onglet Réglages.

installation.py verifier    -> version installée, mises à jour disponibles (git fetch)
installation.py appliquer   -> git pull --ff-only
installation.py modele      -> effet de profondeur prêt ou non, et les modèles (voir modeles.py)

Tokimy installé avec git clone se met à jour lui-même. Une copie modifiée à la main
n'est jamais écrasée : la mise à jour est alors refusée, avec la raison.
"""
import json
import os
import subprocess
import sys
from pathlib import Path

ICI = Path(__file__).resolve().parent.parent


def git(*args, delai=20):
    r = subprocess.run(["git", "-C", str(ICI), *args], capture_output=True, text=True, timeout=delai,
                       env=os.environ | {"GIT_TERMINAL_PROMPT": "0", "LC_ALL": "C"})
    return r.returncode, r.stdout.strip()


def version():
    _, court = git("rev-parse", "--short", "HEAD")
    _, date = git("log", "-1", "--format=%cs")
    return {"version": court, "date": date}


def verifier():
    if not (ICI / ".git").exists():
        return {"git": False}
    if git("rev-parse", "--abbrev-ref", "@{u}")[0] != 0:
        return {"git": True, "erreur": "sans-suivi"} | version()
    try:
        code, _ = git("fetch", "--quiet", delai=30)
    except subprocess.TimeoutExpired:
        code = 1
    sortie = {"git": True} | version()
    if code != 0:
        return sortie | {"erreur": "reseau"}
    _, derriere = git("rev-list", "--count", "HEAD..@{u}")
    _, devant = git("rev-list", "--count", "@{u}..HEAD")
    _, nouveautes = git("log", "--no-merges", "--format=%s", "-n", "8", "HEAD..@{u}")
    _, modifs = git("status", "--porcelain", "--untracked-files=no")
    return sortie | {"derriere": int(derriere or 0), "devant": int(devant or 0),
                     "nouveautes": [n for n in nouveautes.splitlines() if n][:8], "local": bool(modifs)}


def appliquer():
    etat = verifier()
    if not etat.get("git"):
        return {"ok": False, "erreur": "sans-git"}
    if etat.get("erreur"):
        return {"ok": False, "erreur": etat["erreur"]}
    if etat.get("local"):
        return {"ok": False, "erreur": "local"}
    if etat.get("devant"):
        return {"ok": False, "erreur": "diverge"}
    code, _ = git("pull", "--ff-only", "--quiet", delai=60)
    if code == 0:
        relancer()
    return {"ok": code == 0, "erreur": "" if code == 0 else "pull"} | version()


def relancer():
    """Relance Tokimy à froid : le rechargement à chaud de Quickshell ne voit pas les nouveaux
    fichiers (un nouveau singleton, par exemple) et peut laisser l'interface cassée."""
    commande = ICI / "tokimy"
    subprocess.Popen(["bash", "-c", 'sleep 2; "$0" stop; "$0" start', str(commande)],
                     start_new_session=True, stdin=subprocess.DEVNULL, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)


def modele():
    import modeles
    return {"pret": modeles.actif() is not None} | modeles.liste()


def main():
    actions = {"verifier": verifier, "appliquer": appliquer, "modele": modele}
    if len(sys.argv) != 2 or sys.argv[1] not in actions:
        print(__doc__, file=sys.stderr)
        sys.exit(2)
    try:
        print(json.dumps(actions[sys.argv[1]](), ensure_ascii=False))
    except Exception as e:
        print(json.dumps({"ok": False, "erreur": type(e).__name__}))


if __name__ == "__main__":
    main()
