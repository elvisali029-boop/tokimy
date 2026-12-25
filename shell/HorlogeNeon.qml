import QtQuick
import QtQuick.Effects

// Enseigne au néon : un tube presque blanc au cœur, une lueur colorée autour,
// la date dans un second néon de la couleur opposée. De temps en temps, le tube grésille.
Item {
    id: h
    property real u: 1
    property color teinte: "white"
    property string police: ""
    property bool ombreLignes: false // la lueur remplace l'ombre

    // Une vraie couleur de néon : la couleur choisie, ou l'accent si elle est grise (« auto »)
    readonly property color base: teinte.hslSaturation > 0.25 ? teinte : Tokimy.accent
    readonly property real ton: base.hslHue < 0 ? 0.88 : base.hslHue
    readonly property color neon: Qt.hsla(ton, 0.95, 0.6, 1)
    readonly property color coeur: Qt.hsla(ton, 0.7, 0.92, 1)
    readonly property real ton2: (ton + 0.5) % 1
    readonly property color neon2: Qt.hsla(ton2, 0.95, 0.6, 1)
    readonly property color coeur2: Qt.hsla(ton2, 0.7, 0.92, 1)

    implicitWidth: Math.max(heure.width, date.width) + 120 * u
    implicitHeight: heure.height + date.height + 110 * u

    component Tube: Txt {
        id: t
        property color lueur: h.neon
        layer.enabled: true
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: t.lueur
            shadowBlur: 1
            shadowOpacity: 1
            blurMax: 40
            shadowHorizontalOffset: 0
            shadowVerticalOffset: 0
        }
    }
    // Halo large, derrière les tubes
    MultiEffect {
        anchors.fill: tubes
        source: tubes
        blurEnabled: true
        blur: 1
        blurMax: 64
        brightness: 0.1
        opacity: 0.75 * tubes.opacity
    }
    Item {
        id: tubes
        anchors.fill: parent
        Tube {
            id: heure
            anchors.horizontalCenter: parent.horizontalCenter
            y: 50 * h.u
            text: `${Tokimy.heures}:${Tokimy.minutes}`
            color: h.coeur
            font { family: h.police; weight: Font.Normal; pixelSize: 170 * h.u; letterSpacing: 4 * h.u }
        }
        Tube {
            id: date
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: heure.bottom
            anchors.topMargin: -10 * h.u
            text: Tokimy.locale.toString(Tokimy.date, "ddd d MMM").replace(/\./g, "").toUpperCase()
            color: h.coeur2
            lueur: h.neon2
            font { family: h.police; weight: Font.Medium; pixelSize: 34 * h.u; letterSpacing: 10 * h.u }
        }
    }

    // Grésillement : rare, court, jamais régulier
    Timer {
        interval: 9000
        running: true
        repeat: true
        onTriggered: {
            interval = 6000 + Math.random() * 14000;
            gresille.restart();
        }
    }
    SequentialAnimation {
        id: gresille
        NumberAnimation { target: tubes; property: "opacity"; to: 0.35; duration: 40 }
        NumberAnimation { target: tubes; property: "opacity"; to: 1; duration: 60 }
        PauseAnimation { duration: 90 }
        NumberAnimation { target: tubes; property: "opacity"; to: 0.55; duration: 30 }
        NumberAnimation { target: tubes; property: "opacity"; to: 1; duration: 120 }
    }
}
