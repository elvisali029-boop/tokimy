import QtQuick

// Étiquette en verre : un mot, un pseudo, une citation courte dans une pastille
CarteVerre {
    id: w
    property string contenu: ""

    rayon: Math.min(height / 2, 30 * u)
    width: mot.width + 44 * u
    height: mot.height + 20 * u

    Txt {
        id: mot
        anchors.centerIn: parent
        text: w.contenu || "Tokimy"
        color: w.texte
        horizontalAlignment: Text.AlignHCenter
        font { family: w.police; weight: Font.Bold; pixelSize: 22 * w.u; letterSpacing: 1.5 * w.u }
    }
}
