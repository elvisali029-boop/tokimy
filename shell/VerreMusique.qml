import QtQuick
import Quickshell.Widgets

// Lecture en cours en verre : pochette, titre, progression, commandes,
// et trois lignes de paroles synchronisées si l'utilisateur les a activées
CarteVerre {
    id: w
    property string contenu: "" // « paroles » : le titre et l'artiste partent alors vers LRCLIB
    readonly property bool interactif: true // boutons cliquables sur le bureau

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
    function temps(s: real): string {
        const t = Math.max(0, Math.floor(s));
        return `${Math.floor(t / 60)}:${String(t % 60).padStart(2, "0")}`;
    }

    width: 340 * u
    height: col.height + 2 * marge

    Column {
        id: col
        x: w.marge
        y: w.marge
        width: w.width - 2 * w.marge
        spacing: 12 * w.u

        Row {
            spacing: 14 * w.u
            ClippingRectangle {
                width: 72 * w.u
                height: width
                radius: 14 * w.u
                color: w.voile(0.14)
                Icone {
                    anchors.centerIn: parent
                    visible: pochette.status !== Image.Ready
                    text: "music_note"
                    color: w.texte2
                    font.pixelSize: 34 * w.u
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
                width: col.width - 72 * w.u - 14 * w.u
                spacing: 3 * w.u
                Txt {
                    text: Tokimy.tr("En lecture", "Now playing").toUpperCase()
                    color: w.vif
                    font { family: w.police; weight: Font.Bold; pixelSize: 11 * w.u; letterSpacing: 1.4 * w.u }
                }
                Txt {
                    width: parent.width
                    text: w.titre || Tokimy.tr("Aucune lecture", "Nothing playing")
                    color: w.texte
                    elide: Text.ElideRight
                    font { family: w.police; weight: Font.Bold; pixelSize: 18 * w.u }
                }
                Txt {
                    width: parent.width
                    visible: text !== ""
                    text: w.artiste
                    color: w.texte2
                    elide: Text.ElideRight
                    font { family: w.police; pixelSize: 14 * w.u }
                }
            }
        }

        Column {
            width: parent.width
            spacing: 5 * w.u
            Rectangle {
                width: parent.width
                height: 4 * w.u
                radius: height / 2
                color: w.voile(0.2)
                Rectangle {
                    width: parent.width * Tokimy.progression
                    height: parent.height
                    radius: parent.radius
                    color: w.vif
                    Behavior on width { NumberAnimation { duration: 250 } }
                }
            }
            Item {
                width: parent.width
                height: ecoule.height
                visible: (w.l?.length ?? 0) > 0
                Txt { id: ecoule; text: w.temps(w.l?.position ?? 0); color: w.texte2; font { family: w.police; pixelSize: 11 * w.u } }
                Txt { anchors.right: parent.right; text: "-" + w.temps((w.l?.length ?? 0) - (w.l?.position ?? 0)); color: w.texte2; font { family: w.police; pixelSize: 11 * w.u } }
            }
        }

        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 26 * w.u
            component Bouton: MouseArea {
                property alias icone: symbole.text
                property real taille: 26 * w.u
                width: taille + 10 * w.u
                height: width
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                opacity: enabled ? (containsMouse ? 1 : 0.85) : 0.35
                Icone { id: symbole; anchors.centerIn: parent; color: w.texte; font.pixelSize: parent.taille }
            }
            Bouton { anchors.verticalCenter: parent.verticalCenter; icone: "skip_previous"; enabled: w.l?.canGoPrevious ?? false; onClicked: w.l.previous() }
            Bouton {
                anchors.verticalCenter: parent.verticalCenter
                icone: w.joue ? "pause" : "play_arrow"
                taille: 30 * w.u
                enabled: w.l?.canTogglePlaying ?? false
                onClicked: w.l.togglePlaying()
                Rectangle { anchors.fill: parent; radius: width / 2; color: w.voile(0.14); z: -1 }
            }
            Bouton { anchors.verticalCenter: parent.verticalCenter; icone: "skip_next"; enabled: w.l?.canGoNext ?? false; onClicked: w.l.next() }
        }

        Column {
            visible: w.contenu === "paroles" && w.titre !== ""
            width: parent.width
            spacing: 5 * w.u
            Rectangle { width: parent.width; height: Math.max(1, Math.round(w.u)); color: w.voile(0.16) }
            Item { width: 1; height: 2 * w.u }
            component Ligne: Txt {
                width: col.width
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WrapAtWordBoundaryOrAnywhere
                maximumLineCount: 2
                elide: Text.ElideRight
                font.family: w.police
            }
            Ligne { visible: w.p.length > 0; text: w.ligne(w.i - 1); color: w.texte2; opacity: 0.7; font.pixelSize: 13 * w.u }
            Ligne {
                id: chantee
                text: w.p.length ? (w.ligne(w.i) || "·  ·  ·")
                    : Tokimy.etatParoles === "cours" ? Tokimy.tr("Recherche des paroles…", "Looking for lyrics…")
                    : Tokimy.tr("Pas de paroles pour ce morceau", "No lyrics for this song")
                color: w.p.length ? w.vif : w.texte2
                font { pixelSize: (w.p.length ? 17 : 13) * w.u; weight: w.p.length ? Font.Bold : Font.Normal }
                Behavior on text {
                    SequentialAnimation {
                        NumberAnimation { target: chantee; property: "opacity"; to: 0; duration: 90 }
                        PropertyAction {}
                        NumberAnimation { target: chantee; property: "opacity"; to: 1; duration: 200 }
                    }
                }
            }
            Ligne { visible: w.p.length > 0; text: w.ligne(w.i + 1); color: w.texte2; opacity: 0.7; font.pixelSize: 13 * w.u }
        }
    }
}
