import QtQuick

// Météo compacte en verre : le ciel et la température en grand, la ville, le temps et le max/min
// à côté, puis les quatre prochaines heures
CarteVerre {
    id: w
    readonly property var m: Tokimy.meteo && !Tokimy.meteo.erreur ? Tokimy.meteo : null
    readonly property var auj: m?.jours?.[0] ?? null
    readonly property var heures: (m?.heures ?? []).slice(1, 5)

    rayon: 20 * u
    width: Math.max(haut.width, heuresLigne.width) + 2 * marge
    height: col.height + 2 * marge

    function icone(etat: string, jour: bool): string {
        return ({ clair: jour ? "clear_day" : "bedtime", variable: jour ? "partly_cloudy_day" : "partly_cloudy_night",
            couvert: "cloud", brouillard: "foggy", pluie: "rainy", neige: "weather_snowy", orage: "thunderstorm" })[etat] ?? "cloud";
    }
    function nom(etat: string): string {
        return ({ clair: Tokimy.tr("Dégagé", "Clear"), variable: Tokimy.tr("Éclaircies", "Partly cloudy"), couvert: Tokimy.tr("Couvert", "Cloudy"),
            brouillard: Tokimy.tr("Brouillard", "Fog"), pluie: Tokimy.tr("Pluie", "Rain"), neige: Tokimy.tr("Neige", "Snow"), orage: Tokimy.tr("Orage", "Storm") })[etat] ?? "";
    }
    function heure(h: int): string {
        return Tokimy.heure24 ? `${h}h` : `${h % 12 || 12}${h < 12 ? "AM" : "PM"}`;
    }

    Column {
        id: col
        x: w.marge
        y: w.marge
        spacing: 12 * w.u

        Row {
            id: haut
            spacing: 10 * w.u
            Icone {
                anchors.verticalCenter: parent.verticalCenter
                text: w.m ? w.icone(w.m.etat, w.m.jour) : Tokimy.ville ? "cloud_off" : "location_off"
                color: w.texte
                font.pixelSize: 44 * w.u
            }
            Txt {
                anchors.verticalCenter: parent.verticalCenter
                text: w.m ? `${w.m.temp}°` : "--°"
                color: w.texte
                font { family: w.police; weight: Font.Medium; pixelSize: 44 * w.u }
            }
            Column {
                anchors.verticalCenter: parent.verticalCenter
                spacing: 1 * w.u
                Txt {
                    text: Tokimy.ville?.nom ?? Tokimy.tr("Ville à choisir", "Pick a city")
                    color: w.texte
                    font { family: w.police; weight: Font.Bold; pixelSize: 14 * w.u }
                }
                Txt {
                    visible: w.m !== null
                    text: w.m ? w.nom(w.m.etat) : ""
                    color: w.texte2
                    font { family: w.police; pixelSize: 12 * w.u }
                }
                Txt {
                    visible: w.auj !== null
                    text: w.auj ? `↑ ${w.auj.max}°  ↓ ${w.auj.min}°` : ""
                    color: w.texte2
                    font { family: w.police; pixelSize: 11 * w.u }
                }
            }
        }

        Row {
            id: heuresLigne
            visible: w.heures.length > 0
            spacing: 18 * w.u
            Repeater {
                model: w.heures
                Column {
                    id: colonne
                    required property var modelData
                    spacing: 5 * w.u
                    Txt {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: w.heure(colonne.modelData.heure)
                        color: w.texte2
                        font { family: w.police; weight: Font.Medium; pixelSize: 11 * w.u }
                    }
                    Icone {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: w.icone(colonne.modelData.etat, colonne.modelData.jour)
                        color: w.texte
                        font.pixelSize: 20 * w.u
                    }
                    Txt {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: `${colonne.modelData.temp}°`
                        color: w.texte
                        font { family: w.police; weight: Font.Bold; pixelSize: 13 * w.u }
                    }
                }
            }
        }
    }
}
