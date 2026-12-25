// Onglet Fonds de l'éditeur : images (Wallhaven et ses fonds) ou fonds animés (PageFondsAnimes)
import QtQuick

Column {
    id: pf
    spacing: 12

    component Titre: Txt { color: "#f2f2f5"; font { family: "Rubik"; pixelSize: 15; weight: Font.DemiBold } }
    component Note: Txt { width: pf.width; wrapMode: Text.Wrap; color: "#a9abb5"; font { family: "Rubik"; pixelSize: 13 } }
    // Un choix parmi d'autres (catégorie, tri)
    component Puce: Btn { implicitHeight: 30; radius: 15 }

    function mo(octets: real): string {
        return octets >= 1048576 ? `${(octets / 1048576).toLocaleString(Tokimy.locale, "f", 1)} ${Tokimy.tr("Mo", "MB")}`
            : `${Math.max(1, Math.round(octets / 1024))} ${Tokimy.tr("Ko", "KB")}`;
    }

    function ouvrirImages(): void {
        if (Fonds.vue !== "images")
            return;
        Fonds.lister(false);
        if (!Fonds.cherche)
            Fonds.chercher(false);
    }
    Component.onCompleted: ouvrirImages()

    // Images fixes (Wallhaven) ou vidéos en boucle (fonds animés)
    Row {
        spacing: 6
        Repeater {
            model: [["images", Tokimy.tr("Images", "Images"), "image"], ["animes", Tokimy.tr("Animés", "Live"), "movie"]]
            Btn {
                required property var modelData
                texte: modelData[1]
                icone: modelData[2]
                actif: Fonds.vue === modelData[0]
                onClic: { Fonds.vue = modelData[0]; pf.ouvrirImages(); }
            }
        }
    }

    Column {
        width: pf.width
        spacing: 12
        visible: Fonds.vue === "images"

        // ---------- Wallhaven ----------
        Titre { text: Tokimy.tr("Catalogue Wallhaven", "Wallhaven catalog") }
        Row {
            spacing: 8
            Champ {
                id: recherche
                width: pf.width - bouton.width - 8
                indice: Tokimy.tr("Ville la nuit, montagne, Frieren… vide pour tout", "Night city, mountain, Frieren… empty for all")
                Component.onCompleted: texte = Fonds.texte
                onValide: { Fonds.texte = texte.trim(); Fonds.chercher(false); }
            }
            Btn { id: bouton; icone: "search"; texte: Tokimy.tr("Chercher", "Search"); enabled: Fonds.etat !== "cours"; onClic: recherche.valide() }
        }
        Flow {
            width: pf.width
            spacing: 6
            Repeater {
                model: [["tout", Tokimy.tr("Tout", "All")], ["anime", "Anime"], ["general", Tokimy.tr("Paysages et décors", "Scenery")], ["personnes", Tokimy.tr("Personnes", "People")]]
                Puce { required property var modelData; texte: modelData[1]; actif: Fonds.categorie === modelData[0]; onClic: { Fonds.categorie = modelData[0]; Fonds.chercher(false); } }
            }
        }
        Flow {
            width: pf.width
            spacing: 6
            Repeater {
                model: [["tendances", Tokimy.tr("Tendances", "Trending"), "trending_up"], ["populaires", Tokimy.tr("Les plus aimés", "Most liked"), "favorite"], ["recents", Tokimy.tr("Récents", "Latest"), "schedule"], ["aleatoire", Tokimy.tr("Au hasard", "Random"), "shuffle"]]
                Puce { required property var modelData; texte: modelData[1]; icone: modelData[2]; actif: Fonds.tri === modelData[0]; onClic: { Fonds.tri = modelData[0]; Fonds.chercher(false); } }
            }
            Puce { icone: "4k"; texte: Tokimy.tr("4K et plus", "4K and up"); actif: Fonds.k4; onClic: { Fonds.k4 = !Fonds.k4; Fonds.chercher(false); } }
        }
        Note {
            visible: Fonds.etat !== "" || Fonds.erreur !== ""
            text: Fonds.erreur === "disque" ? Tokimy.tr("Impossible d'enregistrer le fond : vérifiez la place libre.", "Could not save the wallpaper: check your free space.")
                : Fonds.erreur !== "" ? Tokimy.tr("Le téléchargement a échoué. Vérifiez la connexion, puis réessayez.", "The download failed. Check your connection, then try again.")
                : Fonds.etat === "cours" ? Tokimy.tr("Recherche…", "Searching…")
                : Fonds.etat === "vide" ? Tokimy.tr("Aucun fond trouvé. Essayez un autre mot, ou sans « 4K et plus ».", "No wallpaper found. Try another word, or without “4K and up”.")
                : Tokimy.tr("Pas de réponse de Wallhaven. Vérifiez la connexion.", "No answer from Wallhaven. Check your connection.")
        }
        Grid {
            columns: 2
            spacing: 8
            Repeater {
                model: Fonds.resultats
                Rectangle {
                    id: tuile
                    required property var modelData
                    readonly property var avance: Fonds.progression[modelData.id]
                    readonly property bool enCours: avance !== undefined
                    readonly property bool pret: modelData.chemin !== ""
                    width: (pf.width - 8) / 2
                    height: width * 9 / 16
                    radius: 12
                    color: modelData.couleur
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
                    // Ombre du bas pour lire la résolution sur n'importe quelle image
                    Rectangle {
                        anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
                        height: 34
                        gradient: Gradient {
                            GradientStop { position: 0; color: "transparent" }
                            GradientStop { position: 1; color: "#cc000000" }
                        }
                    }
                    Txt {
                        anchors { left: parent.left; bottom: parent.bottom; margins: 8 }
                        text: tuile.modelData.resolution.replace("x", " × ") + "  ·  " + pf.mo(tuile.modelData.octets)
                        color: "#f2f2f5"
                        font { family: "Rubik"; pixelSize: 11 }
                    }
                    Rectangle {
                        visible: tuile.pret
                        anchors { right: parent.right; top: parent.top; margins: 7 }
                        width: 24; height: 24; radius: 12
                        color: "#7fd3ad"
                        Icone { anchors.centerIn: parent; text: "check"; font.pixelSize: 17; color: "#10241b" }
                    }
                    // Au survol : télécharger, ou mettre en fond une fois téléchargé
                    Rectangle {
                        anchors.fill: parent
                        color: "#99000000"
                        visible: zone.hovered || tuile.enCours
                        Btn {
                            anchors.centerIn: parent
                            visible: !tuile.enCours
                            icone: tuile.pret ? "wallpaper" : "download"
                            texte: tuile.pret ? Tokimy.tr("Mettre en fond", "Set as wallpaper") : Tokimy.tr("Télécharger", "Download")
                            onClic: tuile.pret ? Fonds.appliquer(tuile.modelData.chemin) : Fonds.telecharger(tuile.modelData.id)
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
                    }
                    HoverHandler { id: zone }
                }
            }
        }
        Btn {
            visible: Fonds.resultats.length > 0 && Fonds.page < Fonds.derniere
            icone: "expand_more"
            texte: Fonds.etat === "cours" ? Tokimy.tr("Chargement…", "Loading…") : Tokimy.tr("Plus de fonds", "More wallpapers")
            enabled: Fonds.etat !== "cours"
            onClic: Fonds.chercher(true)
        }
        Note { text: Tokimy.tr("Seuls le texte cherché et les filtres sont envoyés à wallhaven.cc, sans compte. Seuls les fonds tous publics sont montrés.", "Only your search and filters are sent to wallhaven.cc, without an account. Only all-ages wallpapers are shown.") }

        // ---------- Fonds de l'ordinateur ----------
        Item { width: 1; height: 6 }
        Titre { text: Tokimy.tr("Mes fonds", "My wallpapers") }
        Row {
            width: pf.width
            spacing: 8
            Note {
                width: pf.width - dossierBtn.width - 8
                anchors.verticalCenter: parent.verticalCenter
                text: Fonds.dossier ? `${Fonds.dossier.replace(Tokimy.home, "~")}  ·  ${Fonds.total} ${Fonds.total > 1 ? Tokimy.tr("fonds", "wallpapers") : Tokimy.tr("fond", "wallpaper")}` : Tokimy.tr("Chargement…", "Loading…")
            }
            Btn { id: dossierBtn; icone: "folder_open"; texte: Tokimy.tr("Ouvrir", "Open"); onClic: Fonds.ouvrirDossier() }
        }
        Note {
            visible: Fonds.application !== "" && Fonds.application !== "ok"
            text: Fonds.application === "cours" ? Tokimy.tr("Changement du fond…", "Changing the wallpaper…")
                : Fonds.application === "outil" ? Tokimy.tr("Aucun outil de fond d'écran trouvé (Caelestia, awww, swww ou hyprpaper).", "No wallpaper tool found (Caelestia, awww, swww or hyprpaper).")
                : Tokimy.tr("Le fond n'a pas pu être changé.", "The wallpaper could not be changed.")
        }
        Note { visible: Fonds.listeEnCours && Fonds.mesFonds.length === 0; text: Tokimy.tr("Préparation des miniatures…", "Preparing thumbnails…") }
        Grid {
            columns: 3
            spacing: 6
            Repeater {
                model: Fonds.mesFonds
                Rectangle {
                    id: mien
                    required property var modelData
                    readonly property bool actuel: Tokimy.fond === modelData.chemin
                    width: (pf.width - 12) / 3
                    height: width * 9 / 16
                    radius: 10
                    color: "#24262c"
                    clip: true
                    border { width: actuel ? 2 : 0; color: "#7fd3ad" }
                    Image {
                        anchors { fill: parent; margins: mien.actuel ? 2 : 0 }
                        source: `file://${mien.modelData.miniature}`
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                        sourceSize.width: 240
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
                        onClicked: Fonds.appliquer(mien.modelData.chemin)
                    }
                }
            }
        }
        Btn {
            visible: Fonds.mesFonds.length < Fonds.total
            icone: "expand_more"
            texte: Fonds.listeEnCours ? Tokimy.tr("Chargement…", "Loading…") : Tokimy.tr("Afficher plus", "Show more")
            enabled: !Fonds.listeEnCours
            onClic: Fonds.lister(true)
        }
    }
    PageFondsAnimes {
        width: pf.width
        visible: Fonds.vue === "animes"
    }
}
