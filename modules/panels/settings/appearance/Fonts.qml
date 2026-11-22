import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import qs.services
import qs.components
import qs.commons
import QtQuick.Controls.Basic
import Quickshell.Io

Item {
    id: root

    // Font list model
    ListModel {
        id: fontListModel
    }

    property bool isLoading: true
    property int highlightedIndex: 0

    // Process to get font list
    Process {
        id: fcListProcess
        command: ["bash", "-c", "fc-list : family | tr ',' '\\n' | sed 's/^[ \\t]*//' | grep -v '^Noto ' | sort -u"]

        stdout: StdioCollector {
            onStreamFinished: {
                var fonts = FontService.bundledFamilies.concat(this.text.trim().split('\n'));
                fontListModel.clear();
                var seen = [];

                for (var i = 0; i < fonts.length; i++) {
                    if (fonts[i].trim() !== "" && seen.indexOf(fonts[i].trim()) === -1) {
                        seen.push(fonts[i].trim());
                        fontListModel.append({
                            "name": fonts[i].trim()
                        });
                    }
                }

                isLoading = false;

                // Tìm và set current index sau khi load xong
                var currentIndex = findCurrentFontIndex();
                if (currentIndex !== -1) {
                    highlightedIndex = currentIndex;
                    fontCombo.currentIndex = currentIndex;
                } else if (fontListModel.count > 0) {
                    highlightedIndex = 0;
                    fontCombo.currentIndex = 0;
                }

            }
        }
    }

    function findCurrentFontIndex() {
        var currentFont = Settings.appearance.font || "Iosevka";

        for (var i = 0; i < fontListModel.count; i++) {
            if (fontListModel.get(i).name === currentFont) {
                return i;
            }
        }
        return -1;
    }

    function addFallbackFonts() {
        var fallbackFonts = FontService.bundledFamilies.concat(["Iosevka", "JetBrains Mono", "Noto Sans", "DejaVu Sans"]);

        for (var i = 0; i < fallbackFonts.length; i++) {
            fontListModel.append({
                "name": fallbackFonts[i]
            });
        }
        isLoading = false;
    }

    function refreshFontList() {
        isLoading = true;
        fontListModel.clear();
        fcListProcess.running = true;
    }

    Component.onCompleted: {
        refreshFontList();
    }

    ColumnLayout {
        width: parent.width
        spacing: ScalerService.s(20)

        // Title
        HeaderSettings {
            name: "Font Settings"
            Layout.fillWidth: true
        }

        Rectangle {
            Layout.fillWidth: true
            height: ScalerService.s(1)
            color: theme.primary.foreground
            opacity: 0.2
        }

        CustomRectangle {
            Layout.fillWidth: true
            implicitHeight: pixelFonts.implicitHeight + ScalerService.s(32)
            color: theme.primary.dim_background
            radius: StyleService.radius(8)

            ColumnLayout {
                id: pixelFonts
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.margins: ScalerService.s(16)
                spacing: ScalerService.s(10)
                CustomText {
                    Layout.fillWidth: true
                    name: "VT323 — Tiếng Việt rõ nét: Cài đặt, Âm lượng, Kết nối"
                    fontFamily: FontService.terminalFamily
                    size: "normal"
                    wrapMode: Text.WordWrap
                }
                CustomText {
                    Layout.fillWidth: true
                    name: "Pixelify Sans — Retro Desktop 0123456789"
                    fontFamily: FontService.displayFamily
                    size: "normal"
                    wrapMode: Text.WordWrap
                }
                CustomText {
                    Layout.fillWidth: true
                    name: Settings.general.lang === "vi"
                        ? "Đã kèm sẵn hai font pixel. Dùng VT323 để hiển thị đầy đủ dấu tiếng Việt."
                        : "Two pixel fonts are bundled. Use VT323 for full Vietnamese accents."
                    size: "small"
                    wrapMode: Text.WordWrap
                    textColor: theme.primary.dim_foreground
                }
            }
        }

        // Loading indicator
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: ScalerService.s(100)
            color: Qt.alpha(theme.primary.background, 0.5)
            radius: StyleService.radius(8)
            visible: isLoading

            ColumnLayout {
                anchors.centerIn: parent
                spacing: ScalerService.s(10)

                CustomText {
                    name: "Loading fonts..."
                    textColor: theme.primary.foreground
                    Layout.alignment: Qt.AlignHCenter
                    opacity: 0.7
                }
            }
        }

        // Simple ComboBox for fonts
        Rectangle {
            Layout.fillWidth: true
            implicitHeight: fontSettings.implicitHeight
            color: "transparent"
            visible: !isLoading

            ColumnLayout {
                id: fontSettings
                width: parent.width
                spacing: ScalerService.s(10)

                CustomText {
                    name: "Select Font"
                    textColor: theme.primary.foreground
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: ScalerService.s(10)

                    ComboBox {
                        id: fontCombo
                        Layout.fillWidth: true
                        model: fontListModel
                        textRole: "name"
                        font.family: FontService.family
                        currentIndex: highlightedIndex

                        onActivated: {
                            if (currentIndex >= 0 && currentIndex < fontListModel.count) {
                                root.highlightedIndex = currentIndex;
                                var selectedFont = fontListModel.get(currentIndex).name;
                                Settings.appearance.font = selectedFont;
                            }
                        }

                        background: Rectangle {
                            color: theme.button.background
                            border.color: theme.button.border
                            border.width: 1
                            radius: StyleService.radius(4)
                            RetroFrame { sunken: true }
                        }

                        delegate: ItemDelegate {
                            width: parent.width
                            highlighted: fontCombo.highlightedIndex === index

                            contentItem: CustomText {
                                name: model.name
                                font.family: model.name
                                textColor: highlighted ? theme.primary.foreground : theme.primary.dim_foreground
                                elide: Text.ElideRight
                                verticalAlignment: Text.AlignVCenter
                            }

                            background: Rectangle {
                                color: highlighted ? theme.button.background_select : "transparent"
                            }
                        }
                    }

                    SettingsIconButton {
                        name: "refresh"
                        text: LanguageService.translations.settings?.navigation?.refresh_fonts || "Refresh fonts"
                        onClicked: {
                            refreshFontList();
                        }
                    }
                }
            }
        }
    }
}
