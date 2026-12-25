import QtQuick

// Horloge binaire : une colonne par chiffre de l'heure, des minutes et des secondes,
// chaque point vaut 8, 4, 2 ou 1. Le chiffre est rappelé sous sa colonne.
Row {
    id: h
    property real u: 1
    property color teinte: "white"
    property string police: ""
    readonly property real point: 30 * u
    readonly property var valeurs: {
        const d = Tokimy.date;
        const hr = Tokimy.heure24 ? d.getHours() : d.getHours() % 12 || 12;
        return [hr, d.getMinutes(), d.getSeconds()];
    }
    spacing: 30 * u

    Repeater {
        model: 3 // heures, minutes, secondes
        Row {
            id: groupe
            required property int index
            readonly property int v: h.valeurs[index]
            spacing: 12 * h.u
            Repeater {
                // dizaines puis unités ; bits utiles : 2 ou 3 pour les dizaines, 4 pour les unités
                model: [{ c: Math.floor(groupe.v / 10), bits: groupe.index === 0 ? 2 : 3 }, { c: groupe.v % 10, bits: 4 }]
                Column {
                    id: colonne
                    required property var modelData
                    spacing: 12 * h.u
                    Repeater {
                        model: 4
                        Rectangle {
                            required property int index
                            readonly property int poids: 8 >> index
                            readonly property bool utile: 3 - index < colonne.modelData.bits
                            readonly property bool allume: (colonne.modelData.c & poids) !== 0
                            width: h.point
                            height: h.point
                            radius: width / 2
                            opacity: utile ? 1 : 0
                            color: allume ? h.teinte : "transparent"
                            border { width: allume ? 0 : Math.max(1, 2 * h.u); color: Qt.rgba(h.teinte.r, h.teinte.g, h.teinte.b, 0.35) }
                            Behavior on color { ColorAnimation { duration: 160 } }
                        }
                    }
                    Txt {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: colonne.modelData.c
                        color: h.teinte
                        opacity: 0.6
                        font { family: h.police; weight: Font.DemiBold; pixelSize: 18 * h.u }
                    }
                }
            }
        }
    }
}
