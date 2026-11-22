import QtQuick
import QtQuick.Layouts
import Quickshell.Bluetooth
import Quickshell.Services.UPower
import Quickshell.Services.Pipewire
import qs.commons
import qs.services

BarSection {
    id: root
    property var sink: Pipewire.defaultAudioSink
    property var batteryDevice: UPower.displayDevice
    property var adapter: Bluetooth.defaultAdapter
    property var network: NetworkService
    property var brightness: BrightnessService
    property bool trayAvailable: TrayService.hasTray
    property real volumeWheel: 0
    property real brightnessWheel: 0
    onSinkChanged: volumeWheel = 0
    readonly property int volume: Math.round((sink?.audio?.volume ?? 0) * 100)
    readonly property int batteryPercent: Math.round(Math.max(0, Math.min(1, Number(batteryDevice?.percentage) || 0)) * 100)
    readonly property string batteryState: batteryDevice ? UPowerDeviceState.toString(batteryDevice.state) : "Unknown"
    readonly property bool charging: batteryState === "Charging"
    readonly property bool disconnected: network.connectedWifi === "Disconnected"
    readonly property string trayArrow: Settings.bar.position === "bottom" ? "keyboard_arrow_up"
        : Settings.bar.position === "left" ? "keyboard_arrow_right"
        : Settings.bar.position === "right" ? "keyboard_arrow_left" : "keyboard_arrow_down"
    // A numeric model preserves click feedback while service values update.
    readonly property var entries: [
        {key: "tray", panel: "tray", visible: trayAvailable, path: "", glyph: trayArrow, image: false,
            kind: "tray", label: "", title: "System tray"},
        {key: "bluetooth", panel: "bluetooth", visible: Settings.bar.bluetooth.active !== false,
            path: "settings/bluetooth.png", glyph: adapter?.enabled ? "bluetooth" : "bluetooth_disabled",
            image: Settings.bar.bluetooth.style === 1 && Boolean(adapter?.enabled), kind: "bluetooth", label: "",
            title: "Bluetooth: " + (adapter?.enabled ? "on" : "off")},
        {key: "wifi", panel: "wifi", visible: Settings.bar.wifi.active !== false,
            path: disconnected ? "wifi/no-wifi.png" : network.wifi_icon,
            glyph: disconnected ? "wifi_off" : Settings.bar.wifi.style === 3 ? network.wifi_icon_text_2 : network.wifi_icon_text_1,
            image: Settings.bar.wifi.style === 1, kind: "wifi", label: "", title: "Network: " + network.connectedWifi},
        {key: "volume", panel: "mixer", visible: Settings.bar.volume.active !== false,
            path: sink?.audio?.muted || volume === 0 ? "volume/mute.png" : "volume/volume.png",
            glyph: !sink?.audio || sink.audio.muted || volume === 0 ? "volume_off" : volume < 60 ? "volume_down" : "volume_up",
            image: Settings.bar.volume.style === 1, kind: "speaker",
            label: !vertical && Settings.bar.volume.style === 1 ? (sink?.audio ? volume + "%" : "—") : "",
            title: sink?.audio ? "Volume: " + volume + "%" + (sink.audio.muted ? ", muted" : "") : "Audio output unavailable"},
        {key: "brightness", panel: "", visible: Settings.bar.brightness.active !== false,
            path: "bright/brightness.png", glyph: "brightness_6", image: Settings.bar.brightness.style === 1,
            kind: "brightness", label: "", title: "Brightness: " + Math.round(brightness.currentBrightness * 100) + "%"},
        {key: "battery", panel: "battery", visible: Boolean(batteryDevice?.isLaptopBattery) && Settings.bar.battery.active !== false,
            path: charging ? "battery/charge.png" : batteryPercent <= 30 ? "battery/battery-1.png" : batteryPercent <= 60 ? "battery/battery-2.png" : batteryPercent <= 90 ? "battery/battery-3.png" : "battery/full.png",
            glyph: charging ? "battery_charging_full" : batteryPercent <= 15 ? "battery_1_bar"
                : batteryPercent <= 30 ? "battery_2_bar" : batteryPercent <= 45 ? "battery_3_bar"
                : batteryPercent <= 60 ? "battery_4_bar" : batteryPercent <= 75 ? "battery_5_bar"
                : batteryPercent <= 90 ? "battery_6_bar" : "battery_full", image: Settings.bar.battery.style !== 2,
            kind: "battery", label: !vertical ? batteryPercent + "%" : "",
            title: "Battery: " + batteryPercent + "%, " + batteryState},
        {key: "dashboard", panel: "dashboard", visible: true, path: "system/poweroff.png", glyph: "power_settings_new",
            image: true, kind: "power", label: "", title: "Dashboard and session controls"}
    ]
    implicitWidth: vertical ? ScalerService.s(40) : content.implicitWidth + padding * 2
    implicitHeight: vertical ? content.implicitHeight + padding * 2 : ScalerService.s(50)

    function toggleMute() {
        if (sink?.audio) sink.audio.muted = !sink.audio.muted;
    }
    function adjust(key, event) {
        const angle = event.angleDelta.y || event.angleDelta.x;
        const amount = angle || ((event.pixelDelta?.y || event.pixelDelta?.x || 0) * 3);
        if (key === "volume") {
            if (!sink?.audio) return;
            volumeWheel += amount;
            const steps = Math.trunc(volumeWheel / 120);
            if (!steps) return;
            volumeWheel -= steps * 120;
            sink.audio.volume = Math.round(Math.max(0, Math.min(1.5, sink.audio.volume + steps * 0.05)) * 100) / 100;
            if (steps > 0 && sink.audio.muted) sink.audio.muted = false;
        } else if (key === "brightness") {
            brightnessWheel += amount;
            const steps = Math.trunc(brightnessWheel / 120);
            if (!steps) return;
            brightnessWheel -= steps * 120;
            brightness.changeBright(steps * 0.05);
        }
    }
    GridLayout {
        id: content
        anchors.fill: parent
        anchors.margins: root.padding
        columns: root.vertical ? 1 : 7
        rowSpacing: ScalerService.s(2)
        columnSpacing: ScalerService.s(5)
        Repeater {
            model: 7
            BarIconButton {
                required property int index
                readonly property var entry: root.entries[index]
                objectName: "bar-" + entry.key
                visible: entry.visible
                enabled: entry.key !== "brightness" || (root.brightness.available ?? true)
                Layout.fillHeight: true
                Layout.fillWidth: true
                panelName: entry.panel
                text: entry.title
                accessibleDescription: entry.key === "volume" ? "Scroll to adjust; right-click to mute" : entry.key === "brightness" ? "Scroll to adjust; click to show brightness" : ""
                path: entry.path
                name: entry.glyph
                label: entry.label
                readoutWidth: entry.label ? ScalerService.s(38) : 0
                imageStyle: entry.image
                motionType: entry.kind
                activity: entry.key === "battery" && root.charging ? 1 : 0
                iconSize: ScalerService.s(root.vertical ? 22 : 32)
                idlePhase: root.idlePhase
                idleIndex: 8 + index
                animationsEnabled: root.animationsEnabled
                wheelEnabled: entry.key === "brightness" || (entry.key === "volume" && Boolean(root.sink?.audio))
                secondaryEnabled: entry.key === "volume" && Boolean(root.sink?.audio)
                onClicked: if (entry.key === "brightness") root.brightness.showOsd()
                onWheel: event => root.adjust(entry.key, event)
                onSecondaryClicked: root.toggleMute()
            }
        }
    }
}
