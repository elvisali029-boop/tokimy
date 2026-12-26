// État de Tokimy : réglages, thèmes, fond d'écran, couleurs et données des widgets.
pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Services.Mpris

Singleton {
    id: r

    readonly property string home: Quickshell.env("HOME")
    readonly property string scripts: `${Quickshell.shellDir}/../scripts`
    readonly property string themesFournis: `${Quickshell.shellDir}/../themes`
    readonly property string donnees: `${Quickshell.env("XDG_DATA_HOME") || home + "/.local/share"}/tokimy`
    readonly property string mesThemes: `${donnees}/themes`
    readonly property string config: Quickshell.env("TOKIMY_CONFIG") || `${Quickshell.env("XDG_CONFIG_HOME") || home + "/.config"}/tokimy/config.json`

    // ---------- Langue ----------
    readonly property bool francais: Installation.langue === "fr" // anglais par défaut (Réglages)
    readonly property var locale: Qt.locale(francais ? "fr_FR" : "en_US")
    function tr(fr: string, en: string): string { return francais ? fr : en; }

    // ---------- Catalogue ----------
    readonly property var catalogue: [
        { type: "verrou", nom: tr("Classique", "Classic"), fichier: "HorlogeVerrou.qml", icone: "schedule", horloge: true },
        { type: "empilee", nom: tr("Empilée", "Stacked"), fichier: "HorlogeEmpilee.qml", icone: "view_agenda", horloge: true },
        { type: "analogique", nom: tr("Aiguilles", "Analog"), fichier: "HorlogeAnalogique.qml", icone: "nest_clock_farsight_analog", horloge: true, secondes: true },
        { type: "mots", nom: tr("En toutes lettres", "In words"), fichier: "HorlogeMots.qml", icone: "match_case", horloge: true },
        { type: "anneau", nom: tr("Anneau", "Ring"), fichier: "HorlogeAnneau.qml", icone: "progress_activity", horloge: true, secondes: true },
        { type: "kanji", nom: tr("Japonaise", "Japanese"), fichier: "HorlogeKanji.qml", icone: "translate", horloge: true },
        // Comme l'écran verrouillé d'iOS 26 : chiffres en verre liquide qui courbent le fond (shaders/verre-liquide.frag)
        { type: "verre", nom: tr("Verre liquide", "Liquid glass"), fichier: "HorlogeVerre.qml", icone: "water_drop", horloge: true },
        { type: "geante", nom: tr("Géante", "Tall"), fichier: "HorlogeGeante.qml", icone: "height", horloge: true },
        // « secondes » : l'horloge bouge chaque seconde, l'heure est alors lue plus souvent
        { type: "volets", nom: tr("Volets", "Flip"), fichier: "HorlogeVolets.qml", icone: "splitscreen", horloge: true },
        { type: "neon", nom: tr("Néon", "Neon"), fichier: "HorlogeNeon.qml", icone: "highlight", horloge: true },
        { type: "lcd", nom: tr("Écran LCD", "LCD"), fichier: "HorlogeLcd.qml", icone: "calculate", horloge: true, secondes: true },
        { type: "led", nom: tr("Panneau LED", "LED board"), fichier: "HorlogeLed.qml", icone: "blur_on", horloge: true },
        { type: "binaire", nom: tr("Binaire", "Binary"), fichier: "HorlogeBinaire.qml", icone: "grain", horloge: true, secondes: true },
        { type: "terminal", nom: "Terminal", fichier: "HorlogeTerminal.qml", icone: "code", horloge: true },
        { type: "bauhaus", nom: "Bauhaus", fichier: "HorlogeBauhaus.qml", icone: "watch", horloge: true, secondes: true },
        { type: "contour", nom: tr("Contour", "Outline"), fichier: "HorlogeContour.qml", icone: "text_fields", horloge: true },
        { type: "editorial", nom: tr("Éditorial", "Editorial"), fichier: "HorlogeEditorial.qml", icone: "newspaper", horloge: true },
        { type: "journee", nom: tr("Journée", "Day progress"), fichier: "HorlogeJournee.qml", icone: "wb_twilight", horloge: true },
        { type: "romaine", nom: tr("Romaine", "Roman"), fichier: "HorlogeRomaine.qml", icone: "account_balance", horloge: true },
        { type: "orbites", nom: tr("Orbites", "Rings"), fichier: "HorlogeOrbites.qml", icone: "donut_large", horloge: true, secondes: true },
        { type: "cote", nom: tr("Côte à côte", "Side by side"), fichier: "HorlogeCote.qml", icone: "vertical_split", horloge: true },
        { type: "meteo", nom: tr("Météo", "Weather"), fichier: "WidgetMeteo.qml", icone: "partly_cloudy_day", horloge: false },
        { type: "systeme", nom: tr("Système", "System"), fichier: "WidgetSysteme.qml", icone: "memory", horloge: false },
        { type: "musique", nom: tr("Musique", "Music"), fichier: "WidgetMusique.qml", icone: "music_note", horloge: false },
        { type: "visualiseur", nom: tr("Visualiseur", "Visualizer"), fichier: "WidgetVisualiseur.qml", icone: "graphic_eq", horloge: false },
        { type: "agenda", nom: tr("Agenda", "Calendar"), fichier: "WidgetAgenda.qml", icone: "event", horloge: false },
        { type: "github", nom: "GitHub", fichier: "WidgetGithub.qml", icone: "commit", horloge: false },
        { type: "anime", nom: tr("Sorties anime", "Anime"), fichier: "WidgetAnime.qml", icone: "live_tv", horloge: false },
        { type: "texte", nom: tr("Texte", "Text"), fichier: "WidgetTexte.qml", icone: "title", horloge: false, exemple: tr("Mon texte", "My text") },
        // « local » : reste sur cet ordinateur, jamais dans un thème partagé
        { type: "image", nom: tr("Image, GIF", "Image, GIF"), fichier: "WidgetImage.qml", icone: "image", horloge: false, local: true },
        { type: "commande", nom: tr("Commande", "Command"), fichier: "WidgetCommande.qml", icone: "terminal", horloge: false, local: true, exemple: "uptime -p" },
        { type: "conky", nom: "Conky", fichier: "WidgetConky.qml", icone: "monitoring", horloge: false, local: true },
        { type: "perso", nom: tr("Personnel", "Custom"), fichier: "", icone: "extension", horloge: false, local: true },
        // Style du HUD de bureau de Caelestia, mêmes sources de données
        { type: "hud-meteo", nom: tr("Météo", "Weather"), fichier: "HudMeteo.qml", icone: "partly_cloudy_day", horloge: false, hud: true },
        { type: "hud-taches", nom: tr("À faire", "To-do"), fichier: "HudTaches.qml", icone: "checklist", horloge: false, hud: true },
        { type: "hud-agenda", nom: "Agenda", fichier: "HudAgenda.qml", icone: "event_note", horloge: false, hud: true },
        { type: "hud-systeme", nom: tr("Système", "System"), fichier: "HudSysteme.qml", icone: "memory", horloge: false, hud: true },
        { type: "hud-github", nom: "GitHub", fichier: "HudGithub.qml", icone: "commit", horloge: false, hud: true },
        { type: "hud-musique", nom: tr("En lecture", "Now playing"), fichier: "HudMusique.qml", icone: "music_note", horloge: false, hud: true },
        { type: "hud-horloge", nom: tr("Horloge", "Clock"), fichier: "HudHorloge.qml", icone: "schedule", horloge: true, hud: true },
        { type: "hud-degrade", nom: tr("Dégradé de contraste", "Contrast gradient"), fichier: "HudDegrade.qml", icone: "gradient", horloge: false, hud: true, exemple: "gauche" },
        // Cartes en verre dépoli, dans l'esprit des widgets de macOS : voir CarteVerre.qml
        { type: "verre-meteo", nom: tr("Météo", "Weather"), fichier: "VerreMeteo.qml", icone: "partly_cloudy_day", horloge: false, verre: true },
        { type: "verre-musique", nom: tr("En lecture", "Now playing"), fichier: "VerreMusique.qml", icone: "music_note", horloge: false, verre: true },
        { type: "verre-calendrier", nom: tr("Calendrier", "Calendar"), fichier: "VerreCalendrier.qml", icone: "calendar_month", horloge: false, verre: true },
        { type: "verre-compte", nom: tr("Compte à rebours", "Countdown"), fichier: "VerreCompte.qml", icone: "hourglass_top", horloge: false, verre: true, exemple: tr("01-01 Nouvel an", "01-01 New Year") },
        { type: "verre-texte", nom: tr("Étiquette", "Label"), fichier: "VerreTexte.qml", icone: "label", horloge: false, verre: true, exemple: "Tokimy" },
        { type: "verre-meteo-mini", nom: tr("Météo compacte", "Compact weather"), fichier: "VerreMeteoMini.qml", icone: "rainy", horloge: false, verre: true },
        { type: "verre-musique-mini", nom: tr("Musique compacte", "Compact music"), fichier: "VerreMusiqueMini.qml", icone: "queue_music", horloge: false, verre: true },
        { type: "verre-jourj", nom: tr("Jour J", "Countdown pill"), fichier: "VerreJourJ.qml", icone: "celebration", horloge: false, verre: true, exemple: tr("01-01 Nouvel an", "01-01 New Year") }
    ]
    // Widgets de l'utilisateur : des fichiers QML dans ce dossier
    readonly property string dossierPerso: config.replace(/[^\/]*$/, "") + "widgets"
    property var persos: []
    property var persosRefuses: []
    function nomPerso(f: string): string { return f.replace(/\.qml$/, "").replace(/[-_]+/g, " "); }
    readonly property var ajoutablesHud: catalogue.filter(c => c.hud)
    readonly property var ajoutablesVerre: catalogue.filter(c => c.verre)
    readonly property var ajoutablesHorloges: catalogue.filter(c => c.horloge && !c.hud && !c.verre)
    readonly property var ajoutables: catalogue.filter(c => c.type !== "perso" && !c.hud && !c.verre && !c.horloge)
        .concat(persos.map(f => ({ type: "perso", nom: nomPerso(f), icone: "extension", contenu: f })))
    function source(w: var): string {
        if (w.type === "perso")
            return w.contenu ? `file://${dossierPerso}/${w.contenu}` : "";
        return modele(w.type)?.fichier ?? "";
    }
    function nomDe(w: var): string {
        return (w.type === "perso" ? nomPerso(w.contenu) : "") || (modele(w.type)?.nom ?? "");
    }
    // Noms simples seulement : avec une espace et un accent, Qt plante à la fermeture
    function contenuValide(w: var): string {
        const c = typeof w.contenu === "string" ? w.contenu.slice(0, 4000) : "";
        // rien n'est envoyé ni montré sans l'accord de l'utilisateur : les thèmes n'emportent pas ces choix
        if (typesMusique.includes(w.type))
            return c === "paroles" ? c : "";
        if (typesCompte.includes(w.type)) // « MM-JJ Nom » chaque année, « AAAA-MM-JJ Nom » une fois
            return /^(\d{4}-)?(0[1-9]|1[0-2])-(0[1-9]|[12]\d|3[01])( [^\n]{1,60})?$/.test(c) ? c : "01-01";
        if (w.type === "visualiseur")
            return stylesVisualiseur.some(s => s.id === c) ? c : "soie";
        if (w.type === "verre-texte")
            return c.slice(0, 200);
        if (w.type === "hud-github")
            return c === "prives" ? c : "";
        if (w.type === "hud-degrade") // côté, puis largeur et opacité facultatives : « droite 640 0.62 »
            return /^(gauche|droite)( \d{2,4} (0(\.\d+)?|1))?$/.test(c) ? c : "gauche";
        return w.type === "perso" && !/^[A-Za-z0-9][A-Za-z0-9_-]*\.qml$/.test(c) ? "" : c;
    }
    function modele(type: string): var { return catalogue.find(c => c.type === type) ?? null; }
    // Les widgets qui montrent la musique (et peuvent montrer les paroles), et les comptes à rebours
    readonly property var typesMusique: ["musique", "hud-musique", "verre-musique", "verre-musique-mini"]
    readonly property var typesCompte: ["verre-compte", "verre-jourj"]
    // Dans l'ordre des numéros de shaders/visualiseur.frag ; mêmes noms dans scripts/theme.py
    readonly property var stylesVisualiseur: [
        { id: "montagnes", nom: tr("Montagnes", "Mountains") },
        { id: "aurore", nom: tr("Aurore", "Aurora") },
        { id: "soie", nom: tr("Soie", "Silk") },
        { id: "lucioles", nom: tr("Lucioles", "Fireflies") },
        { id: "soleil", nom: tr("Soleil", "Sunrise") },
        { id: "reliefs", nom: tr("Reliefs", "Ridges") },
        { id: "fil", nom: tr("Fil", "Thread") },
        { id: "traits", nom: tr("Traits", "Lines") },
        { id: "perles", nom: tr("Perles", "Beads") },
        { id: "echo", nom: tr("Écho", "Echo") }
    ]

    // ---------- Réglages ----------
    property var widgets: []
    property bool heure24: true
    property var ville: null // { nom, lat, lon }
    property var agendaSources: [] // adresses iCal, fichiers .ics ou « khal » : jamais dans un thème
    property string githubUtilisateur: "" // jamais dans un thème non plus
    property var animes: [] // suivis : { id, titre }
    property string fondManuel: ""
    property bool charge: false
    property string dernierTexte: ""

    readonly property var ids: widgets.map(w => w.id)
    function widget(id: string): var { return widgets.find(w => w.id === id) ?? null; }
    function present(type: string): bool { return widgets.some(w => w.type === type); }

    function borne(v: var, bas: real, haut: real, defaut: real): real {
        return typeof v === "number" && isFinite(v) ? Math.min(haut, Math.max(bas, v)) : defaut;
    }

    function normaliser(l: var): var {
        const vus = {};
        return (Array.isArray(l) ? l : []).filter(w => w && modele(w.type)).map((w, i) => {
            let id = typeof w.id === "string" && w.id && !vus[w.id] ? w.id : `n${Date.now()}-${i}`;
            vus[id] = true;
            return {
                id: id, type: w.type,
                x: borne(w.x, 0, 1, 0.5), y: borne(w.y, 0, 1, 0.5),
                taille: borne(w.taille, 0.3, 4, 1), opacite: borne(w.opacite, 0.1, 1, 1),
                police: typeof w.police === "string" ? w.police : "",
                couleur: /^(auto|accent|fond[1-5]|shell[1-3]|blanc|noir|#[0-9a-fA-F]{6})$/.test(w.couleur) ? w.couleur : "auto",
                ombre: w.ombre !== false, profondeur: w.profondeur === true,
                ancre: /^(centre|haut|bas|gauche|droite|(haut|bas)-(gauche|droite))$/.test(w.ancre) ? w.ancre : "centre",
                matiere: /^(clair|givre|sombre|teinte)$/.test(w.matiere) ? w.matiere : "clair", // cartes en verre
                contenu: contenuValide(w), intervalle: Math.round(borne(w.intervalle, 1, 86400, 30))
            };
        });
    }

    function depart(): var {
        return normaliser([
            { id: "w1", type: "verrou", x: 0.5, y: 0.2, profondeur: true, couleur: "shell1" },
            { id: "w2", type: "meteo", x: 0.13, y: 0.15, couleur: "shell1" },
            { id: "w3", type: "systeme", x: 0.88, y: 0.15, couleur: "shell1" }
        ]);
    }

    FileView {
        id: fichier

        path: r.config
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: {
            if (text() === r.dernierTexte)
                return;
            let c;
            try {
                c = JSON.parse(text());
            } catch (e) {
                // Fichier abîmé : on le garde de côté au lieu de l'écraser
                console.warn("Tokimy : config.json illisible, copie gardée dans config.json.abime");
                if (!r.charge) {
                    Quickshell.execDetached(["cp", r.config, r.config + ".abime"]);
                    r.widgets = r.depart();
                    r.charge = true;
                }
                return;
            }
            r.dernierTexte = text();
            r.lire(c);
            r.charge = true;
            r.reference = r.texteActuel;
        }
        onLoadFailed: {
            if (r.charge)
                return;
            r.widgets = r.depart();
            r.charge = true;
            r.premiereFois = true;
            r.sauver();
        }
    }

    function lire(c: var): void {
        widgets = normaliser(c.widgets);
        heure24 = c.heure24 !== false;
        ville = c.ville && typeof c.ville.lat === "number" && typeof c.ville.lon === "number" ? c.ville : null;
        agendaSources = Array.isArray(c.agenda) ? c.agenda.filter(a => typeof a === "string" && a && a.length < 2000).slice(0, 10) : [];
        githubUtilisateur = typeof c.github === "string" && /^[A-Za-z0-9-]{1,39}$/.test(c.github) ? c.github : "";
        animes = (Array.isArray(c.animes) ? c.animes : []).filter(a => a && Number.isInteger(a.id) && a.id > 0 && typeof a.titre === "string").slice(0, 30);
        fondManuel = typeof c.fond === "string" ? c.fond : "";
    }

    // Dans l'éditeur, tout est un brouillon : rien n'est écrit avant que l'utilisateur applique
    readonly property string texteActuel: texteAvec(widgets)
    function texteAvec(l: var): string {
        return JSON.stringify({ version: 1, heure24: heure24, ville: ville, agenda: agendaSources, github: githubUtilisateur, animes: animes, fond: fondManuel, widgets: l }, null, 2) + "\n";
    }
    property string reference: "" // réglages appliqués
    readonly property bool modifie: edition && texteActuel !== reference
    // ce que les autres écrans continuent d'afficher pendant l'édition
    readonly property var appliques: edition && reference ? JSON.parse(reference).widgets : widgets
    readonly property var idsAppliques: appliques.map(w => w.id)

    Timer { id: sauvegarde; interval: 300; onTriggered: r.ecrire() }
    function sauver(): void { if (charge && !edition) sauvegarde.restart(); }
    function ecrire(): void {
        sauvegarde.stop();
        dernierTexte = texteActuel;
        reference = texteActuel;
        fichier.setText(dernierTexte);
    }

    // Première ouverture : place l'horloge toute seule. Ce n'est pas un choix de l'utilisateur, donc c'est
    // enregistré tout de suite, mais sans rien enregistrer d'autre de son brouillon.
    function placerDepart(id: string, place: var): void {
        const poser = l => l.map(w => w.id === id ? Object.assign({}, w, place) : w);
        if (!edition) {
            widgets = poser(widgets);
            ecrire();
            return;
        }
        const c = JSON.parse(reference), avant = c.widgets.find(w => w.id === id), actuel = widget(id);
        if (!avant || !actuel || actuel.x !== avant.x || actuel.y !== avant.y)
            return; // déjà déplacée ou supprimée à la main
        c.widgets = poser(c.widgets);
        widgets = poser(widgets);
        reference = JSON.stringify(c, null, 2) + "\n";
        dernierTexte = reference;
        fichier.setText(reference);
    }

    // ---------- Modifications (avec annulation) ----------
    property var historique: []
    property string derniereCle: ""
    property real derniereDate: 0

    // cle : regroupe les petits changements successifs (curseur, glissement) en une seule annulation
    function appliquer(l: var, cle: string): void {
        const t = Date.now();
        if (!cle || cle !== derniereCle || t - derniereDate > 1000)
            historique = historique.concat([widgets]).slice(-50);
        derniereCle = cle;
        derniereDate = t;
        widgets = l;
        sauver();
    }
    function regler(id: string, valeurs: var): void {
        appliquer(widgets.map(w => w.id === id ? Object.assign({}, w, valeurs) : w), id + Object.keys(valeurs).join());
    }
    property bool autresCaches: false // l'éditeur a dû dessiner son fond : les widgets des autres programmes sont dessous
    function ajouter(type: string, contenu: string): void {
        // un seul visualiseur : le deuxième se poserait exactement sur le premier
        const deja = type === "visualiseur" ? widgets.find(w => w.type === type) : null;
        if (deja) {
            selection = deja.id;
            if (contenu) regler(deja.id, { contenu: contenu });
            return;
        }
        const m = modele(type);
        if (!m)
            return;
        const id = `n${Date.now()}`;
        const decalage = widgets.length % 5 * 0.03;
        // par défaut, la couleur principale du thème du shell (ou « auto » s'il n'y en a pas) ;
        // sur le verre clair, « auto » : le texte se lit toujours sur ce qu'il y a derrière
        const place = type === "visualiseur" ? { x: 0.5, y: 1, ancre: "bas" } : { x: 0.42 + decalage, y: 0.42 + decalage };
        appliquer(widgets.concat(normaliser([Object.assign({ id: id, type: type, contenu: contenu || m.exemple || "", couleur: m.verre || type === "visualiseur" ? "auto" : "shell1" }, place)])), "");
        selection = id;
    }
    function supprimer(id: string): void {
        appliquer(widgets.filter(w => w.id !== id), "");
        if (selection === id)
            selection = "";
    }
    function annuler(): void {
        if (!historique.length)
            return;
        widgets = historique[historique.length - 1];
        historique = historique.slice(0, -1);
        derniereCle = "";
        if (!widget(selection))
            selection = "";
        sauver();
    }

    // ---------- Éditeur ----------
    property bool edition: false
    property bool apercu: false // éditeur ouvert, mais sans panneau ni cadres
    onEditionChanged: apercu = false
    property string ecranEdition: ""
    property string selection: ""
    property string message: ""
    onMessageChanged: if (message) effacer.restart()
    Timer { id: effacer; interval: 6000; onTriggered: r.message = "" }

    function basculerEdition(): void {
        if (edition) {
            // ferme aussi Tokimy s'il masque d'autres widgets, pour les remettre
            quitterEdition([commande, "_fin_edition"]);
        } else {
            ecranEdition = Hyprland.focusedMonitor?.name ?? Quickshell.screens[0]?.name ?? "";
            if (!Quickshell.screens.some(s => s.name === ecranEdition))
                ecranEdition = Quickshell.screens[0]?.name ?? "";
            listerThemes();
            listerGalerie();
            listerPersos();
            listerExistants();
            listerConkys();
            lireDemarrage();
            if (sauvegarde.running)
                ecrire();
            historique = [];
            derniereCle = "";
            reference = texteActuel;
            brouillonId = "";
            edition = true;
        }
    }

    // Quitter l'éditeur : s'il reste des changements, l'utilisateur décide d'abord. Puis lance la commande.
    property var suite: null // commande en attente de sa réponse
    readonly property bool question: edition && suite !== null
    function quitterEdition(commandeSuivante: var): void {
        if (modifie && (aGarder || reglagesModifies)) {
            apercu = false;
            suite = commandeSuivante;
            return;
        }
        // le travail est déjà dans un brouillon enregistré : rien à demander, le bureau reste comme avant
        if (modifie)
            revenir();
        finir(commandeSuivante);
    }
    function repondre(garder: bool): void {
        const s = suite;
        if (garder)
            ecrire();
        else
            revenir();
        finir(s);
    }
    function revenir(): void {
        lire(JSON.parse(reference));
        // les données demandées pour le brouillon (autre ville, autre compte…) ne valent plus
        meteo = github = agenda = null;
        if (veutMeteo) actualiserMeteo();
        if (veutGithub) actualiserGithub();
        if (veutAgenda) actualiserAgenda();
    }
    // Bouton « Appliquer » : accord donné, on ferme l'éditeur
    function appliquerBrouillon(): void {
        ecrire();
        basculerEdition();
    }
    function finir(commandeSuivante: var): void {
        suite = null;
        edition = false;
        brouillonId = "";
        selection = "";
        historique = [];
        fichier.waitForJob();
        Quickshell.execDetached(commandeSuivante);
    }

    // ---------- Brouillons gardés ----------
    // Des bureaux mis de côté : { id, nom, date, widgets }. Ils restent sur cet ordinateur, commandes et images comprises.
    property var brouillons: []
    property string brouillonId: "" // celui qui est ouvert dans l'éditeur
    readonly property var brouillonOuvert: brouillons.find(b => b.id === brouillonId) ?? null
    // le travail à l'écran n'est ni sur le bureau, ni dans un brouillon
    readonly property bool aGarder: edition && JSON.stringify(widgets) !== JSON.stringify(brouillonOuvert ? brouillonOuvert.widgets : appliques)
    readonly property bool reglagesModifies: edition && texteAvec(appliques) !== reference

    FileView {
        id: fichierBrouillons
        path: `${r.donnees}/brouillons.json`
        printErrors: false
        onLoaded: {
            let l;
            try {
                l = JSON.parse(text()).brouillons;
                if (!Array.isArray(l)) throw 0;
            } catch (e) {
                Quickshell.execDetached(["cp", path, path + ".abime"]);
                return;
            }
            r.brouillons = l.filter(b => b && typeof b.id === "string" && typeof b.nom === "string")
                .map(b => ({ id: b.id, nom: b.nom.slice(0, 60), date: Number(b.date) || 0, widgets: r.normaliser(b.widgets) }));
        }
    }
    function noterBrouillons(l: var): void {
        brouillons = l;
        fichierBrouillons.setText(JSON.stringify({ version: 1, brouillons: l }, null, 1) + "\n");
        fichierBrouillons.waitForJob();
    }
    function nomLibre(base: string): string {
        const racine = base.replace(/ \d+$/, ""), pris = nom => brouillons.some(b => b.nom === nom);
        let n = pris(racine) ? 2 : 1;
        while (pris(`${racine} ${n}`)) n++;
        return `${racine} ${n}`;
    }
    function creerBrouillon(nom: string, liste: var): string {
        const id = `b${Date.now()}`;
        noterBrouillons([{ id: id, nom: nom, date: Date.now(), widgets: liste }].concat(brouillons));
        return id;
    }
    // Met à jour le brouillon ouvert, ou en crée un avec ce qui est à l'écran
    function garderBrouillon(): void {
        if (brouillonOuvert)
            noterBrouillons(brouillons.map(b => b.id === brouillonId ? Object.assign({}, b, { date: Date.now(), widgets: widgets }) : b));
        else
            brouillonId = creerBrouillon(nomLibre(tr("Brouillon", "Draft")), widgets);
        message = tr("Brouillon enregistré : ", "Draft saved: ") + brouillonOuvert.nom;
    }
    // Ouvre un brouillon (ou un bureau vide). Le travail en cours n'est jamais perdu : il est mis de côté.
    function ouvrirBrouillon(id: string): void {
        let note = "";
        if (aGarder) {
            const nom = nomLibre(brouillonOuvert ? brouillonOuvert.nom : tr("Brouillon", "Draft"));
            creerBrouillon(nom, widgets);
            note = tr("Votre travail en cours est gardé : ", "Your current work was kept: ") + nom;
        }
        selection = "";
        historique = [];
        derniereCle = "";
        widgets = brouillons.find(b => b.id === id)?.widgets ?? [];
        brouillonId = id;
        message = note;
    }
    function nouveauBrouillon(): void {
        ouvrirBrouillon("");
        brouillonId = creerBrouillon(nomLibre(tr("Brouillon", "Draft")), []);
    }
    function renommerBrouillon(id: string, nom: string): void {
        const n = nom.trim().slice(0, 60);
        if (n)
            noterBrouillons(brouillons.map(b => b.id === id ? Object.assign({}, b, { nom: n }) : b));
    }
    function copierBrouillon(id: string): void {
        const b = brouillons.find(x => x.id === id);
        if (b)
            creerBrouillon(nomLibre(b.nom), b.widgets);
    }
    function supprimerBrouillon(id: string): void {
        noterBrouillons(brouillons.filter(b => b.id !== id));
        if (brouillonId === id)
            brouillonId = "";
    }

    // ---------- Widgets d'autres programmes, déjà installés ----------
    readonly property string commande: `${Quickshell.shellDir}/../tokimy`
    property var existants: []
    Script { id: existantsProc }
    function listerExistants(): void {
        existantsProc.lancer([commande, "existants"], v => { r.existants = v.widgets ?? []; });
    }
    // Démarrage avec la session (entrée dans ~/.config/autostart) ; session : la session lance ces entrées
    property var demarrage: ({ actif: false, session: true })
    Script { id: demarrageProc }
    function lireDemarrage(): void {
        demarrageProc.lancer([commande, "autostart", "--json"], v => { r.demarrage = v ?? r.demarrage; });
    }
    function reglerDemarrage(oui: bool): void {
        demarrageProc.lancer(["sh", "-c", '"$0" autostart "$1" >/dev/null 2>&1 </dev/null; "$0" autostart --json',
            commande, oui ? "on" : "off"], v => { r.demarrage = v ?? r.demarrage; });
    }
    property var conkys: ({ installe: true, fichiers: [] })
    Script { id: conkyProc }
    function listerConkys(): void {
        conkyProc.lancer(["python3", `${scripts}/conky.py`], v => { r.conkys = v; });
    }
    // Lance une action (retirer, remettre, masquer, origine) puis relit la liste
    function agirExistant(action: string, nom: string): void {
        existantsProc.lancer(["sh", "-c", '"$0" "$@" >/dev/null 2>&1 </dev/null; "$0" existants', commande, action, nom], v => { r.existants = v.widgets ?? []; });
    }
    function modifierExistant(nom: string): void {
        quitterEdition([commande, "modifier", nom]);
    }

    // Ferme Tokimy en entier ; la commande relance aussi les widgets masqués
    function quitter(): void {
        if (edition) {
            quitterEdition([commande, "_stop"]);
            return;
        }
        ecrire();
        fichier.waitForJob();
        Quickshell.execDetached([commande, "_stop"]);
    }

    IpcHandler {
        target: "tokimy"
        function editer(): void { r.basculerEdition(); }
        // avant de fermer Tokimy : « demande » s'il faut d'abord la réponse de l'utilisateur
        function fermer(): string {
            if (!r.modifie)
                return "ok";
            if (!r.suite) r.quitter();
            return "demande";
        }
        function importer(chemin: string): void { r.importer(chemin); }
        function apercu(): void { if (r.edition) r.apercu = !r.apercu; }
        function ajouter(type: string): void { r.ajouter(type, ""); }
        function annuler(): void { r.annuler(); }
        function etat(): string {
            return JSON.stringify({ edition: r.edition, modifie: r.modifie, aGarder: r.aGarder, brouillon: r.brouillonOuvert?.nom ?? "", brouillons: r.brouillons.map(b => `${b.nom}:${b.widgets.length}`), question: r.question, apercu: r.apercu, selection: r.selection, message: r.message, fond: r.fond, decoupe: r.decoupe, widgets: r.widgets });
        }
    }

    // ---------- Thèmes ----------
    property var themes: []

    component Script: Process {
        id: script

        property var fini: null
        function lancer(commande: var, suite: var): void {
            running = false;
            fini = suite;
            command = commande;
            running = true;
        }
        stdout: StdioCollector {
            id: sortie
            onStreamFinished: {
                let v = null;
                try { v = JSON.parse(sortie.text); } catch (e) { return; }
                if (script.fini) script.fini(v);
            }
        }
    }

    Script { id: listeProc }
    Script { id: themeProc }
    Script { id: persoProc }
    function listerPersos(): void {
        persoProc.lancer(["python3", `${scripts}/theme.py`, "widgets", dossierPerso], v => { r.persos = v.widgets ?? []; r.persosRefuses = v.refuses ?? []; });
    }
    function listerThemes(): void {
        listeProc.lancer(["python3", `${scripts}/theme.py`, "lister", mesThemes, themesFournis], v => { r.themes = v.themes ?? []; });
    }
    function exporter(nom: string): void {
        const propre = nom.trim().replace(/[\/\x00-\x1f]/g, "-").replace(/^\.+/, "");
        if (!propre)
            return;
        if (themes.some(t => t.fichier === `${mesThemes}/${propre}.tokimy`)) {
            message = tr("Ce nom existe déjà : choisissez-en un autre.", "That name is taken: pick another one.");
            return;
        }
        // le brouillon s'enregistre comme thème sans être appliqué au bureau
        brouillon.setText(JSON.stringify({ widgets: widgets }));
        brouillon.waitForJob();
        themeProc.lancer(["python3", `${scripts}/theme.py`, "exporter", brouillon.path, `${mesThemes}/${propre}.tokimy`, propre], v => {
            r.message = v.ok ? tr("Enregistré : ", "Saved: ") + v.fichier : v.erreur;
            Quickshell.execDetached(["rm", "-f", brouillon.path]);
            r.listerThemes();
        });
    }
    FileView { id: brouillon; path: r.config.replace(/[^\/]*$/, "") + "brouillon.json"; preload: false; printErrors: false }
    function importer(chemin: string): void {
        themeProc.lancer(["python3", `${scripts}/theme.py`, "lire", chemin], v => {
            if (!v.ok) {
                r.message = tr("Thème refusé : ", "Theme rejected: ") + v.erreur;
                return;
            }
            r.poser(v.nom, v.widgets);
        });
    }
    function poser(nom: string, liste: var): void {
        selection = "";
        // un thème ne remplace pas les images, commandes, conky et widgets personnels
        appliquer(normaliser(liste.concat(widgets.filter(w => modele(w.type).local))), "");
        message = tr("Thème à l'essai : ", "Trying theme: ") + nom + tr("\nCtrl+Z pour revenir en arrière", "\nCtrl+Z to go back");
    }

    // ---------- Galerie en ligne ----------
    property var galerie: []
    property string etatGalerie: "" // "", "cours", "copie"
    Script { id: galerieProc }
    Script { id: partageProc }
    function listerGalerie(): void {
        etatGalerie = "cours";
        galerieProc.lancer(["python3", `${scripts}/galerie.py`, "lire"], v => {
            r.galerie = v.themes.map(t => ({ nom: t.nom, auteur: t.auteur, widgets: r.normaliser(t.widgets) }));
            r.etatGalerie = v.source === "ligne" ? "" : "copie";
        });
    }
    // Ouvre GitHub avec le thème déjà rempli ; l'éditeur se ferme pour laisser voir le navigateur
    function partager(chemin: string): void {
        partageProc.lancer(["python3", `${scripts}/theme.py`, "partager", chemin], v => {
            if (!v.ok) {
                r.message = v.erreur;
                return;
            }
            r.quitterEdition(["sh", "-c", 'xdg-open "$1"; exec "$0" _fin_edition', r.commande, v.url]);
        });
    }

    // ---------- Fond d'écran ----------
    property string fondTrouve: ""
    readonly property string fond: fondManuel || fondTrouve
    property string decoupe: ""
    property real fondRatio: 16 / 9
    property var luma: []
    property bool fondAnime: false // GIF, WebP animé ou vidéo : pas de détourage
    // Vidéo jouée par mpvpaper (fonds animés) ; fondFixe en est une image, pour les aperçus
    readonly property bool fondVideo: /\.(mp4|webm|mkv|mov|m4v|ogv)$/i.test(fond)
    property string imageVideo: ""
    readonly property string fondFixe: fondVideo ? imageVideo : fond
    property var masque: [] // part du sujet dans chaque case, même grille que luma
    property int gl: 1
    property int gh: 1
    property var palette: ["#b8c4d0"] // teintes du fond, la plus présente d'abord
    readonly property color accentFond: palette[0]
    property bool profondeurInstallee: false
    property bool analyseEnCours: analyseProc.running

    Process {
        running: true
        command: ["bash", `${r.scripts}/fond.sh`]
        stdout: SplitParser { onRead: l => r.fondTrouve = l }
    }
    // Le fond animé de la dernière session revient au démarrage (rien s'il n'y en avait pas)
    Process {
        running: true
        command: ["python3", `${r.scripts}/fondsanimes.py`, "reprendre"]
    }
    Process {
        running: true
        command: ["python3", `${r.scripts}/modeles.py`, "pret"]
        onExited: code => {
            r.profondeurInstallee = code === 0;
            r.pret = true;
        }
    }
    // Modèle de détourage téléchargé, changé ou supprimé dans les Réglages : on détoure à nouveau
    property string modeleVu: ""
    Connections {
        target: Installation
        function onModeleChanged(): void {
            const m = Installation.modele;
            if (!m)
                return;
            const avant = r.modeleVu;
            r.modeleVu = m.actif ?? "";
            if ((m.pret === true) !== r.profondeurInstallee || (avant !== "" && avant !== r.modeleVu)) {
                r.profondeurInstallee = m.pret === true;
                r.analyser();
            }
        }
    }
    property bool pret: false
    onPretChanged: analyser()
    onFondChanged: analyser()

    function analyser(): void {
        if (!pret || !fond)
            return;
        decoupe = "";
        analyseProc.running = false;
        analyseProc.command = [profondeurInstallee ? `${donnees}/venv/bin/python` : "python3", `${scripts}/analyse.py`, fond];
        analyseProc.running = true;
    }
    Process {
        id: analyseProc
        stdout: SplitParser {
            onRead: l => {
                let v;
                try { v = JSON.parse(l); } catch (e) { return; }
                if (v.luma) {
                    r.gl = v.gl;
                    r.gh = v.gh;
                    r.fondRatio = v.ratio;
                    r.palette = v.palette;
                    r.luma = v.luma;
                    r.fondAnime = v.anime === true;
                    r.imageVideo = v.video === true ? v.image ?? "" : "";
                }
                if (v.decoupe !== undefined) {
                    r.masque = v.masque;
                    r.decoupe = v.decoupe;
                }
            }
        }
    }

    // Moyenne d'une grille (0 à 1) sous un rectangle donné en fractions de l'écran
    function clarte(x: real, y: real, w: real, h: real, ratioEcran: real): real {
        return moyenne(luma, x, y, w, h, ratioEcran);
    }
    // Pareil, en comptant les dégradés de contraste posés sur le bureau (liste : les widgets affichés)
    function clarteVue(liste: var, x: real, y: real, w: real, h: real, ratioEcran: real): real {
        let c = clarte(x, y, w, h, ratioEcran);
        const base = fondShell.a > 0 ? fondShell : Qt.rgba(0.055, 0.055, 0.055, 1);
        for (const d of liste) {
            if (d.type !== "hud-degrade")
                continue;
            const p = String(d.contenu || "gauche").split(" "), droite = p[0] === "droite", a = d.ancre ?? "";
            const large = Number(p[1] ?? (droite ? 640 : 520)) * d.taille / (1080 * ratioEcran);
            const gauche = Math.min(1 - large, Math.max(0, d.x - large * (/gauche/.test(a) ? 0 : /droite/.test(a) ? 1 : 0.5)));
            const part = (x + w / 2 - gauche) / large;
            if (part < 0 || part > 1)
                continue;
            const force = Number(p[2] ?? (droite ? 0.62 : 0.5)) * (droite ? part : 1 - part) * (d.opacite ?? 1);
            c = c * (1 - force) + (0.2126 * base.r + 0.7152 * base.g + 0.0722 * base.b) * force;
        }
        return c;
    }
    function moyenne(grille: var, x: real, y: real, w: real, h: real, ratioEcran: real): real {
        if (!grille.length)
            return 0;
        // même cadrage que PreserveAspectCrop
        const vx = Math.min(1, ratioEcran / fondRatio), vy = Math.min(1, fondRatio / ratioEcran);
        const fx = v => (1 - vx) / 2 + Math.min(1, Math.max(0, v)) * vx;
        const fy = v => (1 - vy) / 2 + Math.min(1, Math.max(0, v)) * vy;
        const x0 = Math.min(gl - 1, Math.floor(fx(x) * gl)), x1 = Math.max(x0 + 1, Math.ceil(fx(x + w) * gl));
        const y0 = Math.min(gh - 1, Math.floor(fy(y) * gh)), y1 = Math.max(y0 + 1, Math.ceil(fy(y + h) * gh));
        let s = 0, n = 0;
        for (let j = y0; j < Math.min(y1, gh); j++)
            for (let i = x0; i < Math.min(x1, gl); i++) {
                s += grille[j * gl + i];
                n++;
            }
        return n ? s / n : 0;
    }

    // Place où le sujet mord un peu le widget sans le cacher, le plus près possible du haut-centre.
    // w et h : taille du widget en fractions de l'écran ; autres : rectangles à éviter. Renvoie le centre conseillé.
    function bonnePlace(w: real, h: real, ratioEcran: real, autres: var): var {
        let mieux = null;
        for (let x = Math.max(0.02 + w / 2, 0.1); x <= Math.min(0.98 - w / 2, 0.9) + 0.001; x += 0.02)
            for (let y = 0.05 + h / 2; y <= 0.95 - h / 2; y += 0.02) {
                const cache = moyenne(masque, x - w / 2, y - h / 2, w, h, ratioEcran);
                // un chiffre entièrement caché rend l'heure illisible : on regarde aussi la pire tranche
                let pire = 0;
                for (let k = 0; k < 6; k++)
                    pire = Math.max(pire, moyenne(masque, x - w / 2 + k * w / 6, y - h / 2 + h * 0.25, w / 6, h * 0.65, ratioEcran));
                let croise = 0;
                for (const a of autres)
                    croise += Math.max(0, Math.min(x + w / 2, a.x + a.w) - Math.max(x - w / 2, a.x)) * Math.max(0, Math.min(y + h / 2, a.y + a.h) - Math.max(y - h / 2, a.y)) / (w * h);
                const cout = Math.abs(x - 0.5) * 0.6 + y * 0.8 + 4 * Math.max(0, cache - 0.2) + 4 * Math.max(0, pire - 0.5) + 1.5 * Math.max(0, 0.06 - cache) + 6 * croise;
                if (!mieux || cout < mieux.cout)
                    mieux = { cout: cout, x: x, y: y };
            }
        return mieux ? { x: mieux.x, y: mieux.y } : { x: 0.5, y: 0.2 };
    }
    property bool premiereFois: false

    // ---------- Couleurs ----------
    property color accentCaelestia: "transparent"
    readonly property color accent: accentCaelestia.a > 0 && !fondManuel ? accentCaelestia : accentFond

    // Thème de couleurs du shell : Caelestia, sinon pywal ou wallust (~/.cache/wal/colors.json)
    property var shellCaelestia: []
    property var shellWal: []
    // Textes sur fond sombre du shell (onSurface, onSurfaceVariant), pour les widgets du HUD
    property color texteCaelestia1: "transparent"
    property color texteCaelestia2: "transparent"
    property color texteWal1: "transparent"
    property color texteWal2: "transparent"
    property color fondCaelestia: "transparent" // fond du shell, pour les dégradés du HUD
    property color fondWal: "transparent"
    readonly property color fondShell: shellCaelestia.length ? fondCaelestia : fondWal
    readonly property var shellPalette: shellCaelestia.length ? shellCaelestia : shellWal
    readonly property string shellNom: shellCaelestia.length ? "Caelestia" : shellWal.length ? "pywal" : ""

    FileView {
        path: `${Quickshell.env("XDG_STATE_HOME") || r.home + "/.local/state"}/caelestia/scheme.json`
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: {
            try {
                const c = JSON.parse(text()).colours;
                r.accentCaelestia = `#${c.primary}`;
                r.shellCaelestia = [c.primary, c.secondary, c.tertiary].filter(h => /^[0-9a-fA-F]{6}$/.test(h)).map(h => `#${h}`);
                r.texteCaelestia1 = /^[0-9a-fA-F]{6}$/.test(c.onSurface) ? `#${c.onSurface}` : "transparent";
                r.texteCaelestia2 = /^[0-9a-fA-F]{6}$/.test(c.onSurfaceVariant) ? `#${c.onSurfaceVariant}` : "transparent";
                r.fondCaelestia = /^[0-9a-fA-F]{6}$/.test(c.background) ? `#${c.background}` : "transparent";
            } catch (e) {}
        }
    }
    FileView {
        path: `${Quickshell.env("XDG_CACHE_HOME") || r.home + "/.cache"}/wal/colors.json`
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: {
            try {
                const j = JSON.parse(text()), c = j.colors;
                r.shellWal = [c.color4, c.color5, c.color6].filter(h => /^#[0-9a-fA-F]{6}$/.test(h));
                r.texteWal1 = /^#[0-9a-fA-F]{6}$/.test(j.special?.foreground) ? j.special.foreground : "transparent";
                r.texteWal2 = /^#[0-9a-fA-F]{6}$/.test(c.color7) ? c.color7 : "transparent";
                r.fondWal = /^#[0-9a-fA-F]{6}$/.test(j.special?.background) ? j.special.background : "transparent";
            } catch (e) {}
        }
    }

    function nuance(base: color, satMax: real, l: real): color {
        return Qt.hsla(Math.max(0, base.hslHue), base.hslHue < 0 ? 0 : Math.min(base.hslSaturation, satMax), l, 1);
    }
    function luminance(c: color): real {
        const f = v => v <= 0.04 ? v / 12.92 : Math.pow((v + 0.055) / 1.055, 2.4);
        return 0.2126 * f(c.r) + 0.7152 * f(c.g) + 0.0722 * f(c.b);
    }
    // Garde la teinte, et l'éclaircit ou l'assombrit jusqu'à ce qu'elle se lise sur ce qu'il y a derrière
    function lisible(base: color, clarteFond: real): color {
        const clair = clarteFond <= 0.55, f = Math.pow(clarteFond, 2.2) + 0.05;
        let c = base;
        for (let l = clair ? 0.7 : 0.36; clair ? l <= 0.93 : l >= 0.12; l += clair ? 0.02 : -0.02) {
            c = nuance(base, 0.9, l);
            const v = luminance(c) + 0.05;
            if (Math.max(v, f) / Math.min(v, f) >= 4)
                break;
        }
        return c;
    }
    // Ne touche une couleur imposée que si elle se perd dans le fond
    function ajuster(c: color, clarteFond: real): color {
        const v = luminance(c) + 0.05, f = Math.pow(clarteFond, 2.2) + 0.05;
        return Math.max(v, f) / Math.min(v, f) >= 2.5 ? c : lisible(c, clarteFond);
    }
    // clarteFond : luminosité (0 à 1) du fond d'écran derrière le widget
    function couleur(choix: string, clarteFond: real): color {
        if (choix === "blanc") return "#ffffff";
        if (choix === "noir") return "#101014";
        if (choix === "accent") return lisible(accent, clarteFond);
        if (choix.startsWith("fond")) return lisible(palette[(Number(choix[4]) - 1) % palette.length], clarteFond);
        // les couleurs du shell restent exactes tant qu'elles se lisent sur le fond
        if (choix.startsWith("shell")) return shellPalette.length ? ajuster(shellPalette[(Number(choix[5]) - 1) % shellPalette.length], clarteFond) : couleur("auto", clarteFond);
        if (choix.startsWith("#")) return choix;
        return nuance(accent, 0.55, clarteFond > 0.55 ? 0.14 : 0.92);
    }

    // Textes des widgets du HUD : ceux du shell s'ils vont avec la teinte (clair avec clair), sinon tirés d'elle
    function texteHud(teinte: color, second: bool): color {
        const s = shellCaelestia.length ? (second ? texteCaelestia2 : texteCaelestia1) : (second ? texteWal2 : texteWal1);
        const clair = teinte.hslLightness > 0.5;
        return s.a > 0 && (s.hslLightness > 0.5) === clair ? s : nuance(teinte, 0.15, clair ? (second ? 0.7 : 0.9) : (second ? 0.32 : 0.14));
    }

    // Accorde tous les widgets au fond d'écran en une fois
    function couleurStyle(style: string, w: var, i: int): string {
        return style === "multi" ? `fond${i % 5 + 1}` : style === "vif" ? "fond1" : style === "shell" ? "shell1" : "auto";
    }
    function accorder(style: string): void {
        appliquer(widgets.map((w, i) => Object.assign({}, w, { couleur: couleurStyle(style, w, i) })), "");
    }
    function accorde(style: string): bool {
        return widgets.length > 0 && widgets.every((w, i) => w.couleur === couleurStyle(style, w, i));
    }

    // ---------- Heure ----------
    readonly property alias date: horloge.date
    // une horloge qui bouge chaque seconde (drapeau « secondes » du catalogue) demande l'heure plus souvent
    readonly property bool veutSecondes: charge && widgets.some(w => modele(w.type)?.secondes === true)
    SystemClock {
        id: horloge
        precision: r.veutSecondes ? SystemClock.Seconds : SystemClock.Minutes
    }
    // au tout premier calcul, l'horloge système n'a pas encore donné la date
    readonly property string heures: !date ? "" : heure24 ? Qt.formatDateTime(date, "HH") : String(date.getHours() % 12 || 12)
    readonly property string minutes: date ? Qt.formatDateTime(date, "mm") : ""
    readonly property string jour: {
        if (!date)
            return "";
        const s = locale.toString(date, francais ? "dddd d MMMM" : "dddd, MMMM d");
        return s.charAt(0).toUpperCase() + s.slice(1);
    }

    // ---------- Météo ----------
    property var meteo: null
    property var lieux: []
    property string etatRecherche: "" // "", "cours", "vide", "erreur"
    readonly property bool veutMeteo: ville !== null && ["meteo", "verre-meteo", "verre-meteo-mini"].some(t => present(t))

    Script { id: meteoProc }
    Script { id: villeProc }
    Timer {
        interval: r.meteo && !r.meteo.cache && !r.meteo.erreur ? 15 * 60000 : 60000
        running: r.veutMeteo
        repeat: true
        triggeredOnStart: true
        onTriggered: r.actualiserMeteo()
    }
    function actualiserMeteo(): void {
        if (ville)
            meteoProc.lancer(["python3", `${scripts}/meteo.py`, "prevoir", String(ville.lat), String(ville.lon)], v => { r.meteo = v; });
    }
    function chercherVille(nom: string): void {
        if (!nom.trim())
            return;
        etatRecherche = "cours";
        lieux = [];
        villeProc.lancer(["python3", `${scripts}/meteo.py`, "chercher", nom.trim()], v => {
            r.lieux = Array.isArray(v) ? v : [];
            r.etatRecherche = v.erreur ? "erreur" : r.lieux.length ? "" : "vide";
        });
    }
    function choisirVille(v: var): void {
        ville = { nom: v.nom, lat: v.lat, lon: v.lon };
        lieux = [];
        meteo = null;
        actualiserMeteo();
        sauver();
    }

    // ---------- Météo du HUD : wttr.in comme Caelestia, à la ville choisie sinon au lieu deviné ----------
    property var hudMeteo: null
    readonly property bool veutHudMeteo: charge && present("hud-meteo")

    Script { id: hudMeteoProc }
    Timer {
        interval: r.hudMeteo && !r.hudMeteo.cache && !r.hudMeteo.erreur ? 30 * 60000 : 2 * 60000
        running: r.veutHudMeteo
        repeat: true
        triggeredOnStart: true
        onTriggered: r.actualiserHudMeteo()
    }
    function actualiserHudMeteo(): void {
        const lieu = ville ? [String(ville.lat), String(ville.lon)] : [];
        hudMeteoProc.lancer(["python3", `${scripts}/meteo.py`, "wttr", francais ? "fr" : "en"].concat(lieu), v => { r.hudMeteo = v; });
    }
    onFrancaisChanged: if (veutHudMeteo) actualiserHudMeteo()
    onVilleChanged: if (veutHudMeteo) actualiserHudMeteo()

    // ---------- GIF animés de 7TV : chercher, puis télécharger dans ~/.local/share/tokimy/gifs ----------
    property var septtv: []
    property string rechercheSeptTV: "" // "", "cours", "vide", "erreur"
    property string septtvEnCours: "" // identifiant en train d'être téléchargé

    Script { id: septtvProc }
    Script { id: septtvTelechargement }
    function chercherSeptTV(texte: string): void {
        rechercheSeptTV = "cours";
        septtvProc.lancer(["python3", `${scripts}/septtv.py`, "chercher", texte.trim()], v => {
            r.septtv = Array.isArray(v) ? v : [];
            r.rechercheSeptTV = !Array.isArray(v) ? "erreur" : r.septtv.length ? "" : "vide";
        });
    }
    // suite(chemin) : quoi faire du fichier une fois enregistré
    function telechargerSeptTV(id: string, suite: var): void {
        septtvEnCours = id;
        septtvTelechargement.lancer(["python3", `${scripts}/septtv.py`, "telecharger", id], v => {
            r.septtvEnCours = "";
            if (v.chemin) suite(v.chemin); else r.rechercheSeptTV = "erreur";
        });
    }

    // ---------- GitHub du HUD : le compte connecté à gh, sinon le compte public des Réglages ----------
    property var hudGithub: null
    readonly property bool veutHudGithub: charge && present("hud-github")

    Script { id: hudGithubProc }
    Timer {
        interval: r.hudGithub && !r.hudGithub.erreur && !r.hudGithub.cache ? 15 * 60000 : 5 * 60000
        running: r.veutHudGithub
        repeat: true
        triggeredOnStart: true
        onTriggered: r.actualiserHudGithub()
    }
    function actualiserHudGithub(): void {
        hudGithubProc.lancer(["python3", `${scripts}/github.py`, "activite", githubUtilisateur], v => { r.hudGithub = v; });
    }
    onGithubUtilisateurChanged: if (veutHudGithub) actualiserHudGithub()

    // ---------- Agenda ----------
    property var agenda: null
    property bool khalDispo: false
    readonly property bool veutAgenda: agendaSources.length > 0 && present("agenda")

    Script { id: agendaProc }
    Script { id: khalProc }
    Timer {
        interval: r.agenda && !r.agenda.erreur && !r.agenda.cache && !(r.agenda.erreurs ?? []).length ? 10 * 60000 : 2 * 60000
        running: r.veutAgenda
        repeat: true
        triggeredOnStart: true
        onTriggered: r.actualiserAgenda()
    }
    function actualiserAgenda(): void {
        if (agendaSources.length)
            agendaProc.lancer(["python3", `${scripts}/agenda.py`, "lire", "7"].concat(agendaSources), v => { r.agenda = v; });
    }
    function detecterAgendas(): void {
        khalProc.lancer(["python3", `${scripts}/agenda.py`, "detecter"], v => { r.khalDispo = v.khal === true; });
    }
    function ajouterAgenda(source: string): void {
        const s = source.trim().replace(/^~/, home);
        if (!s || agendaSources.includes(s))
            return;
        agendaSources = agendaSources.concat([s]).slice(0, 10);
        agenda = null;
        actualiserAgenda();
        sauver();
    }
    function retirerAgenda(source: string): void {
        agendaSources = agendaSources.filter(a => a !== source);
        agenda = null;
        actualiserAgenda();
        sauver();
    }
    // Une adresse iCal secrète ne s'affiche jamais en entier
    function nomAgenda(source: string): string {
        const m = /^(?:https?|webcals?):\/\/([^\/]+)/.exec(source);
        return source === "khal" ? "khal" : m ? `${m[1]}/…` : source.replace(home, "~");
    }

    // ---------- GitHub ----------
    property var github: null
    readonly property bool veutGithub: githubUtilisateur !== "" && present("github")

    Script { id: githubProc }
    Timer {
        interval: r.github && !r.github.erreur && !r.github.cache ? 60 * 60000 : 5 * 60000
        running: r.veutGithub
        repeat: true
        triggeredOnStart: true
        onTriggered: r.actualiserGithub()
    }
    function actualiserGithub(): void {
        if (githubUtilisateur)
            githubProc.lancer(["python3", `${scripts}/github.py`, "contributions", githubUtilisateur], v => { r.github = v; });
    }
    function choisirGithub(nom: string): void {
        const n = nom.trim().replace(/^@/, "").replace(/^https?:\/\/github\.com\//, "").replace(/\/.*$/, "");
        if (n !== "" && !/^[A-Za-z0-9-]{1,39}$/.test(n))
            return;
        githubUtilisateur = n;
        github = null;
        actualiserGithub();
        sauver();
    }

    // ---------- Anime ----------
    property var episodes: []
    property bool erreurAnime: false
    property var trouvesAnime: []
    property string rechercheAnime: "" // "", "cours", "vide", "erreur"
    readonly property bool veutAnime: charge && present("anime")
    readonly property string cleAnimes: animes.map(a => a.id).join()
    onCleAnimesChanged: if (veutAnime) actualiserAnime()
    Script { id: animeProc }
    Script { id: chercheAnimeProc }
    Timer {
        // une demande toutes les 30 min, ou un peu après chaque sortie
        readonly property real prochaine: Math.min(...r.episodes.map(e => e.date * 1000 - Date.now() + 120000).filter(t => t > 0), 30 * 60000)
        interval: r.erreurAnime ? 2 * 60000 : Math.max(60000, prochaine)
        running: r.veutAnime
        repeat: true
        triggeredOnStart: true
        onTriggered: r.actualiserAnime()
    }
    function actualiserAnime(): void {
        animeProc.lancer(["python3", `${scripts}/anime.py`, "sorties"].concat(animes.map(a => String(a.id))), v => {
            r.erreurAnime = !v.ok || v.copie;
            if (v.ok) r.episodes = v.episodes;
        });
    }
    function chercherAnime(nom: string): void {
        if (!nom.trim())
            return;
        rechercheAnime = "cours";
        trouvesAnime = [];
        chercheAnimeProc.lancer(["python3", `${scripts}/anime.py`, "chercher", nom.trim()], v => {
            r.trouvesAnime = v.animes ?? [];
            r.rechercheAnime = !v.ok ? "erreur" : r.trouvesAnime.length ? "" : "vide";
        });
    }
    function suivre(a: var, oui: bool): void {
        episodes = [];
        animes = animes.filter(x => x.id !== a.id).concat(oui ? [{ id: a.id, titre: a.titre }] : []).slice(0, 30);
        sauver();
    }

    // ---------- Système ----------
    property real cpu: 0
    property real memoire: 0
    property real disque: 0
    property real temperature: 0
    property var precedent: null
    // Pour le widget Système du HUD, calculés comme Caelestia
    property real memoireUtilisee: 0 // Gio
    property real memoireTotale: 0
    property real disqueRacine: 0
    property real temperatureMax: 0
    property real recu: 0 // octets par seconde
    property real envoye: 0
    property int allume: 0 // secondes
    property real precedentT: 0

    Process {
        running: r.present("systeme") || r.present("hud-systeme")
        command: ["bash", `${r.scripts}/systeme.sh`]
        stdout: SplitParser {
            onRead: l => {
                const v = l.trim().split(/\s+/).map(Number);
                if (v.length < 6 || v.some(isNaN))
                    return;
                const p = r.precedent;
                if (p && v[0] > p[0])
                    r.cpu = Math.max(0, 1 - (v[1] - p[1]) / (v[0] - p[0]));
                const t = Date.now(), dt = Math.max(0.2, (t - r.precedentT) / 1000);
                if (p && p.length >= 12 && v.length >= 12) {
                    r.recu = Math.max(0, (v[9] - p[9]) / dt);
                    r.envoye = Math.max(0, (v[10] - p[10]) / dt);
                }
                r.precedent = v;
                r.precedentT = t;
                r.memoire = 1 - v[3] / v[2];
                r.disque = v[4] / 100;
                r.temperature = v[5] / 1000;
                if (v.length >= 12) {
                    r.memoireUtilisee = (v[2] - v[3]) / 1048576;
                    r.memoireTotale = v[2] / 1048576;
                    r.disqueRacine = v[6] > 0 ? v[7] / v[6] : 0;
                    r.temperatureMax = v[8] / 1000;
                    r.allume = v[11];
                }
            }
        }
    }

    // ---------- Musique ----------
    // Celui qui joue, sinon le dernier qui a joué, sinon un lecteur prêt
    property var dernierActif: null
    readonly property var lecteur: {
        const l = Array.from(Mpris.players.values);
        return l.find(p => p.isPlaying) ?? (l.includes(dernierActif) ? dernierActif : null) ?? l.find(p => p.canPlay && p.trackTitle) ?? null;
    }
    onLecteurChanged: if (lecteur?.isPlaying) dernierActif = lecteur
    readonly property real progression: lecteur && lecteur.length > 0 ? Math.min(1, lecteur.position / lecteur.length) : 0
    Timer {
        interval: r.paroles.length ? 200 : 1000
        running: (r.lecteur?.isPlaying ?? false) && r.typesMusique.some(t => r.present(t))
        repeat: true
        onTriggered: r.lecteur.positionChanged()
    }

    // Paroles : [[ms, texte], ...], voir scripts/paroles.py
    property var paroles: []
    property string etatParoles: "" // "", "cours", "vide", "erreur"
    readonly property bool veutParoles: charge && widgets.some(w => w.contenu === "paroles" && typesMusique.includes(w.type) && !(w.type === "hud-musique" && parolesCachees))
    property bool parolesCachees: false // bouton du widget « En lecture »
    readonly property string morceau: veutParoles && lecteur?.trackTitle ? [lecteur.trackArtist, lecteur.trackTitle, Math.round(lecteur.length)].join("\n") : ""
    readonly property int ligneParole: {
        const t = (lecteur?.position ?? 0) * 1000 + 150;
        let i = -1;
        while (i + 1 < paroles.length && paroles[i + 1][0] <= t) i++;
        return i;
    }
    Script { id: parolesProc }
    onMorceauChanged: {
        parolesProc.running = false;
        paroles = [];
        etatParoles = morceau ? "cours" : "";
        attenteParoles.restart();
    }
    // les lecteurs donnent le titre, l'artiste et la durée en plusieurs fois
    Timer { id: attenteParoles; interval: 700; onTriggered: r.chercherParoles() }
    Timer { id: reessaiParoles; interval: 30000; onTriggered: if (r.etatParoles === "erreur") r.chercherParoles() }
    function chercherParoles(): void {
        if (!morceau)
            return;
        const l = lecteur, duree = l.lengthSupported ? l.length : 0, demande = morceau;
        parolesProc.lancer(["python3", `${scripts}/paroles.py`, l.trackArtist ?? "", l.trackTitle, l.trackAlbum ?? "", String(duree), String(l.metadata["xesam:url"] ?? "")], v => {
            if (demande !== r.morceau)
                return;
            r.paroles = v.lignes;
            r.etatParoles = !v.ok ? "erreur" : v.lignes.length ? "" : "vide";
            if (!v.ok)
                reessaiParoles.restart();
        });
    }
}
