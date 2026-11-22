import QtQuick
import QtQuick.Window
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import qs.commons
import qs.components
import qs.services
import qs.modules.bar.widget as Bar

ShellRoot {
    id: test
    property var theme: ThemeService.theme
    property int phase: 0
    property int ticks: 0
    property bool failed: false
    property var horizontalTrack: null
    property var verticalTrack: null
    property real reversalStart: 0
    property int mouthChanges: 0
    property int previousMouthChanges: 0
    property real previousGhostPhase: 0
    property int ghostFrames: 0
    property int ghostLooks: 0
    property bool checkedAllEmpty: false
    property real previousEmptyPhase: 0
    property var originalSlot: null
    property string requested: ""
    property bool capture: false
    property int frames: 0
    property int forwardRestored: 0
    property int reverseRestored: 0

    function check(condition, message) {
        if (!condition) {
            failed = true;
            console.error("PACMAN_FAIL: " + message);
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

    function populate(count, active) {
        backendData.clear();
        for (let i = 0; i < count; i++)
            backendData.append({id: i + 1, isActive: i === active, isOccupied: i % 3 === 1});
        Settings.bar.workspaceCount = count;
        CompositorService.syncWorkspaces();
    }

    function focus(index) { CompositorService.switchToWorkspaceById(String(index + 1)); }

    function checkPassedIcons(track, forward, offset) {
        if (!track.moving) return 0;
        let mask = 0;
        const icons = [forward ? 3 : 5, 4];
        for (let i = 0; i < icons.length; i++) {
            const index = icons[i];
            const passed = forward ? track.position > index + 0.5 : track.position < index - 0.5;
            if (!passed) continue;
            const icon = find(track, "workspace-" + (i === 0 ? "ghost-" : "empty-") + index);
            check(!track.consumed(index) && icon.visible && icon.opacity === 1 && icon.scale === 1,
                "passed " + (i === 0 ? "ghost" : "empty icon") + " restores immediately during "
                + (forward ? "forward" : "reverse") + " travel, orientation " + offset
                + ": position=" + track.position + ", opacity=" + icon.opacity + ", scale=" + icon.scale);
            mask |= 1 << (offset + i);
        }
        return mask;
    }

    Connections {
        target: test.horizontalTrack ? test.find(test.horizontalTrack, "workspace-pacman") : null
        function onMouthChanged() { test.mouthChanges++; }
    }
    Connections {
        target: test.horizontalTrack ? test.find(test.horizontalTrack, "workspace-ghost-1") : null
        function onSkirtFrameChanged() { test.ghostFrames++; }
        function onGazeXChanged() { test.ghostLooks++; }
    }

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
        width: 620
        height: 480
        color: theme.primary.background
        Rectangle { anchors.fill: parent; color: theme.primary.background }
        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 28
            spacing: 18
            CustomText { name: "PAC-MAN · WORKSPACES"; isBold: true }
            CustomText { name: "Chuyển workspace · Quay đầu · Hồi icon ngay"; size: "small" }
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 56
                color: theme.primary.dim_background
                radius: 8
                Bar.WorkspaceSectionHorizontal { id: horizontal; anchors.centerIn: parent }
            }
            RowLayout {
                Layout.fillHeight: true
                Layout.fillWidth: true
                spacing: 24
                Rectangle {
                    Layout.preferredWidth: 56
                    Layout.fillHeight: true
                    color: theme.primary.dim_background
                    radius: 8
                    Bar.WorkspaceSectionVertical { id: vertical; isVertical: true; anchors.centerIn: parent }
                }
                CustomText {
                    name: "Pacman chạy đến workspace đang chọn.\nIcon hiện lại ngay khi Pacman đi qua.\nĐổi nhanh vẫn quay đầu đúng vị trí."
                    size: "small"
                    Layout.fillWidth: true
                    wrapMode: Text.WordWrap
                }
            }
        }
    }

    Process { id: finish; command: ["kill", "-TERM", String(Quickshell.processId)] }
    Timer {
        interval: 60
        repeat: true
        running: test.capture
        onTriggered: {
            if (test.frames >= 24) { test.capture = false; return; }
            const file = Quickshell.env("PACMAN_CAPTURE_DIR") + "/frame-" + String(test.frames++).padStart(3, "0") + ".png";
            window.contentItem.grabToImage(result => result.saveToFile(file));
        }
    }
    Timer {
        interval: 80
        repeat: true
        running: true
        onTriggered: {
            if (++test.ticks > 180) {
                test.check(false, "animation did not settle at phase " + test.phase);
                finish.running = true;
                return;
            }
            if (!Settings.ready || !FontService.ready) return;
            const h = test.horizontalTrack;
            const v = test.verticalTrack;
            if (test.phase === 0) {
                CompositorService.backend = backend;
                test.populate(7, 0);
                test.horizontalTrack = test.find(horizontal, "pacman-workspaces");
                test.verticalTrack = test.find(vertical, "pacman-workspaces");
            } else if (test.phase === 1) {
                test.check(h && v && h.initialized && !h.moving && h.position === 0, "initial focus snaps into place");
                const ghost = test.find(h, "workspace-ghost-1");
                const player = test.find(h, "workspace-pacman");
                test.check(ghost.width === player.width && ghost.height === player.height, "ghosts and Pacman share the same sprite size");
                const empty = test.find(h, "workspace-empty-2");
                test.check(empty.visible && empty.width === player.width && empty.height === player.height,
                    "empty workspaces use the same icon frame as the characters");
                test.check(h.emptyAnimating, "empty-workspace breathing starts while visible");
                test.check(h.ghostsAnimating, "occupied workspace ghosts animate while visible");
                test.previousGhostPhase = h.ghostPhase;
                test.focus(5);
            } else if (test.phase === 2) {
                test.check(h.moving && h.position > 0 && h.position < 5, "travel interpolates between workspaces");
                test.check(h.facing === 0 && v.facing === 90, "horizontal and vertical forward facing");
                test.check(h.consumed(0) && !h.consumed(5), "only the icon under Pacman is eaten");
                test.check(h.ghostPhase !== test.previousGhostPhase, "shared ghost clock advances");
                test.check(test.find(h, "workspace-ghost-1").gazeX <= 0
                    && test.find(v, "workspace-ghost-1").gazeY <= 0, "ghost eyes track Pacman in either orientation");
                test.reversalStart = h.position;
                test.previousMouthChanges = test.mouthChanges;
                test.focus(0);
                test.check(Math.abs(h.position - test.reversalStart) < 0.01, "reversal preserves the on-screen position");
            } else if (test.phase === 3) {
                test.check(h.facing === 180 && v.facing === 270, "Pacman turns toward the previous workspace");
                test.check(h.position < test.reversalStart, "reverse travel moves backward");
                test.check(test.mouthChanges - test.previousMouthChanges > 2, "mouth chomps while traveling");
            } else if (test.phase === 4) {
                if (h.moving || v.moving) return;
                test.check(h.position === 0 && test.find(h, "workspace-pacman").mouth === 0.32, "mouth settles when travel ends");
                // A jump canceled before its first frame must not keep traveling.
                test.focus(6); test.focus(0);
                test.check(!h.moving && h.position === 0, "immediate reversal cancels the pending journey");
                test.focus(6); test.focus(4); test.focus(2);
            } else if (test.phase === 5) {
                if (h.moving || v.moving) return;
                if (test.checkedAllEmpty) {
                    test.check(!h.ghostsAnimating && h.emptyAnimating && h.ghostPhase !== test.previousEmptyPhase,
                        "power pellets keep animating when there are no occupied workspaces");
                    CompositorService.uiWorkspaces = [];
                    test.phase++;
                    return;
                }
                test.check(h.position === 2 && v.position === 2, "rapid switching settles on the latest focus");
                test.check(test.ghostFrames > 0 && test.ghostLooks > 0, "ghost feet and eyes both animate");
                test.originalSlot = test.find(h, "workspace-slot-1");
                backendData.setProperty(1, "isOccupied", false);
                CompositorService.syncWorkspaces();
                test.check(!h.moving && test.find(h, "workspace-slot-1") === test.originalSlot, "occupancy refresh preserves input targets and idle position");
                backendData.setProperty(4, "isOccupied", false);
                CompositorService.syncWorkspaces();
                test.checkedAllEmpty = true;
                test.previousEmptyPhase = h.ghostPhase;
                return;
            } else if (test.phase === 6) {
                test.check(h.count === 0 && !h.moving && !test.find(h, "workspace-pacman").visible, "empty workspace list is safe");
                test.check(!h.ghostsAnimating, "empty tracks stop the ghost clock");
                test.check(!h.emptyAnimating, "empty tracks stop the pellet clock");
                CompositorService.syncWorkspaces();
                Settings.bar.style = "style2";
                Settings.bar.styleWorkspace = "icon";
                Settings.bar.iconWorkspace = "pac_man";
                Settings.appearance.iconTheme = "pixel";
            } else if (test.phase === 7) {
                test.check(horizontal.pacmanStyle && vertical.pacmanStyle && h.slotSize === 22, "pixel/font mode and compact bars share the animation");
                test.check(!h.moving && h.position === 2, "restoring the model initializes at actual focus");
                backendData.setProperty(1, "isOccupied", true);
                backendData.setProperty(3, "isOccupied", true);
                backendData.setProperty(5, "isOccupied", true);
                CompositorService.syncWorkspaces();
                test.capture = true;
                test.focus(6);
                // Resizing the moving track must preserve its slot position.
                Settings.bar.style = "style1";
            } else if (test.phase === 8) {
                test.forwardRestored |= test.checkPassedIcons(h, true, 0) | test.checkPassedIcons(v, true, 2);
                if (h.moving || v.moving) return;
                test.check(test.forwardRestored === 15, "both orientations restore ghosts and empty icons before forward arrival");
                v.wheel({angleDelta: {x: 120, y: 0}});
                test.check(CompositorService.activeWorkspace === "6", "vertical scroll reaches the compositor adapter");
                h.activate(1);
                test.check(test.requested === "2", "click forwards the original workspace id");
            } else if (test.phase === 9) {
                test.reverseRestored |= test.checkPassedIcons(h, false, 0) | test.checkPassedIcons(v, false, 2);
                if (h.moving || v.moving || test.frames < 24) return;
                test.check(test.reverseRestored === 15, "both orientations restore ghosts and empty icons before reverse arrival");
                test.populate(3, 1);
                test.focus(2);
                test.populate(1, 0);
            } else if (test.phase === 10) {
                if (h.moving || v.moving) return;
                test.check(h.count === 1 && h.position === 0, "shrinking the list retargets within bounds");
                test.populate(7, 0);
                test.focus(6);
                horizontal.visible = false;
                test.check(!h.moving && h.position === 6, "hidden bars stop animating");
                test.check(!h.ghostsAnimating, "hidden bars stop ghost animation too");
                test.check(!h.emptyAnimating, "hidden bars stop pellet animation too");
                horizontal.visible = true;
            } else if (test.phase === 11) {
                test.check(!h.moving && h.position === 6, "showing the bar preserves focus without replaying travel");
                Settings.bar.styleWorkspace = "number";
                Settings.bar.iconWorkspace = "en";
            } else if (test.phase === 12) {
                test.check(!horizontal.pacmanStyle && !h.visible, "number styles use their dedicated renderer");
                Settings.bar.styleWorkspace = "icon";
                Settings.bar.iconWorkspace = "pokemon";
            } else if (test.phase === 13) {
                test.check(!horizontal.pacmanStyle, "other icon styles use their dedicated renderer");
                Settings.bar.styleWorkspace = "image";
                Settings.bar.iconWorkspace = "pacman";
            } else if (test.phase === 14) {
                if (test.frames < 24) return;
                console.log(test.failed ? "PACMAN_FAIL" : "PACMAN_PASS");
                finish.running = true;
            }
            test.phase++;
        }
    }
}
