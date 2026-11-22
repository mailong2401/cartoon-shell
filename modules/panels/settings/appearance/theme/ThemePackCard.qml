import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import qs.commons
import qs.components
import qs.services

AbstractButton {
    id: root
    property string title: ""
    property string description: ""
    property bool compact: false
    property bool pixelPreview: false
    Layout.fillWidth: true
    Layout.preferredWidth: ScalerService.s(320)
    Layout.minimumWidth: 0
    implicitHeight: ScalerService.s(compact ? 140 : 240)
    Layout.preferredHeight: implicitHeight
    Layout.maximumHeight: implicitHeight
    hoverEnabled: true
    focusPolicy: Qt.StrongFocus
    Accessible.role: Accessible.RadioButton
    Accessible.name: title
    Accessible.description: description
    Accessible.checked: checked
    Accessible.onPressAction: clicked()
    padding: ScalerService.s(compact ? 8 : 14)
    ToolTip.visible: compact && (hovered || activeFocus)
    ToolTip.text: description
    ToolTip.delay: 450
    background: Rectangle {
        radius: StyleService.radius(14)
        color: root.hovered ? theme.button.background_select : theme.button.background
        border.color: root.checked || root.activeFocus ? theme.button.text : theme.button.border
        border.width: ScalerService.s(root.checked || root.activeFocus ? 3 : 1)
        RetroFrame { sunken: root.down }
    }
    contentItem: ColumnLayout {
        id: cardContent
        spacing: ScalerService.s(root.compact ? 6 : 12)
        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.minimumHeight: ScalerService.s(root.compact ? 70 : 100)
            radius: root.pixelPreview ? 0 : ScalerService.s(10)
            color: root.pixelPreview ? "#a1b6ab" : "#183341"
            // A live, code-drawn miniature of each theme, independent of the active pack.
            Rectangle {
                anchors.fill: parent
                anchors.margins: ScalerService.s(root.compact ? 6 : 14)
                radius: root.pixelPreview ? 0 : ScalerService.s(12)
                color: root.pixelPreview ? "#d4d0c8" : "#202c39"
                border.color: root.pixelPreview ? "#242521" : "#557886"
                border.width: ScalerService.s(2)
                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: ScalerService.s(root.compact ? 4 : 8)
                    spacing: ScalerService.s(root.compact ? 4 : 8)
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: ScalerService.s(22)
                        radius: root.pixelPreview ? 0 : ScalerService.s(5)
                        color: root.pixelPreview ? "#3159b9" : "#355365"
                        Text {
                            anchors.fill: parent
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                            fontSizeMode: Text.Fit
                            minimumPixelSize: ScalerService.s(8)
                            text: root.pixelPreview ? "Pixel Desktop" : "Cartoon Desktop"
                            color: "#ffffff"
                            font.family: root.pixelPreview ? FontService.terminalFamily : "ComicShannsMono Nerd Font"
                            font.pixelSize: ScalerService.s(root.pixelPreview ? 20 : 13)
                        }
                    }
                    RowLayout {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        spacing: ScalerService.s(10)
                        Rectangle {
                            Layout.preferredWidth: ScalerService.s(root.compact ? 28 : 50)
                            Layout.fillHeight: true
                            color: root.pixelPreview ? "#bcb8b0" : "#293e4c"
                            radius: root.pixelPreview ? 0 : ScalerService.s(6)
                            Column {
                                anchors.fill: parent
                                anchors.margins: ScalerService.s(6)
                                spacing: ScalerService.s(6)
                                Repeater {
                                    model: 3
                                    Rectangle {
                                        required property int index
                                        width: parent.width
                                        height: ScalerService.s(8)
                                        radius: root.pixelPreview ? 0 : ScalerService.s(4)
                                        color: index === 0 ? (root.pixelPreview ? "#3159b9" : "#78c5e7") : (root.pixelPreview ? "#99978f" : "#557886")
                                    }
                                }
                            }
                        }
                        RowLayout {
                            Layout.fillWidth: true
                            Layout.alignment: Qt.AlignVCenter
                            Repeater {
                                model: ["filebrowser/folder.png", "system/setting.png", "settings/clock.png"]
                                Item {
                                    required property string modelData
                                    Layout.fillWidth: true
                                    Layout.fillHeight: true
                                    implicitHeight: ScalerService.s(48)
                                    IconImage {
                                        anchors.centerIn: parent
                                        width: Math.max(0, Math.min(ScalerService.s(40), parent.width, parent.height))
                                        height: width
                                        path: parent.modelData
                                        iconTheme: root.pixelPreview ? "pixel" : "classic"
                                        size: "large"
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
        RowLayout {
            Layout.fillWidth: true
            CustomText {
                name: root.title
                size: root.compact ? "xs" : "small"
                isBold: true
                Layout.fillWidth: true
                elide: Text.ElideRight
            }
            Rectangle {
                objectName: "theme-pack-check"
                visible: root.checked
                implicitWidth: ScalerService.s(root.compact ? 20 : 26)
                implicitHeight: implicitWidth
                radius: StyleService.radius(13)
                color: theme.button.text
                Text {
                    anchors.centerIn: parent
                    text: "✓"
                    color: theme.primary.background
                    font.pixelSize: ScalerService.s(18)
                    font.bold: true
                }
            }
        }
        CustomText {
            Layout.fillWidth: true
            visible: !root.compact
            name: root.description
            size: root.compact ? "xs" : "small"
            wrapMode: Text.WordWrap
            maximumLineCount: 2
            elide: Text.ElideRight
            textColor: theme.primary.dim_foreground
        }
    }
}
