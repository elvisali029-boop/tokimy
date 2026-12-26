// Le son en barres, pour le widget Visualiseur. cava écoute ce qui sort des haut-parleurs, jamais le micro,
// et ne tourne que si un visualiseur est posé et qu'un lecteur joue. Rien n'est enregistré ni envoyé.
pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: a

    readonly property int nombre: 48 // « bars » dans scripts/visualiseur.conf
    property var niveaux: Array(nombre).fill(0) // 0 à 1, des graves aux aigus
    property bool manque: false // cava n'est pas installé
    readonly property bool voulu: Tokimy.charge && Tokimy.present("visualiseur") && (Tokimy.lecteur?.isPlaying ?? false)
    // Dans l'éditeur sans musique : une forme fixe, pour voir ce qu'on place
    readonly property var exemple: Array.from({ length: nombre }, (_, i) =>
        (0.3 + 0.7 * Math.abs(Math.sin(i * 0.55) * Math.cos(i * 0.21 + 0.4))) * (1 - 0.55 * i / nombre))
    readonly property var valeurs: Tokimy.edition && !proc.running ? exemple : niveaux

    function suivre(): void {
        relance.stop();
        manque = false; // cava a pu être installé entre-temps
        proc.running = voulu;
    }
    onVouluChanged: suivre()
    Component.onCompleted: suivre()

    Process {
        id: proc
        // sh : code 127 si cava n'existe pas
        command: ["sh", "-c", 'exec cava -p "$1"', "sh", `${Quickshell.shellDir}/../scripts/visualiseur.conf`]
        stdout: SplitParser {
            onRead: ligne => {
                const v = ligne.split(";", a.nombre);
                if (v.length === a.nombre)
                    a.niveaux = v.map(n => Math.min(1, Number(n) / 1000 || 0));
            }
        }
        onExited: code => {
            if (code === 127)
                a.manque = true;
            else if (a.voulu)
                relance.restart();
        }
    }
    Timer { id: relance; interval: 3000; onTriggered: proc.running = a.voulu }

    // La musique s'arrête : les barres retombent en douceur
    Timer {
        interval: 33
        repeat: true
        running: !proc.running && a.niveaux.some(n => n > 0)
        onTriggered: a.niveaux = a.niveaux.map(n => n < 0.01 ? 0 : n * 0.8)
    }
}
