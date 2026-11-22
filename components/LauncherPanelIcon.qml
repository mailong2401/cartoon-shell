import QtQuick
import QtQuick.Window
import qs.commons
import qs.services

// All launcher icons share the panel clock, with a small stagger per icon.
WorkspaceIconMotion {
    id: root
    property string path: "launcher/dashboard.png"
    property string name: "apps"
    property url iconSource: ""
    property bool appIcon: false
    property bool animationsEnabled: true
    property real idlePhase: 0
    property int idleIndex: 0
    property real idleAmount: motionEnabled && !hovered && !pressed ? 1 : 0
    readonly property bool idleAnimating: motionEnabled && idleAmount > 0.001
    readonly property real idleWave: idleAmount > 0.001
        ? Math.sin((idlePhase + idleIndex * 0.137) * Math.PI * 2) : 0
    readonly property bool imageMode: appIcon || Settings.appearance.styleIcons !== "icon"

    implicitWidth: ScalerService.s(32)
    implicitHeight: implicitWidth
    motionEnabled: animationsEnabled && visible && enabled && opacity > 0.05
        && (Window.window?.visible ?? false)
    idleOffset: height * 0.02 * idleWave * idleAmount
    idleRotation: idleWave * 0.9 * idleAmount
    idleScale: idleWave * 0.012 * idleAmount
    Behavior on idleAmount { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }

    ThemedIcon {
        anchors.fill: parent
        visible: root.imageMode
        iconSource: root.iconSource.toString() || (Directories.assetsPath + "/" + root.path)
        asynchronous: root.appIcon
    }
    IconText {
        anchors.centerIn: parent
        visible: !root.imageMode
        name: root.name
        textColor: ThemeService.theme.button.text
        font.pixelSize: Math.min(root.width, root.height)
    }
}
