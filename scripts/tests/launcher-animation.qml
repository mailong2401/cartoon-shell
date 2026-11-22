import QtQuick
import QtQuick.Window
import QtTest
import Quickshell
import Quickshell.Io
import qs.commons
import qs.components
import qs.services

ShellRoot {
    id: test
    property int phase: 0
    property int frames: 0
    property int clicks: 0
    property bool failed: false
    property real previousIdlePhase: 0
    property string caption: "Idle · Nhấp nhô nhẹ"

    function check(condition, message) {
        if (!condition) {
            failed = true;
            console.error("LAUNCHER_FAIL: " + message);
        }
    }
    function click() {
        input.mouseClick(button, button.width / 2, button.height / 2, Qt.LeftButton, Qt.NoModifier, -1);
    }

    TestEvent { id: input }
    Process { id: finish; command: ["kill", "-TERM", String(Quickshell.processId)] }
    Window {
        id: window
        visible: true
        width: 360
        height: 200
        color: "#171c26"
        Item {
            id: preview
            width: 360
            height: 200
            Rectangle { anchors.fill: parent; color: "#171c26" }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                y: 24
                text: test.caption
                color: "#e8e5ef"
                font.pixelSize: 16
            }
            Row {
                anchors.centerIn: parent
                spacing: 28
                LauncherButton { iconSize: 26; anchors.verticalCenter: parent.verticalCenter }
                LauncherButton { iconSize: 32; anchors.verticalCenter: parent.verticalCenter }
                LauncherButton {
                    id: button
                    iconSize: 40
                    anchors.verticalCenter: parent.verticalCenter
                    onClicked: test.clicks++
                }
                LauncherButton {
                    iconSize: 80
                    anchors.verticalCenter: parent.verticalCenter
                    // Mirror the real button's interaction in the larger preview.
                    emphasis: button.emphasis
                    pressAmount: button.pressAmount
                    clickProgress: button.clickProgress
                }
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                y: 164
                text: "26px · 32px · 40px · Chi tiết"
                color: "#a8a6b8"
                font.pixelSize: 12
            }
        }
    }
    Timer {
        interval: 70
        repeat: true
        running: Settings.ready && test.frames < 60
        onTriggered: {
            const file = Quickshell.env("LAUNCHER_CAPTURE_DIR") + "/frame-" + String(test.frames++).padStart(3, "0") + ".png";
            preview.grabToImage(result => result.saveToFile(file));
        }
    }
    Timer {
        interval: 140
        repeat: true
        running: true
        onTriggered: {
            if (!Settings.ready) return;
            if (test.phase === 0) {
                window.requestActivate();
                input.mouseMove(preview, 4, 4, -1, Qt.NoButton, Qt.NoModifier);
                test.previousIdlePhase = button.idlePhase;
            } else if (test.phase === 4) {
                test.check(button.idleAnimating && button.idlePhase !== test.previousIdlePhase, "idle animation advances");
                test.caption = "Hover · Bung nhẹ bốn ô";
                input.mouseMove(button, 20, 20, -1, Qt.NoButton, Qt.NoModifier);
            } else if (test.phase === 7) {
                test.check(button.hovered && button.emphasis > 0.99 && !button.idleAnimating, "real pointer hover expands the icon");
                test.caption = "Click · Nhấn xuống";
                input.mousePress(button, 20, 20, Qt.LeftButton, Qt.NoModifier, -1);
            } else if (test.phase === 9) {
                test.check(button.down && button.pressAmount > 0.99 && test.clicks === 0, "press squashes artwork without activating early");
                test.caption = "Click · Bật lại và mở launcher";
                input.mouseRelease(button, 20, 20, Qt.LeftButton, Qt.NoModifier, -1);
            } else if (test.phase === 10) {
                test.check(test.clicks === 1 && VisibleService.launcher && button.clickProgress < 1, "click opens launcher immediately while feedback plays");
            } else if (test.phase === 14) {
                test.check(button.clickProgress === 1 && button.pressAmount === 0, "click feedback returns to rest");
                input.mouseMove(preview, 4, 4, -1, Qt.NoButton, Qt.NoModifier);
                button.forceActiveFocus(Qt.TabFocusReason);
                input.keyClick(Qt.Key_Space, Qt.NoModifier, -1);
            } else if (test.phase === 15) {
                test.check(test.clicks === 2 && !VisibleService.launcher, "keyboard activation closes the launcher exactly once");
                test.click();
                test.click();
            } else if (test.phase === 16) {
                test.check(test.clicks === 4 && !VisibleService.launcher, "rapid clicks keep input responsive and preserve toggle parity");
                button.enabled = false;
                test.click();
            } else if (test.phase === 17) {
                test.check(test.clicks === 4 && !button.idleAnimating, "disabled button neither activates nor animates");
                button.enabled = true;
                button.visible = false;
                test.previousIdlePhase = button.idlePhase;
            } else if (test.phase === 19) {
                test.check(!button.idleAnimating && button.idlePhase === test.previousIdlePhase && button.clickProgress === 1,
                    "hidden button stops idle and click animations");
                button.visible = true;
                button.focus = false;
                Settings.appearance.iconTheme = "pixel";
                test.caption = "Pixel · Hover và click";
                input.mouseMove(preview, 4, 4, -1, Qt.NoButton, Qt.NoModifier);
            } else if (test.phase === 20) {
                input.mouseMove(button, 20, 20, -1, Qt.NoButton, Qt.NoModifier);
            } else if (test.phase === 22) {
                test.check(button.pixelStyle && button.hovered && button.emphasis > 0.99, "pixel theme keeps hover feedback");
                test.click();
            } else if (test.phase === 26) {
                test.check(test.clicks === 5 && VisibleService.launcher && button.clickProgress === 1, "pixel click feedback settles and opens launcher");
                VisibleService.launcher = false;
                input.mouseMove(preview, 4, 4, -1, Qt.NoButton, Qt.NoModifier);
                button.focus = false;
                test.caption = "Idle · Trở lại nhịp nhẹ";
            } else if (test.phase === 32) {
                test.check(button.idleAnimating && button.emphasis === 0, "external panel close restores idle state");
                console.log(test.failed ? "LAUNCHER_FAIL" : "LAUNCHER_PASS");
                finish.running = true;
            }
            test.phase++;
        }
    }
}
