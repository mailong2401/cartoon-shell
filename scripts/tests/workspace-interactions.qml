import QtQuick
import QtQuick.Window
import QtTest
import Quickshell
import Quickshell.Io
import qs.commons
import qs.components
import qs.services
import qs.modules.bar.widget as Bar

ShellRoot {
    id: test
    property var theme: ThemeService.theme
    property var steps: []
    property var pending: null
    property int step: 0
    property int frames: 0
    property bool ready: false
    property bool failed: false
    property string caption: "Workspace · Hover và click"
    property string requested: ""

    function check(condition, message) {
        if (!condition) {
            failed = true;
            console.error("WORKSPACE_INTERACTION_FAIL: " + message);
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
    function track(bar) { return find(bar, "pacman-workspaces"); }
    function slot(bar, index) { return find(track(bar), "workspace-slot-" + index); }
    function motion(bar, index) { return find(track(bar), "workspace-icon-motion-" + index); }
    function player(bar) { return find(track(bar), "workspace-player-motion"); }
    function focus(index) { CompositorService.switchToWorkspaceById(String(index + 1)); }
    function outside() { input.mouseMove(preview, 4, 4, -1, Qt.NoButton, Qt.NoModifier); }
    function hover(item) { input.mouseMove(item, item.width * 0.8, item.height * 0.2, -1, Qt.NoButton, Qt.NoModifier); }
    function press(item) { input.mousePress(item, item.width / 2, item.height / 2, Qt.LeftButton, Qt.NoModifier, -1); }
    function release(item) { input.mouseRelease(item, item.width / 2, item.height / 2, Qt.LeftButton, Qt.NoModifier, -1); }
    function click(item) { input.mouseClick(item, item.width / 2, item.height / 2, Qt.LeftButton, Qt.NoModifier, -1); }
    function add(caption, action, verify, delay) { steps.push({caption, action, verify, delay: delay || 240}); }

    function buildSteps() {
        for (const bar of [horizontal, vertical]) {
            let originalSlot = null;
            let originalX = 0;
            add("Pacman · Hover và click", () => { outside(); focus(0); },
                () => check(!track(bar).moving && track(bar).position === 0, "reset at actual workspace"), 750);
            add("Ghost · Nhìn theo con trỏ", () => {
                originalSlot = slot(bar, 1);
                originalX = originalSlot.x;
                hover(originalSlot);
            }, () => {
                const ghost = find(track(bar), "workspace-ghost-1");
                check(motion(bar, 1).hoverAmount > 0.99 && motion(bar, 1).scale > 1,
                    "ghost hover gently lifts and enlarges the artwork");
                check(ghost.gazeX > 0 && ghost.gazeY < 0, "ghost eyes look toward the pointer");
                check(originalSlot.x === originalX && originalSlot.width === track(bar).slotSize,
                    "hover preserves input geometry");
            });
            add("Ghost · Nhấn xuống", () => press(originalSlot),
                () => check(motion(bar, 1).pressAmount > 0.99 && track(bar).activeIndex === 0,
                    "press gives feedback before switching"), 100);
            add("Ghost · Click và di chuyển", () => release(originalSlot), () => {
                check(requested === "2" && track(bar).moving, "pointer click switches immediately");
                check(slot(bar, 1) === originalSlot && motion(bar, 1).clickProgress < 1,
                    "click feedback survives compositor updates");
            }, 80);
            add("Ghost · Đến workspace", () => {}, () => check(!track(bar).moving, "travel settles"), 500);
            add("Empty · Hover mềm", () => hover(slot(bar, 2)),
                () => check(motion(bar, 2).hoverAmount > 0.99 && motion(bar, 1).hoverAmount === 0,
                    "empty hover enters smoothly and previous icon returns to rest"));
            add("Empty · Click", () => click(slot(bar, 2)),
                () => check(requested === "3" && motion(bar, 2).clickProgress < 1, "empty click animates and switches"), 80);
            add("Pacman · Hover workspace hiện tại", () => {},
                () => check(!track(bar).moving && player(bar).hoverAmount > 0.99,
                    "active Pacman picks up hover after arrival"), 500);
            add("Pacman · Nhấn xuống", () => press(slot(bar, 2)),
                () => check(player(bar).pressAmount > 0.99, "active Pacman squashes on press"), 100);
            add("Pacman · Bật lại", () => release(slot(bar, 2)),
                () => check(!track(bar).moving && player(bar).clickProgress < 1,
                    "clicking current workspace rebounds without replaying travel"), 80);
            add("Trở lại bình thường", () => outside(),
                () => check(player(bar).hoverAmount === 0 && player(bar).pressAmount === 0
                    && player(bar).clickProgress === 1, "pointer exit restores the active icon"), 400);
            add("Bàn phím · Chuyển workspace", () => {
                slot(bar, 4).forceActiveFocus(Qt.TabFocusReason);
                input.keyClick(Qt.Key_Space, Qt.NoModifier, -1);
            }, () => check(requested === "5" && motion(bar, 4).clickProgress < 1,
                "keyboard activation shares click feedback"), 80);
            add("Dừng khi ẩn", () => { track(bar).activate(0); bar.visible = false; },
                () => check(!track(bar).moving && player(bar).clickProgress === 1
                    && motion(bar, 4).clickProgress === 1, "hidden bar stops feedback"), 100);
            add("Hiện lại", () => { bar.visible = true; slot(bar, 4).focus = false; }, () => {});
        }
        for (const bar of [horizontal, vertical]) {
            for (const mode of ["image", "icon", "number"]) {
                let button = null;
                add("Đồng bộ · " + mode, () => {
                    outside();
                    Settings.bar.styleWorkspace = mode;
                    Settings.bar.iconWorkspace = mode === "image" ? "luffy" : mode === "icon" ? "pokemon" : "en";
                    focus(0);
                }, () => check(!bar.pacmanStyle, "fallback renderer loads"), 120);
                add("Hover · " + mode, () => {
                    button = find(bar, "workspace-icon-button-2");
                    hover(button);
                }, () => check(button.hovered && find(button, "workspace-icon-motion").hoverAmount > 0.99,
                    "fallback hover shares natural motion"));
                add("Click · " + mode, () => click(button), () => {
                    check(requested === "2" && find(bar, "workspace-icon-button-2") === button,
                        "fallback workspace button survives focus updates");
                    check(find(button, "workspace-icon-motion").clickProgress < 1,
                        "fallback click feedback plays after switching");
                }, 80);
                add("Scroll · " + mode, () => {
                    input.mouseWheel(button, button.width / 2, button.height / 2,
                        Qt.NoButton, Qt.NoModifier, bar === vertical ? 120 : 0, bar === vertical ? 0 : 120, -1);
                }, () => check(requested === "1", "wheel navigation still reaches compositor: "
                    + mode + ", vertical=" + (bar === vertical) + ", actual=" + requested), 80);
            }
        }
        add("Classic · Hover Pacman", () => {
            outside();
            Settings.bar.styleWorkspace = "image";
            Settings.bar.iconWorkspace = "pacman";
            Settings.appearance.iconTheme = "classic";
            focus(0);
        }, () => {}, 150);
        add("Classic · Hover Pacman", () => hover(slot(horizontal, 0)),
            () => check(player(horizontal).hoverAmount > 0.99, "classic theme shares active hover"));
    }

    TestEvent { id: input }
    ListModel { id: backendData }
    QtObject {
        id: backend
        property var workspaces: backendData
        function switchToWorkspace(workspace) {
            test.requested = String(workspace.id);
            for (let i = 0; i < backendData.count; i++)
                backendData.setProperty(i, "isActive", String(backendData.get(i).id) === test.requested);
        }
    }
    Window {
        id: window
        visible: true
        width: 520
        height: 400
        Item {
            id: preview
            width: 520
            height: 400
            Rectangle { anchors.fill: parent; color: "#171c26" }
            Text { x: 28; y: 24; text: test.caption; color: "#e8e5ef"; font.pixelSize: 18 }
            Bar.WorkspaceSectionHorizontal { id: horizontal; anchors.horizontalCenter: parent.horizontalCenter; y: 86 }
            Bar.WorkspaceSectionVertical { id: vertical; x: 52; y: 150; isVertical: true }
            Text {
                x: 128; y: 190; width: 340
                text: "Nâng nhẹ khi hover\nNhún và bật lại khi click\nKhông có nền hover"
                color: "#b4b2c5"; font.pixelSize: 17; lineHeight: 1.5
            }
        }
    }
    Process { id: finish; command: ["kill", "-TERM", String(Quickshell.processId)] }
    Timer {
        interval: 70
        running: test.ready
        repeat: true
        onTriggered: {
            const file = Quickshell.env("WORKSPACE_INTERACTION_CAPTURE_DIR") + "/frame-" + String(test.frames++).padStart(3, "0") + ".png";
            preview.grabToImage(result => result.saveToFile(file));
        }
    }
    Timer {
        id: driver
        interval: 100
        repeat: false
        running: true
        onTriggered: {
            if (!Settings.ready || !FontService.ready) { restart(); return; }
            if (!test.ready) {
                CompositorService.backend = backend;
                for (let i = 0; i < 7; i++)
                    backendData.append({id: i + 1, isActive: i === 0, isOccupied: i % 2 === 1});
                Settings.bar.workspaceCount = 7;
                Settings.bar.style = "style1";
                Settings.bar.styleWorkspace = "image";
                Settings.bar.iconWorkspace = "pacman";
                Settings.appearance.iconTheme = "pixel";
                CompositorService.syncWorkspaces();
                window.requestActivate();
                test.buildSteps();
                test.ready = true;
            }
            if (test.pending) test.pending.verify();
            if (test.step >= test.steps.length) {
                console.log(test.failed ? "WORKSPACE_INTERACTION_FAIL" : "WORKSPACE_INTERACTION_PASS");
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
