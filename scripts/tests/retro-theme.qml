import QtQuick
import QtQuick.Window
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import qs.commons
import qs.components
import qs.services
import qs.modules.panels.settings.appearance.theme as ThemeSettings
import qs.modules.panels.settings.appearance as Appearance

ShellRoot {
    id: test
    property var theme: ThemeService.theme
    property int stage: 0
    property int ticks: 0
    property bool failed: false
    property bool restoring: Quickshell.env("RETRO_THEME_EXPECT") === "restore"

    function check(condition, message) {
        if (!condition) {
            failed = true;
            console.error("RETRO_THEME_FAIL: " + message);
        }
    }

    function find(item, name) {
        if (item.objectName === name) return item;
        for (const child of item.children || []) {
            const result = find(child, name);
            if (result) return result;
        }
        return null;
    }

    function checkPrevious() {
        check(test.find(selector, "restore-retro-theme").checked && !test.find(selector, "apply-retro-theme").checked,
            "only the Cartoon pack is selected");
        check(Settings.appearance.theme === "nord", "previous palette restored at stage " + stage + ": " + Settings.appearance.theme);
        check(Settings.appearance.mode === "dark" && !Settings.appearance.dynamic, "previous mode restored");
        check(Settings.appearance.font === "DejaVu Sans", "previous font restored");
        check(Settings.appearance.iconTheme === "classic" && Settings.appearance.styleIcons === "icon", "previous icons restored");
        check(Settings.appearance.radius1 === 21 && Settings.appearance.radius2 === 15 && Settings.appearance.radius3 === 7, "previous radii restored");
        check(!Settings.appearance.enableBorder && !StyleService.retro, "previous controls restored");
    }

    Window {
        id: window
        visible: true
        width: 880
        height: 610
        color: theme.primary.background
        Rectangle { anchors.fill: parent; color: theme.primary.background }
        Appearance.Fonts { visible: false; width: 800; height: 600 }

        ColumnLayout {
            id: content
            anchors.fill: parent
            anchors.margins: 24
            spacing: 20
            ThemeSettings.RetroThemeSettings { id: selector }
            CustomText { id: sampleText; name: "Tiếng Việt rõ nét: Cài đặt • Âm lượng • Kết nối"; size: "normal" }
            RowLayout {
                spacing: 18
                Repeater {
                    model: ["system/setting.png", "cpu/cpu.png", "wifi/wifi.png", "filebrowser/folder.png", "settings/clock.png", "settings/keyboard.png"]
                    delegate: IconImage {
                        required property string modelData
                        path: modelData
                        size: "large"
                    }
                }
                Item { Layout.fillWidth: true }
            }
            RowLayout {
                spacing: 20
                ButtonText { name: "Cài đặt"; size: "small" }
                CustomToggleSwitch { adapter: true }
                CustomToggleSwitch { adapter: false }
                CustomSlider { enabled: true; value: 0.65; Layout.preferredWidth: 220 }
                Item { Layout.fillWidth: true }
            }
            CustomText {
                name: "Pixelify Sans — Retro Desktop 0123456789"
                fontFamily: FontService.displayFamily
                size: "normal"
            }
            Item { Layout.fillHeight: true }
        }
    }

    Process { id: finish; command: ["kill", "-TERM", String(Quickshell.processId)] }
    Timer {
        interval: 250
        running: true
        repeat: true
        onTriggered: {
            test.ticks++;
            if (test.ticks > 45) {
                test.check(false, "theme did not settle");
                finish.running = true;
                return;
            }
            if (!Settings.ready || !FontService.ready) return;
            if (test.stage === 0) {
                if (test.restoring) {
                    test.check(StyleService.retro && Settings.appearance.font === "VT323", "complete theme persisted after restart");
                    test.check(Settings.appearance.retroPrevious.theme === "nord", "previous snapshot persisted");
                    test.find(selector, "restore-retro-theme").clicked();
                } else {
                    test.checkPrevious();
                    test.find(selector, "apply-retro-theme").clicked();
                }
            } else if (test.stage === 1) {
                if (test.restoring) {
                    if (ThemeService.theme.primary.background.toLowerCase() !== "#2e3440") return;
                    test.checkPrevious();
                    console.log(test.failed ? "RETRO_THEME_FAIL" : "RETRO_THEME_RESTORE_PASS");
                    finish.running = true;
                    return;
                }
                if (ThemeService.theme.name !== "Retro Pixel") return;
                test.check(StyleService.retro && !Settings.appearance.dynamic, "static retro palette active");
                test.check(test.find(selector, "apply-retro-theme").checked && !test.find(selector, "restore-retro-theme").checked,
                    "only the Pixel pack is selected");
                test.check(Settings.appearance.mode === "light" && Settings.appearance.font === "VT323", "font and mode applied");
                test.check(Settings.appearance.iconTheme === "pixel" && Settings.appearance.styleIcons === "image", "icon pack applied");
                test.check(Settings.appearance.radius1 === 0 && Settings.appearance.enableBorder, "square bordered controls");
                test.check(FontService.terminalFamily === "VT323" && FontService.displayFamily === "Pixelify Sans", "bundled fonts registered");
                test.check(sampleText.font.pixelSize > ScalerService.s(24 * 1.3), "pixel text is larger than the regular UI");
                window.contentItem.grabToImage(result => result.saveToFile(Quickshell.env("RETRO_THEME_SCREENSHOT")));
                ThemeService.changeTheme("retro-pixel");
                test.check(Settings.appearance.retroPrevious.theme === "nord", "reapplying preserves snapshot");
            } else if (test.stage === 2) {
                ThemeService.changeTheme("dracula");
                test.check(Settings.appearance.font === "DejaVu Sans" && Settings.appearance.radius1 === 21, "another theme restores appearance");
                ThemeService.changeTheme("nord");
                test.checkPrevious();
                ThemeService.changeTheme("retro-pixel");
            } else if (test.stage === 4) {
                console.log(test.failed ? "RETRO_THEME_FAIL" : "RETRO_THEME_APPLY_PASS");
                finish.running = true;
            }
            test.stage++;
        }
    }
}
