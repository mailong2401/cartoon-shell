import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import qs.commons
import qs.components
import qs.services

ColumnLayout {
    id: root
    Layout.fillWidth: true
    spacing: ScalerService.s(12)

    readonly property var translations: LanguageService.translations?.appearance || ({})
    readonly property var previewIcons: ["system/setting.png", "cpu/cpu.png", "wifi/wifi.png", "filebrowser/folder.png"]

    CustomText {
        name: root.translations.icon_theme_label || "Icon theme"
        size: "small"
        isBold: true
        Layout.fillWidth: true
    }

    CustomText {
        name: root.translations.icon_theme_description || "Change icons across the shell. Your choice is saved automatically."
        size: "xs"
        textColor: theme.primary.dim_foreground
        Layout.fillWidth: true
        wrapMode: Text.WordWrap
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: ScalerService.s(12)

        Repeater {
            model: [
                { value: "classic", title: root.translations.icon_theme_classic || "Original" },
                { value: "pixel", title: root.translations.icon_theme_pixel || "Pixel" }
            ]

            delegate: Button {
                id: card
                required property var modelData
                objectName: "icon-theme-" + modelData.value
                readonly property bool selected: IconThemeService.themeName === modelData.value
                Layout.fillWidth: true
                Layout.preferredHeight: ScalerService.s(116)
                text: modelData.title
                checkable: true
                checked: selected
                Accessible.name: modelData.title
                Accessible.description: root.translations.icon_theme_description || "Icon theme for the entire shell"

                onClicked: {
                    Settings.appearance.iconTheme = modelData.value;
                    SoundService.playSound("pick");
                }

                background: Rectangle {
                    radius: ScalerService.s(Settings.appearance.radius2)
                    color: card.selected || card.hovered ? theme.button.background_select : theme.button.background
                    border.width: card.selected || card.activeFocus ? ScalerService.s(2) : ScalerService.s(1)
                    border.color: card.selected || card.activeFocus ? theme.button.text : theme.button.border
                }

                contentItem: ColumnLayout {
                    spacing: ScalerService.s(8)

                    RowLayout {
                        Layout.alignment: Qt.AlignHCenter
                        spacing: ScalerService.s(8)
                        Repeater {
                            model: root.previewIcons
                            delegate: IconImage {
                                required property string modelData
                                path: modelData
                                iconTheme: card.modelData.value
                                size: "normal"
                            }
                        }
                    }

                    RowLayout {
                        Layout.alignment: Qt.AlignHCenter
                        spacing: ScalerService.s(6)

                        SettingsIcon {
                            name: "check"
                            size: "xs"
                            textColor: theme.button.text
                            opacity: card.selected ? 1 : 0
                        }
                        CustomText {
                            name: card.modelData.title
                            size: "small"
                            isBold: card.selected
                            textColor: theme.button.text
                        }
                    }
                }
            }
        }
    }
}
