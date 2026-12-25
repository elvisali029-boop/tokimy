import QtQuick

// Météo en verre, comme le widget moyen de macOS : ville, température et ciel,
// puis maintenant et les cinq heures suivantes
CarteVerre {
    id: w
    readonly property var m: Tokimy.meteo && !Tokimy.meteo.erreur ? Tokimy.meteo : null
    readonly property var auj: m?.jours?.[0] ?? null
    readonly property var colonnes: m ? [{ heure: -1, temp: m.temp, etat: m.etat, jour: m.jour }].concat((m.heures ?? []).slice(1, 6)) : []

    width: 340 * u
    height: col.height + 2 * marge

    function icone(etat: string, jour: bool): string {
        return ({ clair: jour ? "clear_day" : "bedtime", variable: jour ? "partly_cloudy_day" : "partly_cloudy_night",
            couvert: "cloud", brouillard: "foggy", pluie: "rainy", neige: "weather_snowy", orage: "thunderstorm" })[etat] ?? "cloud";
    }
    function nom(etat: string): string {
        return ({ clair: Tokimy.tr("Ciel dégagé", "Clear"), variable: Tokimy.tr("Éclaircies", "Partly cloudy"), couvert: Tokimy.tr("Couvert", "Cloudy"),
            brouillard: Tokimy.tr("Brouillard", "Fog"), pluie: Tokimy.tr("Pluie", "Rain"), neige: Tokimy.tr("Neige", "Snow"), orage: Tokimy.tr("Orage", "Storm") })[etat] ?? "";
    }
    function heure(h: int): string {
        if (h < 0) return Tokimy.tr("Maint.", "Now");
        return Tokimy.heure24 ? String(h) : `${h % 12 || 12}${h < 12 ? "AM" : "PM"}`;
    }

    Column {
        id: col
        x: w.marge
        y: w.marge
        width: w.width - 2 * w.marge
        spacing: 14 * w.u

        Item {
            width: parent.width
            height: Math.max(gauche.height, droite.height)
            Column {
                id: gauche
                width: parent.width - droite.width - 10 * w.u
                Row {
                    width: parent.width
                    spacing: 4 * w.u
                    Txt {
                        width: Math.min(implicitWidth, parent.width - 20 * w.u)
                        text: Tokimy.ville?.nom ?? Tokimy.tr("Ville à choisir", "Pick a city")
                        color: w.texte
                        elide: Text.ElideRight
                        font { family: w.police; weight: Font.DemiBold; pixelSize: 16 * w.u }
                    }
                    Icone {
                        anchors.verticalCenter: parent.verticalCenter
                        visible: Tokimy.ville !== null
                        text: "near_me"
                        color: w.texte
                        font.pixelSize: 14 * w.u
                    }
                }
                Txt {
                    text: w.m ? `${w.m.temp}°` : "--°"
                    color: w.texte
                    font { family: w.police; weight: Font.Light; pixelSize: 50 * w.u }
                }
            }
            Column {
                id: droite
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 6 * w.u
                spacing: 2 * w.u
                Icone {
                    anchors.right: parent.right
                    text: w.m ? w.icone(w.m.etat, w.m.jour) : Tokimy.ville ? "cloud_off" : "location_off"
                    color: w.texte
                    font.pixelSize: 26 * w.u
                }
                Txt {
                    anchors.right: parent.right
                    text: w.m ? w.nom(w.m.etat) : ""
                    color: w.texte
                    font { family: w.police; weight: Font.DemiBold; pixelSize: 14 * w.u }
                }
                Txt {
                    anchors.right: parent.right
                    visible: w.auj !== null
                    text: w.auj ? Tokimy.tr(`Max ${w.auj.max}°  Min ${w.auj.min}°`, `H:${w.auj.max}°  L:${w.auj.min}°`) : ""
                    color: w.texte2
                    font { family: w.police; pixelSize: 13 * w.u }
                }
            }
        }

        // Maintenant puis heure par heure ; ancien cache sans heures : la ligne reste cachée
        Row {
            visible: w.colonnes.length > 1
            width: parent.width
            Repeater {
                model: w.colonnes
                Column {
                    id: colonne
                    required property var modelData
                    width: col.width / Math.max(1, w.colonnes.length)
                    spacing: 6 * w.u
                    Txt {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: w.heure(colonne.modelData.heure)
                        color: w.texte2
                        font { family: w.police; weight: Font.Medium; pixelSize: 12 * w.u }
                    }
                    Icone {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: w.icone(colonne.modelData.etat, colonne.modelData.jour)
                        color: w.texte
                        font.pixelSize: 22 * w.u
                    }
                    Txt {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: `${colonne.modelData.temp}°`
                        color: w.texte
                        font { family: w.police; weight: Font.DemiBold; pixelSize: 14 * w.u }
                    }
                }
            }
        }
    }
}
