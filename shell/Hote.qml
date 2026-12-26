import QtQuick
import Quickshell

// Place un widget à l'écran et le rend déplaçable dans l'éditeur
Item {
    id: hote

    property string wid
    property bool edition: false
    property bool applique: false // autre écran pendant l'édition : montre ce qui est appliqué, pas le brouillon
    property real echelle: 1
    readonly property var cfg: (applique ? Tokimy.appliques.find(w => w.id === wid) : Tokimy.widget(wid)) ?? ({ type: "", x: 0.5, y: 0.5, taille: 1, opacite: 1, police: "", couleur: "auto", ombre: true, profondeur: false, matiere: "clair", contenu: "", intervalle: 30 })
    readonly property bool interactif: cfg.type === "musique" || contenu.item?.interactif === true
    readonly property Region region: Region { item: hote }
    readonly property bool glisse: souris.drag_
    readonly property bool aimanteX: glisse && px === 0.5
    readonly property bool aimanteY: glisse && py === 0.5
    property real gx: 0
    property real gy: 0
    readonly property real px: glisse ? gx : cfg.x
    readonly property real py: glisse ? gy : cfg.y
    // Point du widget posé en (x, y) : le centre, ou un bord ou un coin pour qu'il grandisse dans l'autre sens
    readonly property real ax: /gauche/.test(cfg.ancre ?? "") ? 0 : /droite/.test(cfg.ancre ?? "") ? 1 : 0.5
    readonly property real ay: /haut/.test(cfg.ancre ?? "") ? 0 : /bas/.test(cfg.ancre ?? "") ? 1 : 0.5
    readonly property real clarteFond: clarteIci(0, height, 0, width)
    // luminosité derrière un morceau du widget (en pixels) ; x et l facultatifs : toute la largeur
    function clarteIci(y: real, h: real, x: var, l: var): real {
        const W = parent.width, H = parent.height;
        return Tokimy.clarteVue(applique ? Tokimy.appliques : Tokimy.widgets, (hote.x + (x ?? 0)) / W, (hote.y + y) / H, (l ?? width) / W, h / H, W / H);
    }
    signal saisi

    function conseil(): var {
        const W = parent.width, H = parent.height;
        const autres = Array.from(parent.children).filter(c => c.wid !== undefined && c !== hote)
            .map(c => ({ x: c.x / W, y: c.y / H, w: c.width / W, h: c.height / H }));
        const c = Tokimy.bonnePlace(width / W, height / H, W / H, autres); // un centre
        return { x: c.x + (ax - 0.5) * width / W, y: c.y + (ay - 0.5) * height / H };
    }
    function placer(): void { Tokimy.regler(wid, conseil()); }
    Connections {
        target: Tokimy
        enabled: Tokimy.premiereFois && hote.cfg.profondeur
        function onDecoupeChanged(): void {
            if (!Tokimy.decoupe)
                return;
            Tokimy.premiereFois = false;
            Tokimy.placerDepart(hote.wid, hote.conseil());
        }
    }

    z: cfg.type === "visualiseur" ? (cfg.profondeur ? 0 : 2.5) : cfg.profondeur ? 1 : 3 // le visualiseur, derrière les autres widgets
    width: vide.visible ? vide.width : contenu.width
    height: vide.visible ? vide.height : contenu.height
    x: dedans(parent.width * px, width, parent.width, ax)
    y: dedans(parent.height * py, height, parent.height, ay)
    // Reste entier à l'écran, même si le contenu s'allonge (texte de l'heure, prévisions…)
    function dedans(point: real, taille: real, place: real, ancre: real): real {
        const v = point - taille * ancre;
        return Math.round(taille < place ? Math.min(place - taille, Math.max(0, v)) : v);
    }

    Loader {
        id: contenu

        property color teinte: Tokimy.couleur(hote.cfg.couleur, hote.clarteFond)
        Behavior on teinte { ColorAnimation { duration: 250 } }

        opacity: hote.cfg.opacite
        source: Tokimy.source(hote.cfg)
        onLoaded: {
            // un widget personnel peut ne pas avoir toutes ces propriétés
            const lier = (nom, f) => { if (item[nom] !== undefined) item[nom] = Qt.binding(f); };
            lier("u", () => hote.echelle * hote.cfg.taille);
            lier("teinte", () => contenu.teinte);
            // listes tout en hauteur : une couleur par ligne, selon le fond derrière elle (y et h dans le widget)
            lier("teinteLigne", () => (y, h, x, l) => Tokimy.couleur(hote.cfg.couleur, hote.clarteIci(y, h, x, l)));
            // couleurs écrites dans un conky ; avec Blanc, Noir ou une couleur précise, elles restent telles quelles
            lier("ajusterLigne", () => (c, y, h, x, l) => /^(blanc|noir|#)/.test(hote.cfg.couleur) ? c : Tokimy.ajuster(c, hote.clarteIci(y, h, x, l)));
            lier("ombreLignes", () => hote.cfg.ombre);
            lier("police", () => hote.cfg.police || "Rubik");
            lier("intervalle", () => hote.cfg.intervalle);
            // cartes en verre : leur place à l'écran, pour flouter le bon morceau du fond d'écran
            lier("place", () => Qt.rect(hote.x, hote.y, hote.parent?.width ?? 0, hote.parent?.height ?? 0));
            lier("choix", () => hote.cfg.couleur);
            lier("largeurEcran", () => hote.parent?.width ?? 0);
            lier("matiere", () => hote.cfg.matiere ?? "clair");
            if (hote.cfg.type !== "perso")
                lier("contenu", () => hote.cfg.contenu);
        }
        // les listes colorées ligne par ligne dessinent elles-mêmes leurs ombres
        layer.enabled: hote.cfg.ombre && item?.ombreLignes === undefined
        layer.effect: Ombre { teinte: contenu.teinte }
    }

    // Dans l'éditeur, un widget vide ou en erreur reste visible pour pouvoir le régler
    Rectangle {
        id: vide
        visible: hote.edition && contenu.width < 1
        width: motif.width + 32
        height: 52
        radius: 12
        color: "#cc1f2025"
        Txt {
            id: motif
            anchors.centerIn: parent
            text: `${Tokimy.nomDe(hote.cfg)} : ` + (contenu.status === Loader.Error ? Tokimy.tr("erreur dans le fichier", "error in the file") : Tokimy.tr("rien à afficher", "nothing to show"))
            color: "#f2f2f5"
            font { family: "Rubik"; pixelSize: 15 }
        }
    }

    MouseArea {
        id: souris

        property bool drag_: false
        property point depart
        property real x0
        property real y0

        anchors.fill: parent
        visible: hote.edition
        cursorShape: drag_ ? Qt.ClosedHandCursor : Qt.OpenHandCursor
        onPressed: e => {
            Tokimy.selection = hote.wid;
            hote.saisi();
            depart = mapToItem(hote.parent, e.x, e.y);
            x0 = hote.cfg.x;
            y0 = hote.cfg.y;
        }
        onPositionChanged: e => {
            const p = mapToItem(hote.parent, e.x, e.y);
            if (!drag_ && Math.hypot(p.x - depart.x, p.y - depart.y) < 4)
                return;
            const aimant = (v, taille) => Math.abs(v - 0.5) * taille < 10 ? 0.5 : Math.min(1, Math.max(0, v));
            hote.gx = aimant(x0 + (p.x - depart.x) / hote.parent.width, hote.parent.width);
            hote.gy = aimant(y0 + (p.y - depart.y) / hote.parent.height, hote.parent.height);
            drag_ = true;
        }
        onReleased: finir()
        onCanceled: drag_ = false
        onWheel: e => {
            Tokimy.selection = hote.wid;
            Tokimy.regler(hote.wid, { taille: Math.min(4, Math.max(0.3, hote.cfg.taille * (1 + e.angleDelta.y / 2400))) });
        }
        function finir(): void {
            if (drag_)
                Tokimy.regler(hote.wid, { x: hote.gx, y: hote.gy });
            drag_ = false;
        }
    }
}
