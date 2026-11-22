import QtQuick
import QtQuick.Layouts
import QtQuick.Controls.Fusion
import qs.services
import qs.commons
import qs.components

Rectangle {
    id: root
    property string iconSource: ""
    property color bgColor: "white"
    property real animationProgress: 0
    property real revealThreshold: 0.6

    Layout.fillWidth: true
    Layout.fillHeight: true
    radius: StyleService.radius(18)
    color: bgColor
    border.color: theme.button.border
    border.width: Settings.appearance.enableBorder ? ScalerService.s(1) : 0
    opacity: root.animationProgress > revealThreshold ? 1 : 0
    Behavior on opacity {
        NumberAnimation {
            duration: 200
        }
    }

    ThemedIcon {
        anchors.centerIn: parent
        anchors.margins: ScalerService.s(8)
        width: parent.width * 0.6
        height: parent.height * 0.6
        iconSource: "image://icon/" + root.iconSource
        fillMode: Image.PreserveAspectFit
        visible: status === Image.Ready
        opacity: root.animationProgress > revealThreshold + 0.5 ? 1 : 0
        Behavior on opacity {
            NumberAnimation {
                duration: 200
            }
        }

        // Placeholder when no icon
        Text {
            anchors.centerIn: parent
            text: "?"
            color: theme.primary.dim_foreground
            font.pixelSize: FontService.pixelSize(24, FontService.family)
            font.family: FontService.family
            visible: parent.status !== Image.Ready
        }
    }

    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor

        onEntered: {
            root.scale = 1.05;
        }

        onExited: {
            root.scale = 1.0;
        }

        Behavior on scale {
            NumberAnimation {
                duration: 150
                easing.type: Easing.OutCubic
            }
        }
    }

    Behavior on scale {
        NumberAnimation {
            duration: 150
            easing.type: Easing.OutCubic
        }
    }
}
