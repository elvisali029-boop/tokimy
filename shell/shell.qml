//@ pragma UseQApplication
// Tokimy : fond d'écran < widgets « profonds » < sujet de la photo < autres widgets < fenêtres.
// L'éditeur passe la même fenêtre au premier plan, avec le fond d'écran dessous.

import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland

ShellRoot {
    // Démarre la vérification des mises à jour (voir Installation.qml)
    readonly property bool majAuto: Installation.automatique

    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: win

            required property ShellScreen modelData
            readonly property bool edition: Tokimy.edition && Tokimy.ecranEdition === modelData.name
            readonly property bool apercu: edition && Tokimy.apercu
            readonly property bool reglage: edition && !apercu
            // Bureau sans fenêtre : l'éditeur reste transparent, on voit le vrai fond et les widgets des autres programmes.
            // Sinon il dessine son propre fond, pour cacher les fenêtres.
            readonly property var fenetres: Hyprland.monitorFor(modelData)?.activeWorkspace?.toplevels?.values ?? null
            readonly property bool degage: fenetres !== null && fenetres.length === 0
            readonly property bool fondDessine: edition && !degage
            onEditionChanged: if (edition) Hyprland.refreshToplevels()
            Binding { target: Tokimy; property: "autresCaches"; value: win.fondDessine; when: win.edition }
            readonly property real echelle: height / 1080
            property var hotes: ({})
            readonly property var choisi: reglage ? hotes[Tokimy.selection] ?? null : null

            function noter(id: string, item: var): void {
                const h = Object.assign({}, hotes);
                if (item) h[id] = item; else delete h[id];
                hotes = h;
            }

            screen: modelData
            color: "transparent"
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.namespace: "tokimy"
            WlrLayershell.layer: edition ? WlrLayer.Overlay : WlrLayer.Bottom
            WlrLayershell.keyboardFocus: edition ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
            anchors { top: true; bottom: true; left: true; right: true }

            // Hors édition, seuls les widgets avec des boutons captent la souris
            Region { id: toutCliquable; item: scene }
            mask: edition ? toutCliquable : boutons
            Region {
                id: boutons
                regions: Object.values(win.hotes).filter(h => h.interactif).map(h => h.region)
            }

            Item {
                id: scene
                anchors.fill: parent
                focus: true

                // Raccourcis de fenêtre : ils marchent même quand un champ de texte a le focus
                Shortcut { sequence: "Escape"; enabled: win.edition; onActivated: { if (Tokimy.question) Tokimy.suite = null; else if (win.apercu) Tokimy.apercu = false; else Tokimy.basculerEdition(); } }
                Shortcut { sequence: "Ctrl+P"; enabled: win.edition && !Tokimy.question; onActivated: Tokimy.apercu = !Tokimy.apercu }
                Shortcut { sequence: "Ctrl+S"; enabled: win.reglage && !Tokimy.question; onActivated: Tokimy.garderBrouillon() }
                Shortcut { sequence: "Ctrl+Q"; enabled: win.edition; onActivated: Tokimy.quitter() }

                // Un champ qui disparaît (onglet, sélection, éditeur fermé) emporte le focus : on le reprend
                readonly property Item cibleClavier: Window.activeFocusItem
                onCibleClavierChanged: Qt.callLater(reprendre)
                function reprendre(): void {
                    const f = Window.activeFocusItem;
                    if (win.edition && (!f || !f.visible || f === Window.contentItem))
                        forceActiveFocus();
                }
                Connections {
                    target: win
                    function onEditionChanged(): void { scene.forceActiveFocus(); }
                }

                Keys.onPressed: e => {
                    if (!win.reglage || Tokimy.question)
                        return;
                    const w = Tokimy.widget(Tokimy.selection);
                    const pas = (e.modifiers & Qt.ShiftModifier) ? 10 : 1;
                    const bouger = (dx, dy) => { if (w) Tokimy.regler(w.id, { x: Math.min(1, Math.max(0, w.x + dx * pas / width)), y: Math.min(1, Math.max(0, w.y + dy * pas / height)) }); };
                    if (e.key === Qt.Key_Z && (e.modifiers & Qt.ControlModifier)) Tokimy.annuler();
                    else if (!scene.activeFocus) return; // on écrit dans un champ du panneau
                    else if (e.key === Qt.Key_Delete && w) Tokimy.supprimer(w.id);
                    else if (e.key === Qt.Key_Left) bouger(-1, 0);
                    else if (e.key === Qt.Key_Right) bouger(1, 0);
                    else if (e.key === Qt.Key_Up) bouger(0, -1);
                    else if (e.key === Qt.Key_Down) bouger(0, 1);
                    else return;
                    e.accepted = true;
                }

                Rectangle { anchors.fill: parent; visible: win.fondDessine; color: "#1b1c20" }
                Image {
                    anchors.fill: parent
                    visible: win.fondDessine && !Tokimy.fondAnime && !Tokimy.fondVideo
                    source: win.fondDessine && Tokimy.fond && !Tokimy.fondAnime && !Tokimy.fondVideo ? `file://${Tokimy.fond}` : ""
                    sourceSize.width: 2560
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                }
                // Un fond animé bouge aussi dans l'éditeur
                AnimatedImage {
                    anchors.fill: parent
                    visible: win.fondDessine && Tokimy.fondAnime && !Tokimy.fondVideo
                    source: win.fondDessine && Tokimy.fond && Tokimy.fondAnime && !Tokimy.fondVideo ? `file://${Tokimy.fond}` : ""
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                    playing: visible
                }
                // Une vidéo : son image fixe, puis la vidéo elle-même par-dessus si Qt Multimedia est là
                Image {
                    anchors.fill: parent
                    visible: win.fondDessine && Tokimy.fondVideo
                    source: win.fondDessine && Tokimy.fondVideo && Tokimy.fondFixe ? `file://${Tokimy.fondFixe}` : ""
                    sourceSize.width: 2560
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                }
                Loader {
                    anchors.fill: parent
                    active: win.fondDessine && Tokimy.fondVideo
                    source: "FondVideo.qml"
                }
                MouseArea {
                    anchors.fill: parent
                    enabled: win.edition
                    onClicked: { Tokimy.selection = ""; scene.forceActiveFocus(); }
                }

                Repeater {
                    model: ScriptModel { values: Tokimy.edition && !win.edition ? Tokimy.idsAppliques : Tokimy.ids }
                    Hote {
                        required property string modelData
                        wid: modelData
                        edition: win.reglage
                        applique: Tokimy.edition && !win.edition
                        echelle: win.echelle
                        onSaisi: scene.forceActiveFocus()
                        Component.onCompleted: win.noter(wid, this)
                        Component.onDestruction: win.noter(wid, null)
                    }
                }

                Image {
                    z: 2
                    anchors.fill: parent
                    // seulement si un widget passe derrière le sujet : sinon il couvrirait les widgets d'un autre shell
                    readonly property bool utile: win.fondDessine || Tokimy.widgets.some(w => w.profondeur)
                    source: Tokimy.decoupe && utile ? `file://${Tokimy.decoupe}` : ""
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                    opacity: status === Image.Ready ? 1 : 0
                    Behavior on opacity { NumberAnimation { duration: 400 } }
                }

                // Repères de centrage
                Rectangle { z: 4; visible: win.choisi?.aimanteX ?? false; anchors.horizontalCenter: parent.horizontalCenter; width: 1; height: parent.height; color: "#ccffffff" }
                Rectangle { z: 4; visible: win.choisi?.aimanteY ?? false; anchors.verticalCenter: parent.verticalCenter; height: 1; width: parent.width; color: "#ccffffff" }

                Rectangle {
                    z: 5
                    visible: win.choisi !== null
                    x: (win.choisi?.x ?? 0) - 10
                    y: (win.choisi?.y ?? 0) - 10
                    width: (win.choisi?.width ?? 0) + 20
                    height: (win.choisi?.height ?? 0) + 20
                    radius: 10
                    color: "transparent"
                    border { width: 2; color: "white" }
                    Rectangle { anchors.fill: parent; anchors.margins: 2; radius: 8; color: "transparent"; border { width: 1; color: "#80000000" } }
                }

                // Aperçu : le bureau tel qu'il sera ; un clic ramène l'éditeur
                MouseArea {
                    z: 10
                    anchors.fill: parent
                    visible: win.apercu
                    onClicked: Tokimy.apercu = false
                    Rectangle {
                        anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 40 }
                        width: rappel.width + 36
                        height: 44
                        radius: 22
                        color: "#e61f2025"
                        opacity: 0
                        Txt { id: rappel; anchors.centerIn: parent; text: Tokimy.tr("Cliquez ou appuyez sur Échap pour revenir", "Click or press Esc to go back"); color: "#f2f2f5"; font { family: "Rubik"; pixelSize: 15 } }
                        SequentialAnimation on opacity {
                            running: win.apercu
                            NumberAnimation { from: 0; to: 1; duration: 200 }
                            PauseAnimation { duration: 2000 }
                            NumberAnimation { to: 0; duration: 500 }
                        }
                    }
                }

                // Des changements attendent l'accord de l'utilisateur
                Rectangle {
                    z: 20
                    anchors.fill: parent
                    visible: win.edition && Tokimy.question
                    color: "#99000000"
                    MouseArea { anchors.fill: parent; hoverEnabled: true; onWheel: e => e.accepted = true }
                    Rectangle {
                        anchors.centerIn: parent
                        width: choix.width + 56
                        height: demande.height + 52
                        radius: 18
                        color: "#1f2025"
                        border { width: 1; color: "#3d3f47" }
                        Column {
                            id: demande
                            anchors.centerIn: parent
                            spacing: 18
                            Txt { text: Tokimy.tr("Appliquer vos changements au bureau ?", "Apply your changes to the desktop?"); color: "#f2f2f5"; font { family: "Rubik"; pixelSize: 19; weight: Font.DemiBold } }
                            Txt { width: choix.width; wrapMode: Text.Wrap; text: Tokimy.tr("Sans votre accord, le bureau reste comme avant.", "Without your approval, the desktop stays as it was.")
                                + (Tokimy.reglagesModifies ? Tokimy.tr(" Un brouillon garde les widgets, pas les changements faits dans Réglages.", " A draft keeps the widgets, not the changes made in Settings.") : ""); color: "#a9abb5"; font { family: "Rubik"; pixelSize: 14 } }
                            Row {
                                id: choix
                                spacing: 10
                                Btn { actif: true; icone: "check"; texte: Tokimy.tr("Appliquer", "Apply"); onClic: Tokimy.repondre(true) }
                                Btn { visible: Tokimy.aGarder; icone: "bookmark"; texte: Tokimy.brouillonOuvert ? Tokimy.tr("Enregistrer le brouillon", "Save draft") : Tokimy.tr("Garder en brouillon", "Keep as draft"); onClic: { Tokimy.garderBrouillon(); Tokimy.repondre(false); } }
                                Btn { icone: "close"; texte: Tokimy.tr("Ne pas appliquer", "Don't apply"); onClic: Tokimy.repondre(false) }
                                Btn { icone: "edit"; texte: Tokimy.tr("Continuer l'édition", "Keep editing"); onClic: Tokimy.suite = null }
                            }
                        }
                    }
                }

                Loader {
                    id: panneau
                    z: 6
                    active: win.edition
                    visible: !win.apercu
                    width: 420
                    height: parent.height - 48
                    y: 24
                    x: item?.aGauche ? 24 : parent.width - width - 24
                    source: "Panneau.qml"
                    Binding { target: panneau.item; property: "clarteFond"; value: win.choisi?.clarteFond ?? 0; when: panneau.status === Loader.Ready }
                    Binding { target: panneau.item; property: "ratio"; value: win.width / win.height; when: panneau.status === Loader.Ready }
                    Connections {
                        target: win.edition ? panneau.item : null
                        function onPlacer(): void { win.choisi?.placer(); }
                    }
                }
            }
        }
    }
}
