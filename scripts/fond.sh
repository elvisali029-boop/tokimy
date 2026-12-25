#!/usr/bin/env bash
# Écrit le chemin du fond d'écran à chaque changement.
# Sources : le fond animé posé par Tokimy (mpvpaper), Caelestia, awww/swww, hyprpaper.
caelestia="${XDG_STATE_HOME:-$HOME/.local/state}/caelestia/wallpaper/path.txt"
anime="${XDG_STATE_HOME:-$HOME/.local/state}/tokimy/fond-anime"
ici=$(dirname "$(readlink -f "$0")")
dernier=""
# La vidéo jouée par le mpvpaper de Tokimy, s'il tourne encore (voir fondsanimes.py)
video() {
    local pid="" chemin="" avant="" maintenant=""
    [[ -r $anime ]] || return 1
    { read -r pid; read -r chemin; read -r avant; } < "$anime"
    [[ $pid =~ ^[0-9]+$ && -f $chemin && -r /proc/$pid/cmdline ]] || return 1
    tr '\0' '\n' < "/proc/$pid/cmdline" | head -1 | grep -q '\(^\|/\)mpvpaper$' || return 1
    tr '\0' '\n' < "/proc/$pid/cmdline" | grep -qxF -- "$chemin" || return 1
    # Une autre image choisie dans Caelestia depuis : elle remplace le fond animé
    if [[ -n $avant && -r $caelestia ]]; then
        read -r maintenant < "$caelestia"
        if [[ -n $maintenant && $maintenant != "$avant" ]]; then
            python3 "$ici/fondsanimes.py" arreter >/dev/null
            return 1
        fi
    fi
    echo "$chemin"
}
trouver() {
    local p="" outil
    video && return
    if [[ -r $caelestia ]]; then
        read -r p < "$caelestia"
        [[ -f $p ]] && { echo "$p"; return; }
    fi
    for outil in awww swww; do
        if command -v "$outil" >/dev/null; then
            p=$("$outil" query 2>/dev/null | sed -n 's/.*currently displaying: image: //p' | head -1)
            [[ -f $p ]] && { echo "$p"; return; }
        fi
    done
    if command -v hyprpaper >/dev/null; then
        p=$(hyprctl hyprpaper listactive 2>/dev/null | sed -n 's/^[^/]*\(\/.*\)$/\1/p' | head -1)
        [[ -f $p ]] && echo "$p"
    fi
}
while :; do
    p=$(trouver)
    if [[ -n $p && $p != "$dernier" ]]; then
        echo "$p"
        dernier=$p
    fi
    sleep 3
done
