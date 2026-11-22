import QtQuick
import Quickshell
import Quickshell.Io
import qs.commons
import qs.services

ShellRoot {
    property int stage: 0
    Process { id: finish; command: ["kill", "-TERM", String(Quickshell.processId)] }
    Timer {
        interval: 300
        running: true
        repeat: true
        onTriggered: {
            if (!Settings.ready) return;
            if (stage === 0) {
                ProgramCheckerService.matugenAvailable = true;
                Settings.appearance.theme = "matugen";
                Settings.appearance.dynamic = true;
                for (let i = 0; i < 20; i++) ThemeService.refresh();
            } else if (stage <= 3) {
                ThemeService.refresh();
            } else if (stage === 4) {
                Settings.appearance.mode = "light";
                ThemeService.refresh();
            } else if (stage === 5) {
                // A mode change while the light request is still running must
                // discard its output and reuse the already cached dark palette.
                Settings.appearance.mode = "dark";
                ThemeService.refresh();
            } else if (stage === 10) {
                if (ThemeService.theme.primary.background !== "#112233")
                    console.error("REFRESH_FAIL: stale colors replaced the dark palette");
                else console.log("REFRESH_PASS");
                finish.running = true;
            }
            stage++;
        }
    }
}
