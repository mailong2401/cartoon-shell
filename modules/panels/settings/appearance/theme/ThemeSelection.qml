import QtQuick
import QtQuick.Layouts
import "." as Com
import qs.services
import qs.commons
import qs.components

RowLayout {
    id: themeSelection
    spacing: ScalerService.s(12)

    CustomText {
        name: lang.appearance?.theme_label || "Chủ đề:"
        size: "small"
        isBold: true
        Layout.fillWidth: true
        Layout.minimumWidth: 0
        elide: Text.ElideRight
    }

    Row {
        spacing: ScalerService.s(12)

        // Light Theme Card
        Com.ThemeCard {
            width: ScalerService.s(80)
            height: ScalerService.s(64)
            type: "light"
            isSelected: theme.type === "light"
            label: lang.appearance?.theme_light || "Sáng"
            onClicked: {
                // Set theme to matugen and mode to light
                ThemeService.changeTheme("matugen");
                Settings.appearance.mode = "light";
            }
        }

        // Dark Theme Card
        Com.ThemeCard {
            width: ScalerService.s(80)
            height: ScalerService.s(64)
            type: "dark"
            isSelected: theme.type === "dark"
            label: lang.appearance?.theme_dark || "Tối"
            onClicked: {
                ThemeService.changeTheme("matugen");
                Settings.appearance.mode = "dark";
            }
        }
    }
}
