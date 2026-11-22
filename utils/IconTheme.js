.pragma library

// Paths are relative to assets/. Unmapped artwork keeps its native resolution.
var assets = {
    "system/setting.png": "settings", "system/poweroff.png": "power",
    "system/sys-reboot.png": "reboot", "system/sys-sleep.png": "sleep",
    "system/sys-lock.png": "lock", "system/sys-exit.png": "logout",
    "system/mixer.png": "mixer", "launcher/dashboard.png": "launcher",
    "launcher/dashboard": "launcher", "launcher/win11.svg": "launcher",
    "launcher/search.png": "search", "cpu/cpu.png": "cpu",
    "panel/memory.png": "memory", "wifi/wifi.png": "wifi-full",
    "wifi/wifi_2.png": "wifi-medium", "wifi/wifi_1.png": "wifi-low",
    "wifi/no-wifi.png": "wifi-off", "settings/bluetooth.png": "bluetooth",
    "volume/volume.png": "volume-high", "volume/mute.png": "volume-mute",
    "bright/brightness.png": "brightness", "battery/battery-3.png": "battery-full",
    "battery/full.png": "battery-full", "battery/battery-1.png": "battery-low",
    "battery/low.png": "battery-low", "battery/charge.png": "battery-charge",
    "settings/home.png": "home", "settings/paint-brush.png": "paint",
    "settings/network.png": "network", "settings/volume.png": "mixer",
    "settings/speedometer.png": "performance", "settings/keyboard.png": "keyboard",
    "settings/Wallpaper.png": "wallpaper", "settings/clock.png": "clock",
    "settings/fonts.png": "fonts", "settings/icons.png": "icons",
    "settings/effects.png": "effects", "settings/layout.png": "layout",
    "settings/theme.png": "paint", "settings/lockscreen.png": "lock",
    "settings/privacy.png": "privacy", "settings/mark.png": "info",
    "settings/languages.png": "language", "settings/time.png": "calendar",
    "settings/startup.png": "startup", "settings/behavior.png": "behavior",
    "settings/notification.png": "notifications", "dashboard/clock.png": "clock",
    "filebrowser/folder.png": "folder", "filebrowser/file.png": "file",
    "filebrowser/documents.png": "documents", "filebrowser/downloads.png": "downloads",
    "filebrowser/pictures.png": "pictures", "filebrowser/music.png": "music",
    "filebrowser/audio.png": "music", "filebrowser/video.png": "video",
    "filebrowser/zip.png": "archive", "filebrowser/rar.png": "archive",
    "filebrowser/config.png": "settings", "filebrowser/home.png": "home",
    "filebrowser/local.png": "disk",
    "weather/icon_weather_status/sun.png": "sun",
    "weather/icon_weather_status/night.png": "moon",
    "weather/icon_weather_status/cloudy.png": "cloud",
    "weather/icon_weather_status/cloudy_sunny.png": "sun-cloud",
    "weather/icon_weather_status/rain.png": "rain",
    "weather/icon_weather_status/thunder.png": "thunder",
    "weather/icon_weather_status/snowy.png": "snow",
    "weather/icon_weather_status/fog.png": "fog",
    "weather/icon_weather_status/mist.png": "fog"
};

var glyphs = {
    "settings": "settings", "power_settings_new": "power", "restart_alt": "reboot",
    "bedtime": "sleep", "dark_mode": "moon", "light_mode": "sun",
    "lock": "lock", "lock_open": "lock", "logout": "logout",
    "dashboard": "launcher", "apps": "launcher", "search": "search",
    "memory": "cpu", "memory_alt": "memory", "storage": "disk",
    "wifi": "wifi-full", "android_wifi_3_bar": "wifi-full",
    "signal_wifi_4_bar": "wifi-full", "wifi_2_bar": "wifi-medium",
    "network_wifi_3_bar": "wifi-medium", "wifi_1_bar": "wifi-low",
    "network_wifi_1_bar": "wifi-low", "wifi_off": "wifi-off",
    "bluetooth": "bluetooth", "bluetooth_connected": "bluetooth",
    "volume_up": "volume-high", "volume_down": "volume-medium",
    "volume_mute": "volume-low", "volume_off": "volume-mute",
    "brightness_1": "brightness", "brightness_2": "brightness",
    "brightness_3": "brightness", "brightness_4": "brightness",
    "brightness_5": "brightness", "brightness_6": "brightness",
    "brightness_7": "brightness", "brightness_high": "brightness",
    "battery_full": "battery-full", "battery_alert": "battery-low",
    "battery_charging_full": "battery-charge", "home": "home",
    "palette": "paint", "brush": "paint", "language": "network",
    "public": "network", "tune": "mixer", "equalizer": "mixer",
    "speed": "performance", "keyboard": "keyboard", "keyboard_alt": "keyboard",
    "keyboard_keys": "shortcuts", "wallpaper": "wallpaper",
    "schedule": "clock", "timer": "clock", "alarm": "clock",
    "nest_clock_farsight_analog": "clock", "font_download": "fonts",
    "text_fields": "fonts", "category": "icons", "auto_awesome": "effects",
    "mobile_layout": "panel", "dashboard_customize": "layout",
    "mouse": "cursor", "border_style": "border", "folder": "folder",
    "description": "documents", "download": "downloads", "image": "pictures",
    "music_note": "music", "movie": "video", "inventory_2": "archive",
    "play_arrow": "play", "pause": "pause", "skip_previous": "previous",
    "skip_next": "next", "close": "close", "add": "plus", "check": "check",
    "done": "check", "expand_more": "chevron", "expand_less": "chevron",
    "keyboard_arrow_down": "chevron", "keyboard_arrow_up": "chevron",
    "chevron_left": "chevron", "chevron_right": "chevron",
    "keyboard_arrow_left": "chevron", "keyboard_arrow_right": "chevron"
};

// Settings aliases share subjects with image mode, including older saved styles.
var settingsGlyphs = {
    "open_in_full": "border", "close_fullscreen": "layout",
    "format_paint": "paint", "captive_portal": "network",
    "brand_awareness": "mixer", "avg_pace": "performance",
    "info": "info", "translate": "language", "calendar_month": "calendar",
    "rocket_launch": "startup", "psychology_alt": "behavior",
    "notifications": "notifications", "privacy_tip": "privacy",
    "add_reaction": "icons", "wand_stars": "effects",
    "auto_awesome_mosaic": "layout", "remove": "minus",
    "delete": "trash", "warning": "warning", "refresh": "refresh",
    "accessibility_new": "accessibility", "battery_android_frame_4": "battery-full"
};
Object.keys(settingsGlyphs).forEach(function (name) { glyphs[name] = settingsGlyphs[name]; });

function assetName(source, assetsRoot) {
    var value = String(source || "");
    var base = String(assetsRoot || "").replace(/\/$/, "");
    if (value.indexOf("file://") === 0)
        value = value.slice(7);
    try { value = decodeURIComponent(value); } catch (error) {}
    if (value.indexOf(base + "/") !== 0)
        return "";
    var relative = value.slice(base.length + 1).replace(/^\/+/, "");
    return Object.prototype.hasOwnProperty.call(assets, relative) ? assets[relative] : "";
}

function glyphName(name) {
    return Object.prototype.hasOwnProperty.call(glyphs, name) ? glyphs[name] : "";
}

function glyphAsset(name) {
    var icon = glyphName(name);
    if (!icon) return "";
    var paths = Object.keys(assets);
    for (var i = 0; i < paths.length; i++) {
        if (assets[paths[i]] === icon) return paths[i];
    }
    return "icons/pixel/" + icon + ".png";
}

function glyphRotation(name) {
    if (name === "expand_less" || name === "keyboard_arrow_up") return 180;
    if (name === "chevron_left" || name === "keyboard_arrow_left") return 90;
    if (name === "chevron_right" || name === "keyboard_arrow_right") return -90;
    return 0;
}
