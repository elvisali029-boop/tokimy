import QtQuick

// L'heure en chiffres romains, gravée comme sur un fronton : heures, ornement, minutes, puis la date
Column {
    id: h
    property real u: 1
    property color teinte: "white"
    property string police: ""
    // Rubik est la police par défaut de Tokimy : ici, une police à empattements va mieux
    readonly property string famille: police && police !== "Rubik" ? police : "serif"
    spacing: 8 * u

    // « N » (nulla) : le zéro des moines copistes
    function romain(n: int): string {
        if (n <= 0)
            return "N";
        const t = [[1000, "M"], [900, "CM"], [500, "D"], [400, "CD"], [100, "C"], [90, "XC"], [50, "L"], [40, "XL"], [10, "X"], [9, "IX"], [5, "V"], [4, "IV"], [1, "I"]];
        let r = "";
        for (const [v, s] of t)
            while (n >= v) { r += s; n -= v; }
        return r;
    }

    Txt {
        anchors.horizontalCenter: parent.horizontalCenter
        text: h.romain(Number(Tokimy.heures))
        color: h.teinte
        font { family: h.famille; weight: Font.Medium; pixelSize: 128 * h.u; letterSpacing: 10 * h.u }
    }
    Row {
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 16 * h.u
        Rectangle { anchors.verticalCenter: parent.verticalCenter; width: 90 * h.u; height: Math.max(1, 2 * h.u); color: h.teinte; opacity: 0.7 }
        Rectangle { anchors.verticalCenter: parent.verticalCenter; width: 12 * h.u; height: width; rotation: 45; color: h.teinte; antialiasing: true }
        Rectangle { anchors.verticalCenter: parent.verticalCenter; width: 90 * h.u; height: Math.max(1, 2 * h.u); color: h.teinte; opacity: 0.7 }
    }
    Txt {
        anchors.horizontalCenter: parent.horizontalCenter
        text: h.romain(Tokimy.date.getMinutes())
        color: h.teinte
        opacity: 0.9
        font { family: h.famille; weight: Font.Normal; pixelSize: 72 * h.u; letterSpacing: 8 * h.u }
    }
    Txt {
        anchors.horizontalCenter: parent.horizontalCenter
        text: `${Tokimy.locale.toString(Tokimy.date, "dddd")} ${h.romain(Tokimy.date.getDate())} ${Tokimy.locale.toString(Tokimy.date, "MMMM")}`.toUpperCase()
        color: h.teinte
        opacity: 0.75
        font { family: h.famille; pixelSize: 20 * h.u; letterSpacing: 6 * h.u }
    }
}
