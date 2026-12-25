import QtQuick
import QtQuick.Effects

// Carte en verre dépoli, dans l'esprit des widgets de macOS et d'iOS : le fond d'écran flouté
// derrière la carte, une matière par-dessus (clair, givré, sombre ou teinté), un reflet et un liseré.
// Les widgets « verre-… » partent de cette carte et posent leur contenu dessus.
Item {
    id: c

    // Remplis par Hote.qml
    property real u: 1
    property color teinte: "white"
    property string police: "Rubik"
    property bool ombreLignes: true // ombre de la carte ; Hote.qml n'ajoute pas la sienne
    property string matiere: "clair"
    property rect place: Qt.rect(0, 0, 0, 0) // position du widget à l'écran, puis taille de l'écran

    property real rayon: 24 * u
    readonly property real marge: 16 * u

    // Texte : en verre clair, la couleur choisie dans l'éditeur (« auto » se lit sur le fond) ; sinon fixé par la matière
    readonly property color texte: matiere === "givre" ? "#1d1d1f" : matiere === "clair" ? teinte : "#f5f5f7"
    readonly property color texte2: Qt.rgba(texte.r, texte.g, texte.b, 0.66)
    readonly property bool texteClair: texte.hslLightness > 0.5
    // Couleur vive : bouton lecture, jauges, ligne chantée, jour du calendrier
    readonly property color vif: matiere === "clair" ? texte : Tokimy.nuance(Tokimy.accent, 0.85, texteClair ? 0.78 : 0.42)
    function voile(a: real): color { return Qt.rgba(texte.r, texte.g, texte.b, a); }

    // Le fond d'écran est connu et fixe : on peut le flouter. Un GIF animé n'a qu'un voile plus épais.
    readonly property bool flou: Tokimy.fond !== "" && !Tokimy.fondAnime && place.width > 0
    readonly property real bord: 64 // le flou mélange aussi ce qui entoure la carte (autant que blurMax)
    readonly property color matierePleine: {
        const f = flou ? 1 : 1.6; // sans flou, le fond se voit trop : voile plus couvrant
        if (matiere === "givre") return Qt.rgba(0.96, 0.96, 0.97, Math.min(0.92, 0.6 * f));
        if (matiere === "sombre") return Qt.rgba(0.07, 0.07, 0.09, Math.min(0.85, 0.46 * f));
        if (matiere === "teinte") {
            const t = Tokimy.nuance(Tokimy.accent, 0.7, 0.36);
            return Qt.rgba(t.r, t.g, t.b, Math.min(0.88, 0.55 * f));
        }
        return texteClair ? Qt.rgba(0.08, 0.08, 0.1, 0.24 * f) : Qt.rgba(1, 1, 1, 0.34 * f);
    }

    RectangularShadow {
        anchors.fill: parent
        visible: c.ombreLignes
        radius: c.rayon
        offset.y: 8 * c.u
        blur: 30 * c.u
        color: Qt.rgba(0, 0, 0, c.matiere === "givre" ? 0.16 : 0.26)
    }

    // Le morceau de fond d'écran qui est derrière la carte, avec ses abords
    Item {
        id: derriere
        x: -c.bord
        y: -c.bord
        width: c.width + 2 * c.bord
        height: c.height + 2 * c.bord
        visible: false
        clip: true
        layer.enabled: c.flou
        Image {
            // même cadrage que le fond d'écran : tout l'écran, recadré sans déformer
            x: c.bord - c.place.x
            y: c.bord - c.place.y
            width: c.place.width
            height: c.place.height
            // chemin encodé : un « # » ou un « ? » dans le nom du fichier ne coupe pas l'adresse
            source: c.flou ? `file://${Tokimy.fond.split("/").map(encodeURIComponent).join("/")}` : ""
            sourceSize.width: 1280 // flouté de toute façon : inutile de charger plus
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
        }
    }
    Item {
        id: forme
        anchors.fill: derriere
        visible: false
        layer.enabled: c.flou
        Rectangle { x: c.bord; y: c.bord; width: c.width; height: c.height; radius: c.rayon }
    }
    MultiEffect {
        anchors.fill: derriere
        visible: c.flou
        source: derriere
        blurEnabled: true
        blur: 1
        blurMax: 64
        autoPaddingEnabled: false // sinon le masque s'étire sur la marge ajoutée et le flou déborde de la carte
        saturation: 0.3 // couleurs plus vives sous le verre, comme sur macOS
        maskEnabled: true
        maskSource: forme
    }

    // Matière, reflet venu d'en haut, liseré qui accroche la lumière
    Rectangle {
        anchors.fill: parent
        radius: c.rayon
        color: c.matierePleine
    }
    Rectangle {
        anchors.fill: parent
        radius: c.rayon
        gradient: Gradient {
            GradientStop { position: 0; color: Qt.rgba(1, 1, 1, c.matiere === "givre" ? 0.3 : 0.15) }
            GradientStop { position: 0.5; color: Qt.rgba(1, 1, 1, 0) }
        }
    }
    Rectangle {
        anchors.fill: parent
        radius: c.rayon
        color: "transparent"
        border.width: Math.max(1, Math.round(c.u))
        border.color: Qt.rgba(1, 1, 1, c.matiere === "givre" ? 0.6 : c.matiere === "sombre" ? 0.12 : 0.3)
    }
}
