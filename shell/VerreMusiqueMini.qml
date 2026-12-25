import QtQuick
import Quickshell.Widgets

// Lecture en cours, version compacte : pochette, titre, artiste et petites commandes sur une ligne,
// puis trois lignes de paroles alignées à gauche si l'utilisateur les a activées
CarteVerre {
    id: w
    property string contenu: "" // « paroles » : le titre et l'artiste partent alors vers LRCLIB
    readonly property bool interactif: true

    readonly property var l: Tokimy.lecteur
    readonly property bool joue: l?.isPlaying ?? false
    readonly property string titre: {
        const t = (l?.trackTitle ?? "").trim();
        return t && !/^[0.]+$/.test(t) ? t : "";
    }
    readonly property string artiste: (l?.trackArtist ?? "").trim() || (l?.trackAlbum ?? "").trim()
    readonly property var p: Tokimy.paroles
    readonly property int i: Tokimy.ligneParole
    function ligne(k: int): string { return k >= 0 && k < p.length ? p[k][1] : ""; }

    rayon: 20 * u
    width: 300 * u
    height: col.height + 2 * marge

    Column {
        id: col
        x: w.marge
        y: w.marge
        width: w.width - 2 * w.marge
        spacing: 12 * w.u

        Row {
            spacing: 12 * w.u
            ClippingRectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: 54 * w.u
                height: width
                radius: 10 * w.u
                color: w.voile(0.14)
                Icone {
                    anchors.centerIn: parent
                    visible: pochette.status !== Image.Ready
                    text: "music_note"
                    color: w.texte2
                    font.pixelSize: 26 * w.u
                }
                Image {
                    id: pochette
                    anchors.fill: parent
                    source: w.l?.trackArtUrl ?? ""
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                    visible: status === Image.Ready
                }
            }
            Column {
                anchors.verticalCenter: parent.verticalCenter
                width: col.width - 54 * w.u - 12 * w.u
                spacing: 2 * w.u
                Txt {
                    text: Tokimy.tr("En lecture", "Now playing").toUpperCase()
                    color: w.texte2
                    font { family: w.police; weight: Font.Bold; pixelSize: 9 * w.u; letterSpacing: 1.2 * w.u }
                }
                Txt {
                    width: parent.width
                    text: w.titre || Tokimy.tr("Aucune lecture", "Nothing playing")
                    color: w.texte
                    elide: Text.ElideRight
                    font { family: w.police; weight: Font.Bold; pixelSize: 15 * w.u }
                }
                Txt {
                    width: parent.width
                    visible: text !== ""
                    text: w.artiste
                    color: w.texte2
                    elide: Text.ElideRight
                    font { family: w.police; pixelSize: 12 * w.u }
                }
                Item { width: 1; height: 4 * w.u }
                Row {
                    spacing: 8 * w.u
                    component Bouton: MouseArea {
                        id: b
                        property alias icone: symbole.text
                        property bool plein: false
                        width: 24 * w.u
                        height: width
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        opacity: enabled ? (containsMouse ? 1 : 0.9) : 0.35
                        Rectangle {
                            anchors.fill: parent
                            radius: width / 2
                            color: b.plein ? w.texte : w.voile(0.16)
                        }
                        Icone {
                            id: symbole
                            anchors.centerIn: parent
                            // sur le bouton plein, l'icône prend la couleur du verre
                            color: b.plein ? (w.texteClair ? "#1d1d1f" : "#ffffff") : w.texte
                            font.pixelSize: 16 * w.u
                        }
                    }
                    Bouton { icone: "skip_previous"; enabled: w.l?.canGoPrevious ?? false; onClicked: w.l.previous() }
                    Bouton { icone: w.joue ? "pause" : "play_arrow"; plein: true; enabled: w.l?.canTogglePlaying ?? false; onClicked: w.l.togglePlaying() }
                    Bouton { icone: "skip_next"; enabled: w.l?.canGoNext ?? false; onClicked: w.l.next() }
                }
            }
        }

        Column {
            visible: w.contenu === "paroles" && w.titre !== ""
            width: parent.width
            spacing: 4 * w.u
            component Ligne: Txt {
                width: col.width
                wrapMode: Text.WrapAtWordBoundaryOrAnywhere
                maximumLineCount: 2
                elide: Text.ElideRight
                font.family: w.police
            }
            Ligne { visible: w.p.length > 0; text: w.ligne(w.i - 1); color: w.texte2; opacity: 0.75; font.pixelSize: 11 * w.u }
            Ligne {
                id: chantee
                text: w.p.length ? (w.ligne(w.i) || "·  ·  ·")
                    : Tokimy.etatParoles === "cours" ? Tokimy.tr("Recherche des paroles…", "Looking for lyrics…")
                    : Tokimy.tr("Pas de paroles pour ce morceau", "No lyrics for this song")
                color: w.p.length ? w.texte : w.texte2
                font { pixelSize: (w.p.length ? 14 : 11) * w.u; weight: w.p.length ? Font.Bold : Font.Normal }
                Behavior on text {
                    SequentialAnimation {
                        NumberAnimation { target: chantee; property: "opacity"; to: 0; duration: 90 }
                        PropertyAction {}
                        NumberAnimation { target: chantee; property: "opacity"; to: 1; duration: 200 }
                    }
                }
            }
            Ligne { visible: w.p.length > 0; text: w.ligne(w.i + 1); color: w.texte2; opacity: 0.75; font.pixelSize: 11 * w.u }
        }
    }
}
