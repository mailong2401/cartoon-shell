import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell.Io
import qs.services
import qs.components
import qs.commons

Rectangle {
    id: root
    Layout.preferredWidth: ScalerService.s(210)
    property real animationProgress: 0
    property real iconIdlePhase: 0
    property bool iconMotionEnabled: true

    SequentialAnimation on animationProgress {
        running: true

        NumberAnimation {
            from: 0
            to: 1
            duration: 700
            easing.type: Easing.Linear
        }
    }
    Layout.fillHeight: true
    color: Qt.alpha(theme.primary.dim_background, 0.6)
    border.color: theme.button.border
    radius: ScalerService.s(Settings.appearance.radius2)
    border.width: Settings.appearance.enableBorder ? ScalerService.s(2) : 0

    signal confirmRequested(string action, string actionLabel)

    function showConfirmDialog(action, actionLabel) {
        // Emit signal để parent components xử lý
        confirmRequested(action, actionLabel);
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: ScalerService.s(12)
        spacing: ScalerService.s(10)

        // Tiêu đề Menu
        Item {
            Layout.fillWidth: true
            Layout.preferredHeight: ScalerService.s(60)
            CustomRectangle {
                id: launcherButton
                objectName: "launcher-sidebar-launcher"
                anchors.centerIn: parent
                implicitWidth: root.animationProgress > 0.1 ? parent.width : 0
                implicitHeight: root.animationProgress > 0.1 ? parent.height : 0
                color: mouseAreaLauncher.containsMouse ? Qt.alpha(theme.button.background_select, 0.6) : Qt.alpha(theme.button.background, 0.6)
                border.color: mouseAreaLauncher.containsPress ? theme.button.border_select : theme.button.border
                border.width: Settings.appearance.enableBorder ? ScalerService.s(1) : 0
                radius: ScalerService.s(Settings.appearance.radius3)

                RowLayout {
                    anchors.fill: parent
                    anchors.margins: ScalerService.s(8)

                    LauncherPanelIcon {
                        id: launcherIcon
                        objectName: "launcher-sidebar-icon-launcher"
                        Layout.preferredWidth: ScalerService.s(32)
                        Layout.preferredHeight: ScalerService.s(32)
                        path: "launcher/dashboard.png"
                        name: "apps"
                        idlePhase: root.iconIdlePhase
                        idleIndex: 0
                        animationsEnabled: root.iconMotionEnabled
                        hovered: mouseAreaLauncher.containsMouse
                        pressed: mouseAreaLauncher.pressed
                        pointerX: mouseAreaLauncher.containsMouse ? (mouseAreaLauncher.mouseX / mouseAreaLauncher.width - 0.5) * 2 : 0
                        opacity: root.animationProgress > 0.2 ? 1 : 0
                    }

                    CustomText {
                        opacity: root.animationProgress > 0.2 ? 1 : 0
                        text: lang.system.application
                        scale: mouseAreaLauncher.containsMouse ? 1.05 : 1.0
                        textColor: mouseAreaLauncher.containsMouse ? theme.primary.bright_foreground : theme.primary.foreground
                        isBold: mouseAreaLauncher.containsMouse
                        size: "small"
                    }

                    Item {
                        Layout.fillWidth: true
                    }

                    // Indicator khi selected
                    Rectangle {
                        Layout.preferredWidth: ScalerService.s(4)
                        Layout.preferredHeight: ScalerService.s(20)
                        radius: StyleService.radius(2)
                        color: theme.normal.green
                        visible: false // Sẽ được điều khiển bởi trạng thái selected
                        opacity: mouseAreaLauncher.containsMouse ? 1.0 : 0.8

                        scale: false ? 1.0 : 0.0 // Thay false bằng điều kiện selected thực tế
                        Behavior on scale {
                            NumberAnimation {
                                duration: 300
                                easing.type: Easing.OutBack
                            }
                        }
                        Behavior on opacity {
                            NumberAnimation {
                                duration: 200
                            }
                        }
                    }
                }

                MouseArea {
                    id: mouseAreaLauncher
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        launcherIcon.playClick();
                        SoundService.playSound("pick");
                        VisibleService.togglePanel("listLauncher");
                    }
                    onEntered: {
                        SoundService.playSound("hover");
                    }
                }
            }
        }

        // Cài đặt
        Item {
            Layout.fillWidth: true
            Layout.preferredHeight: ScalerService.s(60)
            CustomRectangle {
                id: settingsButton
                objectName: "launcher-sidebar-settings"
                implicitWidth: root.animationProgress > 0.2 ? parent.width : 0
                implicitHeight: root.animationProgress > 0.2 ? parent.height : 0
                anchors.centerIn: parent
                border.width: Settings.appearance.enableBorder ? ScalerService.s(1) : 0
                radius: ScalerService.s(Settings.appearance.radius3)
                color: mouseAreaSettings.containsMouse ? Qt.alpha(theme.button.background_select, 0.6) : Qt.alpha(theme.button.background, 0.6)
                border.color: mouseAreaSettings.containsPress ? theme.button.border_select : theme.button.border


                RowLayout {
                    anchors.fill: parent
                    anchors.margins: ScalerService.s(8)

                    LauncherPanelIcon {
                        id: settingsIcon
                        objectName: "launcher-sidebar-icon-settings"
                        Layout.preferredWidth: ScalerService.s(32)
                        Layout.preferredHeight: ScalerService.s(32)
                        path: "system/setting.png"
                        name: "settings"
                        idlePhase: root.iconIdlePhase
                        idleIndex: 1
                        animationsEnabled: root.iconMotionEnabled
                        hovered: mouseAreaSettings.containsMouse
                        pressed: mouseAreaSettings.pressed
                        pointerX: mouseAreaSettings.containsMouse ? (mouseAreaSettings.mouseX / mouseAreaSettings.width - 0.5) * 2 : 0
                        opacity: root.animationProgress > 0.3 ? 1 : 0
                    }

                    CustomText {
                        text: lang.settings.title
                        textColor: mouseAreaSettings.containsMouse ? theme.primary.bright_foreground : theme.primary.foreground
                        isBold: mouseAreaSettings.containsMouse
                        size: "small"
                        scale: mouseAreaSettings.containsMouse ? 1.05 : 1.0
                        opacity: root.animationProgress > 0.3 ? 1 : 0
                    }

                    Item {
                        Layout.fillWidth: true
                    }

                    // Indicator khi selected
                    Rectangle {
                        Layout.preferredWidth: ScalerService.s(4)
                        Layout.preferredHeight: ScalerService.s(20)
                        radius: StyleService.radius(2)
                        color: theme.normal.blue
                        visible: false // Sẽ được điều khiển bởi trạng thái selected
                        opacity: mouseAreaSettings.containsMouse ? 1.0 : 0.8

                        scale: false ? 1.0 : 0.0 // Thay false bằng điều kiện selected thực tế
                        Behavior on scale {
                            NumberAnimation {
                                duration: 300
                                easing.type: Easing.OutBack
                            }
                        }
                        Behavior on opacity {
                            NumberAnimation {
                                duration: 200
                            }
                        }
                    }
                }

                MouseArea {
                    id: mouseAreaSettings
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        settingsIcon.playClick();
                        SoundService.playSound("pick");
                        VisibleService.togglePanel("setting");
                    }
                    onEntered: {
                        SoundService.playSound("hover");
                    }
                }
            }
        }

        // Chế độ ngủ - Sửa theo chuẩn CustomRectangle
        Item {
            Layout.fillWidth: true
            Layout.preferredHeight: ScalerService.s(60)
            CustomRectangle {
                id: sleepButton
                objectName: "launcher-sidebar-sleep"
                anchors.centerIn: parent
                implicitWidth: root.animationProgress > 0.3 ? parent.width : 0
                implicitHeight: root.animationProgress > 0.3 ? parent.height : 0
                color: mouseAreaSleep.containsMouse ? Qt.alpha(theme.button.background_select, 0.6) : Qt.alpha(theme.button.background, 0.6)
                border.color: mouseAreaSleep.containsPress ? theme.button.border_select : theme.button.border
                border.width: Settings.appearance.enableBorder ? ScalerService.s(1) : 0
                radius: ScalerService.s(Settings.appearance.radius3)

                RowLayout {
                    anchors.fill: parent
                    anchors.margins: ScalerService.s(8)

                    LauncherPanelIcon {
                        id: sleepIcon
                        objectName: "launcher-sidebar-icon-sleep"
                        Layout.preferredWidth: ScalerService.s(32)
                        Layout.preferredHeight: ScalerService.s(32)
                        path: "system/sys-sleep.png"
                        name: "moon_stars"
                        idlePhase: root.iconIdlePhase
                        idleIndex: 2
                        animationsEnabled: root.iconMotionEnabled
                        hovered: mouseAreaSleep.containsMouse
                        pressed: mouseAreaSleep.pressed
                        pointerX: mouseAreaSleep.containsMouse ? (mouseAreaSleep.mouseX / mouseAreaSleep.width - 0.5) * 2 : 0
                        opacity: root.animationProgress > 0.4 ? 1 : 0
                    }

                    CustomText {
                        text: lang.system.sleep
                        textColor: mouseAreaSleep.containsMouse ? theme.primary.bright_foreground : theme.primary.foreground
                        isBold: mouseAreaSleep.containsMouse
                        size: "small"
                        opacity: root.animationProgress > 0.4 ? 1 : 0
                        scale: mouseAreaSleep.containsMouse ? 1.05 : 1.0
                    }

                    Item {
                        Layout.fillWidth: true
                    }

                    Rectangle {
                        Layout.preferredWidth: ScalerService.s(4)
                        Layout.preferredHeight: ScalerService.s(20)
                        radius: StyleService.radius(2)
                        color: theme.normal.blue
                        visible: false
                        opacity: mouseAreaSleep.containsMouse ? 1.0 : 0.8
                        scale: false ? 1.0 : 0.0
                        Behavior on scale {
                            NumberAnimation {
                                duration: 300
                                easing.type: Easing.OutBack
                            }
                        }
                        Behavior on opacity {
                            NumberAnimation {
                                duration: 200
                            }
                        }
                    }
                }

                MouseArea {
                    id: mouseAreaSleep
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        sleepIcon.playClick();
                        SoundService.playSound("pick");
                        showConfirmDialog("sleep", lang?.confirm?.sleep || "chuyển sang chế độ ngủ");
                    }
                    onEntered: {
                        SoundService.playSound("hover");
                    }
                }
            }
        }

        // Khóa màn hình - Sửa theo chuẩn CustomRectangle
        Item {
            Layout.fillWidth: true
            Layout.preferredHeight: ScalerService.s(60)
            CustomRectangle {
                id: lockButton
                objectName: "launcher-sidebar-lock"
                anchors.centerIn: parent
                implicitWidth: root.animationProgress > 0.4 ? parent.width : 0
                implicitHeight: root.animationProgress > 0.4 ? parent.height : 0
                color: mouseAreaLock.containsMouse ? Qt.alpha(theme.button.background_select, 0.6) : Qt.alpha(theme.button.background, 0.6)
                border.color: mouseAreaLock.containsPress ? theme.button.border_select : theme.button.border
                border.width: Settings.appearance.enableBorder ? ScalerService.s(1) : 0
                radius: ScalerService.s(Settings.appearance.radius3)

                RowLayout {
                    anchors.fill: parent
                    anchors.margins: ScalerService.s(8)

                    LauncherPanelIcon {
                        id: lockIcon
                        objectName: "launcher-sidebar-icon-lock"
                        Layout.preferredWidth: ScalerService.s(32)
                        Layout.preferredHeight: ScalerService.s(32)
                        path: "system/sys-lock.png"
                        name: "lock_clock"
                        idlePhase: root.iconIdlePhase
                        idleIndex: 3
                        animationsEnabled: root.iconMotionEnabled
                        hovered: mouseAreaLock.containsMouse
                        pressed: mouseAreaLock.pressed
                        pointerX: mouseAreaLock.containsMouse ? (mouseAreaLock.mouseX / mouseAreaLock.width - 0.5) * 2 : 0
                        opacity: root.animationProgress > 0.5 ? 1 : 0
                    }

                    CustomText {
                        text: lang.system.lock
                        textColor: mouseAreaLock.containsMouse ? theme.primary.bright_foreground : theme.primary.foreground
                        isBold: mouseAreaLock.containsMouse
                        size: "small"
                        scale: mouseAreaLock.containsMouse ? 1.05 : 1.0
                        opacity: root.animationProgress > 0.5 ? 1 : 0
                    }

                    Item {
                        Layout.fillWidth: true
                    }

                    Rectangle {
                        Layout.preferredWidth: ScalerService.s(4)
                        Layout.preferredHeight: ScalerService.s(20)
                        radius: StyleService.radius(2)
                        color: theme.normal.blue
                        visible: false
                        opacity: mouseAreaLock.containsMouse ? 1.0 : 0.8
                        scale: false ? 1.0 : 0.0
                        Behavior on scale {
                            NumberAnimation {
                                duration: 300
                                easing.type: Easing.OutBack
                            }
                        }
                        Behavior on opacity {
                            NumberAnimation {
                                duration: 200
                            }
                        }
                    }
                }

                MouseArea {
                    id: mouseAreaLock
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        lockIcon.playClick();
                        SoundService.playSound("pick");
                        showConfirmDialog("lock", lang?.confirm?.lock || "khóa màn hình");
                    }
                    onEntered: {
                        SoundService.playSound("hover");
                    }
                }
            }
        }

        // Đăng xuất - Sửa theo chuẩn CustomRectangle
        Item {
            Layout.fillWidth: true
            Layout.preferredHeight: ScalerService.s(60)
            CustomRectangle {
                id: logoutButton
                objectName: "launcher-sidebar-logout"
                anchors.centerIn: parent
                implicitWidth: root.animationProgress > 0.5 ? parent.width : 0
                implicitHeight: root.animationProgress > 0.5 ? parent.height : 0
                color: mouseAreaLogout.containsMouse ? Qt.alpha(theme.button.background_select, 0.6) : Qt.alpha(theme.button.background, 0.6)
                border.color: mouseAreaLogout.containsPress ? theme.button.border_select : theme.button.border
                border.width: Settings.appearance.enableBorder ? ScalerService.s(1) : 0
                radius: ScalerService.s(Settings.appearance.radius3)

                RowLayout {
                    anchors.fill: parent
                    anchors.margins: ScalerService.s(8)

                    LauncherPanelIcon {
                        id: logoutIcon
                        objectName: "launcher-sidebar-icon-logout"
                        Layout.preferredWidth: ScalerService.s(32)
                        Layout.preferredHeight: ScalerService.s(32)
                        path: "system/sys-exit.png"
                        name: "logout"
                        idlePhase: root.iconIdlePhase
                        idleIndex: 4
                        animationsEnabled: root.iconMotionEnabled
                        hovered: mouseAreaLogout.containsMouse
                        pressed: mouseAreaLogout.pressed
                        pointerX: mouseAreaLogout.containsMouse ? (mouseAreaLogout.mouseX / mouseAreaLogout.width - 0.5) * 2 : 0
                        opacity: root.animationProgress > 0.6 ? 1 : 0
                    }

                    CustomText {
                        text: lang.system.logout
                        textColor: mouseAreaLogout.containsMouse ? theme.primary.bright_foreground : theme.primary.foreground
                        isBold: mouseAreaLogout.containsMouse
                        size: "small"
                        scale: mouseAreaLogout.containsMouse ? 1.05 : 1.0
                        opacity: root.animationProgress > 0.6 ? 1 : 0
                    }

                    Item {
                        Layout.fillWidth: true
                    }

                    Rectangle {
                        Layout.preferredWidth: ScalerService.s(4)
                        Layout.preferredHeight: ScalerService.s(20)
                        radius: StyleService.radius(2)
                        color: theme.normal.blue
                        visible: false
                        opacity: mouseAreaLogout.containsMouse ? 1.0 : 0.8
                        scale: false ? 1.0 : 0.0
                        Behavior on scale {
                            NumberAnimation {
                                duration: 300
                                easing.type: Easing.OutBack
                            }
                        }
                        Behavior on opacity {
                            NumberAnimation {
                                duration: 200
                            }
                        }
                    }
                }

                MouseArea {
                    id: mouseAreaLogout
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        logoutIcon.playClick();
                        SoundService.playSound("pick");
                        showConfirmDialog("logout", lang?.confirm?.logout || "đăng xuất");
                    }
                    onEntered: {
                        SoundService.playSound("hover");
                    }
                }
            }
        }

        // Khởi động lại - Sửa theo chuẩn CustomRectangle
        Item {
            Layout.fillWidth: true
            Layout.preferredHeight: ScalerService.s(60)
            CustomRectangle {
                id: restartButton
                objectName: "launcher-sidebar-restart"
                anchors.centerIn: parent
                implicitWidth: root.animationProgress > 0.6 ? parent.width : 0
                implicitHeight: root.animationProgress > 0.6 ? parent.height : 0
                color: mouseAreaRestart.containsMouse ? Qt.alpha(theme.button.background_select, 0.6) : Qt.alpha(theme.button.background, 0.6)
                border.color: mouseAreaRestart.containsPress ? theme.button.border_select : theme.button.border
                border.width: Settings.appearance.enableBorder ? ScalerService.s(1) : 0
                radius: ScalerService.s(Settings.appearance.radius3)

                RowLayout {
                    anchors.fill: parent
                    anchors.margins: ScalerService.s(8)

                    LauncherPanelIcon {
                        id: restartIcon
                        objectName: "launcher-sidebar-icon-restart"
                        Layout.preferredWidth: ScalerService.s(32)
                        Layout.preferredHeight: ScalerService.s(32)
                        path: "system/sys-reboot.png"
                        name: "refresh"
                        idlePhase: root.iconIdlePhase
                        idleIndex: 5
                        animationsEnabled: root.iconMotionEnabled
                        hovered: mouseAreaRestart.containsMouse
                        pressed: mouseAreaRestart.pressed
                        pointerX: mouseAreaRestart.containsMouse ? (mouseAreaRestart.mouseX / mouseAreaRestart.width - 0.5) * 2 : 0
                        opacity: root.animationProgress > 0.7 ? 1 : 0
                    }

                    CustomText {
                        text: lang.system.restart
                        textColor: mouseAreaRestart.containsMouse ? theme.primary.bright_foreground : theme.primary.foreground
                        isBold: mouseAreaRestart.containsMouse
                        size: "small"
                        scale: mouseAreaRestart.containsMouse ? 1.05 : 1.0
                        opacity: root.animationProgress > 0.7 ? 1 : 0
                    }

                    Item {
                        Layout.fillWidth: true
                    }

                    Rectangle {
                        Layout.preferredWidth: ScalerService.s(4)
                        Layout.preferredHeight: ScalerService.s(20)
                        radius: StyleService.radius(2)
                        color: theme.normal.blue
                        visible: false
                        opacity: mouseAreaRestart.containsMouse ? 1.0 : 0.8
                        scale: false ? 1.0 : 0.0
                        Behavior on scale {
                            NumberAnimation {
                                duration: 300
                                easing.type: Easing.OutBack
                            }
                        }
                        Behavior on opacity {
                            NumberAnimation {
                                duration: 200
                            }
                        }
                    }
                }

                MouseArea {
                    id: mouseAreaRestart
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        restartIcon.playClick();
                        SoundService.playSound("pick");
                        showConfirmDialog("restart", lang?.confirm?.restart || "khởi động lại");
                    }
                    onEntered: {
                        SoundService.playSound("hover");
                    }
                }
            }
        }

        // Tắt máy - Sửa theo chuẩn CustomRectangle
        Item {
            Layout.fillWidth: true
            Layout.preferredHeight: ScalerService.s(60)
            CustomRectangle {
                id: shutdownButton
                objectName: "launcher-sidebar-shutdown"
                anchors.centerIn: parent
                implicitWidth: root.animationProgress > 0.7 ? parent.width : 0
                implicitHeight: root.animationProgress > 0.7 ? parent.height : 0
                color: mouseAreaShutdown.containsMouse ? Qt.alpha(theme.button.background_select, 0.6) : Qt.alpha(theme.button.background, 0.6)
                border.color: mouseAreaShutdown.containsPress ? theme.button.border_select : theme.button.border
                border.width: Settings.appearance.enableBorder ? ScalerService.s(1) : 0
                radius: ScalerService.s(Settings.appearance.radius3)

                RowLayout {
                    anchors.fill: parent
                    anchors.margins: ScalerService.s(8)

                    LauncherPanelIcon {
                        id: shutdownIcon
                        objectName: "launcher-sidebar-icon-shutdown"
                        Layout.preferredWidth: ScalerService.s(32)
                        Layout.preferredHeight: ScalerService.s(32)
                        path: "system/poweroff.png"
                        name: "power_settings_new"
                        idlePhase: root.iconIdlePhase
                        idleIndex: 6
                        animationsEnabled: root.iconMotionEnabled
                        hovered: mouseAreaShutdown.containsMouse
                        pressed: mouseAreaShutdown.pressed
                        pointerX: mouseAreaShutdown.containsMouse ? (mouseAreaShutdown.mouseX / mouseAreaShutdown.width - 0.5) * 2 : 0
                        opacity: root.animationProgress > 0.8 ? 1 : 0
                    }

                    CustomText {
                        text: lang.system.shutdown
                        textColor: mouseAreaShutdown.containsMouse ? theme.primary.bright_foreground : theme.primary.foreground
                        isBold: mouseAreaShutdown.containsMouse
                        size: "small"
                        scale: mouseAreaShutdown.containsMouse ? 1.05 : 1.0
                        opacity: root.animationProgress > 0.8 ? 1 : 0
                    }

                    Item {
                        Layout.fillWidth: true
                    }

                    Rectangle {
                        Layout.preferredWidth: ScalerService.s(4)
                        Layout.preferredHeight: ScalerService.s(20)
                        radius: StyleService.radius(2)
                        color: theme.normal.blue
                        visible: false
                        opacity: mouseAreaShutdown.containsMouse ? 1.0 : 0.8
                        scale: false ? 1.0 : 0.0
                        Behavior on scale {
                            NumberAnimation {
                                duration: 300
                                easing.type: Easing.OutBack
                            }
                        }
                        Behavior on opacity {
                            NumberAnimation {
                                duration: 200
                            }
                        }
                    }
                }

                MouseArea {
                    id: mouseAreaShutdown
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        shutdownIcon.playClick();
                        SoundService.playSound("pick");
                        showConfirmDialog("shutdown", lang?.confirm?.shutdown || "tắt máy");
                    }
                    onEntered: {
                        SoundService.playSound("hover");
                    }
                }
            }
        }

        Item {
            Layout.fillHeight: true
        }
    }
}
