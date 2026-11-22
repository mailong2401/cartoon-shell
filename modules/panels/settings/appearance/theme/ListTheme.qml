import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell.Io
import qs.commons
import qs.components
import qs.services

ColumnLayout {
    id: root
    Layout.fillWidth: true
    readonly property bool compact: width < ScalerService.s(650)
    spacing: ScalerService.s(8)
    property real animationProgress: 0

    SequentialAnimation on animationProgress {
        running: true

        NumberAnimation {
            from: 0
            to: 1
            duration: 500
            easing.type: Easing.Linear
        }
    }

    CustomText {
        text: Settings.general.lang === "vi" ? "Bảng màu Cartoon" : "Cartoon color palettes"
        color: theme.primary ? theme.primary.foreground : "#d8dee9"
        opacity: root.animationProgress > 0.1 ? 1 : 0
        size: "small"
        Behavior on opacity {
            NumberAnimation {
                duration: 200
            }
        }
        isBold: true
        Layout.alignment: Qt.AlignLeft
    }

    GridLayout {
        Layout.fillWidth: true
        columns: root.compact ? 4 : 3
        uniformCellWidths: true
        columnSpacing: ScalerService.s(10)  // Đã sửa từ: panelManager.fullsetting ? 15 : 10
        rowSpacing: ScalerService.s(10)  // Đã sửa từ: panelManager.fullsetting ? 15 : 10

        Repeater {
            model: [
                {
                    name: "Auto",
                    type: "matugen",
                    accent: "black"
                },
                {
                    name: "Macchiato",
                    type: "macchiato",
                    accent: "#24273a"
                },
                {
                    name: "Gruvbox",
                    type: "gruvbox",
                    accent: "#f5eee6"
                },
                {
                    name: "Tokyo Storm",
                    type: "tokyonightStorm",
                    accent: "#7aa2f7"
                },
                {
                    name: "Nord",
                    type: "nord",
                    accent: "#88c0d0"
                },
                {
                    name: "Dracula",
                    type: "dracula",
                    accent: "#BD93F9"
                },
                {
                    name: "One dark",
                    type: "one_dark",
                    accent: "#61AFEF"
                }
            ]

            delegate: Rectangle {
                id: themeDelegate
                Layout.fillWidth: true
                Layout.minimumWidth: 0
                Layout.preferredHeight: ScalerService.s(root.compact ? 40 : 60)
                radius: StyleService.radius(8)

                opacity: 0

                SequentialAnimation on opacity {
                    running: root.animationProgress > 0.6

                    PauseAnimation {
                        duration: index * 50
                    }

                    NumberAnimation {
                        to: 1
                        duration: 200
                        easing.type: Easing.OutCubic
                    }
                }
                color: Settings.appearance.theme === modal.type ? Qt.alpha(theme.button.text, 0.6) : (themeMouseArea.containsMouse ? Qt.alpha(theme.button.background_select, 0.6) : Qt.alpha(theme.button.background, 0.6))
                border.color: Settings.appearance.theme === modal.type ? Qt.alpha(theme.button.text, 0.6) : (themeMouseArea.containsPress ? Qt.alpha(theme.button.border_select, 0.6) : Qt.alpha(theme.button.border, 0.6))
                border.width: Settings.appearance.enableBorder ? ScalerService.s(2) : 0
                property var modal: ({
                        name: modelData.name,
                        type: modelData.type,
                        accent: modelData.accent
                    })

                MouseArea {
                    id: themeMouseArea
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        SoundService.playSound("pick");
                        if (Settings.appearance.theme !== modal.type) {
                            ThemeService.changeTheme(modal.type);
                        }
                    }
                }

                // ✔ checkmark theme đang active
                Rectangle {
                    visible: Settings.appearance.theme === modal.type
                    width: ScalerService.s(20)
                    height: ScalerService.s(20)
                    radius: StyleService.radius(10)
                    color: theme.button.text
                    anchors.top: parent.top
                    anchors.right: parent.right
                    anchors.margins: ScalerService.s(5)

                    SettingsIcon {
                        name: "check"
                        size: "xs"
                        textColor: theme.primary.background
                        anchors.centerIn: parent
                    }
                }

                RowLayout {
                    anchors.fill: parent
                    anchors.margins: ScalerService.s(root.compact ? 5 : 10)
                    spacing: ScalerService.s(root.compact ? 5 : 10)

                    Rectangle {
                        Layout.preferredWidth: ScalerService.s(root.compact ? 18 : 40)
                        Layout.preferredHeight: ScalerService.s(root.compact ? 24 : 40)
                        radius: StyleService.radius(6)
                        color: modal.accent
                    }

                    CustomText {
                        name: modal.name
                        color: theme.primary ? theme.primary.foreground : "#d8dee9"
                        wrapMode: Text.WordWrap
                        Layout.fillWidth: true
                        Layout.minimumWidth: 0
                        maximumLineCount: 2
                        elide: Text.ElideRight
                        horizontalAlignment: Text.AlignLeft
                        isBold: true
                        size: "xs"
                    }
                }
            }
        }
    }
}
