import QtQuick

// Calendrier en verre, comme celui de macOS : le jour à gauche, le mois à droite
CarteVerre {
    id: w
    readonly property date d: Tokimy.date
    readonly property int premier: Tokimy.locale.firstDayOfWeek // 0 : dimanche
    readonly property int decalage: (new Date(d.getFullYear(), d.getMonth(), 1).getDay() - premier + 7) % 7
    readonly property int nbJours: new Date(d.getFullYear(), d.getMonth() + 1, 0).getDate()
    readonly property real cote: 22 * u

    width: gauche.width + grille.width + 2 * marge + 22 * u
    height: Math.max(gauche.height, mois.height) + 2 * marge

    Column {
        id: gauche
        x: w.marge
        y: w.marge
        width: 104 * w.u
        Txt {
            width: parent.width
            text: Tokimy.locale.toString(w.d, "dddd").toUpperCase()
            color: w.vif
            elide: Text.ElideRight
            font { family: w.police; weight: Font.Bold; pixelSize: 13 * w.u; letterSpacing: 1 * w.u }
        }
        Txt {
            text: w.d.getDate()
            color: w.texte
            font { family: w.police; weight: Font.Light; pixelSize: 64 * w.u }
        }
        Txt {
            width: parent.width
            text: Tokimy.locale.toString(w.d, "MMMM yyyy")
            color: w.texte2
            elide: Text.ElideRight
            font { family: w.police; weight: Font.Medium; pixelSize: 13 * w.u }
        }
    }

    Column {
        id: mois
        anchors.right: parent.right
        anchors.rightMargin: w.marge
        y: w.marge
        spacing: 4 * w.u
        Txt {
            text: Tokimy.locale.toString(w.d, "MMMM").toUpperCase()
            color: w.vif
            font { family: w.police; weight: Font.Bold; pixelSize: 11 * w.u; letterSpacing: 1.2 * w.u }
        }
        Grid {
            id: grille
            columns: 7
            Repeater {
                model: 7
                Txt {
                    required property int index
                    width: w.cote
                    horizontalAlignment: Text.AlignHCenter
                    text: Tokimy.locale.dayName((w.premier + index) % 7, Locale.NarrowFormat)
                    color: w.texte2
                    font { family: w.police; weight: Font.DemiBold; pixelSize: 10 * w.u }
                }
            }
            Repeater {
                model: w.decalage + w.nbJours
                Item {
                    id: caseJour
                    required property int index
                    readonly property int jour: index - w.decalage + 1
                    readonly property bool cejour: jour === w.d.getDate()
                    width: w.cote
                    height: w.cote * 0.92
                    Rectangle {
                        anchors.centerIn: parent
                        visible: caseJour.cejour
                        width: w.cote * 0.9
                        height: width
                        radius: width / 2
                        color: w.vif
                    }
                    Txt {
                        anchors.centerIn: parent
                        visible: caseJour.jour > 0
                        text: caseJour.jour
                        // sur la pastille, le texte prend la couleur du verre
                        color: caseJour.cejour ? (w.vif.hslLightness > 0.55 ? "#1d1d1f" : "#ffffff") : w.texte
                        font { family: w.police; weight: caseJour.cejour ? Font.Bold : Font.Normal; pixelSize: 11 * w.u }
                    }
                }
            }
        }
    }
}
