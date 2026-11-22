import QtQuick
import QtQuick.Window
import QtTest
import Quickshell
import Quickshell.Io
import Quickshell.Services.UPower
import qs.commons
import qs.services
import qs.modules.bar.layout.style1 as Bar

ShellRoot {
    id: test
    property var theme: ThemeService.theme
    property bool ready: false
    property bool failed: false
    property int frames: 0
    property int previousCalls: 0
    property int nextCalls: 0
    property int playCalls: 0
    property int step: 0
    property var steps: []
    property var pending: null
    property var originalVolume: null
    property real previousPhase: 0
    property bool recordedMute: false
    property string caption: "BAR 1 · Chuyển động nhẹ, thao tác rõ ràng"

    function check(condition, message) {
        if (!condition) { failed = true; console.error("BAR1_FAIL: " + message); }
    }
    function find(item, name) {
        if (!item) return null;
        if (item.objectName === name) return item;
        if (item.item) { const found = find(item.item, name); if (found) return found; }
        if (item.contentItem) { const found = find(item.contentItem, name); if (found) return found; }
        for (const child of item.children || []) { const found = find(child, name); if (found) return found; }
        return null;
    }
    function button(name) { return find(horizontal, "bar-" + name); }
    function outside() { input.mouseMove(preview, 4, 4, -1, Qt.NoButton, Qt.NoModifier); }
    function hover(item) { input.mouseMove(item, item.width * 0.6, item.height / 2, -1, Qt.NoButton, Qt.NoModifier); }
    function click(item, right) { input.mouseClick(item, item.width / 2, item.height / 2, right ? Qt.RightButton : Qt.LeftButton, Qt.NoModifier, -1); }
    function wheel(item, amount) { input.mouseWheel(item, item.width / 2, item.height / 2, Qt.NoButton, Qt.NoModifier, 0, amount, -1); }
    function add(caption, action, verify, delay) { steps.push({caption, action, verify, delay: delay || 240}); }
    function setup(bar) {
        const status = find(bar, "style1-status");
        status.sink = sink;
        status.batteryDevice = battery;
        status.network = network;
        status.adapter = adapter;
        status.trayAvailable = true;
        find(bar, "style1-media").player = player;
    }
    function checkLayout(bar) {
        const grid = find(bar, "style1-sections");
        const sections = grid.children.filter(child => child.objectName.startsWith("style1-") && child.visible);
        for (let i = 1; i < sections.length; i++) {
            const previous = sections[i - 1], current = sections[i];
            check(bar.vertical ? current.y >= previous.y + previous.height - 0.5 : current.x >= previous.x + previous.width - 0.5,
                "section capsules never overlap at " + bar.width + "x" + bar.height);
        }
        for (const section of sections) check(section.width > 0 && section.height > 0, "visible sections keep positive geometry");
    }
    function buildSteps() {
        add("Idle · Nhẹ và lệch nhịp", () => { outside(); preview.forceActiveFocus(); previousPhase = horizontal.idlePhase; }, () => {
            check(horizontal.idlePhase !== previousPhase && button("weather").iconMotion.idleAnimating,
                "shared bar clock drives visible icons");
            checkLayout(horizontal); checkLayout(vertical);
        }, 400);
        for (const name of ["weather", "flag", "cpu", "ram", "tray", "bluetooth", "wifi", "volume", "brightness", "battery", "dashboard"]) {
            add("Hover · " + name, () => { VisibleService.closeAllPanels(); hover(button(name)); },
                () => check(button(name).iconMotion.hoverAmount > 0.99 && button(name).iconMotion.idleAmount === 0,
                    name + " changes smoothly from idle to hover"));
            add("Click · " + name, () => click(button(name)), () => {
                check(button(name).iconMotion.clickProgress < 1, name + " shows click feedback");
                if (name === "brightness") check(BrightnessService.shouldShowOsd, "brightness click shows OSD without mute or a bogus panel");
                else check(button(name).panelOpen, name + " opens its own panel and exposes active state");
            }, 60);
        }
        add("Âm lượng · Click phải để mute", () => {
            VisibleService.closeAllPanels(); originalVolume = button("volume"); click(originalVolume, true);
        }, () => {
            check(sink.audio.muted && !VisibleService.mixer, "right-click toggles mute without opening mixer");
            check(button("volume") === originalVolume && originalVolume.iconMotion.clickProgress < 1,
                "live status changes preserve icon feedback and input target");
        }, 60);
        add("Âm lượng · Cuộn và tự bỏ mute", () => wheel(button("volume"), 120),
            () => check(sink.audio.volume === 0.55 && !sink.audio.muted, "one notch adjusts 5% and unmutes"), 80);
        add("Trackpad · Tích lũy bước nhỏ", () => {
            wheel(button("volume"), 30); wheel(button("volume"), 30); wheel(button("volume"), 30);
            check(sink.audio.volume === 0.55, "partial wheel motion does not overshoot");
            wheel(button("volume"), 30);
        }, () => check(sink.audio.volume === 0.6, "four quarter-notches become one 5% step"), 80);
        add("Âm lượng · Giới hạn 0–150%", () => {
            wheel(button("volume"), 4800); check(sink.audio.volume === 1.5, "volume upper bound");
            wheel(button("volume"), -4800);
        }, () => check(sink.audio.volume === 0, "volume lower bound"), 80);
        add("Độ sáng · Nhận đủ mức cuộn", () => wheel(button("brightness"), 360),
            () => check(Math.abs(BrightnessService.currentBrightness - 0.65) < 0.001,
                "three notches adjust brightness by 15%, using the real service with a fake device"), 200);
        add("Độ sáng · Gộp thay đổi liên tục", () => {
            BrightnessService.setBright(0.3); BrightnessService.changeBright(0.25); BrightnessService.changeBright(-0.1);
        }, () => check(Math.abs(BrightnessService.currentBrightness - 0.45) < 0.001,
            "coalesced hardware commands settle at the latest slider/wheel value"), 250);
        add("Độ sáng · Đọc trạng thái chậm", () => BrightnessService.setBright(0.4), () => {}, 100);
        add("Độ sáng · Ưu tiên yêu cầu mới", () => BrightnessService.setBright(0.7), () => {}, 100);
        add("Độ sáng · Bỏ kết quả cũ", () => {},
            () => check(BrightnessService.currentBrightness === 0.7, "a slow old hardware read cannot overwrite the newer target"), 350);
        add("Độ sáng · Giới hạn an toàn", () => BrightnessService.setBright(0),
            () => check(BrightnessService.currentBrightness === 0.02, "brightness never blacks out below 2%"), 180);
        add("Độ sáng · Giá trị không hợp lệ", () => {
            BrightnessService.setBright(2); BrightnessService.setBright(NaN);
        }, () => check(BrightnessService.currentBrightness === 1, "brightness caps at 100% and ignores NaN"), 180);
        add("Độ sáng · Không gọi nhầm mute", () => {
            recordedMute = sink.audio.muted; click(button("brightness"), true);
        }, () => check(sink.audio.muted === recordedMute, "right-click brightness never calls the audio mute action"), 80);
        add("Kết nối · Mất mạng và tắt Bluetooth", () => {
            network.connectedWifi = "Disconnected"; adapter.enabled = false;
        }, () => {
            check(button("wifi").path === "wifi/no-wifi.png" && button("wifi").name === "wifi_off", "disconnected network has an honest icon");
            check(button("bluetooth").name === "bluetooth_disabled", "Bluetooth off state is represented");
            network.connectedWifi = "Cartoon Wi-Fi"; adapter.enabled = true;
        });
        add("Độ sáng · Thiết bị không hỗ trợ", () => {
            BrightnessService.available = false; click(button("brightness"));
        }, () => {
            check(!button("brightness").enabled && !button("brightness").iconMotion.motionEnabled, "unavailable backlight is disabled and quiet");
            BrightnessService.available = true;
        });
        add("Âm thanh · Thiết bị bị rút", () => {
            find(horizontal, "style1-status").sink = null; click(button("volume"), true); wheel(button("volume"), 120);
        }, () => {
            check(button("volume").text.includes("unavailable") && !button("volume").wheelEnabled,
                "missing audio disables adjustment while keeping the mixer accessible");
            find(horizontal, "style1-status").sink = sink;
        }, 80);
        add("Nhạc · Trạng thái phát", () => { VisibleService.closeAllPanels(); hover(button("media-play")); click(button("media-play")); },
            () => check(playCalls === 1 && player.isPlaying && button("media-play").name === "pause", "play is immediate and reflects player state"), 80);
        add("Nhạc · Đúng hướng trước/sau", () => { click(button("media-previous")); click(button("media-next")); },
            () => check(previousCalls === 1 && nextCalls === 1, "previous and next call the right player method once"), 80);
        add("Nhạc · Tôn trọng khả năng player", () => { player.canGoNext = false; click(button("media-next")); },
            () => check(nextCalls === 1 && !button("media-next").enabled, "unsupported actions are disabled"), 80);
        add("Nhạc · Chưa có player", () => { find(horizontal, "style1-media").player = null; VisibleService.closeAllPanels(); }, () => {}, 100);
        add("Nhạc · Mở bảng nhạc", () => click(button("media-play")),
            () => check(VisibleService.music && playCalls === 1 && button("media-play").panelOpen,
                "no-player click opens music safely without a null method or double toggle"), 80);
        add("Bàn phím · Kích hoạt nút", () => {
            VisibleService.closeAllPanels(); button("wifi").forceActiveFocus(Qt.TabFocusReason);
            input.keyClick(Qt.Key_Return, Qt.NoModifier, -1);
        }, () => check(VisibleService.wifi && button("wifi").iconMotion.clickProgress < 1, "keyboard activates once with visible feedback"), 80);
        add("Pin · Trạng thái sạc", () => { battery.state = UPowerDeviceState.Charging; battery.percentage = 0.48; }, () => {
            check(button("battery").path === "battery/charge.png" && button("battery").text.includes("48%"), "charging icon and percentage are live");
            battery.state = UPowerDeviceState.Discharging;
        });
        add("Tùy chọn · Ẩn chỉ số", () => {
            Settings.bar.cpu = {style: 1, active: false}; Settings.bar.ram = {style: 1, active: false};
            Settings.bar.wifi = {style: 1, active: false};
        }, () => {
            check(!find(horizontal, "style1-system").visible && !button("wifi").visible, "bar honors active preferences");
            checkLayout(horizontal);
            Settings.bar.cpu = {style: 1, active: true}; Settings.bar.ram = {style: 1, active: true};
            Settings.bar.wifi = {style: 1, active: true};
        });
        add("Bố cục · Khôi phục các cụm ban đầu", () => {
            find(horizontal, "style1-media").player = player;
            outside();
        }, () => {
            const expected = [["launcher", 60], ["workspaces", Settings.bar.workspaceCount * 38],
                ["media", 340], ["info", 400], ["system", 200], ["status", 430]];
            for (const [name, width] of expected)
                check(Math.abs(find(horizontal, "style1-" + name).width - ScalerService.s(width)) < 1,
                    name + " restores its original horizontal width");
            check(!find(horizontal, "style1-viewport"), "normal layout has no scrolling viewport");
            check(button("calendar").textOnly && button("music-info").textOnly,
                "date and track readouts keep their original text layout");
            checkLayout(horizontal); checkLayout(vertical);
            const profiles = ["weather", "flag", "cpu", "ram", "tray", "bluetooth", "wifi", "volume", "brightness", "battery", "dashboard"]
                .map(name => JSON.stringify(button(name).iconMotion.gesture));
            check(new Set(profiles).size === profiles.length, "each function has a distinct idle/hover/click motion profile");
            const previous = button("media-previous").iconMotion, next = button("media-next").iconMotion;
            check(previous.gesture[9] < 0 && next.gesture[9] > 0, "track clicks follow their action direction");
            check(button("brightness").motionType === "brightness" && button("wifi").motionType === "wifi"
                && button("bluetooth").motionType === "bluetooth", "function-specific profiles are wired to the right icons");
        }, 250);
        add("Classic · Giữ nhịp chuyển động", () => {
            host.width = 1880; Settings.appearance.iconTheme = "classic";
            Settings.bar.volume = {style: 2, active: true};
            find(horizontal, "style1-media").player = player;
            VisibleService.closeAllPanels(); preview.forceActiveFocus(); outside();
        }, () => {}, 100);
        add("Classic · Hover độ sáng", () => hover(button("brightness")),
            () => check(button("brightness").iconMotion.hoverAmount > 0.99, "classic renderer has the same smooth interaction"));
        add("Ẩn bar · Dừng animation", () => { window.visible = false; previousPhase = horizontal.idlePhase; },
            () => check(!horizontal.animationsEnabled && horizontal.idlePhase === previousPhase
                && button("brightness").iconMotion.clickProgress === 1
                && !find(horizontal, "pacman-workspaces").emptyAnimating
                && !find(horizontal, "pacman-workspaces").ghostsAnimating,
                "hidden bar stops all icon clocks and feedback"), 300);
        add("Pixel · Trở lại idle", () => {
            window.visible = true; Settings.appearance.iconTheme = "pixel"; outside(); preview.forceActiveFocus();
        }, () => check(horizontal.animationsEnabled && horizontal.idlePhase !== previousPhase, "showing resumes idle"), 300);
    }

    TestEvent { id: input }
    QtObject {
        id: sink
        property QtObject audio: QtObject { property real volume: 0.5; property bool muted: false }
    }
    QtObject { id: battery; property bool isLaptopBattery: true; property real percentage: 0.73; property int state: UPowerDeviceState.Discharging }
    QtObject { id: adapter; property bool enabled: true }
    QtObject {
        id: network
        property string connectedWifi: "Cartoon Wi-Fi"
        property string wifi_icon: "wifi/wifi.png"
        property string wifi_icon_text_1: "wifi"
        property string wifi_icon_text_2: "network_wifi"
    }
    QtObject {
        id: player
        property bool isPlaying: false
        property bool canTogglePlaying: true
        property bool canGoPrevious: true
        property bool canGoNext: true
        property string trackTitle: "Cartoon Radio · A calm afternoon"
        property string trackArtist: "Pixel Orchestra"
        function togglePlaying() { test.playCalls++; isPlaying = !isPlaying; }
        function previous() { test.previousCalls++; }
        function next() { test.nextCalls++; }
    }
    ListModel { id: workspaces }
    QtObject {
        id: backend
        property var workspaces: workspaces
        function switchToWorkspace(workspace) {
            for (let i = 0; i < workspaces.count; i++) workspaces.setProperty(i, "isActive", workspaces.get(i).id === workspace.id);
        }
    }
    Window {
        id: window
        visible: true; width: 1920; height: 1160
        Item {
            id: preview
            width: 1920; height: 1160
            Rectangle { anchors.fill: parent; color: theme.primary.dim_background }
            Text { x: 20; y: 20; text: test.caption; color: theme.primary.foreground; font.pixelSize: 20 }
            Item { id: host; x: 20; y: 74; width: 1880; height: 50; Bar.HorizontalLayout { id: horizontal } }
            Item { x: 20; y: 158; width: 40; height: 980; Bar.VerticalLayout { id: vertical } }
            Text { x: 100; y: 170; text: "Hover tự nhiên · Click đúng thao tác · Idle theo từng icon"; color: theme.primary.foreground; font.pixelSize: 18 }
            Bar.StatusTraySection {
                x: 100; y: 220; height: 50; width: 600
                sink: sink; batteryDevice: battery; adapter: adapter; network: network; trayAvailable: true
                idlePhase: horizontal.idlePhase; animationsEnabled: horizontal.animationsEnabled
            }
            Bar.MediaSection { x: 100; y: 300; width: 430; height: 50; player: player; idlePhase: horizontal.idlePhase; animationsEnabled: horizontal.animationsEnabled }
            Bar.InfoSection { x: 580; y: 300; width: 650; height: 50; idlePhase: horizontal.idlePhase; animationsEnabled: horizontal.animationsEnabled }
            Text { x: 100; y: 400; width: 1080; wrapMode: Text.WordWrap; text: "Âm lượng: cuộn để chỉnh, click phải để mute. Độ sáng: cuộn để chỉnh, click xem mức sáng.\nKhông có player vẫn mở được bảng nhạc; Idle, hover và click riêng theo chức năng của từng icon."; color: theme.primary.dim_foreground; font.pixelSize: 16; lineHeight: 1.5 }
        }
    }
    Process { id: finish; command: ["kill", "-TERM", String(Quickshell.processId)] }
    Timer {
        interval: 100; repeat: true; running: test.ready && window.visible
        onTriggered: {
            const file = Quickshell.env("BAR1_CAPTURE_DIR") + "/frame-" + String(test.frames++).padStart(3, "0") + ".png";
            preview.grabToImage(result => result.saveToFile(file));
        }
    }
    Timer {
        id: driver
        interval: 100; running: true
        onTriggered: {
            if (!Settings.ready || !FontService.ready || (!test.ready && !BrightnessService.available)) { restart(); return; }
            if (!test.ready) {
                CompositorService.backend = backend;
                for (let i = 0; i < 7; i++) workspaces.append({id: i + 1, isActive: i === 0, isOccupied: i % 2 === 1});
                Settings.bar.workspaceCount = 7; Settings.bar.style = "style1"; Settings.bar.iconWorkspace = "pacman";
                CompositorService.syncWorkspaces();
                setup(horizontal); setup(vertical);
                window.requestActivate(); test.buildSteps(); test.ready = true;
                interval = 600; restart(); return;
            }
            if (test.pending) test.pending.verify();
            if (test.step >= test.steps.length) {
                console.log(test.failed ? "BAR1_FAIL" : "BAR1_PASS"); finish.running = true; return;
            }
            test.pending = test.steps[test.step++]; test.caption = test.pending.caption;
            test.pending.action(); interval = test.pending.delay; restart();
        }
    }
    Timer { interval: 22000; running: true; onTriggered: { test.check(false, "timeout at step " + test.step + ", brightness=" + BrightnessService.available); finish.running = true; } }
}
