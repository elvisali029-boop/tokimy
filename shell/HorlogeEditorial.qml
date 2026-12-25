import QtQuick

// Une une de magazine : le jour en capitales espacées, l'heure en grand caractère à empattements,
// un filet, puis la date en italique avec le numéro de la semaine
Column {
    id: h
    property real u: 1
    property color teinte: "white"
    property string police: ""
    // Rubik est la police par défaut de Tokimy : ici, une police à empattements va mieux
    readonly property string famille: police && police !== "Rubik" ? police : "serif"
    readonly property int semaine: {
        // semaine ISO : celle qui contient le jeudi
        const d = new Date(Date.UTC(Tokimy.date.getFullYear(), Tokimy.date.getMonth(), Tokimy.date.getDate()));
        const j = d.getUTCDay() || 7;
        d.setUTCDate(d.getUTCDate() + 4 - j);
        const debut = new Date(Date.UTC(d.getUTCFullYear(), 0, 1));
        return Math.ceil(((d - debut) / 86400000 + 1) / 7);
    }
    spacing: 6 * u

    Txt {
        text: Tokimy.locale.toString(Tokimy.date, "dddd").toUpperCase()
        color: h.teinte
        font { family: h.famille; weight: Font.DemiBold; pixelSize: 22 * h.u; letterSpacing: 9 * h.u }
    }
    Txt {
        id: heure
        text: `${Tokimy.heures}:${Tokimy.minutes}`
        color: h.teinte
        font { family: h.famille; weight: Font.Normal; pixelSize: 176 * h.u; letterSpacing: -3 * h.u }
    }
    Rectangle {
        width: heure.width
        height: Math.max(1, 2 * h.u)
        color: h.teinte
        opacity: 0.8
    }
    Txt {
        text: Tokimy.locale.toString(Tokimy.date, "d MMMM yyyy") + " · " + Tokimy.tr(`semaine ${h.semaine}`, `week ${h.semaine}`)
        color: h.teinte
        opacity: 0.9
        font { family: h.famille; italic: true; pixelSize: 26 * h.u }
    }
}
