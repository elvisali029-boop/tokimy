import QtQuick

// Cadran Bauhaus, dans l'esprit des réveils allemands des années 70 : cadran plein,
// chiffres géométriques, aiguilles droites et trotteuse jaune.
Item {
    id: h
    property real u: 1
    property color teinte: "white"
    property string police: ""
    // cadran noir sous un texte clair, blanc cassé sous un texte foncé
    readonly property bool nuit: teinte.hslLightness > 0.5
    readonly property color cadran: nuit ? "#161618" : "#f3f1ec"
    readonly property color encre: nuit ? "#f3f1ec" : "#161618"
    readonly property color jaune: "#f6c445"
    readonly property int sec: Tokimy.date.getSeconds()
    readonly property real min: Tokimy.date.getMinutes() + sec / 60
    readonly property real r: width / 2
    implicitWidth: 320 * u
    implicitHeight: 320 * u

    Rectangle {
        anchors.fill: parent
        radius: width / 2
        color: h.cadran
        border { width: Math.max(1, 2 * h.u); color: Qt.rgba(h.encre.r, h.encre.g, h.encre.b, 0.12) }
    }
    // Minutes : de fins traits ; heures : un trait plus long
    Repeater {
        model: 60
        Item {
            required property int index
            anchors.fill: parent
            rotation: index * 6
            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                y: 12 * h.u
                width: (index % 5 === 0 ? 3.5 : 1.5) * h.u
                height: (index % 5 === 0 ? 14 : 7) * h.u
                color: h.encre
                opacity: index % 5 === 0 ? 1 : 0.55
                antialiasing: true
            }
        }
    }
    Repeater {
        model: 12
        Txt {
            required property int index
            readonly property real a: (index + 1) * Math.PI / 6
            x: h.r + Math.sin(a) * h.r * 0.7 - width / 2
            y: h.r - Math.cos(a) * h.r * 0.7 - height / 2
            text: index + 1
            color: h.encre
            font { family: h.police; weight: Font.Medium; pixelSize: 26 * h.u }
        }
    }

    component Aiguille: Rectangle {
        id: aiguille
        property real angle
        property real queue: 0
        x: h.width / 2 - width / 2
        y: h.height / 2 - height + queue
        radius: width / 2
        antialiasing: true
        transform: Rotation { origin.x: aiguille.width / 2; origin.y: aiguille.height - aiguille.queue; angle: aiguille.angle }
    }
    Aiguille { width: 9 * h.u; height: 92 * h.u; queue: 14 * h.u; color: h.encre; angle: (Tokimy.date.getHours() % 12 + h.min / 60) * 30 }
    Aiguille { width: 6 * h.u; height: 132 * h.u; queue: 14 * h.u; color: h.encre; angle: h.min * 6 }
    Aiguille { width: 2.5 * h.u; height: 150 * h.u; queue: 34 * h.u; color: h.jaune; angle: h.sec * 6 }
    Rectangle { anchors.centerIn: parent; width: 16 * h.u; height: width; radius: width / 2; color: h.jaune }
    Rectangle { anchors.centerIn: parent; width: 5 * h.u; height: width; radius: width / 2; color: h.cadran }
}
