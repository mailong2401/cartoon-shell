import QtQuick
import qs.services
import qs.commons

Rectangle {
    id: root

    // Properties
    property string name: "undefined"
    property string size: "normal"
    property bool isBold: false
    property bool hovered: false
    property color textColor: theme.button.text
    property string fontFamily: FontService.family

    radius: StyleService.radius(8)
    RetroFrame { sunken: root.hovered }

    border.width: Settings.appearance.enableBorder ? ScalerService.s(1) : 0
    border.color: root.hovered ? theme.button.border_select : theme.button.border

    color: root.hovered ? theme.button.background_select : theme.button.background

    // Fixed size based on the size property (no hover effect)
    implicitWidth: iconText.width + ScalerService.s(5)
    implicitHeight: iconText.height

    Text {
        id: iconText
        anchors.centerIn: parent

        // Font configuration
        font.family: FontService.textFamily(text, root.fontFamily)
        font.hintingPreference: Font.PreferFullHinting
        renderType: Text.NativeRendering
        font.bold: root.isBold
        font.pixelSize: {
            switch (root.size) {
            case "xs":
                return FontService.pixelSize(16, root.fontFamily);
            case "small":
                return FontService.pixelSize(22, root.fontFamily);
            case "normal":
                return FontService.pixelSize(28, root.fontFamily);
            case "large":
                return FontService.pixelSize(52, root.fontFamily);
            case "xl":
                return FontService.pixelSize(64, root.fontFamily);
            default:
                return FontService.pixelSize(40, root.fontFamily);
            }
        }

        // Bind to root properties
        text: root.name
        color: root.hovered ? Qt.lighter(root.textColor, 1.2) : root.textColor

        // Smooth animation for color only
        Behavior on color {
            ColorAnimation {
                duration: 150
            }
        }
    }

    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor

        onExited: root.hovered = false

        onClicked: {
            root.clicked();
            SoundService.playSound("pick");
        }
        onWheel: event => {
            root.wheel(event);
        }
        onEntered: {
            SoundService.playSound("hover");
            root.hovered = true;
        }
    }

    signal wheel(var event)
    signal clicked
}
