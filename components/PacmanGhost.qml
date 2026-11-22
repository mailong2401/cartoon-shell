import QtQuick
import qs.services
import "../utils/PixelSprites.js" as PixelSprites

// Same 7% silhouette padding and outline as PacmanSprite, at either raster size.
Item {
    id: root
    property real phase: 0
    property real lookX: 0
    property real lookY: 0
    property bool pixelStyle: IconThemeService.themeName === "pixel"
    property color bodyColor: "#e8e5ef"
    property color outlineColor: "#55515f"
    readonly property int skirtFrame: Math.floor(((phase % 1 + 1) % 1) * 4) % 2
    // Quantize tiny eye movements; idle ghosts need only occasional texture updates.
    readonly property real gazeX: Math.round(Math.max(-1, Math.min(1, lookX)) * 3) / 3
    readonly property real gazeY: Math.round(Math.max(-1, Math.min(1, lookY)) * 3) / 3

    implicitWidth: ScalerService.s(28)
    implicitHeight: implicitWidth
    onSkirtFrameChanged: drawing.requestPaint()
    onGazeXChanged: drawing.requestPaint()
    onGazeYChanged: drawing.requestPaint()
    onBodyColorChanged: drawing.requestPaint()
    onOutlineColorChanged: drawing.requestPaint()
    onPixelStyleChanged: drawing.requestPaint()

    Canvas {
        id: drawing
        anchors.centerIn: parent
        width: root.pixelStyle ? 16 : 64
        height: width
        scale: Math.min(root.width, root.height) / width
        smooth: !root.pixelStyle
        onCanvasSizeChanged: requestPaint()

        onPaint: {
            const ctx = getContext("2d");
            const size = width;
            const left = size * 0.07;
            const right = size * 0.93;
            const base = size * 0.90;
            const step = (right - left) / 3;
            const wave = size * (root.skirtFrame === 0 ? 0.055 : -0.055);
            ctx.clearRect(0, 0, size, size);
            if (root.pixelStyle) {
                PixelSprites.ghost(ctx, root.skirtFrame, root.gazeX, root.gazeY,
                    root.bodyColor, "#242521");
                return;
            }
            ctx.beginPath();
            ctx.moveTo(left, size * 0.5);
            ctx.arc(size / 2, size / 2, size * 0.43, Math.PI, Math.PI * 2, false);
            ctx.lineTo(right, base);
            for (let i = 0; i < 3; i++) {
                const start = right - i * step;
                ctx.quadraticCurveTo(start - step * 0.25, base + wave, start - step * 0.5, base);
                ctx.quadraticCurveTo(start - step * 0.75, base - wave, start - step, base);
            }
            ctx.closePath();
            ctx.fillStyle = root.bodyColor;
            ctx.fill();
            ctx.strokeStyle = root.outlineColor;
            ctx.lineWidth = root.pixelStyle ? 1 : 2.8;
            ctx.lineJoin = "round";
            ctx.stroke();

            for (const eyeX of [0.34, 0.66]) {
                ctx.beginPath();
                ctx.arc(size * eyeX, size * 0.43, size * 0.115, 0, Math.PI * 2, false);
                ctx.fillStyle = "#ffffff";
                ctx.fill();
                ctx.beginPath();
                ctx.arc(size * (eyeX + root.gazeX * 0.045), size * (0.43 + root.gazeY * 0.045),
                    size * 0.052, 0, Math.PI * 2, false);
                ctx.fillStyle = "#3c4055";
                ctx.fill();
            }
            ctx.beginPath();
            ctx.arc(size * 0.5, size * 0.65, size * 0.065, 0, Math.PI, false);
            ctx.strokeStyle = root.outlineColor;
            ctx.lineWidth = root.pixelStyle ? 1 : 2.5;
            ctx.stroke();
        }
    }
}
