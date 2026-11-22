import QtQuick
import qs.commons
import qs.components
import qs.services

Rectangle {
    property bool vertical: Settings.bar.position === "left" || Settings.bar.position === "right"
    property real animationProgress: 1
    property real idlePhase: 0
    property bool animationsEnabled: true
    property real padding: ScalerService.s(4)
    implicitHeight: ScalerService.s(50)
    color: ThemeService.theme.primary.background
    radius: ScalerService.s(Settings.appearance.radius2)
    border.color: ThemeService.theme.button.border
    border.width: Settings.appearance.enableBorder ? StyleService.borderWidth(3) : 0
    opacity: animationProgress
    RetroFrame {}
}
