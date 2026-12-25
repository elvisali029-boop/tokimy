// Fonds d'écran : le catalogue de Wallhaven et les fonds de l'ordinateur (onglet Fonds de l'éditeur)
pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: f

    readonly property string script: `${Quickshell.shellDir}/../scripts/fonds.py`
    property string vue: "images"     // onglet Fonds : "images" ou "animes"

    // ---------- Catalogue Wallhaven ----------
    property var resultats: []        // { id, miniature, resolution, octets, categorie, couleur, chemin }
    property string etat: ""          // "", "cours", "vide", "erreur"
    property string texte: ""
    property string categorie: "tout" // tout, general, anime, personnes
    property string tri: "tendances"  // tendances, populaires, recents, aleatoire
    property bool k4: true            // 3840 × 2160 au moins
    property int page: 1
    property int derniere: 1
    property string graine: ""        // garde le même ordre aléatoire d'une page à l'autre
    property bool cherche: false

    function chercher(plus: bool): void {
        if (recherche.running)
            return;
        etat = "cours";
        if (!plus)
            graine = "";
        recherche.suite = plus;
        recherche.command = ["python3", script, "chercher", JSON.stringify({ texte: texte, categorie: categorie, tri: tri, k4: k4, page: plus ? page + 1 : 1, graine: graine })];
        recherche.running = true;
    }
    Process {
        id: recherche
        property bool suite: false
        stdout: StdioCollector {
            id: sortieRecherche
            onStreamFinished: {
                let v = null;
                try { v = JSON.parse(sortieRecherche.text); } catch (e) {}
                if (!v || !Array.isArray(v.resultats)) {
                    f.etat = "erreur";
                    return;
                }
                // une page qui recoupe la précédente (nouveaux fonds entre-temps) : pas de doublon
                const vus = new Set(recherche.suite ? f.resultats.map(r => r.id) : []);
                f.resultats = (recherche.suite ? f.resultats : []).concat(v.resultats.filter(r => !vus.has(r.id)));
                f.page = v.page;
                f.derniere = v.derniere;
                f.graine = v.graine || f.graine;
                f.etat = f.resultats.length ? "" : "vide";
                f.cherche = true;
            }
        }
    }

    // ---------- Téléchargements, un à la fois, les suivants attendent ----------
    property var progression: ({})    // id -> 0 à 1
    property var attente: []
    property string erreur: ""        // reseau, disque, refuse, taille

    function telecharger(id: string): void {
        if (progression[id] !== undefined)
            return;
        erreur = "";
        progression = Object.assign({}, progression, { [id]: 0 });
        attente = attente.concat([id]);
        suivant();
    }
    function suivant(): void {
        if (telechargement.running || !attente.length)
            return;
        telechargement.ident = attente[0];
        attente = attente.slice(1);
        telechargement.command = ["python3", script, "telecharger", telechargement.ident];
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
                        f.progression = Object.assign({}, f.progression, { [telechargement.ident]: v.recu / v.total });
                } else if (v.ok) {
                    const id = telechargement.ident;
                    f.resultats = f.resultats.map(r => r.id === id ? Object.assign({}, r, { chemin: v.chemin }) : r);
                } else if (v.ok === false) {
                    f.erreur = v.erreur || "reseau";
                }
            }
        }
        onExited: {
            f.retirer(telechargement.ident);
            f.lister(false);
            Qt.callLater(f.suivant);
        }
    }

    // ---------- Fonds de l'ordinateur ----------
    property var mesFonds: []         // { chemin, nom, miniature }
    property int total: 0
    property string dossier: ""
    property int nombre: 48
    readonly property bool listeEnCours: liste.running

    function lister(plus: bool): void {
        if (plus)
            nombre += 48;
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
                f.mesFonds = v.fonds ?? [];
                f.total = v.total ?? 0;
                f.dossier = v.dossier ?? "";
            }
        }
    }

    // ---------- Mettre un fond sur le bureau ----------
    property string application: ""   // "", "cours", "ok", "outil", "erreur"
    property string appliquant: ""

    function appliquer(chemin: string): void {
        if (pose.running || !chemin)
            return;
        application = "cours";
        appliquant = chemin;
        pose.command = ["python3", script, "appliquer", chemin];
        pose.running = true;
    }
    Process {
        id: pose
        stdout: StdioCollector {
            id: sortiePose
            onStreamFinished: {
                let v = null;
                try { v = JSON.parse(sortiePose.text); } catch (e) {}
                f.application = v?.ok ? "ok" : v?.erreur === "outil" ? "outil" : "erreur";
            }
        }
    }
    function ouvrirDossier(): void {
        if (dossier)
            Quickshell.execDetached(["xdg-open", dossier]);
    }
}
