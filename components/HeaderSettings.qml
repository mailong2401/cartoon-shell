import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import qs.components
import qs.services
import qs.commons

RowLayout {
    property var name: ""
    property var theme: ThemeService.theme
    property string fontFamily: FontService.family

    Layout.fillWidth: true
    Text {
        renderType: Text.NativeRendering
        text: name
        color: theme.primary.foreground
        font {
            family: fontFamily
            pixelSize: ScalerService.s(24)
            bold: true
        }
        Layout.alignment: Qt.AlignLeft
    }
    Item {
        Layout.fillWidth: true
    }
}
