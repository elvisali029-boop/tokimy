import QtQuick

// Écran à cristaux liquides, comme une montre des années 80 : chiffres à sept segments penchés,
// segments éteints encore visibles, deux points qui battent la seconde, secondes en petit.
Column {
    id: h
    property real u: 1
    property color teinte: "white"
    property string police: ""
    readonly property int sec: Tokimy.date.getSeconds()
    readonly property string hh: Tokimy.heures.padStart(2, " ")
    spacing: 14 * u

    readonly property var carte: ({ "0": "abcdef", "1": "bc", "2": "abged", "3": "abgcd", "4": "fgbc", "5": "afgcd",
        "6": "afgedc", "7": "abc", "8": "abcdefg", "9": "abcdfg", " ": "" })

    component Segment: Rectangle {
        required property Item chiffre
        property string nom
        radius: chiffre.e / 2
        color: h.teinte
        opacity: chiffre.allumes.includes(nom) ? 1 : 0.08
        antialiasing: true
    }
    // Un chiffre : sept segments arrondis, penchés vers la droite
    component Chiffre: Item {
        id: c
        property string valeur: "8"
        property real s: 1 // échelle propre (secondes en petit)
        readonly property real l: 74 * h.u * s
        readonly property real ht: 136 * h.u * s
        readonly property real e: 13 * h.u * s   // épaisseur
        readonly property real j: 2.2 * h.u * s  // jour entre segments
        readonly property string allumes: h.carte[valeur] ?? ""
        width: l + 0.1 * ht
        height: ht
        Item {
            width: c.l
            height: c.ht
            // penché : le haut part vers la droite
            transform: Matrix4x4 { matrix: Qt.matrix4x4(1, -0.1, 0, 0.1 * c.ht, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1) }
            Segment { chiffre: c; nom: "a"; x: c.e / 2 + c.j; y: 0; width: c.l - c.e - 2 * c.j; height: c.e }
            Segment { chiffre: c; nom: "g"; x: c.e / 2 + c.j; y: c.ht / 2 - c.e / 2; width: c.l - c.e - 2 * c.j; height: c.e }
            Segment { chiffre: c; nom: "d"; x: c.e / 2 + c.j; y: c.ht - c.e; width: c.l - c.e - 2 * c.j; height: c.e }
            Segment { chiffre: c; nom: "f"; x: 0; y: c.e / 2 + c.j; width: c.e; height: c.ht / 2 - c.e / 2 - 2 * c.j }
            Segment { chiffre: c; nom: "b"; x: c.l - c.e; y: c.e / 2 + c.j; width: c.e; height: c.ht / 2 - c.e / 2 - 2 * c.j }
            Segment { chiffre: c; nom: "e"; x: 0; y: c.ht / 2 + c.j; width: c.e; height: c.ht / 2 - c.e / 2 - 2 * c.j }
            Segment { chiffre: c; nom: "c"; x: c.l - c.e; y: c.ht / 2 + c.j; width: c.e; height: c.ht / 2 - c.e / 2 - 2 * c.j }
        }
    }

    Row {
        spacing: 12 * h.u
        Chiffre { valeur: h.hh[0] }
        Chiffre { valeur: h.hh[1] }
        // les deux points battent la seconde
        Column {
            anchors.verticalCenter: parent.verticalCenter
            spacing: 34 * h.u
            Repeater {
                model: 2
                Rectangle {
                    width: 14 * h.u
                    height: width
                    radius: 3 * h.u
                    color: h.teinte
                    opacity: h.sec % 2 === 0 ? 1 : 0.12
                    Behavior on opacity { NumberAnimation { duration: 120 } }
                }
            }
        }
        Chiffre { valeur: Tokimy.minutes[0] }
        Chiffre { valeur: Tokimy.minutes[1] }
        Row {
            anchors.bottom: parent.bottom
            spacing: 6 * h.u
            Chiffre { s: 0.42; valeur: String(Math.floor(h.sec / 10)) }
            Chiffre { s: 0.42; valeur: String(h.sec % 10) }
        }
    }
    Txt {
        text: Tokimy.locale.toString(Tokimy.date, "ddd d MMM").replace(/\./g, "").toUpperCase()
        color: h.teinte
        opacity: 0.85
        font { family: h.police; weight: Font.DemiBold; pixelSize: 24 * h.u; letterSpacing: 8 * h.u }
    }
}
