import QtQuick
import Quickshell

// Aperçu d'un thème, en petit, sur le fond d'écran de l'utilisateur
Rectangle {
    id: m
    property var widgets: []
    property real ratio: 16 / 9
    readonly property real echelle: height / 1080

    // Le thème tel qu'il est montré : sans profondeur là où le sujet de ce fond cacherait le widget
    function adaptes(): var {
        return widgets.map((w, i) => Object.assign({}, w, { profondeur: w.profondeur && !repetiteur.itemAt(i)?.cache }));
    }

    height: width / ratio
    color: "#17181c"
    clip: true

    component Fond: Image {
        anchors.fill: parent
        fillMode: Image.PreserveAspectCrop
        sourceSize.width: 960
        asynchronous: true
    }
    Fond { source: Tokimy.fondFixe ? `file://${Tokimy.fondFixe.split("/").map(encodeURIComponent).join("/")}` : "" }
    Fond { z: 2; source: Tokimy.decoupe ? `file://${Tokimy.decoupe}` : "" }
    Repeater {
        id: repetiteur
        model: m.widgets
        Loader {
            id: l
            required property var modelData
            readonly property bool cache: {
                const f = (x, w) => Tokimy.moyenne(Tokimy.masque, x / m.width, y / m.height, w / m.width, height / m.height, m.ratio);
                // un chiffre entièrement caché gêne autant qu'un widget caché à moitié
                let pire = 0;
                for (let k = 0; k < 4; k++)
                    pire = Math.max(pire, f(x + k * width / 4, width / 4));
                return f(x, width) > 0.35 || pire > 0.75;
            }
            z: modelData.profondeur && !cache ? 1 : 3
            // même placement que Hote.qml : le point d'ancrage en (x, y), le widget entier à l'écran
            function dedans(point: real, taille: real, place: real, ancre: real): real {
                const v = point - taille * ancre;
                return taille < place ? Math.min(place - taille, Math.max(0, v)) : v;
            }
            readonly property string ancre: modelData.ancre ?? ""
            x: dedans(m.width * modelData.x, width, m.width, /gauche/.test(ancre) ? 0 : /droite/.test(ancre) ? 1 : 0.5)
            y: dedans(m.height * modelData.y, height, m.height, /haut/.test(ancre) ? 0 : /bas/.test(ancre) ? 1 : 0.5)
            opacity: modelData.opacite
            function clarteIci(y: real, h: real, x: var, large: var): real {
                return Tokimy.clarteVue(m.widgets, (l.x + (x ?? 0)) / m.width, (l.y + y) / m.height, (large ?? width) / m.width, h / m.height, m.ratio);
            }
            readonly property bool programme: ["commande", "conky", "perso"].includes(modelData.type)
            source: programme ? "Vignette.qml" : Tokimy.source(modelData)
            onLoaded: {
                const lier = (nom, f) => { if (item[nom] !== undefined) item[nom] = Qt.binding(f); };
                lier("u", () => m.echelle * l.modelData.taille);
                lier("teinte", () => Tokimy.couleur(l.modelData.couleur, l.clarteIci(0, l.height)));
                lier("teinteLigne", () => (y, h, x, large) => Tokimy.couleur(l.modelData.couleur, l.clarteIci(y, h, x, large)));
                lier("ajusterLigne", () => (c, y, h, x, large) => /^(blanc|noir|#)/.test(l.modelData.couleur) ? c : Tokimy.ajuster(c, l.clarteIci(y, h, x, large)));
                lier("police", () => l.modelData.police || "Rubik");
                if (l.programme) lier("icone", () => Tokimy.modele(l.modelData.type)?.icone ?? "");
                lier("contenu", () => l.modelData.contenu ?? "");
                // cartes en verre : leur matière, et leur place sur ce fond en petit pour le flouter
                lier("choix", () => l.modelData.couleur);
                lier("largeurEcran", () => m.width);
                lier("matiere", () => l.modelData.matiere ?? "clair");
                lier("place", () => Qt.rect(l.x, l.y, m.width, m.height));
            }
        }
    }
    // les boutons des widgets ne doivent pas réagir ici
    MouseArea { z: 5; anchors.fill: parent }
}
