pragma Singleton

import QtQuick
import Quickshell
import qs.commons
import "../utils/IconTheme.js" as IconTheme

Singleton {
    readonly property string themeName: Settings.appearance.iconTheme === "pixel" ? "pixel" : "classic"

    function assetSource(source, selectedTheme) {
        if (selectedTheme !== "pixel")
            return source;
        const name = IconTheme.assetName(source, Directories.assetsPath);
        return name ? Directories.assetsPath + "/icons/pixel/" + name + ".png" : source;
    }

    function glyphSource(name, selectedTheme) {
        if (selectedTheme !== "pixel")
            return "";
        const icon = IconTheme.glyphName(name);
        return icon ? Directories.assetsPath + "/icons/pixel/" + icon + ".png" : "";
    }

    function glyphRotation(name) {
        return IconTheme.glyphRotation(name);
    }
}
