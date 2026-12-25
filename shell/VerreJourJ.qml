import QtQuick

// Compte à rebours en pastille de verre : « Jour J » ou « J-7 » en grand, puis le nom et la date.
// Même contenu que la carte Compte à rebours : « MM-JJ Nom » chaque année, « AAAA-MM-JJ Nom » une fois.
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
    readonly property int jours: cible ? Math.round((cible - auj) / 86400000) : 0

    rayon: 20 * u
    width: ligne.width + 2 * marge
    height: ligne.height + 2 * marge * 0.8

    Row {
        id: ligne
        anchors.centerIn: parent
        spacing: 14 * w.u
        Txt {
            anchors.verticalCenter: parent.verticalCenter
            text: !w.cible || w.jours === 0 ? Tokimy.tr("Jour J", "Today") : w.jours > 0 ? `J-${w.jours}` : `J+${-w.jours}`
            color: w.texte
            font { family: w.police; weight: Font.Bold; pixelSize: 30 * w.u; letterSpacing: -0.5 * w.u }
        }
        Column {
            anchors.verticalCenter: parent.verticalCenter
            spacing: 1 * w.u
            Txt {
                text: Tokimy.tr("Compte à rebours", "Countdown").toUpperCase()
                color: w.texte2
                font { family: w.police; weight: Font.Bold; pixelSize: 9 * w.u; letterSpacing: 1.2 * w.u }
            }
            Txt {
                text: w.nom
                color: w.texte
                font { family: w.police; weight: Font.Bold; pixelSize: 14 * w.u }
            }
            Txt {
                text: !w.cible ? Tokimy.tr("Date à choisir", "Pick a date")
                    : w.jours === 0 ? Tokimy.tr("C'est aujourd'hui !", "It's today!")
                    : Tokimy.locale.toString(w.cible, w.morceaux[1] ? "d MMMM yyyy" : "dddd d MMMM")
                color: w.texte2
                font { family: w.police; pixelSize: 11 * w.u }
            }
        }
    }
}
