pragma Singleton

import QtQuick
import Quickshell
import qs.commons

Singleton {
    readonly property var bundledFamilies: ["VT323", "Pixelify Sans"]
    readonly property bool ready: terminal.status === FontLoader.Ready && display.status === FontLoader.Ready
        && devanagari.status === FontLoader.Ready && arabic.status === FontLoader.Ready
        && hebrew.status === FontLoader.Ready && thai.status === FontLoader.Ready
        && bengali.status === FontLoader.Ready
        && gurmukhi.status === FontLoader.Ready
        && gujarati.status === FontLoader.Ready
        && tamil.status === FontLoader.Ready
        && telugu.status === FontLoader.Ready
        && kannada.status === FontLoader.Ready
        && malayalam.status === FontLoader.Ready
        && khmer.status === FontLoader.Ready
        && lao.status === FontLoader.Ready
        && myanmar.status === FontLoader.Ready
    readonly property string family: {
        // Touch the loaders so bundled families are registered before use.
        const available = ready;
        return Settings.appearance.font || "ComicShannsMono Nerd Font";
    }
    readonly property string terminalFamily: terminal.name || "VT323"
    readonly property string displayFamily: display.name || "Pixelify Sans"

    // VT323 has a smaller visible glyph body than the regular UI font.
    function pixelSize(value, preferred) {
        const pixelTheme = Settings.appearance.theme === "retro-pixel";
        const selected = preferred || family;
        const multiplier = pixelTheme ? (selected === terminalFamily ? 1.4 : 1.2) : 1;
        return ScalerService.s(value * multiplier);
    }

    function textFamily(text, preferred) {
        const registered = ready;
        if (/[\u0900-\u097f]/.test(text)) return devanagari.name || "Noto Sans Devanagari";
        if (/[\u0600-\u06ff]/.test(text)) return arabic.name || "Noto Sans Arabic";
        if (/[\u0590-\u05ff]/.test(text)) return hebrew.name || "Noto Sans Hebrew";
        if (/[\u0e00-\u0e7f]/.test(text)) return thai.name || "Noto Sans Thai";
        if (/[\u0980-\u09ff]/.test(text)) return bengali.name || "Noto Sans Bengali";
        if (/[\u0a00-\u0a7f]/.test(text)) return gurmukhi.name || "Noto Sans Gurmukhi";
        if (/[\u0a80-\u0aff]/.test(text)) return gujarati.name || "Noto Sans Gujarati";
        if (/[\u0b80-\u0bff]/.test(text)) return tamil.name || "Noto Sans Tamil";
        if (/[\u0c00-\u0c7f]/.test(text)) return telugu.name || "Noto Sans Telugu";
        if (/[\u0c80-\u0cff]/.test(text)) return kannada.name || "Noto Sans Kannada";
        if (/[\u0d00-\u0d7f]/.test(text)) return malayalam.name || "Noto Sans Malayalam";
        if (/[\u1780-\u17ff]/.test(text)) return khmer.name || "Noto Sans Khmer";
        if (/[\u0e80-\u0eff]/.test(text)) return lao.name || "Noto Sans Lao";
        if (/[\u1000-\u109f]/.test(text)) return myanmar.name || "Noto Sans Myanmar";
        return preferred;
    }

    FontLoader { id: terminal; source: Qt.resolvedUrl("../assets/fonts/vt323/VT323-Regular.ttf") }
    FontLoader { id: display; source: Qt.resolvedUrl("../assets/fonts/pixelify-sans/PixelifySans.ttf") }
    FontLoader { id: devanagari; source: Qt.resolvedUrl("../assets/fonts/noto-sans-devanagari/NotoSansDevanagari.ttf") }
    FontLoader { id: arabic; source: Qt.resolvedUrl("../assets/fonts/noto-sans-arabic/NotoSansArabic.ttf") }
    FontLoader { id: hebrew; source: Qt.resolvedUrl("../assets/fonts/noto-sans-hebrew/NotoSansHebrew.ttf") }
    FontLoader { id: thai; source: Qt.resolvedUrl("../assets/fonts/noto-sans-thai/NotoSansThai.ttf") }
    FontLoader { id: bengali; source: Qt.resolvedUrl("../assets/fonts/noto-sans-bengali/NotoSansBengali.ttf") }
    FontLoader { id: gurmukhi; source: Qt.resolvedUrl("../assets/fonts/noto-sans-gurmukhi/NotoSansGurmukhi.ttf") }
    FontLoader { id: gujarati; source: Qt.resolvedUrl("../assets/fonts/noto-sans-gujarati/NotoSansGujarati.ttf") }
    FontLoader { id: tamil; source: Qt.resolvedUrl("../assets/fonts/noto-sans-tamil/NotoSansTamil.ttf") }
    FontLoader { id: telugu; source: Qt.resolvedUrl("../assets/fonts/noto-sans-telugu/NotoSansTelugu.ttf") }
    FontLoader { id: kannada; source: Qt.resolvedUrl("../assets/fonts/noto-sans-kannada/NotoSansKannada.ttf") }
    FontLoader { id: malayalam; source: Qt.resolvedUrl("../assets/fonts/noto-sans-malayalam/NotoSansMalayalam.ttf") }
    FontLoader { id: khmer; source: Qt.resolvedUrl("../assets/fonts/noto-sans-khmer/NotoSansKhmer.ttf") }
    FontLoader { id: lao; source: Qt.resolvedUrl("../assets/fonts/noto-sans-lao/NotoSansLao.ttf") }
    FontLoader { id: myanmar; source: Qt.resolvedUrl("../assets/fonts/noto-sans-myanmar/NotoSansMyanmar.ttf") }
}
