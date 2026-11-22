    property int runtimeStep: 0
    property var runtimeLauncher: null
    property var runtimeSettings: null

    function runtimeFind(object, name) {
        if (!object) return null;
        if (object.objectName === name) return object;
        if (object.item) {
            const match = runtimeFind(object.item, name);
            if (match) return match;
        }
        if (object.contentItem) {
            const match = runtimeFind(object.contentItem, name);
            if (match) return match;
        }
        for (const child of object.children || []) {
            const match = runtimeFind(child, name);
            if (match) return match;
        }
        return null;
    }

    Process { id: runtimeFinish; command: ["kill", "-TERM", String(Quickshell.processId)] }
    Process {
        id: runtimeNotification
        command: ["gdbus", "call", "--session", "--dest", "org.freedesktop.Notifications",
            "--object-path", "/org/freedesktop/Notifications", "--method", "org.freedesktop.Notifications.Notify",
            "runtime-test", "0", "", "Runtime check", "Temporary isolated notification", "['test', 'Test']", "{}", "750"]
        onExited: code => { if (code !== 0) console.error("RUNTIME_FAIL: notification delivery"); }
    }
    Timer {
        interval: 450
        repeat: true
        running: true
        onTriggered: {
            if (!Settings.ready || !FontService.ready || !root.lang.settings) return;
            if (root.runtimeStep === 0) VisibleService.launcher = true;
            else if (root.runtimeStep === 1) VisibleService.setting = true;
            else if (root.runtimeStep === 2) {
                root.runtimeLauncher = root.runtimeFind(loaderService, "launcherPanel");
                root.runtimeSettings = root.runtimeFind(root.runtimeLauncher, "settings-panel");
                if (!root.runtimeSettings) {
                    console.error("RUNTIME_FAIL: settings were not loaded");
                    runtimeFinish.running = true;
                    return;
                }
                root.runtimeFind(root.runtimeSettings, "settings-categories").currentIndex = 1;
                root.runtimeSettings.currentTab = 0;
            } else if (root.runtimeStep >= 3 && root.runtimeStep <= 9) {
                root.runtimeSettings.currentTab = root.runtimeStep - 2;
                if (root.runtimeStep === 7) Settings.effects.ambientAnimations = true;
                if (root.runtimeStep === 9) Settings.effects.ambientAnimations = false;
            } else if (root.runtimeStep === 10) {
                root.runtimeFind(root.runtimeSettings, "settings-categories").currentIndex = 0;
                root.runtimeSettings.currentTab = 0;
            } else if (root.runtimeStep >= 11 && root.runtimeStep <= 15) {
                root.runtimeFind(root.runtimeSettings, "settings-categories").currentIndex = root.runtimeStep - 9;
            } else if (root.runtimeStep === 16) {
                root.runtimeFind(root.runtimeSettings, "settings-categories").currentIndex = 1;
                root.runtimeSettings.currentTab = 0;
                root.runtimeFind(root.runtimeSettings, "settings-maximize").clicked();
            } else if (root.runtimeStep === 17) {
                if (!VisibleService.fullsetting || !root.runtimeLauncher.settingsExpanded
                    || root.runtimeLauncher.width < root.runtimeLauncher.screen.width * 0.9
                    || root.runtimeLauncher.height < root.runtimeLauncher.screen.height * 0.85)
                    console.error("RUNTIME_FAIL: settings did not expand to the screen");
                if (Quickshell.env("SETTINGS_FULLSCREEN_PREVIEW"))
                    root.runtimeSettings.grabToImage(result => result.saveToFile(Quickshell.env("SETTINGS_FULLSCREEN_PREVIEW")));
            } else if (root.runtimeStep === 18) {
                root.runtimeFind(root.runtimeSettings, "settings-maximize").clicked();
            } else if (root.runtimeStep === 19) {
                if (VisibleService.fullsetting || root.runtimeLauncher.settingsExpanded
                    || root.runtimeLauncher.width > ScalerService.s(1010)
                    || root.runtimeFind(root.runtimeLauncher, "settings-panel") !== root.runtimeSettings)
                    console.error("RUNTIME_FAIL: restoring settings lost its size or state");
                root.runtimeFind(root.runtimeLauncher, "launcher-search-field").text = "reload-check";
                VisibleService.closeAllPanels();
            } else if (root.runtimeStep === 20) {
                if (root.runtimeFind(loaderService, "launcherPanel"))
                    console.error("RUNTIME_FAIL: launcher was retained after closing");
                VisibleService.launcher = true;
            } else if (root.runtimeStep === 21) {
                const launcher = root.runtimeFind(loaderService, "launcherPanel");
                const search = root.runtimeFind(launcher, "launcher-search-field");
                if (!launcher || launcher === root.runtimeLauncher || !search || search.text !== "")
                    console.error("RUNTIME_FAIL: launcher did not reload with a fresh search field");
                else if (!search.activeFocus)
                    console.error("RUNTIME_FAIL: reopened launcher search has no focus");
                if (VisibleService.fullsetting)
                    console.error("RUNTIME_FAIL: launcher retained the expanded settings state");
                VisibleService.closeAllPanels();
            } else if (root.runtimeStep === 22) {
                runtimeNotification.running = true;
            } else if (root.runtimeStep === 25) {
                console.log("RUNTIME_PASS");
                runtimeFinish.running = true;
            }
            root.runtimeStep++;
        }
    }
