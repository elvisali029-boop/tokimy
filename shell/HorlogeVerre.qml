import QtQuick
import QtQuick.Effects

// Horloge en verre liquide, comme l'écran verrouillé d'iOS 26 et de macOS Tahoe : des chiffres
// en verre épais qui courbent le fond d'écran à leurs bords (voir shaders/verre-liquide.frag).
// La couleur choisie colore la date et, légèrement, le verre.
Item {
    id: h

    // Remplis par Hote.qml
    property real u: 1
    property color teinte: "white"
    property string police: ""
    property bool ombreLignes: true // ombre dessinée ici : celle de Hote.qml ternirait le verre
    property rect place: Qt.rect(0, 0, 0, 0) // position du widget à l'écran, puis taille de l'écran

    readonly property real marge: 44 * u // le relief et l'ombre débordent des chiffres
    readonly property real flouRelief: Math.max(6, Math.min(64, Math.round(15 * u))) // seuls les bords s'arrondissent : le cœur reste plat et clair
    readonly property bool flou: Tokimy.fond !== "" && !Tokimy.fondAnime && place.width > 0
    // le verre tire vers la couleur choisie, sans jamais perdre sa transparence
    readonly property color verreCouleur: Qt.tint("#ffffff", Qt.rgba(teinte.r, teinte.g, teinte.b, 0.22))

    implicitWidth: Math.max(date.width, zone.width)
    implicitHeight: zone.y + zone.height

    Txt {
        id: date
        anchors.horizontalCenter: parent.horizontalCenter
        text: Tokimy.jour
        color: h.teinte
        font { family: h.police; weight: Font.DemiBold; pixelSize: 34 * h.u }
        layer.enabled: h.ombreLignes
        layer.effect: Ombre { teinte: h.teinte }
    }

    Item {
        id: zone
        anchors.horizontalCenter: parent.horizontalCenter
        y: date.height - 34 * h.u
        width: chiffres.width + 2 * h.marge
        height: chiffres.height + 2 * h.marge

        // Forme des chiffres, sans couleur : sert de masque et de relief
        Item {
            id: forme
            anchors.fill: parent
            visible: false
            layer.enabled: true
            Row {
                id: chiffres
                anchors.centerIn: parent
                spacing: 18 * h.u
                component Chiffres: Text {
                    color: "white"
                    renderType: Text.QtRendering // bords lisses à cette taille, pour un relief régulier
                    font { family: h.police; weight: Font.Bold; pixelSize: 300 * h.u; letterSpacing: -6 * h.u }
                }
                Chiffres { text: Tokimy.heures }
                Chiffres { text: Tokimy.minutes }
            }
        }
        // Le relief : la forme floutée, plus haute au cœur des chiffres qu'à leurs bords
        MultiEffect {
            id: relief
            anchors.fill: parent
            source: forme
            autoPaddingEnabled: false // même taille que la forme : les deux se superposent pixel à pixel
            blurEnabled: true
            blur: 1
            blurMax: h.flouRelief
            visible: false
            layer.enabled: true
        }

        // Le morceau de fond d'écran qui est derrière, cadré comme le fond lui-même
        Item {
            id: derriere
            anchors.fill: parent
            visible: false
            clip: true
            layer.enabled: true
            Image {
                x: -(h.place.x + zone.x)
                y: -(h.place.y + zone.y)
                width: h.place.width
                height: h.place.height
                source: h.flou ? `file://${Tokimy.fond.split("/").map(encodeURIComponent).join("/")}` : ""
                sourceSize.width: 2560
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
            }
        }
        MultiEffect {
            id: fondFlou
            anchors.fill: parent
            source: derriere
            autoPaddingEnabled: false
            blurEnabled: true
            blur: 0.6 // verre légèrement dépoli : le fond se devine sans gêner la lecture
            blurMax: 32
            saturation: 0.2
            visible: false
            layer.enabled: true
        }

        // Ombre douce sous le verre, pour le détacher du fond
        MultiEffect {
            anchors.fill: parent
            visible: h.ombreLignes
            source: forme
            autoPaddingEnabled: false
            maskEnabled: true // l'ombre seule, autour : jamais sous le verre
            maskSource: forme
            maskInverted: true
            shadowEnabled: true
            shadowColor: "black"
            shadowOpacity: 0.28
            shadowBlur: 0.9
            shadowVerticalOffset: 8 * h.u
        }

        ShaderEffect {
            anchors.fill: parent
            property var fond: fondFlou
            property var relief: relief
            property var forme: forme
            property vector2d pas: Qt.vector2d(1 / Math.max(1, width), 1 / Math.max(1, height))
            property real pente: h.flouRelief * 1.6
            property real refraction: 24 * h.u
            property real avecFond: h.flou ? 1 : 0
            property color teinteVerre: h.verreCouleur
            property vector2d lumiere: Qt.vector2d(-0.45, -0.9)
            fragmentShader: Qt.resolvedUrl("shaders/verre-liquide.frag.qsb")
        }
    }
}
