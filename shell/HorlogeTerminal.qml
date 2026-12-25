import QtQuick

// L'heure comme dans un terminal : deux commandes, leur réponse, et le curseur qui clignote
Column {
    id: h
    property real u: 1
    property color teinte: "white"
    property string police: ""
    // Rubik est la police par défaut de Tokimy : ici, une police à chasse fixe va mieux
    readonly property string famille: police && police !== "Rubik" ? police : "monospace"
    property bool curseur: true
    spacing: 4 * u

    Timer { interval: 530; running: true; repeat: true; onTriggered: h.curseur = !h.curseur }

    component Invite: Row {
        property string commande: ""
        spacing: 12 * h.u
        Txt { text: "❯"; color: h.teinte; font { family: h.famille; weight: Font.Bold; pixelSize: 24 * h.u } }
        Txt { text: parent.commande; color: h.teinte; opacity: 0.6; font { family: h.famille; pixelSize: 24 * h.u } }
    }

    Invite { commande: "date +'%A %d %B'" }
    Txt { text: Tokimy.locale.toString(Tokimy.date, "dddd d MMMM"); color: h.teinte; opacity: 0.9; font { family: h.famille; pixelSize: 24 * h.u } }
    Item { width: 1; height: 10 * h.u }
    Invite { commande: "date +%R" }
    Txt {
        text: `${Tokimy.heures}:${Tokimy.minutes}`
        color: h.teinte
        font { family: h.famille; weight: Font.Bold; pixelSize: 128 * h.u; letterSpacing: -2 * h.u }
    }
    Row {
        spacing: 12 * h.u
        Txt { text: "❯"; color: h.teinte; font { family: h.famille; weight: Font.Bold; pixelSize: 24 * h.u } }
        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: 13 * h.u
            height: 26 * h.u
            color: h.teinte
            opacity: h.curseur ? 0.9 : 0
        }
    }
}
