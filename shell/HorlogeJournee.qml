import QtQuick

// L'heure et le chemin parcouru dans la journée : une barre de minuit à minuit
Column {
    id: h
    property real u: 1
    property color teinte: "white"
    property string police: ""
    readonly property real part: (Tokimy.date.getHours() * 60 + Tokimy.date.getMinutes()) / 1440
    readonly property real largeur: 470 * u
    spacing: 16 * u

    Row {
        spacing: 22 * h.u
        Txt {
            id: heure
            text: `${Tokimy.heures}:${Tokimy.minutes}`
            color: h.teinte
            font { family: h.police; weight: Font.Bold; pixelSize: 104 * h.u; letterSpacing: -2 * h.u }
        }
        Column {
            anchors.verticalCenter: heure.verticalCenter
            spacing: 2 * h.u
            Txt {
                text: Tokimy.jour
                color: h.teinte
                font { family: h.police; weight: Font.DemiBold; pixelSize: 24 * h.u }
            }
            Txt {
                text: Tokimy.tr(`${Math.round(h.part * 100)} % de la journée`, `${Math.round(h.part * 100)}% of the day`)
                color: h.teinte
                opacity: 0.7
                font { family: h.police; pixelSize: 20 * h.u }
            }
        }
    }

    Item {
        width: h.largeur
        height: 22 * h.u
        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width
            height: 8 * h.u
            radius: height / 2
            color: Qt.rgba(h.teinte.r, h.teinte.g, h.teinte.b, 0.22)
        }
        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: Math.max(height, parent.width * h.part)
            height: 8 * h.u
            radius: height / 2
            color: h.teinte
        }
        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            x: parent.width * h.part - width / 2
            width: 22 * h.u
            height: width
            radius: width / 2
            color: h.teinte
            border { width: Math.max(1, 4 * h.u); color: Qt.rgba(h.teinte.r, h.teinte.g, h.teinte.b, 0.35) }
        }
    }
    Item {
        width: h.largeur
        height: 20 * h.u
        Repeater {
            model: 5 // 0 h, 6 h, 12 h, 18 h, 24 h
            Txt {
                required property int index
                x: h.largeur * index / 4 - (index === 0 ? 0 : index === 4 ? width : width / 2)
                text: Tokimy.heure24 ? `${index * 6} h` : ["0", "6 AM", "12 PM", "6 PM", "12"][index]
                color: h.teinte
                opacity: 0.6
                font { family: h.police; pixelSize: 16 * h.u }
            }
        }
    }
}
