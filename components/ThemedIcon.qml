import QtQuick
import QtQuick.Window
import qs.services

// The common image renderer also handles desktop-provider and tray icons.
Image {
    id: root
    property url iconSource: ""
    property string iconTheme: IconThemeService.themeName
    property bool themeEnabled: true
    readonly property bool pixelStyle: themeEnabled && iconTheme === "pixel"
    readonly property url themedSource: themeEnabled ? IconThemeService.assetSource(iconSource, iconTheme) : iconSource
    property bool fallbackToOriginal: false
    // Stable size buckets avoid re-rasterizing SVGs during layout animations.
    readonly property int rasterSize: Math.min(512, Math.max(64,
        Math.pow(2, Math.ceil(Math.log2(Math.max(1, width, height) * (Screen.devicePixelRatio || 1))))))

    source: fallbackToOriginal ? iconSource : themedSource
    fillMode: Image.PreserveAspectFit
    // Pixel artwork fills the available box and keeps its hard outline.
    readonly property bool pixelArtwork: pixelStyle && !fallbackToOriginal
        && themedSource.toString().indexOf("/icons/pixel/") !== -1
    scale: pixelArtwork ? 1.1 : 1
    smooth: !pixelArtwork
    mipmap: false
    // Bound provider/SVG rasterization even when an icon has huge intrinsic dimensions.
    sourceSize: !themeEnabled ? Qt.size(0, 0)
        : pixelStyle && themedSource.toString() !== iconSource.toString() && !fallbackToOriginal
        ? Qt.size(64, 64)
        : Qt.size(rasterSize, rasterSize)

    onIconSourceChanged: fallbackToOriginal = false
    onThemedSourceChanged: fallbackToOriginal = false
    onStatusChanged: {
        if (status === Image.Error && source.toString() !== iconSource.toString())
            fallbackToOriginal = true;
    }
}
