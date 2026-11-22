pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root
    property real currentBrightness: 0.5
    property bool available: false
    property bool shouldShowOsd: false
    property real pendingBrightness: -1
    property int brightnessRevision: 0

    function showOsd() {
        if (!available) return;
        shouldShowOsd = true;
        hideTimer.restart();
    }
    function changeBright(delta) {
        if (!Number.isFinite(Number(delta))) return;
        setBright(currentBrightness + Number(delta));
    }
    function setBright(value) {
        if (!available || !Number.isFinite(Number(value))) return;
        const target = Math.max(0.02, Math.min(1, Number(value)));
        brightnessRevision++;
        currentBrightness = target;
        pendingBrightness = target;
        showOsd();
        applyPending();
    }
    function applyPending() {
        if (brightnessProcess.running || pendingBrightness < 0) return;
        const target = pendingBrightness;
        pendingBrightness = -1;
        brightnessProcess.command = ["brightnessctl", "-n2", "set", Math.round(target * 100) + "%"];
        brightnessProcess.running = true;
    }
    function init() {
        if (brightnessProcess.running || pendingBrightness >= 0 || getBrightProcess.running) return;
        getBrightProcess.requestRevision = brightnessRevision;
        getBrightProcess.running = true;
    }

    Process {
        id: brightnessProcess
        onExited: {
            if (root.pendingBrightness >= 0) Qt.callLater(root.applyPending);
            else Qt.callLater(root.init);
        }
    }
    Component.onCompleted: Qt.callLater(init)
    Process {
        id: getBrightProcess
        command: ["brightnessctl", "-m"]
        property bool receivedValue: false
        property int requestRevision: -1
        onStarted: receivedValue = false
        stdout: StdioCollector {
            onStreamFinished: {
                const fields = text.trim().split("\n")[0].split(",");
                const value = fields.length >= 4 ? parseFloat(fields[3]) / 100 : NaN;
                if (!Number.isFinite(value)) return;
                getBrightProcess.receivedValue = true;
                root.available = true;
                // Do not overwrite a newer wheel/slider target with an old read.
                if (getBrightProcess.requestRevision === root.brightnessRevision
                    && !brightnessProcess.running && root.pendingBrightness < 0)
                    root.currentBrightness = Math.max(0, Math.min(1, value));
            }
        }
        onExited: code => {
            if (requestRevision !== root.brightnessRevision) { Qt.callLater(root.init); return; }
            if (code !== 0 || !receivedValue) root.available = false;
        }
    }
    IpcHandler {
        target: "brightness"
        function set(value: real) {
            if (!Number.isFinite(value)) return;
            root.brightnessRevision++;
            root.currentBrightness = Math.max(0, Math.min(1, value));
            root.available = true;
            root.showOsd();
        }
    }
    Timer { id: hideTimer; interval: 1500; onTriggered: root.shouldShowOsd = false }
}
