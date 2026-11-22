import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import qs.services
import qs.components
import qs.commons
import Quickshell.Io
import "./icon/" as Com

Item {
    id: root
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
    ScrollView {
        id: scrollView
        anchors.fill: parent
        clip: true
        anchors.margins: ScalerService.s(20)
        contentWidth: availableWidth
        ScrollBar.horizontal.policy: ScrollBar.AlwaysOff

        ColumnLayout {
            id: mainLayout
            width: scrollView.availableWidth
            spacing: ScalerService.s(25)

            HeaderSettings {
                name: LanguageService.translations?.appearance?.icon_settings_title || "Icons Settings"
                Layout.fillWidth: true
            }
            Com.IconThemeSettings {}
            Com.StyleIconSettings {}
            Com.IconWorkspace {
                Layout.fillWidth: true
                animationProgress: root.animationProgress
            }
            Com.PanelSystemStats {}
        }
    }
}
