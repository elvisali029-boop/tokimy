import QtQuick
import QtQuick.Shapes

// Visualiseur : la musique monte du bas de l'écran, aux teintes du bureau. Le style est dans « contenu ».
// montagnes : trois couches translucides ; celle de devant suit le son, les autres la rattrapent et la débordent.
// Les autres styles sont dessinés par la carte graphique (shaders/visualiseur.frag).
// Symétrique, les graves au centre ; les côtés restent bas pour laisser voir les autres widgets.
Item {
    id: w
    property real u: 1
    property color teinte: "white"
    property string contenu: "soie"
    property string choix: "auto"  // couleur choisie dans l'éditeur
    property real largeurEcran: 0  // donnée par Hote.qml et Miniature.qml
    property bool ombreLignes: true // pas d'ombre ajoutée par Hote.qml
    readonly property int n: Audio.nombre
    readonly property bool clair: teinte.hslLightness > 0.5

    // « auto » : trois couleurs prises dans le fond d'écran, quel que soit le shell ; sinon trois nuances de la couleur choisie
    readonly property var teintes: {
        const p = Tokimy.palette, l = clair ? 0.66 : 0.36;
        return choix === "auto" && p.length ? [0, 1, 2].map(i => Tokimy.nuance(p[i % p.length], 0.7, l - 0.05 * i))
            : [teinte, Qt.darker(teinte, 1.2), Qt.darker(teinte, 1.45)];
    }

    // Pour les styles lumineux : plus vives, et toujours trois teintes différentes, même sur un fond d'une seule couleur
    readonly property var vives: {
        const p = Tokimy.palette.map(c => Qt.color(c)), auto = choix === "auto" && p.length, l = clair ? 0.7 : 0.38;
        const base = auto ? p[0] : teinte, gris = base.hslHue < 0 || base.hslSaturation < 0.06;
        return [0, 1, 2].map(i => {
            const c = auto ? p[i % p.length] : base, ecart = Math.abs(c.hslHue - base.hslHue);
            const proche = !i || c.hslHue < 0 || c.hslSaturation < 0.12 || Math.min(ecart, 1 - ecart) < 0.05;
            const t = proche ? (Math.max(0, base.hslHue) + [0, 0.07, -0.08][i] + 1) % 1 : c.hslHue;
            return Qt.hsla(t, gris ? 0.08 : Math.max(0.55, Math.min(0.9, c.hslSaturation * 1.3)), l - 0.03 * i, 1);
        });
    }
    readonly property int numero: Math.max(0, Tokimy.stylesVisualiseur.findIndex(s => s.id === contenu))

    width: largeurEcran || 1920 * u
    height: (numero > 5 ? 680 : 460) * u // les traits fins montent plus haut

    // Surgit du bas quand la musique commence, y redescend quand elle s'arrête
    property real montee: Tokimy.edition || (Tokimy.lecteur?.isPlaying ?? false) ? 1 : 0
    Behavior on montee { NumberAnimation { duration: 1100; easing.type: Easing.OutCubic } }
    visible: montee > 0

    property var suivi: [Array(n).fill(0), Array(n).fill(0), Array(n).fill(0)]
    readonly property var v: Audio.valeurs
    onVChanged: if (visible) avancer()
    Component.onCompleted: avancer()
    // La note la plus forte du passage : les pics gardent leur hauteur même quand la chanson est douce.
    // Elle baisse lentement et jamais sous 0,35, pour qu'un silence reste plat.
    property real fort: 0.35
    property real temps: 0
    property real basse: 0
    function avancer(): void {
        temps += 1 / 60;
        basse += (Math.max(...v.slice(3, 10)) / fort - basse) * 0.25;
        fort = Math.max(0.35, fort * 0.996, ...v.slice(3, 36));
        const vifs = [0.75, 0.3, 0.14]; // part du chemin faite à chaque image
        suivi = suivi.map((s, k) => s.map((x, i) => x + ((v[i] ?? 0) - x) * (Tokimy.edition ? 1 : vifs[k])));
    }

    // Les crêtes d'une couche, du centre vers le bord droit : chaque note forte devient un pic aux flancs creusés, comme une chaîne de montagnes
    function crete(s: var, large: real): var {
        // sans les tout premiers graves, souvent vides, ni les derniers aigus : moins de pics, plus larges
        const de = 3, a = 35, f = 3, m = (a - de) * f, h = Array(m + 1).fill(0), pente = 0.8;
        for (let i = de; i <= a; i++)
            h[(i - de) * f] = Math.pow(Math.min(1, s[i] / fort), 1.8) * (1 - 0.55 * (i - de) / (a - de));
        for (let i = 1; i <= m; i++) h[i] = Math.max(h[i], h[i - 1] * pente);
        for (let i = m - 1; i >= 0; i--) h[i] = Math.max(h[i], h[i + 1] * pente);
        const pts = [Qt.point(-20, height + 20)], bas = 12 * u, L = width / 2;
        const y = i => height - (bas + (height - bas - 4) * (0.76 * h[i] + 0.12 * (h[Math.abs(i - 1)] + h[Math.min(m, i + 1)]))) * montee;
        pts.push(Qt.point(-20, y(0)));
        for (let i = 0; i <= m; i++) pts.push(Qt.point(L * large * i / m, y(i)));
        pts.push(Qt.point(L + 20, height + 20), pts[0]);
        return pts;
    }

    component Couche: ShapePath {
        id: c
        property int rang: 0
        readonly property color ton: w.teintes[rang]
        strokeWidth: Math.max(1, 1.5 * w.u)
        strokeColor: Qt.alpha(Qt.lighter(ton, w.clair ? 1.2 : 0.8), 0.55 - 0.12 * rang)
        joinStyle: ShapePath.RoundJoin
        fillGradient: LinearGradient {
            y1: 0
            y2: w.height
            GradientStop { position: 0; color: Qt.alpha(c.ton, 0.42) }
            GradientStop { position: 1; color: Qt.alpha(c.ton, 0.22) }
        }
        PathPolyline { path: w.crete(w.suivi[c.rang], 1.02 + 0.035 * c.rang) }
    }
    // 32 niveaux, du centre vers le bord, en deux matrices : c'est ce qu'un shader reçoit le plus simplement
    function matrice(k: int, debut: int): var {
        const s = suivi[k];
        return Qt.matrix4x4(...Array.from({ length: 16 }, (_, i) => Math.pow(Math.min(1, s[3 + debut + i] / fort), 1.6) * (1 - 0.4 * (debut + i) / 31)));
    }

    Loader {
        anchors.fill: parent
        sourceComponent: w.numero ? lumiere : montagnes
    }
    Component {
        id: lumiere
        ShaderEffect {
            property real style: w.numero
            property real temps: w.temps
            property real montee: w.montee
            property real basse: w.basse
            property vector2d taille: Qt.vector2d(width, height)
            property color c1: w.vives[0]
            property color c2: w.vives[1]
            property color c3: w.vives[2]
            property matrix4x4 vif0: w.matrice(0, 0)
            property matrix4x4 vif1: w.matrice(0, 16)
            property matrix4x4 lent0: w.matrice(2, 0)
            property matrix4x4 lent1: w.matrice(2, 16)
            fragmentShader: Qt.resolvedUrl("shaders/visualiseur.frag.qsb")
        }
    }
    Component {
        id: montagnes
        Item {
            // Une moitié dessinée, l'autre en miroir : deux fois moins de travail
            Shape {
                id: moitie
                x: w.width / 2
                width: w.width / 2
                height: w.height
                layer.enabled: true
                layer.samples: 4
                Couche { rang: 2 }
                Couche { rang: 1 }
                Couche { rang: 0 }
            }
            ShaderEffectSource {
                width: w.width / 2
                height: w.height
                sourceItem: moitie
                transform: Scale { origin.x: w.width / 4; xScale: -1 }
            }
        }
    }
}
