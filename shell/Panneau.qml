import QtQuick
import Quickshell

Rectangle {
    id: p

    property bool aGauche: false
    signal placer
    property real clarteFond: 0 // derrière le widget choisi
    property real ratio: 16 / 9
    property string onglet: "widgets"
    property bool dansGalerie: true
    readonly property var w: Tokimy.widget(Tokimy.selection)
    readonly property bool verre: (w?.type ?? "").startsWith("verre-")
    function regler(v: var): void { if (w) Tokimy.regler(w.id, v); }

    radius: 18
    color: "#1f2025"
    border { width: 1; color: "#3d3f47" }

    component Titre: Txt { color: "#f2f2f5"; font { family: "Rubik"; pixelSize: 15; weight: Font.DemiBold } }
    component Note: Txt { width: parent?.width ?? 0; wrapMode: Text.Wrap; color: "#a9abb5"; font { family: "Rubik"; pixelSize: 13 } }


    MouseArea { anchors.fill: parent; onWheel: e => e.accepted = true }

    Item {
        id: tete
        anchors { left: parent.left; right: parent.right; top: parent.top; margins: 18 }
        height: 36
        Row {
            anchors.verticalCenter: parent.verticalCenter
            spacing: 10
            Image { source: `file://${Quickshell.shellDir}/../tokimy.svg`; width: 34; height: 34; sourceSize { width: 68; height: 68 } }
            Txt { anchors.verticalCenter: parent.verticalCenter; text: "Tokimy"; color: "#f2f2f5"; font { family: "Rubik"; pixelSize: 21; weight: Font.DemiBold } }
        }
        Row {
            anchors.right: parent.right
            spacing: 8
            Btn { icone: p.aGauche ? "chevron_right" : "chevron_left"; onClic: p.aGauche = !p.aGauche }
            Btn { icone: "undo"; enabled: Tokimy.historique.length > 0; onClic: Tokimy.annuler() }
            Btn { texte: Tokimy.modifie ? Tokimy.tr("Appliquer", "Apply") : Tokimy.tr("Fermer", "Close"); actif: true; onClic: Tokimy.modifie ? Tokimy.appliquerBrouillon() : Tokimy.basculerEdition() }
        }
    }
    Row {
        id: onglets
        anchors { left: tete.left; top: tete.bottom; topMargin: 14 }
        spacing: 5
        Repeater {
            model: [["widgets", "Widgets"], ["brouillons", Tokimy.tr("Brouillons", "Drafts")], ["themes", Tokimy.tr("Thèmes", "Themes")], ["existants", Tokimy.tr("Déjà là", "Existing")], ["fonds", Tokimy.tr("Fonds", "Wallpapers")], ["reglages", Installation.disponibles > 0 ? "•" : "", "settings"]]
            Btn { required property var modelData; implicitWidth: contenu + 14; texte: modelData[1]; icone: modelData[2] ?? ""; actif: p.onglet === modelData[0]; onClic: p.onglet = modelData[0] }
        }
    }

    onOngletChanged: vue.aller(0, false)
    // un widget choisi ou ajouté : ses réglages sont en haut
    readonly property string choisi: w?.id ?? ""
    onChoisiChanged: if (choisi && onglet === "widgets") vue.aller(0, false)
    Shortcut { sequence: "PgDown"; enabled: p.visible && !Tokimy.question; onActivated: vue.avancer(vue.height * 0.85, true) }
    Shortcut { sequence: "PgUp"; enabled: p.visible && !Tokimy.question; onActivated: vue.avancer(-vue.height * 0.85, true) }
    Defil {
        vue: vue
        anchors { left: vue.right; leftMargin: 1; top: vue.top; bottom: vue.bottom }
        onPrise: glisse.stop()
    }

    Flickable {
        id: vue
        anchors { left: tete.left; right: tete.right; top: onglets.bottom; topMargin: 18; bottom: pied.top; bottomMargin: 10 }
        contentHeight: pages.height
        clip: true
        boundsBehavior: Flickable.StopAtBounds

        property real but: 0
        property bool enRoute: false // la molette vient de servir : une liste qui passe sous la souris ne la prend pas
        function aller(y: real, doux: bool): void {
            but = Math.min(Math.max(0, contentHeight - height), Math.max(0, y));
            glisse.stop();
            if (!doux) {
                contentY = but;
                return;
            }
            glisse.to = but;
            glisse.start();
        }
        function avancer(dy: real, doux: bool): void { aller((glisse.running ? but : contentY) + dy, doux); }
        // Hyprland n'annonce que 15 pixels par cran de molette, et réduit souvent le pavé tactile
        function pas(e: var): real { return e.phase === Qt.NoScrollPhase ? e.angleDelta.y : (e.pixelDelta.y || e.angleDelta.y / 8) * 2.5; }
        NumberAnimation { id: glisse; target: vue; property: "contentY"; duration: 140; easing.type: Easing.OutCubic }
        Timer { id: arret; interval: 500; onTriggered: vue.enRoute = false }
        WheelHandler {
            acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
            onWheel: e => {
                vue.enRoute = true;
                arret.restart();
                vue.avancer(-vue.pas(e), e.phase === Qt.NoScrollPhase);
            }
        }

        Column {
            id: pages
            width: vue.width

            // ---------- Widgets ----------
            Column {
                visible: p.onglet === "widgets"
                width: parent.width
                spacing: 14

                Note {
                    visible: Tokimy.autresCaches
                    text: Tokimy.tr("Une fenêtre est ouverte ici : vos autres widgets sont cachés pendant les réglages, et reviennent en quittant. Pour les voir en même temps, ouvrez l'éditeur sur un bureau vide.", "A window is open here: your other widgets are hidden while you edit and come back when you leave. To see them at the same time, open the editor on an empty workspace.")
                }
                // Le widget choisi : ses réglages en premier, le catalogue dessous
                Column {
                    visible: p.w !== null
                    width: parent.width
                    spacing: 14

                    Item {
                        width: parent.width
                        height: 36
                        Titre { anchors.verticalCenter: parent.verticalCenter; text: p.w ? Tokimy.nomDe(p.w) : "" }
                        Btn { anchors.right: parent.right; icone: "delete"; texte: Tokimy.tr("Supprimer", "Delete"); onClic: Tokimy.supprimer(p.w.id) }
                    }
                    Zone {
                        readonly property bool utile: p.w?.type === "texte" || p.w?.type === "verre-texte"
                        readonly property string voulu: utile ? p.w.contenu : ""
                        visible: utile
                        width: parent.width
                        indice: Tokimy.tr("Votre texte", "Your text")
                        onVouluChanged: if (texte !== voulu) texte = voulu
                        Component.onCompleted: texte = voulu
                        onTexteChanged: if (utile && texte !== voulu) p.regler({ contenu: texte })
                    }
                    Champ {
                        id: precis
                        // appliqué seulement avec Entrée : une commande à moitié tapée ne doit jamais partir
                        readonly property bool utile: p.w?.type === "image" || p.w?.type === "commande" || p.w?.type === "conky"
                        readonly property string voulu: utile ? p.w.contenu : ""
                        readonly property string cible: p.w?.id ?? ""
                        visible: utile
                        width: parent.width
                        indice: p.w?.type === "image" ? "~/Images/photo.png" : p.w?.type === "conky" ? "~/.config/conky/conky.conf" : "uptime -p"
                        onVouluChanged: texte = voulu
                        onCibleChanged: texte = voulu
                        Component.onCompleted: texte = voulu
                        onValide: p.regler({ contenu: p.w.type !== "commande" ? texte.trim().replace(/^file:\/\//, "") : texte })
                    }
                    Btn {
                        visible: precis.utile
                        enabled: precis.texte !== precis.voulu
                        icone: "check"
                        texte: Tokimy.tr("Appliquer", "Apply")
                        onClic: precis.valide()
                    }
                    Note {
                        visible: p.w?.type === "conky"
                        text: !Tokimy.conkys.installe ? Tokimy.tr("conky n'est pas installé sur cet ordinateur.", "conky is not installed on this computer.")
                            : Tokimy.tr("Choisissez une configuration, ou tapez son chemin au-dessus. Vos conky vont dans ~/.config/conky.", "Pick a configuration, or type its path above. Put yours in ~/.config/conky.")
                    }
                    Flow {
                        visible: p.w?.type === "conky"
                        width: parent.width
                        spacing: 8
                        Repeater {
                            model: Tokimy.conkys.fichiers
                            Btn { required property var modelData; texte: modelData.nom; actif: p.w?.contenu === modelData.fichier; onClic: p.regler({ contenu: modelData.fichier }) }
                        }
                    }
                    Bascule {
                        visible: Tokimy.typesMusique.includes(p.w?.type)
                        width: parent.width
                        nom: Tokimy.tr("Paroles", "Lyrics")
                        aide: Tokimy.tr("Elles défilent avec la musique. Le titre et l'artiste sont envoyés à LRCLIB.", "They follow the music. The title and artist are sent to LRCLIB.")
                        valeur: p.w?.contenu === "paroles"
                        onChange: v => p.regler({ contenu: v ? "paroles" : "" })
                    }
                    Note {
                        visible: Tokimy.typesMusique.includes(p.w?.type) && p.w.contenu === "paroles"
                        text: Tokimy.tr("Pour mettre les vôtres : un fichier « Artiste - Titre.lrc » dans ", "To use your own: an \"Artist - Title.lrc\" file in ") + `${Tokimy.donnees}/paroles`.replace(Tokimy.home, "~")
                    }
                    Flow {
                        visible: p.w?.type === "visualiseur"
                        width: parent.width
                        spacing: 8
                        Repeater {
                            model: Tokimy.stylesVisualiseur
                            Btn { required property var modelData; texte: modelData.nom; actif: p.w?.contenu === modelData.id; onClic: p.regler({ contenu: modelData.id }) }
                        }
                    }
                    Note {
                        visible: p.w?.type === "visualiseur"
                        text: Audio.manque ? Tokimy.tr("cava n'est pas installé sur cet ordinateur : installez-le, puis relancez la musique.", "cava is not installed on this computer: install it, then restart the music.")
                            : Tokimy.tr("Il monte du bas quand un lecteur joue (avec cava). Il écoute la sortie du son, jamais le micro.", "It rises from the bottom while a player is playing (needs cava). It listens to the sound output, never the microphone.")
                    }
                    // Compte à rebours : un nom et une date, écrite comme dans la langue choisie
                    Column {
                        id: compte
                        readonly property string voulu: Tokimy.typesCompte.includes(p.w?.type) ? p.w.contenu : ""
                        property bool erreur: false
                        visible: Tokimy.typesCompte.includes(p.w?.type)
                        width: parent.width
                        spacing: 10
                        function remplir(): void {
                            const m = /^(?:(\d{4})-)?(\d{2})-(\d{2})(?: (.*))?$/.exec(voulu);
                            nomCompte.texte = m?.[4] ?? "";
                            dateCompte.texte = !m ? "" : (Tokimy.francais ? `${m[3]}/${m[2]}` : `${m[2]}/${m[3]}`) + (m[1] ? `/${m[1]}` : "");
                            erreur = false;
                        }
                        onVouluChanged: remplir()
                        Component.onCompleted: remplir()
                        // « 25/12 », « 25.12.2027 », « 25-12 » ; mois d'abord en anglais
                        function lire(t: string): string {
                            const m = /^\s*(\d{1,2})\s*[\/.\- ]\s*(\d{1,2})(?:\s*[\/.\- ]\s*(\d{4}))?\s*$/.exec(t);
                            if (!m)
                                return "";
                            const jour = Number(Tokimy.francais ? m[1] : m[2]), mois = Number(Tokimy.francais ? m[2] : m[1]);
                            const essai = new Date(m[3] ? Number(m[3]) : 2024, mois - 1, jour); // 2024 : le 29 février existe
                            if (essai.getMonth() !== mois - 1 || essai.getDate() !== jour)
                                return "";
                            const md = `${String(mois).padStart(2, "0")}-${String(jour).padStart(2, "0")}`;
                            return m[3] ? `${m[3]}-${md}` : md;
                        }
                        function appliquer(): void {
                            const d = lire(dateCompte.texte), n = nomCompte.texte.replace(/\s+/g, " ").trim().slice(0, 60);
                            erreur = d === "";
                            if (!erreur)
                                p.regler({ contenu: n ? `${d} ${n}` : d });
                        }
                        Champ { id: nomCompte; width: parent.width; indice: Tokimy.tr("Nom : Noël, Vacances…", "Name: Christmas, Holidays…"); onValide: compte.appliquer() }
                        Champ { id: dateCompte; width: parent.width; indice: Tokimy.tr("Date : 25/12, ou 25/12/2027", "Date: 12/25, or 12/25/2027"); onValide: compte.appliquer() }
                        Btn { icone: "check"; texte: Tokimy.tr("Appliquer", "Apply"); onClic: compte.appliquer() }
                        Note {
                            text: compte.erreur ? Tokimy.tr("Date incomprise. Exemple : 25/12 ou 25/12/2027.", "Date not understood. Example: 12/25 or 12/25/2027.")
                                : Tokimy.tr("Sans année, le compte repart chaque année.", "Without a year, it starts again every year.")
                        }
                    }
                    Bascule {
                        visible: p.w?.type === "hud-github"
                        width: parent.width
                        nom: Tokimy.tr("Projets privés", "Private projects")
                        aide: Tokimy.tr("Montre aussi leurs derniers titres. Attention aux captures d'écran.", "Also shows their latest titles. Careful with screenshots.")
                        valeur: p.w?.contenu === "prives"
                        onChange: v => p.regler({ contenu: v ? "prives" : "" })
                    }
                    Column {
                        visible: p.w?.type === "anime"
                        width: parent.width
                        spacing: 10
                        Titre { text: Tokimy.tr("Animes suivis", "Followed anime") }
                        Note { visible: Tokimy.animes.length === 0; text: Tokimy.tr("Aucun : le widget montre les sorties les plus attendues. Cherchez un anime pour le suivre.", "None: the widget shows the most awaited episodes. Search for an anime to follow it.") }
                        Repeater {
                            model: Tokimy.animes
                            Item {
                                id: suivi
                                required property var modelData
                                width: vue.width
                                height: 36
                                Txt { anchors { left: parent.left; right: oter.left; rightMargin: 8; verticalCenter: parent.verticalCenter } elide: Text.ElideRight; text: suivi.modelData.titre; color: "#f2f2f5"; font { family: "Rubik"; pixelSize: 14 } }
                                Btn { id: oter; anchors.right: parent.right; icone: "close"; onClic: Tokimy.suivre(suivi.modelData, false) }
                            }
                        }
                        Champ { id: anime; width: parent.width; indice: Tokimy.tr("Nom de l'anime, puis Entrée", "Anime name, then Enter"); onValide: Tokimy.chercherAnime(texte) }
                        Btn { icone: "search"; texte: Tokimy.tr("Chercher", "Search"); enabled: anime.texte.trim() !== "" && Tokimy.rechercheAnime !== "cours"; onClic: anime.valide() }
                        Note {
                            visible: Tokimy.rechercheAnime !== ""
                            text: Tokimy.rechercheAnime === "cours" ? Tokimy.tr("Recherche…", "Searching…")
                                : Tokimy.rechercheAnime === "vide" ? Tokimy.tr("Aucun anime trouvé.", "No anime found.")
                                : Tokimy.tr("Pas de réponse. Vérifiez la connexion.", "No answer. Check your connection.")
                        }
                        Repeater {
                            model: Tokimy.trouvesAnime.filter(a => !Tokimy.animes.some(x => x.id === a.id))
                            Item {
                                id: trouve
                                required property var modelData
                                width: vue.width
                                height: 44
                                Column {
                                    anchors { left: parent.left; right: plus.left; rightMargin: 8; verticalCenter: parent.verticalCenter }
                                    Txt { width: parent.width; elide: Text.ElideRight; text: trouve.modelData.titre; color: "#f2f2f5"; font { family: "Rubik"; pixelSize: 14 } }
                                    Txt { text: [trouve.modelData.annee || "", trouve.modelData.encours ? Tokimy.tr("en cours", "airing") : ""].filter(t => t).join(", "); visible: text !== ""; color: "#a9abb5"; font { family: "Rubik"; pixelSize: 12 } }
                                }
                                Btn { id: plus; anchors { right: parent.right; verticalCenter: parent.verticalCenter } icone: "add"; texte: Tokimy.tr("Suivre", "Follow"); onClic: Tokimy.suivre(trouve.modelData, true) }
                            }
                        }
                        Note { text: Tokimy.tr("Dates fournies par AniList, à votre heure. La recherche et la liste suivie lui sont envoyées.", "Dates from AniList, in your time zone. Searches and the followed list are sent to it.") }
                    }
                    Titre { visible: p.w?.type === "commande"; text: Tokimy.tr("Relancer toutes les", "Run again every") }
                    Flow {
                        visible: p.w?.type === "commande"
                        width: parent.width
                        spacing: 8
                        Repeater {
                            model: [[1, "1 s"], [5, "5 s"], [30, "30 s"], [60, "1 min"], [600, "10 min"], [3600, "1 h"]]
                            Btn { required property var modelData; texte: modelData[1]; actif: p.w?.intervalle === modelData[0]; onClic: p.regler({ intervalle: modelData[0] }) }
                        }
                    }
                    Bascule {
                        width: parent.width
                        nom: Tokimy.tr("Effet de profondeur", "Depth effect")
                        aide: !Tokimy.profondeurInstallee ? Tokimy.tr("À installer avec : tokimy setup-depth", "Install it with: tokimy setup-depth")
                            : Tokimy.analyseEnCours ? Tokimy.tr("Détourage du fond en cours…", "Cutting out the wallpaper…")
                            : Tokimy.fondAnime ? Tokimy.tr("Fond animé : la profondeur demande une image fixe.", "Animated wallpaper: depth needs a still image.")
                            : !Tokimy.decoupe ? Tokimy.tr("Aucun sujet net trouvé dans ce fond d'écran.", "No clear subject found in this wallpaper.")
                            : Tokimy.tr("Le sujet de la photo passe devant.", "The photo's subject goes in front.")
                        valeur: p.w?.profondeur ?? false
                        onChange: v => p.regler({ profondeur: v })
                    }
                    Btn {
                        visible: (p.w?.profondeur ?? false) && Tokimy.decoupe !== ""
                        icone: "center_focus_strong"
                        texte: Tokimy.tr("Trouver une bonne place", "Find a good spot")
                        onClic: p.placer()
                    }
                    Bascule { width: parent.width; nom: Tokimy.tr("Ombre", "Shadow"); valeur: p.w?.ombre ?? true; onChange: v => p.regler({ ombre: v }) }
                    Curseur { width: parent.width; nom: Tokimy.tr("Taille", "Size"); bas: 0.3; haut: 4; valeur: p.w?.taille ?? 1; onChange: v => p.regler({ taille: v }) }
                    Curseur { width: parent.width; nom: Tokimy.tr("Opacité", "Opacity"); bas: 0.1; haut: 1; valeur: p.w?.opacite ?? 1; onChange: v => p.regler({ opacite: v }) }

                    Titre { visible: p.verre; text: Tokimy.tr("Matière du verre", "Glass material") }
                    Flow {
                        visible: p.verre
                        width: parent.width
                        spacing: 8
                        Repeater {
                            model: [["clair", Tokimy.tr("Clair", "Clear")], ["givre", Tokimy.tr("Givré", "Frosted")], ["sombre", Tokimy.tr("Sombre", "Dark")], ["teinte", Tokimy.tr("Teinté", "Tinted")]]
                            Btn { required property var modelData; texte: modelData[1]; actif: p.w?.matiere === modelData[0]; onClic: p.regler({ matiere: modelData[0] }) }
                        }
                    }
                    Note { visible: p.verre; text: Tokimy.tr("Le fond d'écran est flouté derrière la carte. La couleur ci-dessous colore le texte du verre clair.", "The wallpaper is blurred behind the card. The color below tints the text of clear glass.") }

                    Titre { text: Tokimy.tr("Couleur", "Color") }
                    Flow {
                        width: parent.width
                        spacing: 8
                        Repeater {
                            model: [["auto", "Auto"], ["accent", "Accent"], ["blanc", Tokimy.tr("Blanc", "White")], ["noir", Tokimy.tr("Noir", "Black")]]
                            Btn { required property var modelData; texte: modelData[1]; actif: p.w?.couleur === modelData[0]; onClic: p.regler({ couleur: modelData[0] }) }
                        }
                    }
                    Row {
                        visible: Tokimy.shellPalette.length > 0
                        spacing: 10
                        Txt { anchors.verticalCenter: parent.verticalCenter; text: Tokimy.shellNom; color: "#a9abb5"; font { family: "Rubik"; pixelSize: 13 } }
                        Repeater {
                            model: Tokimy.shellPalette.length
                            Rectangle {
                                id: pastilleShell
                                required property int index
                                readonly property string choix: `shell${index + 1}`
                                width: 32
                                height: 32
                                radius: 16
                                color: Tokimy.couleur(choix, p.clarteFond)
                                border { width: p.w?.couleur === choix ? 3 : 1; color: p.w?.couleur === choix ? "#f2f2f5" : "#3d3f47" }
                                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: p.regler({ couleur: pastilleShell.choix }) }
                            }
                        }
                    }
                    Row {
                        spacing: 10
                        Txt { anchors.verticalCenter: parent.verticalCenter; text: Tokimy.tr("Du fond", "Wallpaper"); color: "#a9abb5"; font { family: "Rubik"; pixelSize: 13 } }
                        Repeater {
                            model: Tokimy.palette.length
                            Rectangle {
                                id: pastille
                                required property int index
                                readonly property string choix: `fond${index + 1}`
                                width: 32
                                height: 32
                                radius: 16
                                // la vraie couleur du widget, déjà adaptée à sa place
                                color: Tokimy.couleur(choix, p.clarteFond)
                                border { width: p.w?.couleur === choix ? 3 : 1; color: p.w?.couleur === choix ? "#f2f2f5" : "#3d3f47" }
                                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: p.regler({ couleur: pastille.choix }) }
                            }
                        }
                    }
                    Champ {
                        id: hexa
                        readonly property string voulu: p.w?.couleur.startsWith("#") ? p.w.couleur : ""
                        width: parent.width
                        indice: Tokimy.tr("Autre couleur : #ff8800", "Custom color: #ff8800")
                        onVouluChanged: texte = voulu
                        Component.onCompleted: texte = voulu
                        onTexteChanged: if (/^#[0-9a-fA-F]{6}$/.test(texte) && texte !== voulu) p.regler({ couleur: texte })
                    }

                    Titre { text: Tokimy.tr("Police", "Font") }
                    Champ { id: filtre; width: parent.width; indice: Tokimy.tr("Chercher une police", "Search fonts") }
                    Rectangle {
                        width: parent.width
                        height: 190
                        radius: 10
                        color: "#17181c"
                        clip: true
                        Defil { vue: polices; anchors { right: parent.right; rightMargin: 2; top: parent.top; bottom: parent.bottom; topMargin: 6; bottomMargin: 6 } }
                        ListView {
                            id: polices
                            interactive: false
                            WheelHandler {
                                enabled: !vue.enRoute
                                acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
                                onWheel: e => {
                                    const haut = polices.originY, bas = haut + Math.max(0, polices.contentHeight - polices.height);
                                    polices.contentY = Math.min(bas, Math.max(haut, polices.contentY - vue.pas(e)));
                                }
                            }
                            anchors { fill: parent; margins: 6; rightMargin: 18 }
                            boundsBehavior: Flickable.StopAtBounds
                            clip: true
                            model: Qt.fontFamilies().filter(f => !/^Material (Symbols|Icons)/.test(f) && f.toLowerCase().includes(filtre.texte.toLowerCase()))
                            delegate: Rectangle {
                                id: police
                                required property string modelData
                                readonly property bool choisie: (p.w?.police || "Rubik") === modelData
                                width: ListView.view.width
                                height: 34
                                radius: 7
                                color: choisie ? "#f2f2f5" : survol.containsMouse ? "#2c2e35" : "transparent"
                                Txt {
                                    anchors { left: parent.left; right: parent.right; margins: 10; verticalCenter: parent.verticalCenter }
                                    elide: Text.ElideRight
                                    text: police.modelData
                                    color: police.choisie ? "#17181c" : "#f2f2f5"
                                    font { family: police.modelData; pixelSize: 15 }
                                }
                                MouseArea { id: survol; anchors.fill: parent; hoverEnabled: true; onClicked: p.regler({ police: police.modelData }) }
                            }
                        }
                    }
                }

                // Les horloges, les autres widgets, les cartes en verre, puis ceux au style du HUD de Caelestia
                Repeater {
                    model: [[Tokimy.tr("Horloges", "Clocks"), Tokimy.ajoutablesHorloges], [Tokimy.tr("Widgets", "Widgets"), Tokimy.ajoutables],
                        [Tokimy.tr("Cartes en verre (style macOS)", "Glass cards (macOS style)"), Tokimy.ajoutablesVerre],
                        [Tokimy.tr("Style HUD de Caelestia", "Caelestia HUD style"), Tokimy.ajoutablesHud]]
                    Column {
                        id: groupe
                        required property var modelData
                        spacing: 14
                        Titre { text: groupe.modelData[0] }
                        Grid {
                            columns: 4
                            spacing: 8
                            Repeater {
                                model: groupe.modelData[1]
                                Rectangle {
                                    id: tuile
                                    required property var modelData
                                    width: (vue.width - 24) / 4
                                    height: 74
                                    radius: 12
                                    color: zone.containsMouse ? "#3d3f47" : "#2c2e35"
                                    Column {
                                        anchors.centerIn: parent
                                        spacing: 4
                                        Icone { anchors.horizontalCenter: parent.horizontalCenter; text: tuile.modelData.icone; color: "#f2f2f5"; font.pixelSize: 26 }
                                        Txt { width: tuile.width - 6; horizontalAlignment: Text.AlignHCenter; wrapMode: Text.Wrap; maximumLineCount: 2; elide: Text.ElideRight; text: tuile.modelData.nom; color: "#c9cad1"; font { family: "Rubik"; pixelSize: 12 } }
                                    }
                                    MouseArea { id: zone; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: Tokimy.ajouter(tuile.modelData.type, tuile.modelData.contenu ?? "") }
                                }
                            }
                        }
                    }
                }

                // GIF animés de 7TV : un clic l'enregistre, puis l'ajoute (ou remplace l'image choisie)
                Titre { text: p.w?.type === "image" ? Tokimy.tr("Remplacer par un GIF de 7TV", "Replace with a 7TV GIF") : Tokimy.tr("GIF animés · 7TV", "Animated GIFs · 7TV") }
                Row {
                    spacing: 8
                    Champ { id: septtv; width: vue.width - chercher7tv.width - 8; indice: Tokimy.tr("catJAM, pepe… vide pour les tendances", "catJAM, pepe… empty for trending"); onValide: Tokimy.chercherSeptTV(texte) }
                    Btn { id: chercher7tv; icone: "search"; texte: septtv.texte.trim() ? Tokimy.tr("Chercher", "Search") : Tokimy.tr("Tendances", "Trending"); enabled: Tokimy.rechercheSeptTV !== "cours"; onClic: septtv.valide() }
                }
                Note {
                    visible: Tokimy.rechercheSeptTV !== "" || Tokimy.septtvEnCours !== ""
                    text: Tokimy.septtvEnCours ? Tokimy.tr("Téléchargement…", "Downloading…")
                        : Tokimy.rechercheSeptTV === "cours" ? Tokimy.tr("Recherche…", "Searching…")
                        : Tokimy.rechercheSeptTV === "vide" ? Tokimy.tr("Aucun GIF animé trouvé.", "No animated GIF found.")
                        : Tokimy.tr("Pas de réponse de 7TV. Vérifiez la connexion.", "No answer from 7TV. Check your connection.")
                }
                Grid {
                    visible: Tokimy.septtv.length > 0
                    columns: 4
                    spacing: 8
                    Repeater {
                        model: Tokimy.septtv
                        Rectangle {
                            id: emote
                            required property var modelData
                            width: (vue.width - 24) / 4
                            height: 86
                            radius: 12
                            color: survol.containsMouse ? "#3d3f47" : "#2c2e35"
                            opacity: Tokimy.septtvEnCours && Tokimy.septtvEnCours !== modelData.id ? 0.5 : 1
                            // figée sur une image du milieu (la première est souvent vide), animée seulement au survol
                            AnimatedImage {
                                id: apercu7tv
                                anchors { top: parent.top; topMargin: 8; horizontalCenter: parent.horizontalCenter }
                                width: parent.width - 16
                                height: 52
                                fillMode: Image.PreserveAspectFit
                                asynchronous: true
                                source: emote.modelData.anime
                                playing: survol.containsMouse
                                function figer(): void { if (!playing && status === AnimatedImage.Ready) currentFrame = Math.floor(frameCount / 2); }
                                onStatusChanged: figer()
                                onPlayingChanged: figer()
                            }
                            Txt { anchors { bottom: parent.bottom; bottomMargin: 6; horizontalCenter: parent.horizontalCenter } width: parent.width - 8; horizontalAlignment: Text.AlignHCenter; elide: Text.ElideRight; text: emote.modelData.nom; color: "#c9cad1"; font { family: "Rubik"; pixelSize: 11 } }
                            MouseArea {
                                id: survol
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                enabled: Tokimy.septtvEnCours === ""
                                onClicked: {
                                    const image = p.w?.type === "image" ? p.w : null;
                                    Tokimy.telechargerSeptTV(emote.modelData.id, chemin => image ? Tokimy.regler(image.id, { contenu: chemin }) : Tokimy.ajouter("image", chemin));
                                }
                            }
                        }
                    }
                }

                Note {
                    visible: p.w === null
                    text: Tokimy.tr("Cliquez sur un widget de l'écran pour le régler. Glissez-le pour le déplacer, utilisez la molette pour changer sa taille.",
                        "Click a widget on the screen to adjust it. Drag to move it, scroll to resize it.")
                }
                Titre { visible: p.w === null && Tokimy.widgets.length > 0; text: Tokimy.tr("Accorder au fond d'écran", "Match the wallpaper") }
                Row {
                    visible: p.w === null && Tokimy.widgets.length > 0
                    spacing: 8
                    Repeater {
                        model: Tokimy.palette
                        Rectangle { required property var modelData; width: 26; height: 26; radius: 13; color: modelData; border { width: 1; color: "#3d3f47" } }
                    }
                }
                Flow {
                    visible: p.w === null && Tokimy.widgets.length > 0
                    width: parent.width
                    spacing: 8
                    Repeater {
                        model: (Tokimy.shellNom ? [["shell", Tokimy.tr(`Thème ${Tokimy.shellNom}`, `${Tokimy.shellNom} theme`)]] : [])
                            .concat([["discret", Tokimy.tr("Discret", "Subtle")], ["vif", Tokimy.tr("Une couleur", "One color")], ["multi", Tokimy.tr("Multicolore", "Multicolor")]])
                        Btn { required property var modelData; texte: modelData[1]; actif: Tokimy.accorde(modelData[0]); onClic: Tokimy.accorder(modelData[0]) }
                    }
                }
                Note {
                    visible: p.w === null && Tokimy.widgets.length > 0
                    text: Tokimy.tr("Change la couleur de tous les widgets. Elles suivront quand vous changerez de fond.", "Changes the color of every widget. They will follow when you change wallpaper.")
                }

                Note {
                    visible: p.w === null
                    text: Tokimy.tr("Pour ajouter vos propres widgets, mettez des fichiers .qml dans ", "To add your own widgets, put .qml files in ") + Tokimy.dossierPerso.replace(Tokimy.home, "~")
                }
                Note {
                    visible: p.w === null && Tokimy.persosRefuses.length > 0
                    color: "#ffb4a8"
                    text: Tokimy.tr("À renommer sans espace ni accent : ", "Rename without spaces or accents: ") + Tokimy.persosRefuses.join(", ")
                }
                Btn { visible: p.w === null; icone: "refresh"; texte: Tokimy.tr("Actualiser mes widgets", "Refresh my widgets"); onClic: Tokimy.listerPersos() }
            }

            // ---------- Brouillons ----------
            Column {
                visible: p.onglet === "brouillons"
                width: parent.width
                spacing: 14

                Note { text: Tokimy.tr("Préparez autant de bureaux que vous voulez. Le vôtre ne change que si vous en ouvrez un et cliquez sur Appliquer.", "Prepare as many desktops as you like. Yours only changes if you open one and click Apply.") }
                Flow {
                    width: parent.width
                    spacing: 8
                    Btn { icone: "bookmark_add"; texte: Tokimy.tr("Garder ce qui est à l'écran", "Keep what's on screen"); onClic: { Tokimy.brouillonId = ""; Tokimy.garderBrouillon(); } }
                    Btn { icone: "add"; texte: Tokimy.tr("Partir de zéro", "Start empty"); onClic: { Tokimy.nouveauBrouillon(); p.onglet = "widgets"; } }
                }
                Note { visible: Tokimy.brouillons.length === 0; text: Tokimy.tr("Aucun brouillon pour l'instant.", "No drafts yet.") }
                Repeater {
                    model: p.onglet === "brouillons" ? Tokimy.brouillons : []
                    Rectangle {
                        id: br
                        required property var modelData
                        readonly property bool ouvert: Tokimy.brouillonId === modelData.id
                        property bool renomme: false
                        function valider(): void { renomme = false; Tokimy.renommerBrouillon(modelData.id, nomBr.texte); }
                        width: vue.width
                        height: miniBr.height + contenuBr.height + 26
                        radius: 12
                        color: "#2c2e35"
                        border { width: ouvert ? 2 : 0; color: "#f2f2f5" }
                        Miniature { id: miniBr; x: 2; y: 2; width: parent.width - 4; ratio: p.ratio; widgets: br.modelData.widgets }
                        Column {
                            id: contenuBr
                            anchors { left: parent.left; right: parent.right; top: miniBr.bottom; margins: 12 }
                            spacing: 10
                            Column {
                                visible: !br.renomme
                                width: parent.width
                                Txt { width: parent.width; elide: Text.ElideRight; text: br.modelData.nom; color: "#f2f2f5"; font { family: "Rubik"; pixelSize: 15; weight: Font.DemiBold } }
                                Txt {
                                    text: (br.ouvert ? Tokimy.tr("Ouvert · ", "Open · ") : "") + Tokimy.locale.toString(new Date(br.modelData.date), Tokimy.tr("d MMM 'à' HH:mm", "MMM d, HH:mm")) + ` · ${br.modelData.widgets.length} widget${br.modelData.widgets.length > 1 ? "s" : ""}`
                                    color: "#a9abb5"
                                    font { family: "Rubik"; pixelSize: 12 }
                                }
                            }
                            Champ { id: nomBr; visible: br.renomme; width: parent.width; indice: Tokimy.tr("Nom, puis Entrée", "Name, then Enter"); onValide: br.valider() }
                            Row {
                                spacing: 6
                                Btn { actif: true; enabled: !br.ouvert; icone: "edit"; texte: Tokimy.tr("Modifier", "Edit"); onClic: Tokimy.ouvrirBrouillon(br.modelData.id) }
                                Btn { icone: br.renomme ? "check" : "title"; onClic: { if (br.renomme) br.valider(); else { nomBr.texte = br.modelData.nom; br.renomme = true; nomBr.prendre(); } } }
                                Btn { icone: "content_copy"; onClic: Tokimy.copierBrouillon(br.modelData.id) }
                                Btn { confirmer: true; icone: "delete"; texte: Tokimy.tr("Supprimer", "Delete"); onClic: Tokimy.supprimerBrouillon(br.modelData.id) }
                            }
                        }
                    }
                }
            }

            // ---------- Déjà là ----------
            Column {
                visible: p.onglet === "existants"
                width: parent.width
                spacing: 14

                // ---------- HUD de Caelestia ----------
                Column {
                    visible: CaelestiaHud.present
                    width: parent.width
                    spacing: 10
                    Component.onCompleted: CaelestiaHud.detecter()
                    Titre { text: Tokimy.tr("HUD de Caelestia", "Caelestia HUD") }
                    Note {
                        text: Tokimy.tr("Sur votre bureau : ", "On your desktop: ") + (CaelestiaHud.etat.widgets ?? []).map(w => CaelestiaHud.nom(w)).join(", ") + "."
                    }
                    Btn {
                        icone: "content_copy"
                        texte: Tokimy.tr("Reproduire ce bureau dans Tokimy", "Rebuild this desktop in Tokimy")
                        actif: true
                        enabled: (CaelestiaHud.etat.widgets ?? []).length > 0
                        onClic: { CaelestiaHud.reproduire(); p.onglet = "widgets"; }
                    }
                    Note {
                        text: Tokimy.tr("Mêmes widgets, mêmes places, mêmes couleurs et mêmes fichiers (à faire, agenda), sans toucher à Caelestia. Tout arrive en brouillon : déplacez ce que vous voulez, puis Appliquer.",
                            "Same widgets, same spots, same colors and same files (to-do, calendar), without touching Caelestia. It all lands as a draft: move anything you like, then Apply.")
                    }
                    Bascule {
                        width: parent.width
                        nom: Tokimy.tr("Masquer pendant Tokimy", "Hide while Tokimy is open")
                        aide: Tokimy.tr("Par le mode économie de ressources de Caelestia : sa configuration n'est pas modifiée, et le HUD revient quand Tokimy se ferme. Son détourage s'arrête aussi.", "Through Caelestia's resource saving mode: its config isn't changed, and the HUD comes back when Tokimy closes. Its cutout stops too.")
                        valeur: CaelestiaHud.masque
                        onChange: v => CaelestiaHud.masquer(v)
                    }
                    Note {
                        visible: CaelestiaHud.etat.economie === true && !CaelestiaHud.masque
                        text: Tokimy.tr("Caelestia est déjà en économie de ressources : son HUD est masqué.", "Caelestia is already in resource saving mode: its HUD is hidden.")
                    }
                }

                Titre { text: Tokimy.tr("Vos autres widgets", "Your other widgets") }
                Note {
                    text: Tokimy.existants.length ? Tokimy.tr("Modifier : déplacez, agrandissez ou masquez chaque bloc à la souris. Tokimy se ferme pendant ce temps.", "Edit: move, resize or hide each block with the mouse. Tokimy closes meanwhile.")
                        : Tokimy.tr("Aucun autre widget Quickshell trouvé sur le bureau.", "No other Quickshell widget found on the desktop.")
                }
                Repeater {
                    model: Tokimy.existants
                    Rectangle {
                        id: ex
                        required property var modelData
                        width: vue.width
                        height: contenuEx.height + 28
                        radius: 12
                        color: "#2c2e35"
                        Column {
                            id: contenuEx
                            anchors { left: parent.left; right: parent.right; top: parent.top; margins: 14 }
                            spacing: 12
                            Titre { width: parent.width; elide: Text.ElideRight; text: ex.modelData.nom }
                            Note { visible: ex.modelData.retire; text: Tokimy.tr("Supprimé du bureau. Ses fichiers sont gardés.", "Removed from the desktop. Its files are kept.") }
                            Bascule {
                                visible: !ex.modelData.retire
                                width: parent.width
                                nom: Tokimy.tr("Masquer pendant Tokimy", "Hide while Tokimy is open")
                                valeur: ex.modelData.masque
                                onChange: v => Tokimy.agirExistant("masquer", (v ? "+" : "-") + ex.modelData.nom)
                            }
                            Flow {
                                width: parent.width
                                spacing: 8
                                Btn { visible: !ex.modelData.retire; actif: true; icone: "open_with"; texte: Tokimy.tr("Modifier", "Edit"); onClic: Tokimy.modifierExistant(ex.modelData.nom) }
                                Btn { visible: !ex.modelData.retire; confirmer: true; icone: "delete"; texte: Tokimy.tr("Supprimer", "Remove"); onClic: Tokimy.agirExistant("retirer", ex.modelData.nom) }
                                Btn { visible: ex.modelData.retire; actif: true; icone: "undo"; texte: Tokimy.tr("Remettre", "Restore"); onClic: Tokimy.agirExistant("remettre", ex.modelData.nom) }
                                Btn { visible: ex.modelData.retouche && !ex.modelData.retire; confirmer: true; icone: "history"; texte: Tokimy.tr("Comme à l'origine", "Reset"); onClic: Tokimy.agirExistant("origine", ex.modelData.nom) }
                            }
                        }
                    }
                }
            }

            // ---------- Thèmes ----------
            Column {
                visible: p.onglet === "themes"
                width: parent.width
                spacing: 14

                Row {
                    spacing: 8
                    Btn { icone: "public"; texte: Tokimy.tr("Galerie", "Gallery"); actif: p.dansGalerie; onClic: p.dansGalerie = true }
                    Btn { icone: "folder"; texte: Tokimy.tr("Mes thèmes", "My themes"); actif: !p.dansGalerie; onClic: p.dansGalerie = false }
                }
                Column {
                    visible: p.dansGalerie
                    width: parent.width
                    spacing: 14
                    Note {
                        text: Tokimy.etatGalerie === "cours" ? Tokimy.tr("Chargement de la galerie…", "Loading the gallery…")
                            : (Tokimy.etatGalerie === "copie" ? Tokimy.tr("Pas de connexion : voici la dernière copie. ", "Offline: showing the last copy. ") : "")
                            + Tokimy.tr("Les thèmes sont montrés sur votre fond d'écran, avec ses couleurs.", "Themes are shown on your wallpaper, with its colors.")
                    }
                    Repeater {
                        // construit seulement quand la galerie est affichée
                        model: p.onglet === "themes" && p.dansGalerie ? Tokimy.galerie : []
                        Rectangle {
                            id: carte
                            required property var modelData
                            width: vue.width
                            height: mini.height + 54
                            radius: 12
                            color: "#2c2e35"
                            Miniature { id: mini; x: 1; y: 1; width: parent.width - 2; ratio: p.ratio; widgets: carte.modelData.widgets }
                            Column {
                                anchors { left: parent.left; leftMargin: 14; right: prendre.left; rightMargin: 10; verticalCenter: prendre.verticalCenter }
                                Txt { width: parent.width; elide: Text.ElideRight; text: carte.modelData.nom; color: "#f2f2f5"; font { family: "Rubik"; pixelSize: 14 } }
                                Txt { visible: text !== ""; width: parent.width; elide: Text.ElideRight; text: carte.modelData.auteur ? Tokimy.tr("par ", "by ") + carte.modelData.auteur : ""; color: "#a9abb5"; font { family: "Rubik"; pixelSize: 12 } }
                            }
                            Btn { id: prendre;  anchors { right: parent.right; rightMargin: 9; bottom: parent.bottom; bottomMargin: 9 }
                                texte: Tokimy.tr("Essayer", "Try"); onClic: Tokimy.poser(carte.modelData.nom, mini.adaptes()) }
                        }
                    }
                    Btn { icone: "refresh"; texte: Tokimy.tr("Actualiser", "Refresh"); enabled: Tokimy.etatGalerie !== "cours"; onClic: Tokimy.listerGalerie() }
                    Note { text: Tokimy.tr("Pour y ajouter le vôtre : Mes thèmes, puis Partager.", "To add yours: My themes, then Share.") }
                }

                Column {
                visible: !p.dansGalerie
                width: parent.width
                spacing: 14
                Titre { text: Tokimy.tr("Enregistrer mon bureau", "Save my desktop") }
                Champ { id: nomTheme; width: parent.width; indice: Tokimy.tr("Nom du thème", "Theme name"); onValide: Tokimy.exporter(texte) }
                Btn { icone: "save"; texte: Tokimy.tr("Enregistrer", "Save"); enabled: nomTheme.texte.trim() !== ""; onClic: Tokimy.exporter(nomTheme.texte) }
                Note { text: Tokimy.tr("Le fichier contient les widgets, leur style et vos textes. Jamais votre ville, votre fond d'écran, vos images, vos commandes ni vos widgets personnels.", "The file holds the widgets, their style and your texts. Never your city, wallpaper, images, commands or custom widgets.") }

                Titre { text: Tokimy.tr("Essayer un thème", "Try a theme") }
                Note { visible: Tokimy.themes.length === 0; text: Tokimy.tr("Aucun thème enregistré.", "No saved themes.") }
                Repeater {
                    model: Tokimy.themes
                    Rectangle {
                        id: theme
                        required property var modelData
                        width: vue.width
                        height: 54
                        radius: 12
                        color: "#2c2e35"
                        Column {
                            anchors { left: parent.left; leftMargin: 14; right: actions.left; rightMargin: 10; verticalCenter: parent.verticalCenter }
                            Txt { width: parent.width; elide: Text.ElideRight; text: theme.modelData.nom; color: "#f2f2f5"; font { family: "Rubik"; pixelSize: 14 } }
                            Txt { text: `${theme.modelData.nombre} widget${theme.modelData.nombre > 1 ? "s" : ""}`; color: "#a9abb5"; font { family: "Rubik"; pixelSize: 12 } }
                        }
                        Row {
                            id: actions
                            anchors { right: parent.right; rightMargin: 9; verticalCenter: parent.verticalCenter }
                            spacing: 8
                            Btn { visible: theme.modelData.fichier.startsWith(Tokimy.mesThemes + "/"); icone: "share"; texte: Tokimy.tr("Partager", "Share"); onClic: Tokimy.partager(theme.modelData.fichier) }
                            Btn { texte: Tokimy.tr("Essayer", "Try"); onClic: Tokimy.importer(theme.modelData.fichier) }
                        }
                    }
                }
                Note { text: Tokimy.tr("Partager ouvre GitHub dans le navigateur avec le thème et ses textes déjà remplis. Il rejoint la galerie une fois accepté. Il faut un compte GitHub.", "Share opens GitHub in your browser with the theme and its texts filled in. It joins the gallery once accepted. A GitHub account is needed.") }
                Titre { text: Tokimy.tr("Importer un fichier", "Import a file") }
                Champ { id: chemin; width: parent.width; indice: "/home/…/theme.tokimy"; onValide: Tokimy.importer(texte.trim().replace(/^~/, Tokimy.home)) }
                Btn { icone: "download"; texte: Tokimy.tr("Importer", "Import"); enabled: chemin.texte.trim() !== ""; onClic: chemin.valide() }
                }
            }

            // ---------- Réglages ----------
            // ---------- Fonds d'écran ----------
            Loader {
                active: p.onglet === "fonds"
                visible: active
                width: vue.width
                sourceComponent: PageFonds { width: vue.width }
            }

            Column {
                visible: p.onglet === "reglages"
                width: parent.width
                spacing: 14

                Titre { text: Tokimy.tr("Langue", "Language") }
                Row {
                    spacing: 8
                    Btn { texte: "English"; actif: !Tokimy.francais; onClic: Installation.choisirLangue("en") }
                    Btn { texte: "Français"; actif: Tokimy.francais; onClic: Installation.choisirLangue("fr") }
                }
                Bascule { width: parent.width; nom: Tokimy.tr("Heure sur 24 h", "24-hour clock"); valeur: Tokimy.heure24; onChange: v => { Tokimy.heure24 = v; Tokimy.sauver(); } }
                Bascule {
                    width: parent.width
                    nom: Tokimy.tr("Démarrer avec la session", "Start with the session")
                    aide: Tokimy.tr("Les widgets s'affichent dès l'ouverture de la session, sans ouvrir Tokimy.", "The widgets show up as soon as you log in, without opening Tokimy.")
                    valeur: Tokimy.demarrage.actif === true
                    onChange: v => Tokimy.reglerDemarrage(v)
                }
                Note {
                    visible: Tokimy.demarrage.actif === true && Tokimy.demarrage.session === false
                    text: Tokimy.tr("Votre session ne semble pas lancer les applications au démarrage (Hyprland sans uwsm ?). Ajoutez « exec-once = tokimy start » à la configuration de Hyprland.",
                        "Your session doesn't seem to run startup applications (Hyprland without uwsm?). Add “exec-once = tokimy start” to your Hyprland config.")
                }

                // ---------- Mises à jour et modèle de profondeur ----------
                Titre { text: "Tokimy" }
                Note {
                    text: Installation.maj?.git === false ? Tokimy.tr("Installé sans git : mettez-le à jour à la main.", "Installed without git: update it by hand.")
                        : Installation.maj?.version ? Tokimy.tr(`Version ${Installation.maj.version} du ${Installation.maj.date}`, `Version ${Installation.maj.version} from ${Installation.maj.date}`)
                        : Tokimy.tr("Vérification…", "Checking…")
                }
                Column {
                    visible: Installation.disponibles > 0
                    width: parent.width
                    spacing: 4
                    Titre { text: Tokimy.tr("Mise à jour disponible", "Update available"); font.pixelSize: 14 }
                    Repeater {
                        model: Installation.maj?.nouveautes ?? []
                        Note { required property string modelData; text: "• " + modelData }
                    }
                }
                Row {
                    spacing: 8
                    visible: Installation.maj?.git !== false
                    Btn {
                        visible: Installation.disponibles > 0
                        actif: true
                        icone: "system_update"
                        texte: Installation.enCours ? Tokimy.tr("Mise à jour…", "Updating…") : Tokimy.tr("Mettre à jour", "Update")
                        enabled: !Installation.enCours
                        onClic: Installation.mettreAJour()
                    }
                    Btn {
                        icone: "refresh"
                        texte: Tokimy.tr("Vérifier", "Check")
                        enabled: !Installation.enCours
                        onClic: Installation.verifier()
                    }
                    Btn {
                        visible: Installation.resultat === "ok"
                        icone: "restart_alt"
                        texte: Tokimy.tr("Relancer", "Restart")
                        onClic: Installation.relancer()
                    }
                }
                Note {
                    readonly property var raisons: ({
                        ok: Tokimy.tr("Mis à jour : Tokimy redémarre tout seul.", "Updated: Tokimy restarts by itself."),
                        local: Tokimy.tr("Des fichiers de Tokimy ont été modifiés à la main : rien n'est écrasé.", "Tokimy's files were edited by hand: nothing is overwritten."),
                        diverge: Tokimy.tr("Votre copie a ses propres commits : mettez-la à jour avec git.", "Your copy has its own commits: update it with git."),
                        reseau: Tokimy.tr("Pas de réponse de GitHub. Vérifiez la connexion.", "No answer from GitHub. Check your connection."),
                        pull: Tokimy.tr("La mise à jour a échoué.", "The update failed.")
                    })
                    readonly property string raison: Installation.resultat || (Installation.maj?.erreur === "reseau" ? "reseau" : "")
                    visible: raison !== ""
                    text: raisons[raison] ?? Tokimy.tr("La mise à jour a échoué.", "The update failed.")
                }
                Bascule {
                    width: parent.width
                    nom: Tokimy.tr("Chercher les mises à jour", "Look for updates")
                    aide: Tokimy.tr("Toutes les 6 h, auprès de GitHub. Une notification prévient quand il y en a.", "Every 6 h, from GitHub. A notification tells you when there are some.")
                    valeur: Installation.automatique
                    onChange: v => Installation.regler(v)
                }

                Titre { text: Tokimy.tr("Effet de profondeur", "Depth effect") }
                Note {
                    Component.onCompleted: Installation.verifierModele()
                    text: Installation.modele?.pret ? Tokimy.tr("Le sujet du fond d'écran peut passer devant les widgets. Changez de modèle selon vos fonds : tout reste sur l'ordinateur.", "The wallpaper's subject can pass in front of widgets. Pick the model that suits your wallpapers: everything stays on your computer.")
                        : Tokimy.tr("Pour que le sujet du fond d'écran passe devant les widgets, téléchargez un modèle de détourage (plus quelques dépendances Python la première fois). Tout reste sur l'ordinateur.", "To let the wallpaper's subject pass in front of widgets, download a cutout model (plus a few Python packages the first time). Everything stays on your computer.")
                }
                Repeater {
                    model: Installation.modele?.modeles ?? []
                    LigneModele { required property var modelData; m: modelData; width: vue.width }
                }
                Note {
                    visible: Installation.echecModele !== ""
                    text: Installation.echecModele === "abime" ? Tokimy.tr("Le fichier reçu est abîmé : il a été effacé. Réessayez.", "The downloaded file was damaged and has been deleted. Try again.")
                        : Installation.echecModele === "moteur" ? Tokimy.tr("Impossible d'installer onnxruntime. Vérifiez que python-pip et le module venv sont présents.", "Could not install onnxruntime. Check that python-pip and the venv module are available.")
                        : Installation.echecModele === "disque" ? Tokimy.tr("Impossible d'écrire le modèle : vérifiez la place libre.", "Could not write the model: check your free space.")
                        : Tokimy.tr("Le téléchargement s'est arrêté. Vérifiez la connexion : il reprendra où il en était.", "The download stopped. Check your connection: it will resume where it left off.")
                }

                Titre { text: Tokimy.tr("Ville de la météo", "Weather city") }
                Note { visible: Tokimy.ville !== null; text: Tokimy.tr("Actuelle : ", "Current: ") + (Tokimy.ville?.nom ?? "") }
                Champ { id: ville; width: parent.width; indice: Tokimy.tr("Nom de la ville, puis Entrée", "City name, then Enter"); onValide: Tokimy.chercherVille(texte) }
                Btn { icone: "search"; texte: Tokimy.tr("Chercher", "Search"); enabled: ville.texte.trim() !== "" && Tokimy.etatRecherche !== "cours"; onClic: Tokimy.chercherVille(ville.texte) }
                Note {
                    visible: Tokimy.etatRecherche !== ""
                    text: Tokimy.etatRecherche === "cours" ? Tokimy.tr("Recherche…", "Searching…")
                        : Tokimy.etatRecherche === "vide" ? Tokimy.tr("Aucune ville trouvée.", "No city found.")
                        : Tokimy.tr("Pas de réponse. Vérifiez la connexion.", "No answer. Check your connection.")
                }
                Repeater {
                    model: Tokimy.lieux
                    Btn { required property var modelData; width: vue.width; texte: `${modelData.nom}, ${modelData.region}`; clip: true; onClic: Tokimy.choisirVille(modelData) }
                }
                Note { text: Tokimy.tr("Les coordonnées de la ville sont envoyées à Open-Meteo, ou à MET Norway en secours.", "The city's coordinates are sent to Open-Meteo, or MET Norway as a fallback.") }

                Titre { text: Tokimy.tr("Agenda", "Calendar") }
                Repeater {
                    model: Tokimy.agendaSources
                    Item {
                        id: source
                        required property string modelData
                        width: parent.width
                        height: 36
                        Txt {
                            anchors { left: parent.left; right: retirer.left; rightMargin: 10; verticalCenter: parent.verticalCenter }
                            elide: Text.ElideMiddle
                            text: Tokimy.nomAgenda(source.modelData)
                            color: "#f2f2f5"
                            font { family: "Rubik"; pixelSize: 14 }
                        }
                        Btn { id: retirer; anchors.right: parent.right; icone: "close"; onClic: Tokimy.retirerAgenda(source.modelData) }
                    }
                }
                Bascule {
                    visible: Tokimy.khalDispo
                    width: parent.width
                    nom: Tokimy.tr("Agendas de khal", "khal calendars")
                    valeur: Tokimy.agendaSources.includes("khal")
                    onChange: v => v ? Tokimy.ajouterAgenda("khal") : Tokimy.retirerAgenda("khal")
                    Component.onCompleted: Tokimy.detecterAgendas()
                }
                Champ {
                    id: agenda
                    width: parent.width
                    indice: Tokimy.tr("Adresse iCal (https://…) ou fichier .ics, puis Entrée", "iCal address (https://…) or .ics file, then Enter")
                    onValide: { Tokimy.ajouterAgenda(texte); texte = ""; }
                }
                Note {
                    visible: Tokimy.agenda?.erreur === "dependances"
                    text: Tokimy.tr("Il manque python-icalendar et python-dateutil.", "python-icalendar and python-dateutil are missing.")
                }
                Note {
                    visible: (Tokimy.agenda?.erreurs ?? []).length > 0
                    text: Tokimy.tr("Injoignable : ", "Unreachable: ") + (Tokimy.agenda?.erreurs ?? []).map(e => e.source).join(", ")
                }
                Note { text: Tokimy.tr("Google Agenda : Paramètres › votre agenda › « Adresse secrète au format iCal ». L'adresse reste sur cet ordinateur et n'entre jamais dans un thème.", "Google Calendar: Settings › your calendar › “Secret address in iCal format”. The address stays on this computer and never goes into a theme.") }

                Titre { text: "GitHub" }
                Note { visible: Tokimy.githubUtilisateur !== ""; text: Tokimy.tr("Compte : @", "Account: @") + Tokimy.githubUtilisateur }
                Champ {
                    width: parent.width
                    indice: Tokimy.tr("Nom d'utilisateur GitHub, puis Entrée (vide = aucun)", "GitHub username, then Enter (empty = none)")
                    Component.onCompleted: texte = Tokimy.githubUtilisateur
                    onValide: Tokimy.choisirGithub(texte)
                }
                Note {
                    visible: Tokimy.github?.erreur === "introuvable" || Tokimy.github?.erreur === "nom"
                    text: Tokimy.tr("Ce compte GitHub n'existe pas.", "This GitHub account doesn't exist.")
                }
                Note { text: Tokimy.tr("Seul le nom est envoyé à github.com, pour lire vos contributions publiques. Aucun jeton.", "Only the name is sent to github.com to read your public contributions. No token.") }

                Titre { text: Tokimy.tr("Fond d'écran", "Wallpaper") }
                Note { text: Tokimy.fond || Tokimy.tr("Non détecté. Indiquez l'image utilisée.", "Not detected. Enter the image in use.") }
                Champ {
                    width: parent.width
                    indice: Tokimy.tr("Vide = détection automatique", "Empty = detect automatically")
                    Component.onCompleted: texte = Tokimy.fondManuel
                    onValide: { Tokimy.fondManuel = texte.trim().replace(/^~/, Tokimy.home); Tokimy.sauver(); }
                }
            }
        }
    }

    Item {
        id: pied
        anchors { left: tete.left; right: tete.right; bottom: parent.bottom; bottomMargin: 14 }
        height: info.height + 46 + (avis.visible ? avis.height + 10 : 0)
        Note { id: avis; visible: Tokimy.modifie || Tokimy.brouillonOuvert !== null; color: "#ffd9a0"; text: Tokimy.brouillonOuvert ? `${Tokimy.brouillonOuvert.nom} : ` + (Tokimy.aGarder ? Tokimy.tr("changements pas encore enregistrés.", "changes not saved yet.") : Tokimy.tr("brouillon enregistré, pas appliqué au bureau.", "draft saved, not applied to the desktop.")) : Tokimy.tr("Pas encore appliqué : votre bureau ne change pas tant que vous n'avez pas cliqué sur Appliquer.", "Not applied yet: your desktop stays the same until you click Apply.") }
        Row {
            y: avis.visible ? avis.height + 10 : 0
            spacing: 8
            Btn { width: (pied.width - 8) / 2; icone: "visibility"; texte: Tokimy.tr("Aperçu", "Preview"); onClic: Tokimy.apercu = true }
            Btn { width: (pied.width - 8) / 2; enabled: Tokimy.aGarder; icone: "bookmark"; texte: Tokimy.brouillonOuvert ? Tokimy.tr("Enregistrer", "Save") : Tokimy.tr("Garder en brouillon", "Keep as draft"); onClic: Tokimy.garderBrouillon() }
        }
        Note {
            id: info
            anchors.bottom: parent.bottom
            text: Tokimy.message || Tokimy.tr("Échap : fermer    Ctrl+Q : quitter Tokimy\nCtrl+P : aperçu    Ctrl+S : brouillon    Ctrl+Z : annuler    Flèches", "Esc: close    Ctrl+Q: quit Tokimy\nCtrl+P: preview    Ctrl+S: draft    Ctrl+Z: undo    Arrows")
        }
    }
}
