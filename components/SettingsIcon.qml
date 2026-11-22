import QtQuick
import QtQuick.Layouts
import qs.commons
import qs.services
import "../utils/IconTheme.js" as IconTheme

// Give image and font styles the same box, padding and optical center.
Item {
    id: root

    property string name: ""
    property string path: ""
    property string size: "normal"
    property string iconTheme: IconThemeService.themeName
    property string iconStyle: Settings.appearance.styleIcons
    property color textColor: ThemeService.theme.primary.foreground
    readonly property bool useFont: iconTheme !== "pixel" && iconStyle === "icon"
    readonly property string pixelName: IconTheme.glyphName(name)
    readonly property string assetPath: iconTheme === "pixel" && pixelName
        ? "icons/pixel/" + pixelName + ".png" : (path || IconTheme.glyphAsset(name))
    readonly property real extent: ScalerService.s(size === "xs" ? 16
        : size === "small" ? 22 : size === "large" ? 40 : size === "xl" ? 50 : 32)

    implicitWidth: extent
    implicitHeight: extent
    Layout.preferredWidth: extent
    Layout.preferredHeight: extent
    Accessible.ignored: true

    ThemedIcon {
        anchors.fill: parent
        anchors.margins: root.iconTheme === "pixel" || root.size === "xs" ? 0 : ScalerService.s(2)
        visible: !root.useFont
        iconSource: root.assetPath ? Directories.assetsPath + "/" + root.assetPath : ""
        iconTheme: root.iconTheme
        rotation: root.path ? 0 : IconThemeService.glyphRotation(root.name)
    }

    IconText {
        anchors.fill: parent
        anchors.margins: root.size === "xs" ? 0 : ScalerService.s(2)
        visible: root.useFont
        name: root.name
        iconTheme: "classic"
        textColor: root.textColor
        font.pixelSize: Math.min(width, height)
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }
}
