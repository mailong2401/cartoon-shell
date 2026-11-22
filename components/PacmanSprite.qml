import QtQuick
import qs.services
import "../utils/PixelSprites.js" as PixelSprites

// Draw the mouth itself so it can chomp without swapping or stretching images.
Item {
    id: root
    property real mouth: 0.32
    property int facing: 0 // right: 0, down: 90, left: 180, up: 270
    property bool pixelStyle: IconThemeService.themeName === "pixel"
    property color bodyColor: "#ffce50"
    property color outlineColor: "#55515f"

    implicitWidth: ScalerService.s(28)
    implicitHeight: implicitWidth

    onMouthChanged: drawing.requestPaint()
    onBodyColorChanged: drawing.requestPaint()
    onOutlineColorChanged: drawing.requestPaint()
    onPixelStyleChanged: drawing.requestPaint()

    Item {
        anchors.fill: parent
        rotation: root.facing === 90 ? 90 : root.facing === 270 ? -90 : 0
        transform: Scale {
            origin.x: root.width / 2
            xScale: root.facing === 180 ? -1 : 1
        }

        Canvas {
            id: drawing
            // Keep the drawing surface and its visible window the same size.
            // A larger virtual canvas is cropped rather than fitted to the item.
            anchors.centerIn: parent
            width: root.pixelStyle ? 16 : 64
            height: width
            scale: Math.min(root.width, root.height) / width
            smooth: !root.pixelStyle
            onCanvasSizeChanged: requestPaint()

            onPaint: {
                const ctx = getContext("2d");
                const size = canvasSize.width;
                const center = size / 2;
                const radius = size * 0.43;
                const angle = Math.max(0.04, Math.min(0.82, root.mouth));
                ctx.clearRect(0, 0, size, size);
                if (root.pixelStyle) {
                    PixelSprites.pacman(ctx, root.mouth, root.bodyColor, "#242521");
                    return;
                }
                ctx.beginPath();
                ctx.moveTo(center, center);
                ctx.arc(center, center, radius, angle, Math.PI * 2 - angle, false);
                ctx.closePath();
                ctx.fillStyle = root.bodyColor;
                ctx.fill();
                ctx.strokeStyle = root.outlineColor;
                ctx.lineWidth = root.pixelStyle ? 1 : 2.8;
                ctx.lineJoin = "round";
                ctx.stroke();

                ctx.beginPath();
                ctx.arc(center + radius * 0.13, center - radius * 0.56,
                    size * 0.045, 0, Math.PI * 2, false);
                ctx.fillStyle = root.outlineColor;
                ctx.fill();
            }
        }
    }
}
