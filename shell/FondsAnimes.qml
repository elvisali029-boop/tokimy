// Fonds animés : boucles anime (Pixabay) ou vidéos libres (Wikimedia Commons) à chercher, télécharger et mettre en fond
pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: a

    readonly property string script: `${Quickshell.shellDir}/../scripts/fondsanimes.py`

    // ---------- Catalogue ----------
    property var resultats: []        // { id, titre, miniature, largeur, hauteur, octets, duree, auteur, licence, page, chemin }
    property string etat: ""          // "", "cours", "vide", "erreur", "occupe", "cle", "limite"
    property string source: "anime"   // "anime" (Pixabay, avec une clé) ou "nature" (Commons)
    property string texte: ""         // vide : on parcourt le thème
    property string theme: "espace"   // thème de Commons
    property string themeAnime: "ville"
    property bool k4: false           // 4K, sinon Full HD au plus (plus léger à lire)
    property var suite: ({})          // où reprendre pour « Plus de fonds »
    property bool encore: false
    property bool cherche: false

    function chercher(plus: bool): void {
        if (source === "anime" && !cleOk) {
            etat = "cle";
            resultats = [];
            return;
        }
        if (recherche.running)
            return;
        etat = "cours";
        recherche.suiteDemandee = plus;
        recherche.sourceDemandee = source;
        recherche.command = ["python3", script, "chercher", JSON.stringify(Object.assign({ source: source, theme: source === "anime" ? themeAnime : theme, texte: texte, k4: k4 }, plus ? { suite: suite } : {}))];
        recherche.running = true;
    }
    Process {
        id: recherche
        property bool suiteDemandee: false
        property string sourceDemandee: ""
        stdout: StdioCollector {
            id: sortieRecherche
            onStreamFinished: {
                if (recherche.sourceDemandee !== a.source) {
                    Qt.callLater(a.chercher, false); // source changée pendant la recherche
                    return;
                }
                let v = null;
                try { v = JSON.parse(sortieRecherche.text); } catch (e) {}
                if (!v || !Array.isArray(v.resultats)) {
                    if (["cle", "cle-manquante"].includes(v?.erreur))
                        a.cleOk = false;
                    a.etat = ["occupe", "limite"].includes(v?.erreur) ? v.erreur : a.cleOk || a.source !== "anime" ? "erreur" : "cle";
                    if (!recherche.suiteDemandee)
                        a.resultats = [];
                    return;
                }
                const vus = new Set(recherche.suiteDemandee ? a.resultats.map(r => r.id) : []);
                a.resultats = (recherche.suiteDemandee ? a.resultats : []).concat(v.resultats.filter(r => !vus.has(r.id)));
                a.suite = v.suite ?? {};
                a.encore = v.encore === true;
                a.etat = a.resultats.length ? "" : "vide";
                a.cherche = true;
            }
        }
    }

    // ---------- Clé Pixabay (fonds anime) : gardée sur l'ordinateur, jamais affichée ----------
    property bool cleOk: false
    property bool cleConnue: false    // déjà vérifié si une clé est enregistrée
    property string etatCle: ""       // "", "cours", "ok", "forme", "cle", "reseau", "limite"

    function verifierCle(): void {
        if (!sources.running)
            sources.running = true;
    }
    Process {
        id: sources
        command: ["python3", a.script, "sources"]
        stdout: StdioCollector {
            id: sortieSources
            onStreamFinished: {
                let v = null;
                try { v = JSON.parse(sortieSources.text); } catch (e) {}
                a.cleOk = v?.pixabay === true;
                a.cleConnue = true;
                if (a.source === "anime" && !a.cherche)
                    a.chercher(false);
            }
        }
    }
    function enregistrerCle(cle: string): void {
        if (enregistrement.running || !cle.trim())
            return;
        etatCle = "cours";
        enregistrement.cle = cle.trim();
        enregistrement.running = true;
    }
    Process {
        id: enregistrement
        property string cle: ""
        command: ["python3", a.script, "cle"]
        stdinEnabled: true
        // par l'entrée standard : la clé n'apparaît jamais dans la liste des processus
        onStarted: {
            write(cle + "\n");
            cle = "";
            stdinEnabled = false;
        }
        stdout: StdioCollector {
            id: sortieCle
            onStreamFinished: {
                let v = null;
                try { v = JSON.parse(sortieCle.text); } catch (e) {}
                a.etatCle = v?.ok ? "ok" : ["forme", "cle", "limite"].includes(v?.erreur) ? v.erreur : "reseau";
                if (v?.ok) {
                    a.cleOk = true;
                    a.chercher(false);
                }
            }
        }
        onExited: stdinEnabled = true
    }
    function effacerCle(): void {
        Quickshell.execDetached(["python3", script, "cle-effacer"]);
        cleOk = false;
        etatCle = "";
        if (source === "anime") {
            resultats = [];
            etat = "cle";
        }
    }
    function ouvrirPageCle(): void {
        Quickshell.execDetached(["xdg-open", "https://pixabay.com/api/docs/#api_search_videos"]);
    }

    // ---------- Téléchargements, un à la fois, les suivants attendent ----------
    property var progression: ({})    // id -> 0 à 1
    property var attente: []          // { id, k4 }
    property string erreur: ""        // reseau, disque, refuse, occupe

    function telecharger(id: string): void {
        if (progression[id] !== undefined)
            return;
        erreur = "";
        progression = Object.assign({}, progression, { [id]: 0 });
        attente = attente.concat([{ id: id, k4: k4 }]);
        suivant();
    }
    function suivant(): void {
        if (telechargement.running || !attente.length)
            return;
        const t = attente[0];
        attente = attente.slice(1);
        telechargement.ident = t.id;
        telechargement.command = ["python3", script, "telecharger", JSON.stringify(t)];
        telechargement.running = true;
    }
    function retirer(id: string): void {
        const p = Object.assign({}, progression);
        delete p[id];
        progression = p;
    }
    Process {
        id: telechargement
        property string ident: ""
        stdout: SplitParser {
            onRead: l => {
                let v;
                try { v = JSON.parse(l); } catch (e) { return; }
                if (v.recu !== undefined) {
                    if (v.total > 0)
                        a.progression = Object.assign({}, a.progression, { [telechargement.ident]: Math.min(1, v.recu / v.total) });
                } else if (v.ok) {
                    const id = telechargement.ident;
                    a.resultats = a.resultats.map(r => r.id === id ? Object.assign({}, r, { chemin: v.chemin }) : r);
                } else if (v.ok === false) {
                    a.erreur = v.erreur || "reseau";
                }
            }
        }
        onExited: {
            a.retirer(telechargement.ident);
            a.lister(false);
            Qt.callLater(a.suivant);
        }
    }

    // ---------- Vidéos de l'ordinateur ----------
    property var mesFonds: []         // { chemin, nom, miniature, auteur, licence, page }
    property int total: 0
    property string dossier: ""
    property int nombre: 24
    readonly property bool listeEnCours: liste.running

    function lister(plus: bool): void {
        if (plus)
            nombre += 24;
        liste.running = false;
        liste.command = ["python3", script, "liste", String(nombre)];
        liste.running = true;
    }
    Process {
        id: liste
        stdout: StdioCollector {
            id: sortieListe
            onStreamFinished: {
                let v = null;
                try { v = JSON.parse(sortieListe.text); } catch (e) { return; }
                a.mesFonds = v.fonds ?? [];
                a.total = v.total ?? 0;
                a.dossier = v.dossier ?? "";
            }
        }
    }
    // ---------- Mettre une vidéo en fond (mpvpaper) ----------
    property string application: ""   // "", "cours", "ok", "outil", "lecture", "erreur"
    property string appliquant: ""

    function appliquer(chemin: string): void {
        if (pose.running || !chemin)
            return;
        application = "cours";
        appliquant = chemin;
        pose.command = ["python3", script, "appliquer", chemin];
        pose.running = true;
    }
    function arreter(): void {
        if (pose.running)
            return;
        application = "cours";
        appliquant = "";
        pose.command = ["python3", script, "arreter"];
        pose.running = true;
    }
    Process {
        id: pose
        stdout: StdioCollector {
            id: sortiePose
            onStreamFinished: {
                let v = null;
                try { v = JSON.parse(sortiePose.text); } catch (e) {}
                a.application = v?.ok ? "ok" : ["outil", "lecture"].includes(v?.erreur) ? v.erreur : "erreur";
            }
        }
    }

    function ouvrirDossier(): void {
        if (dossier)
            Quickshell.execDetached(["sh", "-c", 'mkdir -p "$1" && exec xdg-open "$1"', "sh", dossier]);
    }
    function ouvrirPage(url: string): void {
        if (/^https:\/\/(commons\.wikimedia\.org|pixabay\.com)\//.test(url))
            Quickshell.execDetached(["xdg-open", url]);
    }
}
