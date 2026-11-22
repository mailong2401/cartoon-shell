import QtQuick
import QtQuick.Window
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import qs.commons
import qs.components
import qs.services
import qs.modules.panels.settings as SettingsUi
import qs.modules.panels.settings.appearance.icon as IconSettings

ShellRoot {
    id: test
    property var theme: ThemeService.theme
    property var lang: LanguageService.translations
    property int stage: 0
    property int ticks: 0
    property bool failed: false

    function check(condition, message) {
        if (!condition) {
            failed = true;
            console.error("ICON_THEME_FAIL: " + message);
        }
    }

    function find(item, name) {
        if (item.objectName === name) return item;
        for (const child of item.children || []) {
            const found = find(child, name);
            if (found) return found;
        }
        return null;
    }

    function checkSettingsIcons(item, fontStyle) {
        let count = 0;
        if (item.pixelName !== undefined && item.assetPath !== undefined) {
            count++;
            check(item.pixelName !== "", "Settings subject is mapped: " + item.name);
            check(item.useFont === fontStyle, "consistent Settings renderer: " + item.name);
            check(item.width > 0 && Math.abs(item.width - item.height) < 0.1, "square Settings bounds: " + item.name);
            const image = item.children[0];
            if (!fontStyle) {
                check(image.status === Image.Ready, "Settings image loads: " + item.name + " " + image.source);
                check(Math.abs(image.x - (item.width - image.width) / 2) < 0.1, "centered Settings artwork: " + item.name);
            }
        }
        if (item.item) count += checkSettingsIcons(item.item, fontStyle);
        if (item.contentItem) count += checkSettingsIcons(item.contentItem, fontStyle);
        for (const child of item.children || []) count += checkSettingsIcons(child, fontStyle);
        return count;
    }

    Window {
        id: window
        visible: true
        width: 1080
        height: 740
        color: theme.primary.background
        Rectangle { anchors.fill: parent; color: theme.primary.background }

        RowLayout {
            id: content
            anchors.fill: parent
            anchors.margins: 24
            spacing: 18

            Loader {
                Layout.preferredWidth: 200
                Layout.fillHeight: true
                active: test.lang.settings !== undefined
                sourceComponent: SettingsUi.Sidebar {}
            }
            ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 18
            IconSettings.IconThemeSettings { id: selector }
            CustomText { name: "Chung"; size: "small" }
            SettingsUi.TopNavigationBar {
                id: generalTabs
                indexCategory: 0
                animationProgress: 1
                onCurrentTab: index => selectedIndex = index
            }
            CustomText { name: "Giao diện"; size: "small" }
            SettingsUi.TopNavigationBar {
                id: appearanceTabs
                indexCategory: 1
                animationProgress: 1
                onCurrentTab: index => selectedIndex = index
            }
            RowLayout {
                spacing: 12
                Repeater {
                    model: ["translate", "calendar_month", "rocket_launch", "psychology_alt", "notifications", "privacy_tip", "info", "delete", "warning", "check", "folder", "play_arrow"]
                    delegate: SettingsIcon {
                        required property string modelData
                        name: modelData
                    }
                }
                Item { Layout.fillWidth: true }
            }
            RowLayout {
                spacing: 12
                SettingsIconButton { name: "refresh"; text: "Refresh" }
                SettingsIconButton { name: "add"; text: "Add" }
                SettingsIconButton { name: "remove"; text: "Remove" }
                Item { Layout.fillWidth: true }
            }
            RowLayout {
                spacing: 16
                ThemedIcon {
                    id: imageIcon
                    iconSource: Directories.assetsPath + "/system/setting.png"
                    Layout.preferredWidth: 48
                    Layout.preferredHeight: 48
                }
                IconText { id: glyphIcon; name: "volume_up"; size: "large" }
                ButtonIconText { name: "play_arrow"; size: "large" }
                IconText { id: unknownGlyph; name: "󰮯"; fontFamily: "Symbols Nerd Font" }
                ThemedIcon {
                    id: mascot
                    iconSource: Directories.assetsPath + "/workspace/pacman/active.png"
                    Layout.preferredWidth: 48
                    Layout.preferredHeight: 48
                }
                ThemedIcon {
                    id: untouched
                    iconSource: Directories.assetsPath + "/system/setting.png"
                    themeEnabled: false
                    Layout.preferredWidth: 48
                    Layout.preferredHeight: 48
                }
            }
            Item { Layout.fillHeight: true }
            }
        }
    }

    Process { id: finish; command: ["kill", "-TERM", String(Quickshell.processId)] }

    Timer {
        interval: 300
        repeat: true
        running: true
        onTriggered: {
            test.ticks++;
            if (!Settings.ready && test.ticks < 20) return;
            LanguageService.init();
            if (!test.lang.settings && test.ticks < 20) return;
            if (test.stage === 0) {
                const expected = Quickshell.env("ICON_THEME_EXPECT") || "classic";
                test.check(Settings.appearance.iconTheme === expected, "persisted theme: " + Settings.appearance.iconTheme);
                test.check(Settings.appearance.styleIcons === "icon", "existing icon/font preference preserved");
                if (expected === "pixel") {
                    test.check(imageIcon.pixelStyle && imageIcon.status === Image.Ready, "pixel theme restored");
                    console.log(test.failed ? "ICON_THEME_FAIL" : "ICON_THEME_RESTORE_PASS");
                    finish.running = true;
                    return;
                }
                test.check(!imageIcon.pixelStyle && imageIcon.smooth, "classic rendering");
                const button = test.find(selector, "icon-theme-pixel");
                test.check(button !== null, "pixel settings button exists");
                if (button) button.clicked();
            } else if (test.stage === 1) {
                test.check(imageIcon.pixelStyle && !imageIcon.smooth && !imageIcon.mipmap && imageIcon.scale > 1, "larger crisp pixel artwork updates live");
                test.check(imageIcon.source.toString().endsWith("/icons/pixel/settings.png"), "mapped image switches live");
                test.check(imageIcon.status === Image.Ready, "mapped image loads");
                test.check(glyphIcon.pixelSource.endsWith("/volume-high.png"), "font icon switches live");
                test.check(!unknownGlyph.layer.enabled, "unmapped glyph remains at native resolution");
                test.check(LanguageService.translations.appearance.icon_theme_classic === "Gốc", "Vietnamese theme labels load");
                test.check(mascot.source.toString().endsWith("/workspace/pacman/active.png") && mascot.smooth, "mascot identity preserved");
                test.check(mascot.sourceSize.width > 0 && mascot.sourceSize.width <= 512, "provider rasterization stays bounded");
                test.check(!untouched.pixelStyle && untouched.smooth, "photo opt out");
                test.check(test.checkSettingsIcons(content, false) >= 36, "all Settings navigation and controls are inspected");
                test.find(generalTabs, "settings-tab-privacy").activate();
                test.find(appearanceTabs, "settings-tab-icons").activate();
                test.check(generalTabs.selectedIndex === 5 && appearanceTabs.selectedIndex === 4, "navigation follows the activated icon");
                test.check(test.find(appearanceTabs, "settings-tab-icons").selected, "current tab is marked");
            } else if (test.stage === 2) {
                Settings.appearance.styleIcons = "image";
            } else if (test.stage === 3) {
                test.checkSettingsIcons(content, false);
                window.contentItem.grabToImage(function(result) { result.saveToFile(Quickshell.env("ICON_THEME_SCREENSHOT")); });
            } else if (test.stage === 4) {
                const button = test.find(selector, "icon-theme-classic");
                if (button) button.clicked();
            } else if (test.stage === 5) {
                test.check(!imageIcon.pixelStyle && !glyphIcon.pixelSource, "switch back to original");
                test.checkSettingsIcons(content, false);
                window.contentItem.grabToImage(function(result) { result.saveToFile(Quickshell.env("ICON_THEME_SCREENSHOT_CLASSIC")); });
            } else if (test.stage === 6) {
                Settings.appearance.styleIcons = "icon";
            } else if (test.stage === 7) {
                test.checkSettingsIcons(content, true);
                test.find(selector, "icon-theme-pixel").clicked();
                Settings.saveImmediate();
            } else if (test.stage === 9) {
                console.log(test.failed ? "ICON_THEME_FAIL" : "ICON_THEME_SWITCH_PASS");
                finish.running = true;
            }
            test.stage++;
        }
    }
}
