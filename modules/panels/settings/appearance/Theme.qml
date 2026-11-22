import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "./theme" as Com
import qs.services
import qs.components

Item {
    ScrollView {
        id: scrollView
        anchors.fill: parent
        anchors.margins: ScalerService.s(12)
        clip: true
        contentWidth: availableWidth
        ScrollBar.horizontal.policy: ScrollBar.AlwaysOff

        ColumnLayout {
            width: scrollView.contentWidth
            spacing: ScalerService.s(8)
            HeaderSettings { name: lang.settings?.navigation?.theme || "Theme"; Layout.fillWidth: true }
            Com.RetroThemeSettings {}
            Com.ThemeSelection { Layout.fillWidth: true; visible: !StyleService.retro }
            Com.ListTheme { Layout.fillWidth: true; visible: !StyleService.retro }
        }
    }
}
