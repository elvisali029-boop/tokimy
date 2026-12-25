#!/usr/bin/env python3
"""Fonds animés : des vidéos à chercher, télécharger, puis mettre en fond d'écran.

fondsanimes.py chercher '<json>'     -> des résultats (thème ou texte, 4K, suite pour les suivants)
fondsanimes.py telecharger '<json>'  -> enregistre la vidéo dans le dossier (une ligne JSON par étape)
fondsanimes.py liste [<nombre>]      -> les vidéos du dossier, de la plus récente à la plus ancienne
fondsanimes.py dossier               -> le dossier des fonds animés
fondsanimes.py appliquer <chemin>    -> met la vidéo en fond, en boucle et sans le son (mpvpaper)
fondsanimes.py arreter               -> arrête le fond animé lancé par Tokimy (le fond fixe revient)
fondsanimes.py reprendre             -> relance le fond animé de la dernière session (démarrage)

fondsanimes.py cle                   -> lit une clé Pixabay sur l'entrée standard, la vérifie et la garde
fondsanimes.py cle-effacer           -> oublie la clé Pixabay
fondsanimes.py sources               -> les sources prêtes ({"pixabay": bool})

Deux sources :
- anime : Pixabay, des boucles anime, lofi, pixel art… gratuites, jusqu'en 4K. Il faut une clé
  gratuite (compte pixabay.com), gardée dans ~/.config/tokimy/pixabay.key, lisible par vous seul.
  Le texte cherché et la clé ne vont qu'à pixabay.com ; les réponses sont gardées 24 h, comme
  Pixabay le demande.
- nature : Wikimedia Commons, des vidéos sous licence libre, sans compte ni clé. Seul le texte
  cherché est envoyé.
L'auteur et la licence de chaque vidéo téléchargée sont gardés dans le dossier (.credits.json).
Le dossier est Vidéos/Wallpapers (d'après user-dirs.dirs).

La vidéo est jouée par mpvpaper, sous les widgets, et se met en pause quand une fenêtre plein
écran la cache. Tokimy n'arrête jamais que le mpvpaper qu'il a lancé lui-même (noté dans
~/.local/state/tokimy/fond-anime). Choisir une autre image dans Caelestia remplace le fond animé.
"""
import hashlib
import html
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

COMMONS = "https://commons.wikimedia.org/w/api.php"
TELECHARGEMENTS = "https://upload.wikimedia.org/"
MINIATURES = ("https://thumb.wikimedia.org/", TELECHARGEMENTS)
AGENT = {"User-Agent": "tokimy-widgets/0.1 (https://github.com/elvisali029-boop/tokimy)"}
CACHE = Path(os.environ.get("XDG_CACHE_HOME") or Path.home() / ".cache") / "tokimy"
VIDEOS = {".mp4", ".webm", ".mkv", ".mov", ".m4v", ".ogv"}
FORMATS = {"video/webm": ".webm", "video/mp4": ".mp4", "video/ogg": ".ogv", "application/ogg": ".ogv"}
MAX_OCTETS = 600 * 1024 * 1024
PIXABAY = "https://pixabay.com/api/videos/"
CDN = "https://cdn.pixabay.com/"
CLE = Path(os.environ.get("XDG_CONFIG_HOME") or Path.home() / ".config") / "tokimy" / "pixabay.key"
CLE_FORME = re.compile(r"\d{1,12}-[0-9a-fA-F]{20,40}")
# Thèmes anime, cherchés sur Pixabay ; seules les vidéos marquées anime (ou pixel art) sont gardées
ANIME = {
    "ville": "anime city night", "lofi": "lofi anime", "pluie": "anime rain", "sakura": "anime cherry blossom",
    "ciel": "anime sky clouds", "couchant": "anime sunset", "chambre": "anime room", "train": "anime train",
    "nuit": "anime starry night", "cyberpunk": "cyberpunk anime", "paysage": "anime landscape", "pixel": "pixel art",
}
MOTS_ANIME = ("anime", "manga", "lofi", "lo-fi", "otaku", "kawaii", "chibi", "ghibli", "japanese animation")
ETATS = Path(os.environ.get("XDG_STATE_HOME") or Path.home() / ".local/state")
ETAT = ETATS / "tokimy" / "fond-anime"  # pid, vidéo, fond de Caelestia au moment de la pose
OPTIONS_MPV = "no-audio loop panscan=1.0 hwdec=auto-safe"
PAR_PAGE = 50
DUREE_MAX = 150
VIDEOINFO = {"prop": "videoinfo", "viprop": "url|size|mime|extmetadata|derivatives", "viurlwidth": 480,
             "viextmetadatafilter": "Artist|LicenseShortName"}
# Chaque thème parcourt des catégories de Commons : plus sûr que le moteur de recherche, souvent saturé
THEMES = {
    "espace": ["Videos from the International Space Station", "Videos of Earth from space",
               "Videos of the Milky Way Galaxy", "Time-lapse videos of astronomy"],
    "aurores": ["Videos of polar aurora", "Videos of aurora borealis viewed from space",
                "Videos of aurora australis viewed from space"],
    "ciel": ["Time-lapse videos of clouds", "Videos of clouds", "Time-lapse videos of sky"],
    "couchant": ["Time-lapse videos of sunsets", "Time-lapse videos of sunrises"],
    "mer": ["Videos of oceans", "Videos of seas", "Videos of beaches"],
    "nature": ["Videos of forests", "Videos of waterfalls", "Videos of rivers", "Time-lapse videos of nature"],
    "pluie": ["Videos of rain", "Videos of lightning", "Time-lapse videos of storms on Earth"],
    "neige": ["Videos of snow", "Time-lapse videos of snow"],
    "ville": ["Time-lapse videos of cities", "Time-lapse videos of streets", "Hyperlapse videos"],
    "feu": ["Videos of fire", "Time-lapse videos of fire", "Videos of fireworks"],
    "sousmarin": ["Underwater videos"],
    "abstrait": ["Videos of fractals"],
}


class Occupe(Exception):
    """Le moteur de recherche de Commons refuse pour l'instant (trop de demandes)."""


class CleRefusee(Exception):
    """Pixabay refuse la clé (fausse, ou supprimée depuis)."""


class Limite(Exception):
    """Trop de demandes à Pixabay d'un coup (100 par minute)."""


def videos_xdg():
    """Le dossier Vidéos de l'utilisateur, d'après user-dirs.dirs (Vidéos, Videos…)."""
    maison = Path.home()
    conf = Path(os.environ.get("XDG_CONFIG_HOME") or maison / ".config") / "user-dirs.dirs"
    try:
        for ligne in conf.read_text().splitlines():
            m = re.match(r'\s*XDG_VIDEOS_DIR="(.*)"', ligne)
            if m:
                return Path(m.group(1).replace("$HOME", str(maison)))
    except OSError:
        pass
    return maison / "Videos"


def dossier():
    if os.environ.get("TOKIMY_FONDS_ANIMES"):
        return Path(os.environ["TOKIMY_FONDS_ANIMES"]).expanduser()
    return videos_xdg() / "Wallpapers"


def demander(params, essais=3):
    q = dict(params, format="json", formatversion="2")
    url = f"{COMMONS}?{urllib.parse.urlencode(q)}"
    with urllib.request.urlopen(urllib.request.Request(url, headers=AGENT), timeout=20) as r:
        d = json.load(r)
    erreur = d.get("error")
    if erreur:
        if "busy" in str(erreur.get("info", "")).lower() and essais > 1:
            time.sleep(6 / essais)  # 2 s, puis 3 s
            return demander(params, essais - 1)
        raise Occupe() if "busy" in str(erreur.get("info", "")).lower() else ValueError(erreur.get("code"))
    return d


def en_cache(cle, duree, calcul):
    """Garde une réponse (une heure pour Commons, 24 h pour Pixabay) : revenir sur une recherche
    ne redemande rien. La clé Pixabay ne fait jamais partie du nom du fichier."""
    dos = CACHE / "fondsanimes"
    f = dos / (hashlib.sha256(cle.encode()).hexdigest()[:24] + ".json")
    try:
        if time.time() - f.stat().st_mtime < duree:
            return json.loads(f.read_text())
    except (OSError, ValueError):
        pass
    v = calcul()
    dos.mkdir(parents=True, exist_ok=True)
    tmp = f.with_suffix(f".{os.getpid()}.tmp")
    tmp.write_text(json.dumps(v))
    os.replace(tmp, f)
    return v


def texte_simple(valeur, n=80):
    """Le texte d'un champ de Commons, sans balises HTML."""
    t = html.unescape(re.sub(r"<[^>]+>", "", str(valeur or "")))
    return re.sub(r"\s+", " ", t).strip()[:n]


def variante(info, k4):
    """La meilleure version de la vidéo : 4K au plus si demandé, sinon Full HD au plus (plus léger)."""
    limite = 4096 if k4 else 2048
    duree = float(info.get("duration") or 0)
    choix = []
    w, h = int(info.get("width") or 0), int(info.get("height") or 0)
    ext = FORMATS.get(info.get("mime", ""))
    if ext and max(w, h) <= limite and int(info.get("size") or 0) <= MAX_OCTETS:
        choix.append((w, h, int(info.get("size") or 0), info.get("url", ""), ext, 1))
    for d in info.get("derivatives") or []:
        if not str(d.get("type", "")).startswith("video/webm"):
            continue  # ni flux DASH ni HLS : un seul fichier
        dw, dh = int(d.get("width") or 0), int(d.get("height") or 0)
        octets = int(float(d.get("bandwidth") or 0) * duree / 8)
        if max(dw, dh) <= limite and octets <= MAX_OCTETS:
            choix.append((dw, dh, octets, d.get("src", ""), ".webm", 0))
    choix = [c for c in choix if c[3].startswith(TELECHARGEMENTS)]
    return max(choix, key=lambda c: (c[0] * c[1], c[5]), default=None)


def nom_fichier(titre, ext, hauteur):
    base = re.sub(r"\.[A-Za-z0-9]+$", "", titre.removeprefix("File:"))
    slug = re.sub(r"[^A-Za-z0-9]+", "-", base).strip("-").lower()[:50] or "video"
    return f"commons-{slug}-{hashlib.sha1(titre.encode()).hexdigest()[:6]}-{hauteur}p{ext}"


def deja(nom):
    p = dossier() / nom
    return str(p) if p.exists() else ""


def titre_valide(titre):
    return isinstance(titre, str) and titre.startswith("File:") and 6 < len(titre) <= 255 and "\n" not in titre


def interroger(q):
    return en_cache(json.dumps(q, sort_keys=True), 3600, lambda: demander(q))


def lire_cle():
    try:
        c = CLE.read_text().strip()
    except OSError:
        return ""
    return c if CLE_FORME.fullmatch(c) else ""


def demander_pixabay(params, cle):
    url = f"{PIXABAY}?{urllib.parse.urlencode(dict(params, key=cle))}"
    try:
        with urllib.request.urlopen(urllib.request.Request(url, headers=AGENT), timeout=20) as r:
            return json.load(r)
    except urllib.error.HTTPError as e:
        if e.code == 429:
            raise Limite() from None
        if e.code in (400, 401, 403):
            raise CleRefusee() from None
        raise ConnectionError(e.code) from None  # jamais l'URL (elle contient la clé) dans une erreur


def pixabay(params, cle):
    return en_cache(json.dumps({"pixabay": params}, sort_keys=True), 86400, lambda: demander_pixabay(params, cle))


def variante_pixabay(hit, k4):
    """4K (large) si demandé, sinon Full HD (medium) : la même règle que pour Commons."""
    videos = hit.get("videos") or {}
    for nom in (("large",) if k4 else ("medium", "small")):
        r = videos.get(nom) or {}
        w, h, octets = int(r.get("width") or 0), int(r.get("height") or 0), int(r.get("size") or 0)
        url, mini = str(r.get("url", "")), str(r.get("thumbnail") or (videos.get("medium") or {}).get("thumbnail") or "")
        if (url.startswith(CDN + "video/") and mini.startswith(CDN) and w and (w >= 3800 or not k4)
                and max(w, h) <= (4096 if k4 else 2048) and octets <= MAX_OCTETS):
            return w, h, octets, url, mini
    return None


def est_anime(hit, pixel):
    tags = str(hit.get("tags", "")).lower()
    return any(m in tags for m in (("pixel",) if pixel else MOTS_ANIME))


def chercher_pixabay(params):
    cle = lire_cle()
    if not cle:
        return {"ok": False, "erreur": "cle-manquante"}
    texte, k4 = str(params.get("texte", "")).strip()[:80], bool(params.get("k4", False))
    theme = params.get("theme") if params.get("theme") in ANIME else "ville"
    pixel = not texte and theme == "pixel" or "pixel" in texte.lower()
    q = (texte if re.search(r"anime|manga|lofi|pixel", texte, re.I) else f"{texte} anime") if texte else ANIME[theme]
    suite = params.get("suite") if isinstance(params.get("suite"), dict) else {}
    page = max(1, min(int(suite.get("page", 1) or 1), 10))
    d = pixabay({"q": q, "video_type": "all", "safesearch": "true", "order": "popular", "per_page": PAR_PAGE,
                 "page": page, "min_width": 3840 if k4 else 1280}, cle)
    resultats = []
    for hit in d.get("hits", []):
        v = variante_pixabay(hit, k4)
        duree = float(hit.get("duration") or 0)
        ident = hit.get("id")
        if not v or not isinstance(ident, int) or v[0] < 1.2 * v[1] or not 3 <= duree <= DUREE_MAX:
            continue
        if not est_anime(hit, pixel):
            continue  # une vraie ville la nuit, un tunnel abstrait… : pas de l'anime
        tags = [t.strip() for t in str(hit.get("tags", "")).split(",") if t.strip()]
        page_url = str(hit.get("pageURL", ""))
        resultats.append({
            "id": f"pixabay:{ident}", "titre": texte_simple(" · ".join(t.capitalize() for t in tags[:4]), 70),
            "miniature": v[4], "largeur": v[0], "hauteur": v[1], "octets": v[2], "duree": round(duree),
            "auteur": texte_simple(hit.get("user")), "licence": "Licence Pixabay",
            "page": page_url if page_url.startswith("https://pixabay.com/") else "",
            "chemin": deja(f"pixabay-{ident}-{v[1]}p.mp4")})
    encore = page < 10 and page * PAR_PAGE < int(d.get("totalHits") or 0)
    return {"resultats": resultats, "suite": {"page": page + 1} if encore else {}, "encore": encore}


def chercher(params):
    if params.get("source") == "anime":
        return chercher_pixabay(params)
    return chercher_commons(params)


def chercher_commons(params):
    """Un thème parcourt ses catégories ; un texte passe par le moteur de recherche de Commons.
    « suite » (rendu par la page précédente) donne où reprendre pour les fonds suivants."""
    texte = str(params.get("texte", "")).strip()[:100]
    k4 = bool(params.get("k4", False))
    suite = params.get("suite") if isinstance(params.get("suite"), dict) else None
    pages, nouvelle = [], {}
    if texte:
        depart = max(0, min(int((suite or {}).get("depart", 0) or 0), 9950))
        d = interroger({"action": "query", "generator": "search", "gsrnamespace": 6, "gsrlimit": PAR_PAGE,
                        "gsroffset": depart, "gsrsearch": f"{texte} filetype:video", **VIDEOINFO})
        pages = sorted(d.get("query", {}).get("pages", []), key=lambda p: p.get("index", 0))
        if "gsroffset" in d.get("continue", {}):
            nouvelle["depart"] = d["continue"]["gsroffset"]
    else:
        for c in THEMES.get(params.get("theme"), THEMES["espace"]):
            if suite is not None and c not in suite:
                continue  # catégorie déjà parcourue jusqu'au bout
            q = {"action": "query", "generator": "categorymembers", "gcmtitle": f"Category:{c}", "gcmtype": "file",
                 "gcmlimit": PAR_PAGE, "gcmsort": "timestamp", "gcmdir": "desc", **VIDEOINFO}
            if suite is not None:
                q["gcmcontinue"] = str(suite[c])[:300]
            d = interroger(q)
            pages += d.get("query", {}).get("pages", [])
            if "gcmcontinue" in d.get("continue", {}):
                nouvelle[c] = d["continue"]["gcmcontinue"]
    resultats, vus = [], set()
    for p in pages:
        if p.get("title") in vus:
            continue  # une vidéo rangée dans deux catégories du thème
        vus.add(p.get("title"))
        info = (p.get("videoinfo") or [{}])[0]
        w, h = int(info.get("width") or 0), int(info.get("height") or 0)
        duree = float(info.get("duration") or 0)
        # un fond : en paysage, au moins 1280 de large, assez long pour boucler, pas un documentaire
        if not titre_valide(p.get("title")) or w < 1280 or w < 1.2 * h or not 3 <= duree <= DUREE_MAX:
            continue
        v = variante(info, k4)
        mini = info.get("thumburl", "")
        if not v or not mini.startswith(MINIATURES) or (k4 and v[0] < 3800):
            continue
        if v[2] < 40_000 * duree:
            continue  # quelques Ko par seconde : une image presque fixe ou noire
        meta = info.get("extmetadata") or {}
        resultats.append({
            "id": p["title"], "titre": texte_simple(re.sub(r"\.[A-Za-z0-9]+$", "", p["title"][5:]), 70),
            "miniature": mini, "largeur": v[0], "hauteur": v[1], "octets": v[2],
            "duree": round(duree),
            "auteur": texte_simple(meta.get("Artist", {}).get("value")),
            "licence": texte_simple(meta.get("LicenseShortName", {}).get("value"), 30),
            "page": info.get("descriptionurl", ""), "chemin": deja(nom_fichier(p["title"], v[4], v[1]))})
    return {"resultats": resultats, "suite": nouvelle, "encore": bool(nouvelle)}


def noter_credit(nom, credit):
    """Auteur et licence, à côté des vidéos : une licence libre demande de pouvoir les retrouver."""
    f = dossier() / ".credits.json"
    try:
        tout = json.loads(f.read_text())
    except (OSError, ValueError):
        tout = {}
    tout[nom] = credit
    tmp = f.with_name(f".credits.{os.getpid()}.tmp")
    tmp.write_text(json.dumps(tout, ensure_ascii=False, indent=1))
    os.replace(tmp, f)


def recevoir(url, nom, ident, prevu, credit):
    """Enregistre la vidéo dans le dossier, avec une ligne JSON de progression toutes les 0,2 s."""
    dos = dossier()
    dos.mkdir(parents=True, exist_ok=True)
    final = dos / nom
    if final.exists():
        return {"ok": True, "chemin": str(final), "deja": True}
    part = dos / f".{nom}.part"
    dernier = 0.0
    try:
        with urllib.request.urlopen(urllib.request.Request(url, headers=AGENT), timeout=30) as r, open(part, "wb") as f:
            total = int(r.headers.get("Content-Length") or 0)
            if total > MAX_OCTETS:
                raise ValueError("trop gros")
            recu = 0
            for bloc in iter(lambda: r.read(1 << 16), b""):
                f.write(bloc)
                recu += len(bloc)
                if recu > MAX_OCTETS:
                    raise ValueError("trop gros")
                if time.monotonic() - dernier > 0.2:
                    dernier = time.monotonic()
                    print(json.dumps({"id": ident, "recu": recu, "total": total or prevu}), flush=True)
        if total and recu != total:
            raise ConnectionError("incomplet")
        os.replace(part, final)
    except (urllib.error.URLError, TimeoutError, ConnectionError, http.client.HTTPException):
        part.unlink(missing_ok=True)
        return {"ok": False, "erreur": "reseau"}
    except (OSError, ValueError):
        part.unlink(missing_ok=True)
        return {"ok": False, "erreur": "disque"}
    try:
        noter_credit(nom, credit)
    except OSError:
        pass
    return {"ok": True, "chemin": str(final)}


def telecharger(params):
    ident, k4 = str(params.get("id", "")), bool(params.get("k4", False))
    m = re.fullmatch(r"pixabay:(\d{1,12})", ident)
    if m:
        cle = lire_cle()
        if not cle:
            return {"ok": False, "erreur": "cle-manquante"}
        hit = (pixabay({"id": m.group(1)}, cle).get("hits") or [{}])[0]
        v = variante_pixabay(hit, k4)
        if not v or str(hit.get("id")) != m.group(1):
            return {"ok": False, "erreur": "refuse"}
        page_url = str(hit.get("pageURL", ""))
        return recevoir(v[3], f"pixabay-{m.group(1)}-{v[1]}p.mp4", ident, v[2], {
            "source": "Pixabay", "titre": texte_simple(hit.get("tags"), 200), "auteur": texte_simple(hit.get("user"), 200),
            "licence": "Licence Pixabay", "page": page_url if page_url.startswith("https://pixabay.com/") else ""})
    if not titre_valide(ident):
        return {"ok": False, "erreur": "id"}
    d = demander({"action": "query", "titles": ident, "prop": "videoinfo",
                  "viprop": "url|size|mime|extmetadata|derivatives", "viextmetadatafilter": "Artist|LicenseShortName"})
    page = (d.get("query", {}).get("pages") or [{}])[0]
    info = (page.get("videoinfo") or [{}])[0]
    v = variante(info, k4)
    if not v:
        return {"ok": False, "erreur": "refuse"}
    meta = info.get("extmetadata") or {}
    return recevoir(v[3], nom_fichier(ident, v[4], v[1]), ident, v[2], {
        "source": "Wikimedia Commons", "titre": ident[5:], "page": info.get("descriptionurl", ""),
        "auteur": texte_simple(meta.get("Artist", {}).get("value"), 200),
        "licence": texte_simple(meta.get("LicenseShortName", {}).get("value"), 60)})


def enregistrer_cle():
    """La clé arrive par l'entrée standard (jamais en argument, visible de tous dans la liste des processus)."""
    cle = sys.stdin.readline().strip()
    if not CLE_FORME.fullmatch(cle):
        return {"ok": False, "erreur": "forme"}
    try:
        demander_pixabay({"q": "anime", "per_page": 3}, cle)
    except Limite:
        pass  # la clé est bonne, Pixabay demande seulement d'attendre un peu
    CLE.parent.mkdir(parents=True, exist_ok=True)
    tmp = CLE.with_name(f".pixabay.{os.getpid()}.tmp")
    fd = os.open(tmp, os.O_WRONLY | os.O_CREAT | os.O_TRUNC, 0o600)
    with os.fdopen(fd, "w") as f:
        f.write(cle + "\n")
    os.replace(tmp, CLE)
    return {"ok": True}


def image(chemin, largeur=480):
    """Une image de la vidéo (vers la première seconde), en cache, refaite si la vidéo change."""
    p = Path(chemin)
    st = p.stat()
    cle = hashlib.sha256(f"{p}:{st.st_mtime_ns}:{st.st_size}:{largeur}".encode()).hexdigest()[:24]
    sortie = CACHE / "miniatures" / f"{cle}.jpg"
    if sortie.exists():
        return str(sortie)
    if not shutil.which("ffmpeg"):
        return ""
    sortie.parent.mkdir(parents=True, exist_ok=True)
    tmp = sortie.with_name(f"{cle}.{os.getpid()}.tmp.jpg")
    for debut in ("1", "0"):  # une vidéo de moins d'une seconde : la toute première image
        try:
            subprocess.run(["ffmpeg", "-nostdin", "-loglevel", "error", "-y", "-ss", debut, "-i", str(p.resolve()),
                            "-frames:v", "1", "-vf", f"scale={largeur}:-2", str(tmp)], capture_output=True, timeout=30)
        except (OSError, subprocess.TimeoutExpired):
            break
        if tmp.exists() and tmp.stat().st_size:
            os.replace(tmp, sortie)
            return str(sortie)
    tmp.unlink(missing_ok=True)
    return ""


def liste(nombre):
    d = dossier()
    try:
        fichiers = [p for p in d.iterdir() if p.is_file() and p.suffix.lower() in VIDEOS and not p.name.startswith(".")]
    except OSError:
        fichiers = []
    fichiers.sort(key=lambda p: p.stat().st_mtime, reverse=True)
    try:
        credits = json.loads((d / ".credits.json").read_text())
    except (OSError, ValueError):
        credits = {}
    sortie = []
    for p in fichiers[:nombre]:
        c = credits.get(p.name) if isinstance(credits.get(p.name), dict) else {}
        sortie.append({"chemin": str(p), "nom": p.name, "miniature": image(p), "auteur": c.get("auteur", ""),
                       "licence": c.get("licence", ""), "page": c.get("page", "")})
    return {"dossier": str(d), "total": len(fichiers), "fonds": sortie}


def fond_caelestia():
    try:
        return (ETATS / "caelestia" / "wallpaper" / "path.txt").read_text().split("\n")[0].strip()
    except OSError:
        return ""


def lecteur():
    """Le mpvpaper lancé par Tokimy s'il tourne encore : (pid, vidéo), sinon None."""
    try:
        pid, chemin = ETAT.read_text().split("\n")[:2]
        pid = int(pid)
        argv = Path(f"/proc/{pid}/cmdline").read_bytes().split(b"\0")
    except (OSError, ValueError):
        return None
    # le même programme sur la même vidéo : jamais un autre processus qui aurait repris ce numéro
    if Path(os.fsdecode(argv[0])).name != "mpvpaper" or os.fsencode(chemin) not in argv:
        return None
    return pid, chemin


def arreter():
    actuel = lecteur()
    if actuel:
        try:
            os.kill(actuel[0], signal.SIGTERM)
        except OSError:
            pass
    ETAT.unlink(missing_ok=True)
    return {"ok": True, "arrete": actuel is not None}


def appliquer(chemin):
    p = Path(chemin).expanduser().absolute()
    if not p.is_file() or p.suffix.lower() not in VIDEOS or "\n" in str(p):
        return {"ok": False, "erreur": "fichier"}
    if not shutil.which("mpvpaper"):
        return {"ok": False, "erreur": "outil"}
    arreter()
    try:
        # sa propre session : le fond reste si Tokimy est relancé ou fermé
        proc = subprocess.Popen(["mpvpaper", "-p", "-a", "FULL", "-o", OPTIONS_MPV, "ALL", str(p)],
                                stdin=subprocess.DEVNULL, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL,
                                start_new_session=True)
    except OSError:
        return {"ok": False, "erreur": "outil"}
    try:
        proc.wait(timeout=1.5)  # arrêté tout de suite : vidéo illisible, ou pas de session Wayland
        return {"ok": False, "erreur": "lecture"}
    except subprocess.TimeoutExpired:
        pass
    ETAT.parent.mkdir(parents=True, exist_ok=True)
    tmp = ETAT.with_name(f".fond-anime.{os.getpid()}")
    tmp.write_text(f"{proc.pid}\n{p}\n{fond_caelestia()}\n")
    os.replace(tmp, ETAT)
    return {"ok": True, "chemin": str(p), "outil": "mpvpaper"}


def reprendre():
    """Au démarrage de Tokimy : relance le fond animé de la dernière session s'il ne tourne plus."""
    if lecteur():
        return {"ok": True, "deja": True}
    try:
        lignes = ETAT.read_text().split("\n")
    except OSError:
        return {"ok": True, "rien": True}
    chemin, avant = (lignes + ["", "", ""])[1:3]
    # pas de vidéo, ou une autre image choisie dans Caelestia depuis : on n'y touche plus
    if not Path(chemin).is_file() or (avant and fond_caelestia() not in ("", avant)):
        ETAT.unlink(missing_ok=True)
        return {"ok": True, "rien": True}
    return appliquer(chemin)


def main():
    signal.signal(signal.SIGTERM, lambda *_: sys.exit(1))
    a = sys.argv[1:]
    try:
        if a[:1] == ["chercher"] and len(a) == 2:
            fin = chercher(json.loads(a[1]))
        elif a[:1] == ["telecharger"] and len(a) == 2:
            fin = telecharger(json.loads(a[1]))
        elif a[:1] == ["liste"] and len(a) <= 2:
            fin = liste(max(1, min(int(a[1]) if len(a) == 2 else 48, 2000)))
        elif a == ["dossier"]:
            fin = {"dossier": str(dossier())}
        elif a[:1] == ["appliquer"] and len(a) == 2:
            fin = appliquer(a[1])
        elif a == ["arreter"]:
            fin = arreter()
        elif a == ["reprendre"]:
            fin = reprendre()
        elif a == ["cle"]:
            fin = enregistrer_cle()
        elif a == ["cle-effacer"]:
            CLE.unlink(missing_ok=True)
            fin = {"ok": True}
        elif a == ["sources"]:
            fin = {"pixabay": lire_cle() != ""}
        else:
            print(__doc__, file=sys.stderr)
            sys.exit(2)
    except Occupe:
        fin = {"ok": False, "erreur": "occupe"}
    except CleRefusee:
        fin = {"ok": False, "erreur": "cle"}
    except Limite:
        fin = {"ok": False, "erreur": "limite"}
    except (urllib.error.URLError, TimeoutError, ConnectionError, http.client.HTTPException, ValueError):
        fin = {"ok": False, "erreur": "reseau"}
    print(json.dumps(fin, ensure_ascii=False), flush=True)


if __name__ == "__main__":
    main()
