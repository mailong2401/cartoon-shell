import QtQuick
import QtQuick.Layouts
import qs.commons
import qs.services

BarSection {
    id: root
    property var player: Players.mprisPlayer
    readonly property bool hasPlayer: player !== null && player !== undefined
    readonly property bool playing: hasPlayer && player.isPlaying
    implicitWidth: ScalerService.s(vertical ? 40 : 340)
    implicitHeight: ScalerService.s(vertical ? 160 : 50)
    GridLayout {
        columns: root.vertical ? 1 : 2
        anchors.fill: parent
        anchors.leftMargin: ScalerService.s(root.vertical ? 4 : 10)
        anchors.rightMargin: ScalerService.s(root.vertical ? 4 : 10)
        anchors.topMargin: ScalerService.s(4)
        anchors.bottomMargin: ScalerService.s(4)
        columnSpacing: ScalerService.s(6)
        rowSpacing: ScalerService.s(6)
        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Item {
                anchors.centerIn: parent
                width: root.vertical ? parent.height : parent.width
                height: root.vertical ? parent.width : parent.height
                rotation: root.vertical ? -90 : 0
                BarIconButton {
                    anchors.fill: parent
                    objectName: "bar-music-info"
                    textOnly: true
                    text: root.player?.trackTitle || "Music"
                    panelName: "music"
                    label: root.player?.trackTitle || "Not Playing"
                    secondaryLabel: root.player?.trackArtist || "Unknown Artist"
                    idlePhase: root.idlePhase
                    animationsEnabled: root.animationsEnabled
                }
            }
        }
        GridLayout {
            id: controls
            Layout.alignment: Qt.AlignCenter
            Layout.fillHeight: !root.vertical
            columns: root.vertical ? 1 : 3
            rowSpacing: 0
            columnSpacing: 0
            BarIconButton {
                objectName: "bar-media-previous"
                visible: !root.vertical
                text: "Previous track"
                name: "skip_previous"
                imageStyle: false
                motionType: "previous"
                iconSize: ScalerService.s(32)
                enabled: root.hasPlayer && root.player.canGoPrevious === true
                idlePhase: root.idlePhase
                idleIndex: 2
                animationsEnabled: root.animationsEnabled
                onClicked: if (root.player?.canGoPrevious) root.player.previous()
            }
            BarIconButton {
                objectName: "bar-media-play"
                text: root.hasPlayer ? (root.playing ? "Pause" : "Play") : "Open music"
                name: root.hasPlayer ? (root.playing ? "pause" : "play_arrow") : "music_note"
                panelName: root.hasPlayer ? "" : "music"
                imageStyle: false
                motionType: root.playing ? "pause" : "play"
                activity: root.playing ? 1 : 0
                iconSize: ScalerService.s(root.vertical ? 22 : 32)
                idlePhase: root.idlePhase
                idleIndex: 1
                animationsEnabled: root.animationsEnabled
                enabled: !root.hasPlayer || root.player.canTogglePlaying === true
                onClicked: {
                    if (root.hasPlayer && root.player.canTogglePlaying) root.player.togglePlaying();
                }
            }
            BarIconButton {
                objectName: "bar-media-next"
                visible: !root.vertical
                text: "Next track"
                name: "skip_next"
                imageStyle: false
                motionType: "next"
                iconSize: ScalerService.s(32)
                enabled: root.hasPlayer && root.player.canGoNext === true
                idlePhase: root.idlePhase
                idleIndex: 2
                animationsEnabled: root.animationsEnabled
                onClicked: if (root.player?.canGoNext) root.player.next()
            }
        }
    }
}
