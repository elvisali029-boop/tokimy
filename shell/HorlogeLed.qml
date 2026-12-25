import QtQuick

// Panneau à LED : chaque chiffre dessiné sur une grille de 5 × 7 points,
// les points éteints restent visibles, comme sur un tableau d'affichage de gare.
Column {
    id: h
    property real u: 1
    property color teinte: "white"
    property string police: ""
    readonly property real point: 13 * u
    readonly property real ecart: 5 * u
    spacing: 18 * u

    // Police 5 × 7 : une ligne de bits par rangée, de haut en bas
    readonly property var police57: ({
        "0": ["01110", "10001", "10011", "10101", "11001", "10001", "01110"],
        "1": ["00100", "01100", "00100", "00100", "00100", "00100", "01110"],
        "2": ["01110", "10001", "00001", "00010", "00100", "01000", "11111"],
        "3": ["11111", "00010", "00100", "00010", "00001", "10001", "01110"],
        "4": ["00010", "00110", "01010", "10010", "11111", "00010", "00010"],
        "5": ["11111", "10000", "11110", "00001", "00001", "10001", "01110"],
        "6": ["00110", "01000", "10000", "11110", "10001", "10001", "01110"],
        "7": ["11111", "00001", "00010", "00100", "01000", "01000", "01000"],
        "8": ["01110", "10001", "10001", "01110", "10001", "10001", "01110"],
        "9": ["01110", "10001", "10001", "01111", "00001", "00010", "01100"],
        ":": ["0", "0", "1", "0", "1", "0", "0"],
        " ": ["00000", "00000", "00000", "00000", "00000", "00000", "00000"]
    })
    readonly property string texte: `${Tokimy.heures.padStart(2, " ")}:${Tokimy.minutes}`

    Row {
        spacing: h.ecart * 2.6
        Repeater {
            model: h.texte.split("")
            Grid {
                id: lettre
                required property string modelData
                readonly property var lignes: h.police57[modelData] ?? h.police57[" "]
                columns: lignes[0].length
                spacing: h.ecart
                Repeater {
                    model: lettre.lignes.length * lettre.columns
                    Rectangle {
                        required property int index
                        readonly property bool allume: lettre.lignes[Math.floor(index / lettre.columns)][index % lettre.columns] === "1"
                        width: h.point
                        height: h.point
                        radius: width / 2
                        color: h.teinte
                        opacity: allume ? 1 : 0.09
                        Behavior on opacity { NumberAnimation { duration: 180 } }
                    }
                }
            }
        }
    }
    Txt {
        anchors.horizontalCenter: parent.horizontalCenter
        text: Tokimy.jour
        color: h.teinte
        opacity: 0.85
        font { family: h.police; weight: Font.Medium; pixelSize: 26 * h.u; letterSpacing: 2 * h.u }
    }
}
