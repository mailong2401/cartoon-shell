import QtQuick
import QtQuick.Controls
import qs.commons
import qs.services

AbstractButton {
    id: root
    property string name: ""

    implicitWidth: ScalerService.s(34)
    implicitHeight: ScalerService.s(34)
    padding: ScalerService.s(6)
    hoverEnabled: true
    Accessible.name: text
    ToolTip.visible: hovered && text !== ""
    ToolTip.text: text
    ToolTip.delay: 450

    contentItem: SettingsIcon {
        name: root.name
        size: "small"
        textColor: ThemeService.theme.button.text
    }

    background: Rectangle {
        radius: StyleService.radius(6)
        color: root.hovered || root.down ? ThemeService.theme.button.background_select : ThemeService.theme.button.background
        border.color: root.hovered || root.activeFocus ? ThemeService.theme.button.border_select : ThemeService.theme.button.border
        border.width: Settings.appearance.enableBorder || root.activeFocus ? StyleService.borderWidth(1) : 0
        RetroFrame { sunken: root.down }
    }

    onClicked: SoundService.playSound("pick")
}
