import QtQuick

// L'heure et la date côte à côte, séparées par un trait, comme sur un écran de verrouillage Android
Row {
    id: h
    property real u: 1
    property color teinte: "white"
    property string police: ""
    spacing: 26 * u

    Txt {
        id: heure
        text: `${Tokimy.heures}:${Tokimy.minutes}`
        color: h.teinte
        font { family: h.police; weight: Font.Light; pixelSize: 150 * h.u; letterSpacing: -3 * h.u }
    }
    Rectangle {
        anchors.verticalCenter: heure.verticalCenter
        width: Math.max(1, 3 * h.u)
        height: 112 * h.u
        radius: width / 2
        color: h.teinte
        opacity: 0.75
    }
    Column {
        anchors.verticalCenter: heure.verticalCenter
        spacing: 2 * h.u
        Txt {
            text: Tokimy.locale.toString(Tokimy.date, "dddd").toUpperCase()
            color: h.teinte
            font { family: h.police; weight: Font.Bold; pixelSize: 30 * h.u; letterSpacing: 3 * h.u }
        }
        Txt {
            text: Tokimy.locale.toString(Tokimy.date, "d MMMM")
            color: h.teinte
            font { family: h.police; weight: Font.Normal; pixelSize: 30 * h.u }
        }
        Txt {
            text: Tokimy.date.getFullYear()
            color: h.teinte
            opacity: 0.6
            font { family: h.police; pixelSize: 22 * h.u }
        }
    }
}
