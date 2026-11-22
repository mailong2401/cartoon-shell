import QtQuick
import qs.services

Text {
    id: root
    property string name: "undefined"
    property string iconTheme: IconThemeService.themeName
    readonly property string pixelSource: IconThemeService.glyphSource(name, iconTheme)

    // xs | small | normal | large | xl
    property string size: "normal"

    property color textColor: theme.primary.foreground
    property string fontFamily: "Material Symbols Rounded"
    font.variableAxes: {
        "FILL": 1
    }
    renderType: Text.NativeRendering

    text: pixelSource ? "\u25a0" : name
    color: pixelSource ? "transparent" : textColor

    // Unmapped glyphs retain native rendering instead of coarse pixelation.

    ThemedIcon {
        anchors.centerIn: parent
        width: root.font.pixelSize
        height: width
        iconSource: root.pixelSource
        iconTheme: root.iconTheme
        visible: root.pixelSource !== ""
        rotation: IconThemeService.glyphRotation(root.name)
        fillMode: Image.PreserveAspectFit
    }

    font.family: fontFamily
    Behavior on opacity {
        NumberAnimation {
            duration: 200
        }
    }

    font.pixelSize: {
        switch (size) {
        case "xs":
            return ScalerService.s(16);
        case "small":
            return ScalerService.s(22);
        case "normal":
            return ScalerService.s(32);
        case "large":
            return ScalerService.s(38);
        case "xl":
            return ScalerService.s(64);
        default:
            return ScalerService.s(40);
        }
    }
}
