import QtQuick
import QtQuick.Window
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import Quickshell.Wayland
import qs.services
import qs.commons
import qs.components

// Import các thành phần phụ trong cùng thư mục
import "../../../components/" as Components
import "./" as LauncherComponents

PanelWindow {
    id: root
    objectName: "launcherPanel"
    visible: VisibleService.launcher
    readonly property bool settingsExpanded: VisibleService.setting && VisibleService.fullsetting
    property real animationProgress: 0
    property real iconIdlePhase: 0
    readonly property bool iconMotionEnabled: visible && animationProgress > 0.8
    NumberAnimation {
        target: root
        property: "iconIdlePhase"
        from: 0
        to: 1
        duration: 5200
        loops: Animation.Infinite
        running: root.iconMotionEnabled
    }
    SequentialAnimation on animationProgress {
        running: true

        NumberAnimation {
            from: 0
            to: 1
            duration: 500
            easing.type: Easing.Linear
        }
    }

    implicitWidth: {
        if (VisibleService.setting) {
            return ScalerService.s(1000);
        } else {
            return ScalerService.s(600);
        }
    }
    implicitHeight: {
        if (VisibleService.setting) {
            return ScalerService.s(700);
        } else {
            return ScalerService.s(640);
        }
    }
    color: "transparent"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
    readonly property bool inputWindowActive: searchBox.Window.active

    signal confirmRequested(string action, string actionLabel)

    Behavior on width {
        NumberAnimation {
            duration: 60
        }
    }
    Behavior on height {
        NumberAnimation {
            duration: 60
        }
    }

    property bool settingsPanelVisible: false
    property bool rootVisible: true

    // Sửa hàm closePanel

    function togglePanel() {
        VisibleService.togglePanel("launcher");
    }

    function closePanel() {
        VisibleService.closeAllPanels();
    }

    anchors {
        // Xác định vị trí anchor dựa trên position của bar
        left: root.settingsExpanded || (Settings.bar.position === "left" || Settings.bar.position === "top" || Settings.bar.position === "bottom")
        right: root.settingsExpanded || Settings.bar.position === "right"
        top: root.settingsExpanded || (Settings.bar.position === "top" || Settings.bar.position === "left" || Settings.bar.position === "right")
        bottom: root.settingsExpanded || Settings.bar.position === "bottom"
    }

    margins {
        top: root.settingsExpanded || Settings.bar.position === "top" || Settings.bar.position === "left" || Settings.bar.position === "right" ? ScalerService.s(10) : 0
        bottom: root.settingsExpanded || Settings.bar.position === "bottom" ? ScalerService.s(10) : 0
        left: root.settingsExpanded || (Settings.bar.position === "left" || Settings.bar.position === "top" || Settings.bar.position === "bottom") ? ScalerService.s(10) : 0
        right: root.settingsExpanded || Settings.bar.position === "right" ? ScalerService.s(10) : 0
    }

    // Focus scope để quản lý focus
    Rectangle {
        anchors.top: Settings.bar.position === "top" ? parent.top : undefined
        anchors.left: Settings.bar.position !== "right" ? parent.left : undefined
        anchors.bottom: Settings.bar.position === "bottom" ? parent.bottom : undefined
        anchors.right: Settings.bar.position === "right" ? parent.right : undefined
        implicitWidth: root.animationProgress > 0 ? parent.width : 0
        implicitHeight: root.animationProgress > 0 ? parent.height : 0
        Behavior on implicitHeight {
            NumberAnimation {
                id: heightAnim
                duration: 500
                easing.type: Easing.OutCubic
            }
        }
        Behavior on implicitWidth {
            NumberAnimation {
                id: widthAnim
                duration: 500
                easing.type: Easing.OutCubic
            }
        }
        Loader {
            anchors.fill: parent

            active: !heightAnim.running && !widthAnim.running

            sourceComponent: FloatingCircles {
                circleColor: theme.button.text
                anchors.fill: parent
                circleCount: 4
            }
        }
        radius: ScalerService.s(Settings.appearance.radius1)
        RetroFrame {}
        color: theme.primary.background
        border.color: theme.button.border
        border.width: Settings.appearance.enableBorder ? StyleService.borderWidth(3) : 0

        ColumnLayout {
            anchors.fill: parent
            Item {
                Layout.fillWidth: true
                Layout.fillHeight: true
                RowLayout {
                    anchors.fill: parent
                    anchors.margins: {
                        if (root.settingsExpanded) {
                            return ScalerService.s(20); // Margin lớn hơn khi full screen
                        }
                        return ScalerService.s(16);
                    }
                    spacing: ScalerService.s(12)

                    LauncherComponents.Sidebar {
                        id: sidebar
                        iconIdlePhase: root.iconIdlePhase
                        iconMotionEnabled: root.iconMotionEnabled
                        visible: !(VisibleService.fullsetting && VisibleService.setting)
                        onConfirmRequested: (action, actionLabel) => {
                            root.confirmRequested(action, actionLabel);
                        }
                    }

                    Loader {
                        id: settingsPanelLoader
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        active: VisibleService.setting
                        source: "../settings/SettingsPanel.qml"
                        onLoaded: {
                            item.launcherPanel = root;
                            item.visible = Qt.binding(function () {
                                return VisibleService.setting;
                            });
                        }
                    }

                    ColumnLayout {
                        visible: !VisibleService.setting
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        spacing: ScalerService.s(10)

                        CustomText {
                            text: lang.system.application
                            isBold: true
                            Layout.alignment: Qt.AlignHCenter
                            size: "2xl"
                            opacity: root.animationProgress > 0.2 ? 1 : 0
                            Behavior on opacity {
                                NumberAnimation {
                                    duration: 200
                                }
                            }
                        }

                        LauncherComponents.LauncherSearch {
                            id: searchBox
                            iconIdlePhase: root.iconIdlePhase
                            iconMotionEnabled: root.iconMotionEnabled
                            onSearchChanged: text => launcherList.runSearch(text)
                            onAccepted: text => launcherList.runSearch(text)
                            opacity: root.animationProgress > 0.3 ? 1 : 0
                            Behavior on opacity {
                                NumberAnimation {
                                    duration: 200
                                }
                            }
                        }

                        LauncherComponents.LauncherList {
                            id: launcherList
                            iconIdlePhase: root.iconIdlePhase
                            iconMotionEnabled: root.iconMotionEnabled
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            opacity: root.animationProgress > 0.4 ? 1 : 0
                            animationProgress: root.animationProgress
                            Behavior on opacity {
                                NumberAnimation {
                                    duration: 200
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    // Khi panel trở nên visible, focus vào search field
    function updateSearchFocus() {
        if (visible && inputWindowActive && !VisibleService.setting) {
            searchBox.searchField.forceActiveFocus();
        } else {
            searchBox.searchField.focus = false;
        }
    }

    onInputWindowActiveChanged: { if (inputWindowActive) updateSearchFocus(); }
    onVisibleChanged: { if (!visible) searchBox.searchField.focus = false; }
    Connections {
        target: VisibleService
        function onSettingChanged() { root.updateSearchFocus(); }
    }

    Shortcut {
        sequence: "Escape"
        onActivated: {
            if (root.settingsExpanded) VisibleService.fullsetting = false;
            else VisibleService.togglePanel("launcher");
        }
    }

}
