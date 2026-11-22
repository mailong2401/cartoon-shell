import QtQuick
import qs.services

// A non-interactive overlay; the containing control keeps all input handling.
Item {
    id: root
    property bool sunken: false
    property bool active: StyleService.retro
    property color highlightColor: ThemeService.theme.retro?.highlight || "#ffffff"
    property color shadowColor: ThemeService.theme.retro?.shadow || "#85867e"
    property color darkColor: ThemeService.theme.retro?.dark || "#40423c"
    readonly property int line: StyleService.pixel
    anchors.fill: parent
    visible: active && width > 4 * line && height > 4 * line
    enabled: false
    z: 90

    Rectangle { anchors.fill: parent; color: "transparent"; border.width: root.line; border.color: root.darkColor }
    Rectangle {
        x: root.line; y: root.line
        width: Math.max(0, parent.width - 2 * root.line); height: root.line
        color: root.sunken ? root.shadowColor : root.highlightColor
    }
    Rectangle {
        x: root.line; y: root.line
        width: root.line; height: Math.max(0, parent.height - 2 * root.line)
        color: root.sunken ? root.shadowColor : root.highlightColor
    }
    Rectangle {
        x: root.line; y: parent.height - 2 * root.line
        width: Math.max(0, parent.width - 2 * root.line); height: root.line
        color: root.sunken ? root.highlightColor : root.shadowColor
    }
    Rectangle {
        x: parent.width - 2 * root.line; y: root.line
        width: root.line; height: Math.max(0, parent.height - 2 * root.line)
        color: root.sunken ? root.highlightColor : root.shadowColor
    }
}
