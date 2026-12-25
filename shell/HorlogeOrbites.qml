import QtQuick

// Trois anneaux qui se remplissent : les heures dehors, les minutes au milieu, les secondes dedans,
// l'heure au centre. Trois couleurs tirées de la couleur choisie (ou de l'accent si elle est grise).
Item {
    id: h
    property real u: 1
    property color teinte: "white"
    property string police: ""
    readonly property var d: Tokimy.date
    readonly property color base: teinte.hslSaturation > 0.25 ? teinte : Tokimy.accent
    readonly property real ton: base.hslHue < 0 ? 0.58 : base.hslHue
    readonly property real clarte: teinte.hslLightness > 0.5 ? 0.64 : 0.42 // se lit sur le fond, comme la couleur choisie
    function couleurN(k: int): color { return Qt.hsla((ton + k * 0.3) % 1, 0.8, clarte, 1); }
    implicitWidth: 330 * u
    implicitHeight: 330 * u

    Arc {
        anchors.fill: parent
        trait: 24 * h.u
        teinte: h.couleurN(0)
        valeur: (Tokimy.heure24 ? h.d.getHours() / 24 : (h.d.getHours() % 12) / 12) + h.d.getMinutes() / (Tokimy.heure24 ? 1440 : 720)
    }
    Arc {
        anchors.centerIn: parent
        width: parent.width - 60 * h.u
        height: width
        trait: 24 * h.u
        teinte: h.couleurN(1)
        valeur: (h.d.getMinutes() + h.d.getSeconds() / 60) / 60
    }
    Arc {
        anchors.centerIn: parent
        width: parent.width - 120 * h.u
        height: width
        trait: 24 * h.u
        teinte: h.couleurN(2)
        valeur: h.d.getSeconds() / 60
    }
    Column {
        anchors.centerIn: parent
        spacing: -2 * h.u
        Txt {
            anchors.horizontalCenter: parent.horizontalCenter
            text: `${Tokimy.heures}:${Tokimy.minutes}`
            color: h.teinte
            font { family: h.police; weight: Font.Bold; pixelSize: 50 * h.u }
        }
        Txt {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Tokimy.locale.toString(h.d, "ddd d").replace(".", "")
            color: h.teinte
            opacity: 0.75
            font { family: h.police; weight: Font.Medium; pixelSize: 18 * h.u }
        }
    }
}
