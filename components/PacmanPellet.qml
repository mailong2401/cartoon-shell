import QtQuick
import qs.services
import "../utils/PixelSprites.js" as PixelSprites

// A workspace-sized power pellet with a breathing halo.
Item {
    id: root
    property real phase: 0
    property bool eaten: false
    property bool hovered: false
    property real hoverAmount: hovered ? 1 : 0
    property bool pixelStyle: IconThemeService.themeName === "pixel"
    readonly property real pulse: (1 - Math.cos(phase * Math.PI * 2)) / 2

    implicitWidth: ScalerService.s(28)
    implicitHeight: implicitWidth
    onPulseChanged: pixelDrawing.requestPaint()
    onHoverAmountChanged: pixelDrawing.requestPaint()
    onPixelStyleChanged: pixelDrawing.requestPaint()
    opacity: eaten ? 0 : 1
    scale: eaten ? 0.18 : 1
    Behavior on opacity {
        enabled: targetValue < 1
        NumberAnimation { duration: 100 }
    }
    Behavior on scale {
        enabled: targetValue < 1
        NumberAnimation { duration: 160; easing.type: Easing.OutCubic }
    }

    Rectangle {
        visible: !root.pixelStyle
        anchors.centerIn: parent
        width: root.width * (0.76 + root.pulse * 0.12)
        height: width
        radius: width / 2
        color: "transparent"
        border.color: "#ffce50"
        border.width: ScalerService.s(1)
        opacity: 0.18 + root.pulse * 0.18 + root.hoverAmount * 0.16
        antialiasing: !root.pixelStyle
    }

    Rectangle {
        objectName: "empty-pellet-core"
        visible: !root.pixelStyle
        anchors.centerIn: parent
        width: root.width * (0.54 + root.pulse * 0.08 + root.hoverAmount * 0.025)
        height: width
        radius: width / 2
        color: "#ffce50"
        border.color: "#55515f"
        border.width: ScalerService.s(1)
        antialiasing: !root.pixelStyle

        Rectangle {
            x: parent.width * 0.23
            y: parent.height * 0.20
            width: parent.width * 0.18
            height: width
            radius: width / 2
            color: "#fff7d9"
            opacity: 0.8
            antialiasing: !root.pixelStyle
        }
    }

    Canvas {
        id: pixelDrawing
        anchors.centerIn: parent
        visible: root.pixelStyle
        width: 16
        height: 16
        scale: Math.min(root.width, root.height) / 16
        smooth: false
        onPaint: {
            const ctx = getContext("2d");
            ctx.clearRect(0, 0, 16, 16);
            PixelSprites.pellet(ctx, root.pulse, root.hoverAmount);
        }
    }
}
