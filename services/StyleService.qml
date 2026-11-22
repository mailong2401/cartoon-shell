pragma Singleton

import QtQuick
import Quickshell
import qs.commons

Singleton {
    readonly property bool retro: Settings.appearance.theme === "retro-pixel"
    readonly property int pixel: Math.max(1, Math.round(ScalerService.s(1)))

    function radius(value) {
        return retro ? 0 : ScalerService.s(value);
    }

    function borderWidth(value) {
        return retro ? pixel : ScalerService.s(value);
    }
}
