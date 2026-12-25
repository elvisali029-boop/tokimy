import QtQuick
import QtQuick.Shapes

// Affiche typographique : les heures en contour, les minutes pleines, la date en petit au-dessus
Column {
    id: h
    property real u: 1
    property color teinte: "white"
    property string police: ""
    readonly property font grande: Qt.font({ family: police || "Rubik", weight: Font.Black, pixelSize: 230 * u })
    spacing: -22 * u

    Txt {
        x: 8 * h.u
        text: Tokimy.jour.toUpperCase()
        color: h.teinte
        font { family: h.police; weight: Font.Bold; pixelSize: 24 * h.u; letterSpacing: 6 * h.u }
    }
    Row {
        spacing: 14 * h.u
        // Heures : seulement le trait du contour
        Item {
            id: contour
            readonly property real trait: Math.max(1.5, 3 * h.u)
            width: mesure.advanceWidth + 2 * trait
            height: pleines.height
            TextMetrics { id: mesure; font: h.grande; text: Tokimy.heures }
            Shape {
                anchors.fill: parent
                preferredRendererType: Shape.CurveRenderer
                ShapePath {
                    strokeColor: h.teinte
                    strokeWidth: contour.trait
                    fillColor: "transparent"
                    joinStyle: ShapePath.RoundJoin
                    // PathText pose le haut réel des chiffres en (x, y) : on le cale sur la ligne de base des minutes
                    PathText {
                        x: contour.trait + mesure.tightBoundingRect.x
                        y: pleines.baselineOffset + mesure.tightBoundingRect.y
                        font: h.grande
                        text: Tokimy.heures
                    }
                }
            }
        }
        // Minutes : pleines
        Txt {
            id: pleines
            text: Tokimy.minutes
            color: h.teinte
            renderType: Text.QtRendering
            font: h.grande
        }
    }
}
