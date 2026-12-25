import QtQuick

// Horloge à volets, comme les vieux réveils : chaque chiffre sur une carte fendue en deux.
// Quand il change, le volet du haut tombe et découvre le nouveau chiffre.
Row {
    id: h
    property real u: 1
    property color teinte: "white"
    property string police: ""
    // cartes sombres sous un texte clair, claires sous un texte foncé
    readonly property bool sombre: teinte.hslLightness > 0.5
    readonly property color carte: sombre ? Qt.rgba(0.1, 0.1, 0.12, 0.82) : Qt.rgba(0.97, 0.97, 0.98, 0.86)
    readonly property color carteBas: sombre ? Qt.rgba(0.07, 0.07, 0.09, 0.86) : Qt.rgba(0.91, 0.91, 0.93, 0.9)
    readonly property string hh: Tokimy.heures
    spacing: 10 * u

    // Une moitié de carte : le haut ou le bas d'un chiffre
    component Moitie: Item {
        id: m
        required property Item volet
        property string c: ""
        property bool haut: true
        width: volet.width
        height: volet.height / 2
        y: haut ? 0 : volet.height / 2
        clip: true
        Rectangle {
            y: m.haut ? 0 : -m.volet.height / 2
            width: m.volet.width
            height: m.volet.height
            radius: 14 * h.u
            color: m.haut ? h.carte : h.carteBas
        }
        Txt {
            y: m.haut ? 0 : -m.volet.height / 2
            width: m.volet.width
            height: m.volet.height
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            text: m.c
            color: h.teinte
            font { family: h.police; weight: Font.Bold; pixelSize: 132 * h.u }
        }
    }

    component Volet: Item {
        id: v
        property string chiffre: "0"
        property string ancien: chiffre
        property string nouveau: chiffre
        width: 118 * h.u
        height: 168 * h.u
        onChiffreChanged: {
            nouveau = chiffre;
            bascule.restart();
        }

        Moitie { volet: v; c: v.nouveau; haut: true }   // découvert quand le volet tombe
        Moitie { volet: v; c: v.ancien; haut: false }   // recouvert quand le volet finit sa course
        Moitie {
            volet: v
            c: v.ancien
            haut: true
            transform: Rotation { id: rotHaut; origin.x: v.width / 2; origin.y: v.height / 2; axis { x: 1; y: 0; z: 0 } }
        }
        Moitie {
            volet: v
            c: v.nouveau
            haut: false
            transform: Rotation { id: rotBas; origin.x: v.width / 2; origin.y: 0; axis { x: 1; y: 0; z: 0 } }
        }
        // La fente et ses deux charnières
        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width
            height: Math.max(1, 2.5 * h.u)
            color: Qt.rgba(0, 0, 0, h.sombre ? 0.55 : 0.18)
        }
        Repeater {
            model: 2
            Rectangle {
                required property int index
                x: index ? v.width - width : 0
                anchors.verticalCenter: parent.verticalCenter
                width: 4 * h.u
                height: 16 * h.u
                radius: width / 2
                color: Qt.rgba(0, 0, 0, h.sombre ? 0.6 : 0.25)
            }
        }

        SequentialAnimation {
            id: bascule
            ScriptAction { script: { rotHaut.angle = 0; rotBas.angle = 90; } }
            NumberAnimation { target: rotHaut; property: "angle"; to: -90; duration: 170; easing.type: Easing.InQuad }
            NumberAnimation { target: rotBas; property: "angle"; to: 0; duration: 230; easing.type: Easing.OutBounce }
            ScriptAction { script: { v.ancien = v.nouveau; rotHaut.angle = 0; } }
        }
    }

    Volet { visible: h.hh.length > 1; chiffre: h.hh.length > 1 ? h.hh[0] : "" }
    Volet { chiffre: h.hh[h.hh.length - 1] }
    Item { width: 14 * h.u; height: 1 }
    Volet { chiffre: Tokimy.minutes[0] }
    Volet { chiffre: Tokimy.minutes[1] }
}
