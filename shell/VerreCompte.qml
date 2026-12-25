import QtQuick

// Compte à rebours en verre. contenu : « MM-JJ Nom » revient chaque année, « AAAA-MM-JJ Nom » une seule fois.
CarteVerre {
    id: w
    property string contenu: ""
    readonly property var morceaux: /^(?:(\d{4})-)?(\d{2})-(\d{2})(?: (.*))?$/.exec(contenu)
    readonly property string nom: morceaux?.[4] || Tokimy.tr("Mon événement", "My event")
    readonly property date auj: new Date(Tokimy.date.getFullYear(), Tokimy.date.getMonth(), Tokimy.date.getDate())
    readonly property var cible: {
        if (!morceaux)
            return null;
        const mois = Number(morceaux[2]) - 1, jour = Number(morceaux[3]);
        if (morceaux[1])
            return new Date(Number(morceaux[1]), mois, jour);
        const c = new Date(auj.getFullYear(), mois, jour);
        return c < auj ? new Date(auj.getFullYear() + 1, mois, jour) : c;
    }
    // arrondi : un changement d'heure ne fait pas sauter un jour
    readonly property int jours: cible ? Math.round((cible - auj) / 86400000) : 0

    width: 210 * u
    height: col.height + 2 * marge

    Column {
        id: col
        x: w.marge
        y: w.marge
        width: w.width - 2 * w.marge
        spacing: 2 * w.u

        Txt {
            text: Tokimy.tr("Jour J", "Countdown").toUpperCase()
            color: w.vif
            font { family: w.police; weight: Font.Bold; pixelSize: 11 * w.u; letterSpacing: 1.4 * w.u }
        }
        Txt {
            width: parent.width
            text: w.nom
            color: w.texte
            elide: Text.ElideRight
            font { family: w.police; weight: Font.Bold; pixelSize: 19 * w.u }
        }
        Item { width: 1; height: 6 * w.u }
        Txt {
            visible: w.cible !== null && w.jours === 0
            width: parent.width
            text: Tokimy.tr("C'est aujourd'hui !", "It's today!")
            color: w.vif
            wrapMode: Text.WordWrap
            font { family: w.police; weight: Font.Bold; pixelSize: 26 * w.u }
        }
        Row {
            visible: w.cible !== null && w.jours !== 0
            spacing: 6 * w.u
            Txt {
                id: nombre
                text: Math.abs(w.jours)
                color: w.texte
                font { family: w.police; weight: Font.Bold; pixelSize: 54 * w.u }
            }
            Txt {
                anchors.baseline: nombre.baseline
                text: Math.abs(w.jours) === 1 ? (w.jours > 0 ? Tokimy.tr("jour", "day") : Tokimy.tr("jour passé", "day ago"))
                    : (w.jours > 0 ? Tokimy.tr("jours", "days") : Tokimy.tr("jours passés", "days ago"))
                color: w.texte2
                font { family: w.police; weight: Font.Medium; pixelSize: 17 * w.u }
            }
        }
        Txt {
            width: parent.width
            text: w.cible ? Tokimy.locale.toString(w.cible, w.morceaux[1] ? "dddd d MMMM yyyy" : "dddd d MMMM")
                : Tokimy.tr("Choisissez une date dans l'éditeur", "Pick a date in the editor")
            color: w.texte2
            wrapMode: Text.WordWrap
            font { family: w.police; pixelSize: 13 * w.u }
        }
    }
}
