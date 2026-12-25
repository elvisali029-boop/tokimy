// Mises à jour de Tokimy et modèle de l'effet de profondeur, depuis l'interface (Réglages)
pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: i

    readonly property string racine: `${Quickshell.shellDir}/..`
    readonly property string reglages: `${Quickshell.env("XDG_CONFIG_HOME") || Quickshell.env("HOME") + "/.config"}/tokimy/installation.json`

    property bool automatique: true // vérifier toutes les 6 h
    property string langue: "en"    // langue de l'interface : anglais par défaut
    property var maj: null          // { git, version, date, derriere, nouveautes, local, erreur }
    property bool enCours: false
    property string resultat: ""    // après « Mettre à jour » : ok, local, diverge, reseau, pull…
    property var modele: null       // { pret, moteur, actif, modeles: [{ id, octets, installe, reprise }] }
    property string telechargement: "" // modèle en cours de téléchargement
    property string etape: ""          // "moteur" (installation de onnxruntime) puis "modele"
    property real recu: 0
    property real total: 0
    property string echecModele: ""    // reseau, abime, moteur, disque…
    property string signale: ""
    readonly property int disponibles: maj?.derriere ?? 0

    FileView {
        id: fichier
        path: i.reglages
        printErrors: false
        onLoaded: {
            try {
                const p = JSON.parse(text());
                i.automatique = p.automatique !== false;
                i.langue = p.langue === "fr" ? "fr" : "en";
            } catch (e) {}
        }
    }
    // Préférences de l'interface, enregistrées tout de suite (hors brouillon)
    function ecrire(): void {
        fichier.setText(JSON.stringify({ automatique: automatique, langue: langue }) + "\n");
    }
    function regler(auto: bool): void {
        automatique = auto;
        ecrire();
    }
    function choisirLangue(l: string): void {
        langue = l === "fr" ? "fr" : "en";
        ecrire();
    }

    component Appel: Process {
        id: appel
        property var suite: null
        function lancer(action: string, f: var): void {
            running = false;
            suite = f;
            command = ["python3", `${i.racine}/scripts/installation.py`, action];
            running = true;
        }
        stdout: StdioCollector {
            id: sortie
            onStreamFinished: {
                let v;
                try { v = JSON.parse(sortie.text); } catch (e) { v = { ok: false, erreur: "illisible" }; }
                if (appel.suite) appel.suite(v);
            }
        }
    }
    Appel { id: verification }
    Appel { id: application }
    Appel { id: etatModele }

    Timer {
        interval: 6 * 3600000
        running: i.automatique
        repeat: true
        triggeredOnStart: true
        onTriggered: i.verifier()
    }

    function verifier(): void {
        if (enCours)
            return;
        enCours = true;
        verification.lancer("verifier", v => {
            i.maj = v;
            i.enCours = false;
            // une seule notification par nouvelle version trouvée
            const cle = `${v.version}:${v.derriere}`;
            if ((v.derriere ?? 0) > 0 && cle !== i.signale) {
                i.signale = cle;
                Quickshell.execDetached(["notify-send", "-a", "Tokimy", "-i", "tokimy",
                    Tokimy.tr("Mise à jour de Tokimy", "Tokimy update"),
                    Tokimy.tr("Nouveautés disponibles : éditeur › Réglages › Mettre à jour.", "Updates available: editor › Settings › Update.")]);
            }
        });
    }
    function mettreAJour(): void {
        if (enCours)
            return;
        enCours = true;
        resultat = "";
        application.lancer("appliquer", v => {
            i.enCours = false;
            i.resultat = v.ok ? "ok" : (v.erreur || "pull");
            if (v.ok)
                i.maj = Object.assign({}, i.maj, { derriere: 0, nouveautes: [], version: v.version, date: v.date });
        });
    }
    // Quitter puis relancer, pour charger les nouveaux fichiers
    function relancer(): void {
        Quickshell.execDetached(["bash", "-c", `"${racine}/tokimy" stop; sleep 1; "${racine}/tokimy" start`]);
    }

    function verifierModele(): void {
        etatModele.lancer("modele", v => { i.modele = v; });
    }
    // Une ligne JSON par étape : on suit la progression en direct
    Process {
        id: profondeur
        property string ident: ""
        property bool fini: false
        stdout: SplitParser {
            onRead: l => {
                let v;
                try { v = JSON.parse(l); } catch (e) { return; }
                if (v.etape) {
                    i.etape = v.etape;
                    i.recu = v.recu ?? 0;
                    i.total = v.total ?? 0;
                } else if (v.ok !== undefined) {
                    profondeur.fini = true;
                    i.echecModele = v.ok ? "" : (v.erreur || "reseau");
                }
            }
        }
        onExited: code => {
            // Arrêté par « Annuler » : pas d'erreur, le début reste pour reprendre
            if (!profondeur.fini && code !== 0 && !i.annule)
                i.echecModele = "reseau";
            i.telechargement = "";
            i.etape = "";
            i.verifierModele();
        }
    }
    property bool annule: false
    function telechargerModele(ident: string): void {
        if (profondeur.running)
            return;
        echecModele = "";
        annule = false;
        recu = 0;
        total = 0;
        telechargement = ident;
        profondeur.fini = false;
        profondeur.command = ["python3", `${racine}/scripts/modeles.py`, "telecharger", ident];
        profondeur.running = true;
    }
    function annulerTelechargement(): void {
        annule = true;
        profondeur.running = false;
    }
    Process {
        id: reglageModele
        onExited: i.verifierModele()
    }
    function choisirModele(ident: string): void {
        reglageModele.command = ["python3", `${racine}/scripts/modeles.py`, "choisir", ident];
        reglageModele.running = true;
    }
    function supprimerModele(ident: string): void {
        reglageModele.command = ["python3", `${racine}/scripts/modeles.py`, "supprimer", ident];
        reglageModele.running = true;
    }
}
