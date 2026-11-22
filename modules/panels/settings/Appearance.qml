import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import qs.services
import qs.components
import "./appearance" as Com
import "./" as Bar

Item {
    id: root

    property int currentTab: 0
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

    ColumnLayout {
        anchors.fill: parent
        spacing: ScalerService.s(10)
        Bar.TopNavigationBar {
            animationProgress: root.animationProgress
            selectedIndex: root.currentTab
            indexCategory: 1
            onCurrentTab: function (index) {
                root.currentTab = index;
            }
        }

        StackLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            currentIndex: root.currentTab

            Loader {
                Layout.fillWidth: true
                Layout.fillHeight: true

                active: root.currentTab === 0

                sourceComponent: Com.Theme {}
            }
            Loader {
                Layout.fillWidth: true
                Layout.fillHeight: true

                active: root.currentTab === 1

                sourceComponent: Com.Panel {}
            }
            Loader {
                Layout.fillWidth: true
                Layout.fillHeight: true

                active: root.currentTab === 2

                sourceComponent: Com.ClockTime {}
            }
            Loader {
                Layout.fillWidth: true
                Layout.fillHeight: true

                active: root.currentTab === 3

                sourceComponent: Com.Fonts {}
            }

            Loader {
                Layout.fillWidth: true
                Layout.fillHeight: true

                active: root.currentTab === 4

                sourceComponent: Com.Icons {}
            }

            Loader {
                Layout.fillWidth: true
                Layout.fillHeight: true

                active: root.currentTab === 5

                sourceComponent: Com.Effects {}
            }

            // Tab 6: Dashboard
            ColumnLayout {
                width: parent.width
                spacing: ScalerService.s(20)

                Text {
                    text: lang?.appearance?.layout || "Layout"
                    color: theme.primary.foreground
                    font {
                        family: FontService.family
                        pixelSize: ScalerService.s(24)
                        bold: true
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    height: ScalerService.s(1)
                    color: theme.primary.foreground
                    opacity: 0.3
                }

                // Layout settings content
                Text {
                    text: "Layout settings content"
                    color: theme.primary.foreground
                    font.pixelSize: ScalerService.s(14)
                }
            }

            Loader {
                Layout.fillWidth: true
                Layout.fillHeight: true

                active: root.currentTab === 7

                sourceComponent: Com.Wallpapers {}
            }
        }
    }
}
