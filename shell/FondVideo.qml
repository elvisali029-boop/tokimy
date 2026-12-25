// La vidéo du fond animé, jouée dans l'éditeur (chargée à part : sans Qt Multimedia, l'image fixe reste)
import QtQuick
import QtMultimedia

Video {
    source: Tokimy.fond ? `file://${Tokimy.fond.split("/").map(encodeURIComponent).join("/")}` : ""
    fillMode: VideoOutput.PreserveAspectCrop
    muted: true
    loops: MediaPlayer.Infinite
    autoPlay: true
}
