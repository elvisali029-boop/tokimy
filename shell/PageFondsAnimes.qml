// Onglet Fonds, partie « Animés » : vidéos libres de Wikimedia Commons, puis ses fonds animés à poser
import QtQuick

Column {
    id: pa
    spacing: 12

    component Titre: Txt { color: "#f2f2f5"; font { family: "Rubik"; pixelSize: 15; weight: Font.DemiBold } }
    component Note: Txt { width: pa.width; wrapMode: Text.Wrap; color: "#a9abb5"; font { family: "Rubik"; pixelSize: 13 } }
    component Puce: Btn { implicitHeight: 30; radius: 15 }

    function mo(octets: real): string {
        return octets >= 1048576 ? `${(octets / 1048576).toLocaleString(Tokimy.locale, "f", 0)} ${Tokimy.tr("Mo", "MB")}`
            : `${Math.max(1, Math.round(octets / 1024))} ${Tokimy.tr("Ko", "KB")}`;
    }
    function duree(s: int): string {
        return `${Math.floor(s / 60)}:${String(s % 60).padStart(2, "0")}`;
    }
    function ouvrir(): void {
        if (!visible)
            return;
        FondsAnimes.lister(false);
        if (!FondsAnimes.cherche)
            FondsAnimes.chercher(false);
    }
    onVisibleChanged: ouvrir()
    Component.onCompleted: ouvrir()

    Titre { text: Tokimy.tr("Fonds animés", "Live wallpapers") }
    Note { text: Tokimy.tr("Des vidéos en boucle sous licence libre, venues de Wikimedia Commons. Choisissez un thème, ou cherchez en anglais : rain, galaxy, ocean…", "Looping videos under free licenses, from Wikimedia Commons. Pick a theme, or search: rain, galaxy, ocean…") }
    Row {
        spacing: 8
        Champ {
            id: recherche
            width: pa.width - bouton.width - 8
            indice: Tokimy.tr("Galaxy, waterfall, neon… vide pour le thème", "Galaxy, waterfall, neon… empty for the theme")
            Component.onCompleted: texte = FondsAnimes.texte
            onValide: { FondsAnimes.texte = texte.trim(); FondsAnimes.chercher(false); }
        }
        Btn { id: bouton; icone: "search"; texte: Tokimy.tr("Chercher", "Search"); enabled: FondsAnimes.etat !== "cours"; onClic: recherche.valide() }
    }
    Flow {
        width: pa.width
        spacing: 6
        Repeater {
            model: [
                ["espace", Tokimy.tr("Espace", "Space"), "rocket_launch"], ["aurores", Tokimy.tr("Aurores", "Auroras"), "auto_awesome"],
                ["ciel", Tokimy.tr("Ciel", "Sky"), "cloud"], ["couchant", Tokimy.tr("Couchers de soleil", "Sunsets"), "wb_twilight"],
                ["mer", Tokimy.tr("Mer", "Sea"), "waves"], ["nature", "Nature", "forest"],
                ["pluie", Tokimy.tr("Pluie et orage", "Rain and storms"), "thunderstorm"], ["neige", Tokimy.tr("Neige", "Snow"), "ac_unit"],
                ["ville", Tokimy.tr("Ville", "City"), "location_city"], ["feu", Tokimy.tr("Feu", "Fire"), "local_fire_department"],
                ["sousmarin", Tokimy.tr("Sous l'eau", "Underwater"), "scuba_diving"], ["abstrait", Tokimy.tr("Fractales", "Fractals"), "blur_on"]
            ]
            Puce {
                required property var modelData
                texte: modelData[1]
                icone: modelData[2]
                actif: FondsAnimes.texte === "" && FondsAnimes.theme === modelData[0]
                onClic: {
                    recherche.texte = "";
                    FondsAnimes.texte = "";
                    FondsAnimes.theme = modelData[0];
                    FondsAnimes.chercher(false);
                }
            }
        }
    }
    Puce {
        icone: "4k"
        texte: Tokimy.tr("4K seulement (plus lourd à lire)", "4K only (heavier to play)")
        actif: FondsAnimes.k4
        onClic: { FondsAnimes.k4 = !FondsAnimes.k4; FondsAnimes.chercher(false); }
    }
    Note {
        visible: FondsAnimes.etat !== "" || FondsAnimes.erreur !== ""
        text: FondsAnimes.erreur === "disque" ? Tokimy.tr("Impossible d'enregistrer la vidéo : vérifiez la place libre.", "Could not save the video: check your free space.")
            : FondsAnimes.erreur !== "" ? Tokimy.tr("Le téléchargement a échoué. Vérifiez la connexion, puis réessayez.", "The download failed. Check your connection, then try again.")
            : FondsAnimes.etat === "cours" ? Tokimy.tr("Recherche…", "Searching…")
            : FondsAnimes.etat === "vide" ? Tokimy.tr("Aucune vidéo trouvée. Essayez un autre mot (en anglais), ou sans « 4K seulement ».", "No video found. Try another word, or without “4K only”.")
            : FondsAnimes.etat === "occupe" ? Tokimy.tr("La recherche de Commons est très demandée en ce moment. Réessayez dans une minute, ou choisissez un thème : ils marchent toujours.", "Commons search is very busy right now. Try again in a minute, or pick a theme: themes always work.")
            : Tokimy.tr("Pas de réponse de Wikimedia Commons. Vérifiez la connexion.", "No answer from Wikimedia Commons. Check your connection.")
    }
    Grid {
        columns: 2
        spacing: 8
        Repeater {
            model: FondsAnimes.resultats
            Rectangle {
                id: tuile
                required property var modelData
                readonly property var avance: FondsAnimes.progression[modelData.id]
                readonly property bool enCours: avance !== undefined
                readonly property bool pret: modelData.chemin !== ""
                width: (pa.width - 8) / 2
                height: width * 9 / 16
                radius: 12
                color: "#24262c"
                clip: true
                Image {
                    anchors.fill: parent
                    source: tuile.modelData.miniature
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                    sourceSize.width: 360
                    opacity: status === Image.Ready ? 1 : 0
                    Behavior on opacity { NumberAnimation { duration: 180 } }
                }
                Rectangle {
                    anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
                    height: 34
                    gradient: Gradient {
                        GradientStop { position: 0; color: "transparent" }
                        GradientStop { position: 1; color: "#cc000000" }
                    }
                }
                Row {
                    anchors { left: parent.left; bottom: parent.bottom; margins: 8 }
                    spacing: 4
                    Icone { text: "play_circle"; color: "#f2f2f5"; font.pixelSize: 14; anchors.verticalCenter: parent.verticalCenter }
                    Txt {
                        text: `${pa.duree(tuile.modelData.duree)}  ·  ${tuile.modelData.hauteur >= 2000 ? "4K" : tuile.modelData.hauteur + "p"}  ·  ${pa.mo(tuile.modelData.octets)}`
                        color: "#f2f2f5"
                        font { family: "Rubik"; pixelSize: 11 }
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }
                Rectangle {
                    visible: tuile.pret
                    anchors { right: parent.right; top: parent.top; margins: 7 }
                    width: 24; height: 24; radius: 12
                    color: "#7fd3ad"
                    Icone { anchors.centerIn: parent; text: "check"; font.pixelSize: 17; color: "#10241b" }
                }
                // Au survol : le titre, l'auteur et la licence, et télécharger ou mettre en fond
                Rectangle {
                    anchors.fill: parent
                    color: "#b3000000"
                    visible: zone.hovered || tuile.enCours
                    Txt {
                        anchors { left: parent.left; right: parent.right; top: parent.top; margins: 8 }
                        text: tuile.modelData.titre
                        elide: Text.ElideRight
                        color: "#f2f2f5"
                        font { family: "Rubik"; pixelSize: 12; weight: Font.Medium }
                    }
                    Btn {
                        anchors.centerIn: parent
                        visible: !tuile.enCours && !tuile.pret
                        icone: "download"
                        texte: Tokimy.tr("Télécharger", "Download")
                        onClic: FondsAnimes.telecharger(tuile.modelData.id)
                    }
                    Btn {
                        anchors.centerIn: parent
                        visible: !tuile.enCours && tuile.pret
                        icone: "wallpaper"
                        texte: Tokimy.tr("Mettre en fond", "Set as wallpaper")
                        onClic: FondsAnimes.appliquer(tuile.modelData.chemin)
                    }
                    Column {
                        visible: tuile.enCours
                        anchors.centerIn: parent
                        width: parent.width - 40
                        spacing: 6
                        Txt {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: tuile.avance > 0 ? `${Math.floor(100 * tuile.avance)} %` : Tokimy.tr("En attente…", "Waiting…")
                            color: "#f2f2f5"
                            font { family: "Rubik"; pixelSize: 13; weight: Font.Medium }
                        }
                        Rectangle {
                            width: parent.width; height: 5; radius: 3
                            color: "#55ffffff"
                            Rectangle {
                                height: parent.height; radius: 3
                                color: "#7fd3ad"
                                width: parent.width * Math.min(1, tuile.avance ?? 0)
                                Behavior on width { NumberAnimation { duration: 200 } }
                            }
                        }
                    }
                    Row {
                        anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: 8 }
                        spacing: 4
                        Txt {
                            width: parent.width - lien.width - 4
                            anchors.verticalCenter: parent.verticalCenter
                            text: [tuile.modelData.auteur, tuile.modelData.licence].filter(t => t).join("  ·  ")
                            elide: Text.ElideRight
                            color: "#c9cbd3"
                            font { family: "Rubik"; pixelSize: 11 }
                        }
                        Icone {
                            id: lien
                            text: "open_in_new"
                            color: survolLien.containsMouse ? "#f2f2f5" : "#c9cbd3"
                            font.pixelSize: 16
                            MouseArea {
                                id: survolLien
                                anchors { fill: parent; margins: -4 }
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: FondsAnimes.ouvrirPage(tuile.modelData.page)
                            }
                        }
                    }
                }
                HoverHandler { id: zone }
            }
        }
    }
    Btn {
        visible: FondsAnimes.resultats.length > 0 && FondsAnimes.encore
        icone: "expand_more"
        texte: FondsAnimes.etat === "cours" ? Tokimy.tr("Chargement…", "Loading…") : Tokimy.tr("Plus de vidéos", "More videos")
        enabled: FondsAnimes.etat !== "cours"
        onClic: FondsAnimes.chercher(true)
    }
    Note { text: Tokimy.tr("Seul le texte cherché est envoyé à commons.wikimedia.org, sans compte. L'auteur et la licence de chaque vidéo téléchargée sont gardés dans son dossier (.credits.json).", "Only your search is sent to commons.wikimedia.org, without an account. The author and license of each downloaded video are kept in its folder (.credits.json).") }

    // ---------- Vidéos de l'ordinateur ----------
    Item { width: 1; height: 6 }
    Titre { text: Tokimy.tr("Mes fonds animés", "My live wallpapers") }
    Row {
        width: pa.width
        spacing: 8
        Note {
            width: pa.width - dossierBtn.width - 8
            anchors.verticalCenter: parent.verticalCenter
            text: FondsAnimes.dossier ? `${FondsAnimes.dossier.replace(Tokimy.home, "~")}  ·  ${FondsAnimes.total} ${FondsAnimes.total > 1 ? Tokimy.tr("vidéos", "videos") : Tokimy.tr("vidéo", "video")}` : Tokimy.tr("Chargement…", "Loading…")
        }
        Btn { id: dossierBtn; icone: "folder_open"; texte: Tokimy.tr("Ouvrir", "Open"); onClic: FondsAnimes.ouvrirDossier() }
    }
    Note {
        visible: FondsAnimes.application !== "" && FondsAnimes.application !== "ok"
        text: FondsAnimes.application === "cours" ? Tokimy.tr("Changement du fond…", "Changing the wallpaper…")
            : FondsAnimes.application === "outil" ? Tokimy.tr("Il faut mpvpaper pour jouer une vidéo en fond : installez le paquet mpvpaper, puis réessayez.", "mpvpaper is needed to play a video as wallpaper: install the mpvpaper package, then try again.")
            : FondsAnimes.application === "lecture" ? Tokimy.tr("mpvpaper n'a pas pu lire cette vidéo.", "mpvpaper could not play this video.")
            : Tokimy.tr("Le fond n'a pas pu être changé.", "The wallpaper could not be changed.")
    }
    Row {
        visible: Tokimy.fondVideo
        width: pa.width
        spacing: 8
        Note {
            width: pa.width - arret.width - 8
            anchors.verticalCenter: parent.verticalCenter
            text: Tokimy.tr("Un fond animé est posé. Il se met en pause quand une fenêtre plein écran le cache.", "A live wallpaper is on. It pauses when a fullscreen window covers it.")
        }
        Btn { id: arret; icone: "stop_circle"; texte: Tokimy.tr("Arrêter", "Stop"); enabled: FondsAnimes.application !== "cours"; onClic: FondsAnimes.arreter() }
    }
    Note {
        visible: !FondsAnimes.listeEnCours && FondsAnimes.total === 0
        text: Tokimy.tr("Aucune vidéo pour l'instant : téléchargez-en une ci-dessus, ou déposez vos vidéos (mp4, webm…) dans ce dossier.", "No video yet: download one above, or drop your own videos (mp4, webm…) in this folder.")
    }
    Note { visible: FondsAnimes.listeEnCours && FondsAnimes.mesFonds.length === 0; text: Tokimy.tr("Préparation des miniatures…", "Preparing thumbnails…") }
    Grid {
        columns: 3
        spacing: 6
        Repeater {
            model: FondsAnimes.mesFonds
            Rectangle {
                id: mien
                required property var modelData
                readonly property bool actuel: Tokimy.fond === modelData.chemin
                width: (pa.width - 12) / 3
                height: width * 9 / 16
                radius: 10
                color: "#24262c"
                clip: true
                border { width: actuel ? 2 : 0; color: "#7fd3ad" }
                Image {
                    anchors { fill: parent; margins: mien.actuel ? 2 : 0 }
                    visible: mien.modelData.miniature !== ""
                    source: mien.modelData.miniature ? `file://${mien.modelData.miniature}` : ""
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                    sourceSize.width: 240
                }
                Icone {
                    anchors { left: parent.left; bottom: parent.bottom; margins: 5 }
                    text: "movie"
                    color: "#f2f2f5"
                    font.pixelSize: 16
                }
                Rectangle {
                    anchors.fill: parent
                    radius: parent.radius
                    color: survolMien.containsMouse && !mien.actuel ? "#55000000" : "transparent"
                    Icone { visible: survolMien.containsMouse && !mien.actuel; anchors.centerIn: parent; text: "wallpaper"; font.pixelSize: 24; color: "#f2f2f5" }
                }
                MouseArea {
                    id: survolMien
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: FondsAnimes.appliquer(mien.modelData.chemin)
                }
            }
        }
    }
    Btn {
        visible: FondsAnimes.mesFonds.length < FondsAnimes.total
        icone: "expand_more"
        texte: FondsAnimes.listeEnCours ? Tokimy.tr("Chargement…", "Loading…") : Tokimy.tr("Afficher plus", "Show more")
        enabled: !FondsAnimes.listeEnCours
        onClic: FondsAnimes.lister(true)
    }
}
