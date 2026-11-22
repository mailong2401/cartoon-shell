import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import qs.commons
import qs.components
import qs.services
import "." as Com

ColumnLayout {
    id: root
    Layout.fillWidth: true
    spacing: ScalerService.s(8)
    readonly property bool compact: width < ScalerService.s(650)
    readonly property bool vietnamese: Settings.general.lang === "vi"

    CustomText {
        name: root.vietnamese ? "Bộ giao diện" : "Theme library"
        size: root.compact ? "small" : "normal"
        isBold: true
    }
    CustomText {
        Layout.fillWidth: true
        name: root.vietnamese ? "Chọn Cartoon gốc hoặc Pixel. Áp dụng đồng bộ màu sắc, biểu tượng, chữ và khung cửa sổ." : "Choose Cartoon or Pixel for coordinated colors, icons, fonts and window frames."
        size: root.compact ? "xs" : "small"
        wrapMode: Text.WordWrap
        textColor: theme.primary.dim_foreground
    }
    GridLayout {
        Layout.fillWidth: true
        columns: 2
        uniformCellWidths: true
        columnSpacing: ScalerService.s(10)
        rowSpacing: ScalerService.s(10)
        Com.ThemePackCard {
            objectName: "restore-retro-theme"
            compact: root.compact
            title: root.vietnamese ? "Cartoon · Gốc" : "Cartoon · Original"
            description: root.vietnamese ? "Góc bo mềm, icon nhiều màu và font chữ quen thuộc." : "Soft corners, colorful icons and the original typography."
            checked: !StyleService.retro
            pixelPreview: false
            onClicked: {
                if (StyleService.retro) ThemeService.restorePreviousTheme();
            }
        }
        Com.ThemePackCard {
            objectName: "apply-retro-theme"
            compact: root.compact
            title: "Pixel"
            description: root.vietnamese ? "Viền đậm, icon pixel, chữ lớn và khung cổ điển." : "Bold outlines, pixel icons, larger text and classic frames."
            checked: StyleService.retro
            pixelPreview: true
            onClicked: {
                if (!StyleService.retro) ThemeService.changeTheme("retro-pixel");
            }
        }
    }
}
