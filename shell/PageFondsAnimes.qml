// Onglet Fonds, partie « Animés » : boucles anime (Pixabay) ou nature (Wikimedia Commons), puis ses fonds animés à poser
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
        if (!FondsAnimes.cleConnue)
            FondsAnimes.verifierCle(); // lance ensuite la première recherche
        else if (!FondsAnimes.cherche)
            FondsAnimes.chercher(false);
    }
    onVisibleChanged: ouvrir()
    Component.onCompleted: ouvrir()

    readonly property bool anime: FondsAnimes.source === "anime"
    readonly property bool sansCle: anime && FondsAnimes.cleConnue && !FondsAnimes.cleOk

    Titre { text: Tokimy.tr("Fonds animés", "Live wallpapers") }
    Row {
        spacing: 6
        Repeater {
            model: [["anime", "Anime", "animation"], ["nature", Tokimy.tr("Nature et espace", "Nature and space"), "landscape"]]
            Puce {
                required property var modelData
                texte: modelData[1]
                icone: modelData[2]
                actif: FondsAnimes.source === modelData[0]
                onClic: {
                    if (FondsAnimes.source === modelData[0])
                        return;
                    recherche.texte = "";
                    FondsAnimes.texte = "";
                    FondsAnimes.source = modelData[0];
                    FondsAnimes.chercher(false);
                }
            }
        }
    }
    Note {
        text: pa.anime ? Tokimy.tr("Des boucles anime, lofi et pixel art gratuites, venues de Pixabay, jusqu'en 4K. Choisissez un thème, ou cherchez : sakura, train, cyberpunk…", "Free anime, lofi and pixel art loops from Pixabay, up to 4K. Pick a theme, or search: sakura, train, cyberpunk…")
            : Tokimy.tr("Des vidéos en boucle sous licence libre, venues de Wikimedia Commons. Choisissez un thème, ou cherchez en anglais : rain, galaxy, ocean…", "Looping videos under free licenses, from Wikimedia Commons. Pick a theme, or search: rain, galaxy, ocean…")
    }

    // ---------- Clé Pixabay, une seule fois ----------
    Rectangle {
        visible: pa.sansCle
        width: pa.width
        height: carte.height + 32
        radius: 14
        color: "#202127"
        border { width: 1; color: "#34363e" }
        Column {
            id: carte
            x: 16; y: 16
            width: parent.width - 32
            spacing: 10
            Row {
                spacing: 8
                Icone { text: "key"; color: "#f6c445"; font.pixelSize: 20; anchors.verticalCenter: parent.verticalCenter }
                Txt {
                    anchors.verticalCenter: parent.verticalCenter
                    text: Tokimy.tr("Une clé gratuite, une seule fois", "A free key, just once")
                    color: "#f2f2f5"
                    font { family: "Rubik"; pixelSize: 14; weight: Font.DemiBold }
                }
            }
            Repeater {
                model: [
                    Tokimy.tr("Les fonds anime viennent de Pixabay, qui demande une clé gratuite :", "Anime wallpapers come from Pixabay, which asks for a free key:"),
                    Tokimy.tr("1. Créez un compte gratuit sur pixabay.com, ou connectez-vous.", "1. Create a free account on pixabay.com, or log in."),
                    Tokimy.tr("2. Ouvrez la page de la clé avec le bouton ci-dessous : une fois connecté, votre clé est écrite à la ligne « key ».", "2. Open the key page with the button below: once logged in, your key is shown on the “key” line."),
                    Tokimy.tr("3. Copiez-la et collez-la ici. Elle reste sur cet ordinateur, lisible par vous seul.", "3. Copy it and paste it here. It stays on this computer, readable only by you.")
                ]
                Txt {
                    required property string modelData
                    width: carte.width
                    wrapMode: Text.Wrap
                    text: modelData
                    color: "#c9cbd3"
                    font { family: "Rubik"; pixelSize: 13 }
                }
            }
            Btn { icone: "open_in_new"; texte: Tokimy.tr("Ouvrir la page de la clé", "Open the key page"); onClic: FondsAnimes.ouvrirPageCle() }
            Row {
                spacing: 8
                Champ {
                    id: champCle
                    width: carte.width - enregistrer.width - 8
                    secret: true
                    indice: Tokimy.tr("Collez votre clé Pixabay", "Paste your Pixabay key")
                    onValide: FondsAnimes.enregistrerCle(texte)
                }
                Btn { id: enregistrer; icone: "check"; texte: Tokimy.tr("Enregistrer", "Save"); enabled: FondsAnimes.etatCle !== "cours" && champCle.texte.trim() !== ""; onClic: champCle.valide() }
            }
            Txt {
                visible: FondsAnimes.etatCle !== "" && FondsAnimes.etatCle !== "ok"
                width: carte.width
                wrapMode: Text.Wrap
                color: FondsAnimes.etatCle === "cours" ? "#a9abb5" : "#ff9b8f"
                font { family: "Rubik"; pixelSize: 13 }
                text: FondsAnimes.etatCle === "cours" ? Tokimy.tr("Vérification auprès de Pixabay…", "Checking with Pixabay…")
                    : FondsAnimes.etatCle === "forme" ? Tokimy.tr("Ce n'est pas une clé Pixabay : elle ressemble à 12345678-a1b2c3… (des chiffres, un tiret, puis des chiffres et des lettres).", "This is not a Pixabay key: it looks like 12345678-a1b2c3… (digits, a dash, then digits and letters).")
                    : FondsAnimes.etatCle === "cle" ? Tokimy.tr("Pixabay refuse cette clé. Recopiez-la en entier depuis la page de la clé.", "Pixabay refuses this key. Copy it again, in full, from the key page.")
                    : FondsAnimes.etatCle === "limite" ? Tokimy.tr("Pixabay demande d'attendre une minute, puis réessayez.", "Pixabay asks you to wait a minute, then try again.")
                    : Tokimy.tr("Pas de réponse de Pixabay. Vérifiez la connexion.", "No answer from Pixabay. Check your connection.")
            }
        }
        Connections {
            target: FondsAnimes
            function onCleOkChanged(): void {
                if (FondsAnimes.cleOk)
                    champCle.texte = "";
            }
        }
    }

    Row {
        visible: !pa.sansCle
        spacing: 8
        Champ {
            id: recherche
            width: pa.width - bouton.width - 8
            indice: pa.anime ? Tokimy.tr("Lofi, sakura, train, cyberpunk… vide pour le thème", "Lofi, sakura, train, cyberpunk… empty for the theme")
                : Tokimy.tr("Galaxy, waterfall, neon… vide pour le thème", "Galaxy, waterfall, neon… empty for the theme")
            Component.onCompleted: texte = FondsAnimes.texte
            onValide: { FondsAnimes.texte = texte.trim(); FondsAnimes.chercher(false); }
        }
        Btn { id: bouton; icone: "search"; texte: Tokimy.tr("Chercher", "Search"); enabled: FondsAnimes.etat !== "cours"; onClic: recherche.valide() }
    }
    Flow {
        visible: pa.anime && !pa.sansCle
        width: pa.width
        spacing: 6
        Repeater {
            model: [
                ["ville", Tokimy.tr("Ville la nuit", "City at night"), "location_city"], ["lofi", "Lofi", "headphones"],
                ["pluie", Tokimy.tr("Pluie", "Rain"), "rainy"], ["sakura", "Sakura", "local_florist"],
                ["ciel", Tokimy.tr("Ciel", "Sky"), "cloud"], ["couchant", Tokimy.tr("Coucher de soleil", "Sunset"), "wb_twilight"],
                ["chambre", Tokimy.tr("Chambre", "Room"), "bed"], ["train", "Train", "train"],
                ["nuit", Tokimy.tr("Nuit étoilée", "Starry night"), "bedtime"], ["cyberpunk", "Cyberpunk", "memory"],
                ["paysage", Tokimy.tr("Paysages", "Landscapes"), "landscape"], ["pixel", "Pixel art", "grid_on"]
            ]
            Puce {
                required property var modelData
                texte: modelData[1]
                icone: modelData[2]
                actif: FondsAnimes.texte === "" && FondsAnimes.themeAnime === modelData[0]
                onClic: {
                    recherche.texte = "";
                    FondsAnimes.texte = "";
                    FondsAnimes.themeAnime = modelData[0];
                    FondsAnimes.chercher(false);
                }
            }
        }
    }
    Flow {
        visible: !pa.anime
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
        visible: !pa.sansCle
        icone: "4k"
        texte: Tokimy.tr("4K seulement (plus lourd à lire)", "4K only (heavier to play)")
        actif: FondsAnimes.k4
        onClic: { FondsAnimes.k4 = !FondsAnimes.k4; FondsAnimes.chercher(false); }
    }
    Note {
        visible: !pa.sansCle && (FondsAnimes.etat !== "" && FondsAnimes.etat !== "cle" || FondsAnimes.erreur !== "")
        text: FondsAnimes.erreur === "disque" ? Tokimy.tr("Impossible d'enregistrer la vidéo : vérifiez la place libre.", "Could not save the video: check your free space.")
            : FondsAnimes.erreur !== "" ? Tokimy.tr("Le téléchargement a échoué. Vérifiez la connexion, puis réessayez.", "The download failed. Check your connection, then try again.")
            : FondsAnimes.etat === "cours" ? Tokimy.tr("Recherche…", "Searching…")
            : FondsAnimes.etat === "vide" ? Tokimy.tr("Aucune vidéo trouvée. Essayez un autre mot (en anglais), ou sans « 4K seulement ».", "No video found. Try another word, or without “4K only”.")
            : FondsAnimes.etat === "limite" ? Tokimy.tr("Pixabay demande d'attendre une minute (trop de recherches d'un coup).", "Pixabay asks you to wait a minute (too many searches at once).")
            : FondsAnimes.etat === "occupe" ? Tokimy.tr("La recherche de Commons est très demandée en ce moment. Réessayez dans une minute, ou choisissez un thème : ils marchent toujours.", "Commons search is very busy right now. Try again in a minute, or pick a theme: themes always work.")
            : pa.anime ? Tokimy.tr("Pas de réponse de Pixabay. Vérifiez la connexion.", "No answer from Pixabay. Check your connection.")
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
    Note {
        visible: !pa.sansCle
        text: pa.anime ? Tokimy.tr("Vidéos fournies par Pixabay. Seuls le texte cherché et votre clé sont envoyés, à pixabay.com. L'auteur de chaque vidéo téléchargée est gardé dans son dossier (.credits.json).", "Videos provided by Pixabay. Only your search and your key are sent, to pixabay.com. The author of each downloaded video is kept in its folder (.credits.json).")
            : Tokimy.tr("Seul le texte cherché est envoyé à commons.wikimedia.org, sans compte. L'auteur et la licence de chaque vidéo téléchargée sont gardés dans son dossier (.credits.json).", "Only your search is sent to commons.wikimedia.org, without an account. The author and license of each downloaded video are kept in its folder (.credits.json).")
    }
    Row {
        visible: pa.anime && FondsAnimes.cleOk
        width: pa.width
        spacing: 8
        Note {
            width: pa.width - effacer.width - 8
            anchors.verticalCenter: parent.verticalCenter
            text: Tokimy.tr("Clé Pixabay enregistrée sur cet ordinateur.", "Pixabay key saved on this computer.")
        }
        Btn { id: effacer; icone: "key_off"; texte: Tokimy.tr("Effacer la clé", "Forget the key"); confirmer: true; onClic: FondsAnimes.effacerCle() }
    }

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
