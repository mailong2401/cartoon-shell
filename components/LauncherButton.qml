import QtQuick
import QtQuick.Controls
import QtQuick.Window
import qs.services

AbstractButton {
    id: root
    objectName: "launcher-button"

    property real iconSize: ScalerService.s(40)
    readonly property bool pixelStyle: IconThemeService.themeName === "pixel"
    readonly property bool panelOpen: VisibleService.launcher
    readonly property bool motionEnabled: visible && enabled && opacity > 0
        && (Window.window?.visible ?? false)
    readonly property bool idleAnimating: motionEnabled && !hovered && !down && !panelOpen
    property real idlePhase: 0
    property real emphasis: hovered || visualFocus ? 1 : (panelOpen ? 0.45 : 0)
    property real pressAmount: down ? 1 : 0
    property real clickProgress: 1
    readonly property real bounce: Math.sin(clickProgress * Math.PI)

    implicitWidth: iconSize
    implicitHeight: iconSize
    padding: 0
    hoverEnabled: true
    focusPolicy: Qt.StrongFocus
    Accessible.name: "Launcher"
    Accessible.description: "Open applications"
    Accessible.role: Accessible.Button
    Accessible.checkable: true
    Accessible.checked: panelOpen
    Accessible.onPressAction: root.clicked()

    HoverHandler { cursorShape: Qt.PointingHandCursor }

    Behavior on emphasis { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
    Behavior on pressAmount { NumberAnimation { duration: 75; easing.type: Easing.OutQuad } }

    NumberAnimation {
        target: root
        property: "idlePhase"
        from: 0
        to: 1
        duration: 3200
        loops: Animation.Infinite
        running: root.idleAnimating
    }
    NumberAnimation {
        id: clickAnimation
        target: root
        property: "clickProgress"
        from: 0
        to: 1
        duration: 420
        easing.type: Easing.OutCubic
    }
    onMotionEnabledChanged: {
        if (!motionEnabled) {
            clickAnimation.stop();
            clickProgress = 1;
        }
    }
    onClicked: {
        if (motionEnabled) clickAnimation.restart();
        SoundService.playSound("pick");
        VisibleService.togglePanel("launcher");
    }

    background: Rectangle {
        radius: root.pixelStyle ? 0 : width * 0.25
        color: "transparent"
        border.width: root.visualFocus ? ScalerService.s(1) : 0
        border.color: ThemeService.theme.button.border_select
    }

    contentItem: Item {
        // Feedback transforms only the artwork; the button's hit area stays fixed.
        Item {
            id: artwork
            anchors.centerIn: parent
            width: root.iconSize
            height: width
            rotation: Math.sin(root.clickProgress * Math.PI * 2) * 5
            transform: Scale {
                origin.x: artwork.width / 2
                origin.y: artwork.height / 2
                xScale: 1 + root.pressAmount * 0.08 + root.bounce * 0.09
                yScale: 1 - root.pressAmount * 0.16 + root.bounce * 0.09
            }

            Repeater {
                model: ["#7dc8d4", "#a6ce85", "#ff8f96", "#94baf7"]
                Item {
                    id: tile
                    required property int index
                    required property color modelData
                    objectName: "launcher-tile-" + index
                    readonly property int column: index % 2
                    readonly property int row: Math.floor(index / 2)
                    readonly property real wave: Math.sin((root.idlePhase + index * 0.22) * Math.PI * 2)
                    readonly property real drift: (1 - root.emphasis) * (root.panelOpen ? 0 : 1)
                    width: root.pixelStyle ? Math.round(root.iconSize * 0.36) : root.iconSize * 0.31
                    height: width
                    x: root.iconSize * (column === 0 ? 0.145 : 0.545)
                        + (column === 0 ? -1 : 1) * root.emphasis * root.iconSize * 0.025
                    y: root.iconSize * (row === 0 ? 0.125 : 0.525)
                        + (row === 0 ? -1 : 1) * root.emphasis * root.iconSize * 0.025
                        + wave * root.iconSize * 0.018 * drift
                    scale: 1 + root.emphasis * 0.06 + wave * 0.025 * drift
                    rotation: (index % 2 === 0 ? -1 : 1) * root.emphasis * 6
                    readonly property real corner: root.pixelStyle ? 0 : width * 0.38

                    Rectangle {
                        visible: !root.pixelStyle
                        x: ScalerService.s(0.5)
                        y: ScalerService.s(1.5)
                        width: tile.width
                        height: tile.height
                        radius: tile.corner
                        color: "#34313e"
                        opacity: 0.65
                    }
                    Rectangle {
                        anchors.fill: parent
                        radius: tile.corner
                        color: Qt.lighter(tile.modelData, 1 + root.emphasis * 0.12)
                        border.color: root.pixelStyle ? "#242521" : "#55515f"
                        border.width: root.pixelStyle ? Math.max(1, Math.round(ScalerService.s(2))) : ScalerService.s(1.2)
                        antialiasing: !root.pixelStyle

                        Rectangle {
                            visible: !root.pixelStyle
                            x: parent.width * 0.24
                            y: parent.height * 0.19
                            width: parent.width * 0.32
                            height: ScalerService.s(1.5)
                            radius: root.pixelStyle ? 0 : height / 2
                            color: "#ffffff"
                            opacity: 0.55
                        }
                    }
                }
            }
        }
    }
}
