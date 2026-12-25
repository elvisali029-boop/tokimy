// Un modèle de détourage dans les Réglages : description, taille, et de quoi le télécharger,
// suivre la progression, le choisir ou l'effacer
import QtQuick

Rectangle {
    id: lm
    readonly property var infosModeles: ({
        "isnet-general-use": [Tokimy.tr("Polyvalent", "All-round"), Tokimy.tr("Le modèle d'origine, bon sur la plupart des fonds.", "The original model, good on most wallpapers.")],
        "isnet-anime": ["Anime", Tokimy.tr("Pour les personnages d'anime et les illustrations.", "For anime characters and illustrations.")],
        "birefnet-lite": ["BiRefNet Lite", Tokimy.tr("Contours plus fins (cheveux, feuillages), un peu plus lent.", "Finer edges (hair, leaves), a bit slower.")],
        "birefnet": ["BiRefNet", Tokimy.tr("Le plus précis, mais lourd et lent : pour un ordinateur puissant.", "The most precise, but heavy and slow: for a powerful computer.")],
        "u2net": ["U²-Net", Tokimy.tr("Le classique de rembg.", "rembg's classic.")],
        "silueta": ["Silueta", Tokimy.tr("Quatre fois plus léger, un peu moins précis.", "Four times lighter, a bit less precise.")],
        "u2netp": [Tokimy.tr("U²-Net mini", "U²-Net mini"), Tokimy.tr("Minuscule et rapide, détourage grossier.", "Tiny and fast, rough cutout.")]
    })
    function mo(octets: real): string {
        return octets >= 1e9 ? `${(octets / 1073741824).toLocaleString(Tokimy.locale, "f", 1)} ${Tokimy.tr("Go", "GB")}`
            : `${Math.max(1, Math.round(octets / 1048576))} ${Tokimy.tr("Mo", "MB")}`;
    }
    property var m
    readonly property bool actif: Installation.modele?.actif === m.id
    readonly property bool enCours: Installation.telechargement === m.id
    height: corps.height + 24
    radius: 12
    color: actif ? "#2a3a33" : "#24262c"
    border { width: actif ? 1 : 0; color: "#5fae8c" }
    Column {
        id: corps
        anchors { left: parent.left; right: actions.left; leftMargin: 14; rightMargin: 10; verticalCenter: parent.verticalCenter }
        spacing: 3
        Txt {
            text: (lm.infosModeles[lm.m.id]?.[0] ?? lm.m.id) + "  ·  " + lm.mo(lm.m.octets)
            color: "#f2f2f5"
            font { family: "Rubik"; pixelSize: 14; weight: Font.Medium }
        }
        Txt {
            width: parent.width
            wrapMode: Text.Wrap
            text: lm.enCours ? (Installation.etape === "moteur" ? Tokimy.tr("Installation du moteur (onnxruntime)…", "Installing the engine (onnxruntime)…")
                    : `${Math.floor(100 * Installation.recu / Math.max(1, Installation.total))} %  ·  ${lm.mo(Installation.recu)} ${Tokimy.tr("sur", "of")} ${lm.mo(Installation.total)}`)
                : (lm.infosModeles[lm.m.id]?.[1] ?? "")
            color: "#a9abb5"
            font { family: "Rubik"; pixelSize: 12 }
        }
        // Barre de progression (qui va et vient pendant l'installation du moteur)
        Rectangle {
            visible: lm.enCours
            width: parent.width
            height: 6
            radius: 3
            color: "#3a3c44"
            clip: true
            Rectangle {
                id: rempli
                height: parent.height
                radius: 3
                color: "#7fd3ad"
                width: Installation.etape === "moteur" ? parent.width * 0.3 : parent.width * Math.min(1, Installation.recu / Math.max(1, Installation.total))
                Behavior on width { enabled: Installation.etape !== "moteur"; NumberAnimation { duration: 240 } }
                SequentialAnimation on x {
                    running: lm.enCours && Installation.etape === "moteur"
                    loops: Animation.Infinite
                    onRunningChanged: if (!running) rempli.x = 0
                    NumberAnimation { from: -rempli.width; to: rempli.parent.width; duration: 1300; easing.type: Easing.InOutSine }
                }
            }
        }
    }
    Row {
        id: actions
        anchors { right: parent.right; rightMargin: 10; verticalCenter: parent.verticalCenter }
        spacing: 6
        Txt {
            visible: lm.actif && !lm.enCours
            anchors.verticalCenter: parent.verticalCenter
            text: Tokimy.tr("Utilisé", "In use")
            color: "#7fd3ad"
            font { family: "Rubik"; pixelSize: 13; weight: Font.Medium }
        }
        Btn {
            visible: lm.m.installe && !lm.actif
            texte: Tokimy.tr("Utiliser", "Use")
            onClic: Installation.choisirModele(lm.m.id)
        }
        Btn {
            visible: !lm.m.installe && !lm.enCours
            icone: "download"
            texte: lm.m.reprise > 0 ? Tokimy.tr("Reprendre", "Resume") + ` (${Math.floor(100 * lm.m.reprise / lm.m.octets)} %)` : Tokimy.tr("Télécharger", "Download")
            enabled: Installation.telechargement === ""
            onClic: Installation.telechargerModele(lm.m.id)
        }
        Btn {
            visible: lm.enCours
            texte: Tokimy.tr("Annuler", "Cancel")
            onClic: Installation.annulerTelechargement()
        }
        Btn {
            visible: (lm.m.installe && !lm.actif) || (lm.m.reprise > 0 && !lm.enCours)
            icone: "delete"
            confirmer: true
            onClic: Installation.supprimerModele(lm.m.id)
        }
    }
}
