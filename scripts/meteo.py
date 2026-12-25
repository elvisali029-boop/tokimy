#!/usr/bin/env python3
"""Météo sans clé d'API.

meteo.py chercher <ville>      -> liste JSON de lieux
meteo.py prevoir <lat> <lon>   -> temps actuel, prochaines heures et 3 jours (Open-Meteo, repli MET Norway)
meteo.py wttr <langue> [<lat> <lon>]  -> comme le HUD de Caelestia : wttr.in, lieu deviné sans ville
"""
import datetime
import json
import os
import re
import sys
import urllib.parse
import urllib.request
from pathlib import Path

CACHE = Path(os.environ.get("XDG_CACHE_HOME", Path.home() / ".cache")) / "tokimy"


def get(url):
    req = urllib.request.Request(url, headers={"User-Agent": "tokimy-widgets/0.1"})
    with urllib.request.urlopen(req, timeout=10) as r:
        return json.load(r)


def chercher(ville):
    q = urllib.parse.urlencode({"name": ville, "count": 5, "language": "fr"})
    r = get(f"https://geocoding-api.open-meteo.com/v1/search?{q}")
    return [{"nom": v["name"], "region": ", ".join(x for x in (v.get("admin1"), v.get("country")) if x),
             "lat": round(v["latitude"], 3), "lon": round(v["longitude"], 3)}
            for v in r.get("results", [])]


def etat_wmo(c):
    if c <= 1: return "clair"
    if c == 2: return "variable"
    if c == 3: return "couvert"
    if c in (45, 48): return "brouillard"
    if c >= 95: return "orage"
    if c in (71, 73, 75, 77, 85, 86): return "neige"
    return "pluie"


def open_meteo(lat, lon):
    r = get("https://api.open-meteo.com/v1/forecast?" + urllib.parse.urlencode({
        "latitude": lat, "longitude": lon, "timezone": "auto", "forecast_days": 3, "forecast_hours": 7,
        "current": "temperature_2m,relative_humidity_2m,weather_code,is_day",
        "hourly": "temperature_2m,weather_code,is_day",
        "daily": "temperature_2m_max,temperature_2m_min,weather_code"}))
    c, d, h = r["current"], r["daily"], r["hourly"]
    # heure locale du lieu : « 2026-12-25T14:00 »
    return {"temp": round(c["temperature_2m"]), "humidite": round(c["relative_humidity_2m"]),
            "etat": etat_wmo(int(c["weather_code"])), "jour": bool(c["is_day"]),
            "heures": [{"heure": int(t[11:13]), "temp": round(a), "etat": etat_wmo(int(k)), "jour": bool(j)}
                       for t, a, k, j in zip(h["time"], h["temperature_2m"], h["weather_code"], h["is_day"])],
            "jours": [{"date": j, "max": round(a), "min": round(b), "etat": etat_wmo(int(k))}
                      for j, a, b, k in zip(d["time"], d["temperature_2m_max"], d["temperature_2m_min"], d["weather_code"])]}


def etat_met(s):
    if "thunder" in s: return "orage"
    if "snow" in s or "sleet" in s: return "neige"
    if "rain" in s: return "pluie"
    if s.startswith(("clearsky", "fair")): return "clair"
    if s.startswith("partlycloudy"): return "variable"
    return "brouillard" if s.startswith("fog") else "couvert"


def met_norway(lat, lon):
    serie = get(f"https://api.met.no/weatherapi/locationforecast/2.0/compact?lat={lat}&lon={lon}")["properties"]["timeseries"]

    def symbole(e):
        for k in ("next_1_hours", "next_6_hours", "next_12_hours"):
            if k in e["data"]:
                return e["data"][k]["summary"]["symbol_code"]
        return "cloudy"

    jours = {}
    for e in serie:
        # heure solaire approchée : suffisant pour regrouper par jour
        t = datetime.datetime.fromisoformat(e["time"].replace("Z", "+00:00")) + datetime.timedelta(hours=lon / 15)
        jours.setdefault(t.date().isoformat(), []).append((abs(t.hour - 13), e["data"]["instant"]["details"]["air_temperature"], symbole(e)))
    c = serie[0]["data"]["instant"]["details"]
    s = symbole(serie[0])
    heures = [(datetime.datetime.fromisoformat(e["time"].replace("Z", "+00:00")) + datetime.timedelta(hours=round(lon / 15)), e) for e in serie[:7]]
    return {"temp": round(c["air_temperature"]), "humidite": round(c["relative_humidity"]),
            "etat": etat_met(s), "jour": not s.endswith("_night"),
            "heures": [{"heure": t.hour, "temp": round(e["data"]["instant"]["details"]["air_temperature"]),
                        "etat": etat_met(symbole(e)), "jour": not symbole(e).endswith("_night")} for t, e in heures],
            "jours": [{"date": j, "max": round(max(x[1] for x in v)), "min": round(min(x[1] for x in v)), "etat": etat_met(min(v)[2])}
                      for j, v in list(jours.items())[:3]]}


def prevoir(lat, lon):
    fichier = CACHE / f"meteo_{lat}_{lon}.json"
    for source in (open_meteo, met_norway):
        try:
            r = source(lat, lon)
        except Exception:
            continue
        CACHE.mkdir(parents=True, exist_ok=True)
        tmp = fichier.with_suffix(".tmp")
        tmp.write_text(json.dumps(r))
        os.replace(tmp, fichier)
        return r
    if fichier.exists():
        return json.loads(fichier.read_text()) | {"cache": True}
    return {"erreur": True}


def wttr(langue, lat=None, lon=None):
    langue = langue if re.fullmatch(r"[a-z]{2}", langue) else "en"
    lieu = f"{lat},{lon}" if lat is not None else ""
    fichier = CACHE / f"wttr_{lieu.replace(',', '_') or 'auto'}_{langue}.json"
    try:
        j = get(f"https://wttr.in/{lieu}?format=j1&lang={langue}")
        c = j["current_condition"][0]
        r = {"temp": int(c["temp_C"]), "ressenti": int(c["FeelsLikeC"]), "humidite": int(c["humidity"]),
             "description": (c.get(f"lang_{langue}") or c["weatherDesc"])[0]["value"].strip(),
             "jours": [{"date": d["date"], "max": int(d["maxtempC"])} for d in j.get("weather", [])[:4]]}
    except Exception:
        if fichier.exists():
            return json.loads(fichier.read_text()) | {"cache": True}
        return {"erreur": True}
    CACHE.mkdir(parents=True, exist_ok=True)
    tmp = fichier.with_suffix(".tmp")
    tmp.write_text(json.dumps(r))
    os.replace(tmp, fichier)
    return r


if __name__ == "__main__":
    if sys.argv[1] == "wttr":
        print(json.dumps(wttr(sys.argv[2], *map(float, sys.argv[3:5])) if len(sys.argv) == 5 else wttr(sys.argv[2])))
    elif sys.argv[1] == "chercher":
        try:
            print(json.dumps(chercher(sys.argv[2])))
        except Exception:
            print(json.dumps({"erreur": True}))
    else:
        print(json.dumps(prevoir(float(sys.argv[2]), float(sys.argv[3]))))
