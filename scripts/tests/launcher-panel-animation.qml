import QtQuick
import QtQuick.Window
import QtQuick.Layouts
import QtTest
import Quickshell
import Quickshell.Io
import qs.commons
import qs.components
import qs.services
import qs.modules.panels.launcher as Launcher

ShellRoot {
    id: test
    property var theme: ThemeService.theme
    property var lang: ({system: {application: "Ứng dụng", sleep: "Ngủ", lock: "Khóa", logout: "Đăng xuất", restart: "Khởi động lại", shutdown: "Tắt máy"}, settings: {title: "Cài đặt"}})
    property bool ready: false
    property bool failed: false
    property int executions: 0
    property int frames: 0
    property string lastConfirmation: ""
    property string caption: "Launcher · Idle, hover và click"
    property real idlePhase: 0
    property real previousPhase: 0
    readonly property bool panelMotionEnabled: window.visible && VisibleService.launcher
    property var steps: []
    property var pending: null
    property int step: 0

    function check(condition, message) {
        if (!condition) { failed = true; console.error("LAUNCHER_PANEL_FAIL: " + message); }
    }
    function find(item, name) {
        if (!item) return null;
        if (item.objectName === name) return item;
        if (item.contentItem) {
            const found = find(item.contentItem, name);
            if (found) return found;
        }
        for (const child of item.children || []) {
            const found = find(child, name);
            if (found) return found;
        }
        return null;
    }
    function icon(slug) { return find(sidebar, "launcher-sidebar-icon-" + slug); }
    function button(slug) { return find(sidebar, "launcher-sidebar-" + slug); }
    function appIcon(index) { return find(list, "launcher-app-icon-" + index); }
    function appRow(index) { return find(list, "launcher-app-row-" + index); }
    function outside() { input.mouseMove(preview, 4, 4, -1, Qt.NoButton, Qt.NoModifier); }
    function hover(item) { input.mouseMove(item, item.width * 0.7, item.height / 2, -1, Qt.NoButton, Qt.NoModifier); }
    function press(item) { input.mousePress(item, item.width / 2, item.height / 2, Qt.LeftButton, Qt.NoModifier, -1); }
    function release(item) { input.mouseRelease(item, item.width / 2, item.height / 2, Qt.LeftButton, Qt.NoModifier, -1); }
    function click(item) { input.mouseClick(item, item.width / 2, item.height / 2, Qt.LeftButton, Qt.NoModifier, -1); }
    function add(caption, action, verify, delay) { steps.push({caption, action, verify, delay: delay || 240}); }

    function buildSteps() {
        add("Idle · Chuyển động lệch nhịp", () => { outside(); preview.forceActiveFocus(); previousPhase = idlePhase; }, () => {
            check(idlePhase !== previousPhase && icon("sleep").idleAnimating && appIcon(1).idleAnimating,
                "sidebar and app icons share a running idle clock");
            check(Math.abs(icon("sleep").idleOffset - icon("lock").idleOffset) > 0.01,
                "idle icons have staggered phases");
            const offscreen = appIcon(12);
            check(offscreen && !offscreen.motionEnabled, "cached app icons outside the viewport do not animate");
        }, 400);
        for (const slug of ["launcher", "settings", "sleep", "lock", "logout", "restart", "shutdown"]) {
            add("Hover · " + slug, () => { VisibleService.setting = false; hover(button(slug)); },
                () => check(icon(slug).hoverAmount > 0.99 && icon(slug).idleAmount === 0,
                    slug + " smoothly replaces idle with hover"));
            add("Nhấn · " + slug, () => press(button(slug)),
                () => check(icon(slug).pressAmount > 0.99, slug + " has press feedback"), 100);
            add("Click · " + slug, () => release(button(slug)), () => {
                check(icon(slug).clickProgress < 1, slug + " rebounds on click");
                if (["sleep", "lock", "logout", "restart", "shutdown"].includes(slug))
                    check(lastConfirmation === slug, slug + " requests confirmation without executing a system action");
            }, 60);
            add("Trở lại idle", () => outside(),
                () => check(icon(slug).clickProgress === 1 && icon(slug).hoverAmount === 0,
                    slug + " feedback settles"), 340);
        }
        add("Tìm kiếm · Hover", () => { VisibleService.setting = false; hover(find(search, "launcher-search-icon")); },
            () => check(find(search, "launcher-search-icon").hoverAmount > 0.99, "search icon hovers"));
        add("Tìm kiếm · Click để nhập", () => click(find(search, "launcher-search-icon")), () => {
            check(search.searchField.activeFocus && find(search, "launcher-search-icon").clickProgress < 1,
                "search icon animates and focuses the field");
            search.searchField.text = "App 1";
        }, 80);
        add("Tìm kiếm · Lọc ứng dụng", () => {}, () => {
            check(list.apps.length === 9 && list.apps.every(app => app.name.includes("App 1")), "search debounce still filters apps");
            search.clear();
            preview.forceActiveFocus();
        });
        add("Tìm kiếm · Xóa bộ lọc", () => {},
            () => check(list.apps.length === 18, "clearing search restores the full app list"));
        add("Ứng dụng · Hover", () => hover(appRow(1)),
            () => check(appIcon(1).hoverAmount > 0.99 && list.currentIndex === 1,
                "app hover animates and updates the keyboard selection: hover=" + appIcon(1).hoverAmount
                    + ", selection=" + list.currentIndex));
        add("Ứng dụng · Nhấn xuống", () => press(appRow(1)),
            () => check(appIcon(1).pressAmount > 0.99 && executions === 0, "app press does not launch early"), 100);
        add("Ứng dụng · Mở ngay khi click", () => release(appRow(1)), () => {
            check(executions === 1 && VisibleService.launcher && appIcon(1).clickProgress < 1,
                "app launches immediately with a short visible rebound");
            click(appRow(1));
            check(executions === 1, "rapid click cannot launch twice during closing feedback");
        }, 60);
        add("Đóng launcher sau phản hồi", () => {},
            () => check(!VisibleService.launcher && !icon("sleep").motionEnabled, "panel closes and idle stops"), 200);
        add("Mở lại · Chuyển sang cài đặt", () => {
            VisibleService.launcher = true;
            preview.forceActiveFocus();
            outside();
        }, () => {
            click(appRow(1));
            click(button("settings"));
        });
        add("Cài đặt · Giữ panel đang mở", () => {}, () => {
            check(executions === 2 && VisibleService.launcher && VisibleService.setting,
                "opening settings cancels the pending app-close timer");
            VisibleService.setting = false;
        });
        add("Bàn phím · Mở ứng dụng", () => {
            preview.forceActiveFocus();
            input.keyClick(Qt.Key_Return, Qt.NoModifier, -1);
        }, () => check(executions === 3 && appIcon(list.currentIndex).clickProgress < 1,
            "keyboard launch shares the icon click animation"), 60);
        add("Đóng launcher sau Enter", () => {},
            () => check(!VisibleService.launcher, "keyboard launch closes after feedback"), 180);
        add("Biểu tượng chữ · Hover", () => {
            VisibleService.launcher = true;
            Settings.appearance.styleIcons = "icon";
            Settings.appearance.iconTheme = "classic";
            hover(button("settings"));
        }, () => check(!icon("settings").imageMode && icon("settings").hoverAmount > 0.99,
            "classic glyph mode keeps hover feedback"));
        add("Biểu tượng chữ · Click", () => click(button("settings")),
            () => check(icon("settings").clickProgress < 1, "glyph mode has click feedback"), 60);
        add("Ẩn panel · Dừng animation", () => {
            outside();
            window.visible = false;
            previousPhase = idlePhase;
        }, () => check(idlePhase === previousPhase && !icon("settings").motionEnabled
            && icon("settings").clickProgress === 1, "hidden window stops the clock and feedback"), 350);
        add("Pixel · Trở lại idle", () => {
            window.visible = true;
            VisibleService.launcher = true;
            VisibleService.setting = false;
            Settings.appearance.styleIcons = "image";
            Settings.appearance.iconTheme = "pixel";
            preview.forceActiveFocus();
            outside();
        }, () => check(idlePhase !== previousPhase && icon("sleep").idleAnimating,
            "reopening resumes idle without stale clicks"), 350);
    }

    TestEvent { id: input }
    QtObject { id: fakeEntry; function execute() { test.executions++; } }
    NumberAnimation {
        target: test; property: "idlePhase"; from: 0; to: 1; duration: 5200
        loops: Animation.Infinite; running: test.panelMotionEnabled
    }
    Window {
        id: window
        visible: true
        width: 720
        height: 660
        Item {
            id: preview
            width: 720
            height: 660
            Rectangle { anchors.fill: parent; color: theme.primary.background }
            Text { x: 24; y: 20; text: test.caption; color: theme.primary.foreground; font.pixelSize: 18 }
            RowLayout {
                x: 20; y: 64; width: 680; height: 576; spacing: 14
                Launcher.Sidebar {
                    id: sidebar
                    iconIdlePhase: test.idlePhase
                    iconMotionEnabled: test.panelMotionEnabled
                    onConfirmRequested: (action, label) => test.lastConfirmation = action
                }
                ColumnLayout {
                    Layout.fillWidth: true; Layout.fillHeight: true; spacing: 12
                    Launcher.LauncherSearch {
                        id: search
                        iconIdlePhase: test.idlePhase
                        iconMotionEnabled: test.panelMotionEnabled
                        onSearchChanged: query => list.runSearch(query)
                    }
                    Launcher.LauncherList {
                        id: list
                        Layout.fillWidth: true; Layout.fillHeight: true
                        animationProgress: 1
                        iconIdlePhase: test.idlePhase
                        iconMotionEnabled: test.panelMotionEnabled
                        visible: !VisibleService.setting
                    }
                }
            }
        }
    }
    Process { id: finish; command: ["kill", "-TERM", String(Quickshell.processId)] }
    Timer {
        interval: 70; repeat: true; running: test.ready && window.visible
        onTriggered: {
            const file = Quickshell.env("LAUNCHER_PANEL_CAPTURE_DIR") + "/frame-" + String(test.frames++).padStart(3, "0") + ".png";
            preview.grabToImage(result => result.saveToFile(file));
        }
    }
    Timer {
        id: driver
        interval: 100; running: true
        onTriggered: {
            if (!Settings.ready || !FontService.ready) { restart(); return; }
            if (!test.ready) {
                Settings.appearance.iconTheme = "pixel";
                Settings.appearance.styleIcons = "image";
                VisibleService.launcher = true;
                list.allApps = Array.from({length: 18}, (_, index) => ({
                    name: "App " + index, comment: "Demo application", icon: "folder", exec: "demo", category: "Other", entry: fakeEntry
                }));
                list.filterApps();
                find(list, "launcher-app-list").cacheBuffer = 1000;
                test.buildSteps();
                test.ready = true;
                window.requestActivate();
                interval = 1000; restart(); return;
            }
            if (test.pending) test.pending.verify();
            if (test.step >= test.steps.length) {
                console.log(test.failed ? "LAUNCHER_PANEL_FAIL" : "LAUNCHER_PANEL_PASS");
                finish.running = true;
                return;
            }
            test.pending = test.steps[test.step++];
            test.caption = test.pending.caption;
            test.pending.action();
            interval = test.pending.delay;
            restart();
        }
    }
}
