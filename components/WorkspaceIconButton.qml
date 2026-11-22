import QtQuick
import QtQuick.Controls
import QtQuick.Window
import qs.commons
import qs.services

AbstractButton {
    id: root
    property string workspaceId: ""
    property string imagePath: ""
    property string glyph: ""
    property string label: ""
    property real iconSize: ScalerService.s(32)
    property real glyphSize: iconSize
    property color textColor: ThemeService.theme.primary.foreground
    property bool isActiveWorkspace: false
    property bool bold: false
    property real animationProgress: 1
    readonly property bool motionEnabled: visible && enabled && animationProgress > 0.2
        && (Window.window?.visible ?? false)
    signal wheel(var event)

    objectName: "workspace-icon-button-" + workspaceId
    implicitWidth: iconSize
    implicitHeight: iconSize
    padding: 0
    hoverEnabled: true
    focusPolicy: Qt.StrongFocus
    opacity: animationProgress > 0.2 ? 1 : 0
    Accessible.role: Accessible.Button
    Accessible.name: "Workspace " + workspaceId
    Accessible.checked: isActiveWorkspace
    Accessible.onPressAction: root.clicked()
    background: Item {}
    HoverHandler { id: pointer; cursorShape: Qt.PointingHandCursor }
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.NoButton
        onWheel: event => root.wheel(event)
    }
    onClicked: {
        motion.playClick();
        SoundService.playSound("pick");
    }

    contentItem: WorkspaceIconMotion {
        id: motion
        objectName: "workspace-icon-motion"
        hovered: root.hovered || root.visualFocus
        pressed: root.down
        motionEnabled: root.motionEnabled
        pointerX: root.hovered ? (pointer.point.position.x / Math.max(1, root.width) - 0.5) * 2 : 0

        ThemedIcon {
            anchors.fill: parent
            visible: root.imagePath !== ""
            iconSource: root.imagePath ? Directories.assetsPath + "/" + root.imagePath : ""
        }
        IconText {
            anchors.centerIn: parent
            visible: root.glyph !== ""
            name: root.glyph
            textColor: root.textColor
            fontFamily: "Symbols Nerd Font"
            font.pixelSize: root.glyphSize
        }
        Text {
            anchors.centerIn: parent
            visible: root.label !== ""
            text: root.label
            color: root.textColor
            font.family: FontService.textFamily(text, FontService.family)
            font.pixelSize: root.glyphSize
            font.bold: root.bold
            renderType: Text.NativeRendering
        }
    }
}
