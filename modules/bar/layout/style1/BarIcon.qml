import QtQuick
import QtQuick.Window
import qs.commons
import qs.components
import qs.services

// Each gesture moves only the artwork; the input target stays in place.
WorkspaceIconMotion {
    id: root
    property string path: ""
    property string name: ""
    property bool imageStyle: true
    property string motionType: "breathe"
    property bool selected: false
    property bool animationsEnabled: true
    property real idlePhase: 0
    property int idleIndex: 0
    property real activity: 0
    property color iconColor: ThemeService.theme.button.text
    property real idleAmount: motionEnabled && !hovered && !pressed && !selected ? 1 : 0
    readonly property bool idleAnimating: motionEnabled && idleAmount > 0.001
    readonly property real wave: idleAnimating ? Math.sin((idlePhase + idleIndex * 0.173) * Math.PI * 2) * idleAmount : 0
    readonly property int direction: motionType === "previous" ? -1 : motionType === "next" ? 1 : 0
    readonly property int trayX: name === "keyboard_arrow_left" ? -1 : name === "keyboard_arrow_right" ? 1 : 0
    readonly property int trayY: name === "keyboard_arrow_up" ? -1 : name === "keyboard_arrow_down" ? 1 : 0
    readonly property real clickWave: motionEnabled ? Math.sin(clickProgress * Math.PI * 4) * (1 - clickProgress) : 0
    // [idle lift, idle turn, idle scale, hover lift, hover turn, hover scale,
    //  click lift, click turn, click scale, click horizontal, click squeeze]
    readonly property var gesture: {
        switch (motionType) {
        case "previous": return [0, 0, .004, 0, -3, .025, 0, -5, .02, -.16, .025];
        case "next": return [0, 0, .004, 0, 3, .025, 0, 5, .02, .16, .025];
        case "play": return [0, 0, .012 + activity * .008, -.015, -3, .055, -.035, -6, .1, .025, .06];
        case "pause": return [0, 0, .008, 0, 0, .035, .025, 0, -.055, 0, -.06];
        case "clock": return [0, .5, .002, -.01, 0, .015, -.015, 2, .02, 0, .015];
        case "sun": return [0, 3, .008, -.02, 12, .035, 0, 28, .04, 0, 0];
        case "weather": return [-.025, .5, .003, -.04, -2, .025, -.065, 3, .04, .025, .03];
        case "flag": return [-.008, 2.2, 0, -.015, -6, .02, -.015, 12, .015, .035, .075];
        case "cpu": return [0, .8, .004 + activity * .008, 0, 5, .035, 0, 12, -.025, 0, .025];
        case "ram": return [0, 0, .005 + activity * .006, -.015, 0, .025, .015, 0, .025, 0, .11];
        case "tray": return [-.012, 0, 0, -.025, 0, .03, -.06, 0, .025, 0, .02];
        case "bluetooth": return [0, 1.2, .004, -.01, -7, .025, 0, 9, .025, 0, .035];
        case "wifi": return [0, 0, .009, -.025, 0, .045, -.035, 0, .075, 0, -.045];
        case "speaker": return [0, 0, .004, 0, -3, .035, 0, 0, .035, .025, .025];
        case "brightness": return [0, 1.4, .007, 0, 15, .025, 0, 35, .035, 0, 0];
        case "battery": return [-.006 * activity, 0, .003 + activity * .012, -.015, -3, .025, -.025, -5, .045, 0, .055];
        case "power": return [0, 0, .003, 0, 0, .045, .025, 0, -.065, 0, -.035];
        default: return [0, 0, .005, -.02, 0, .035, -.025, 0, .045, 0, .03];
        }
    }
    motionEnabled: animationsEnabled && visible && enabled && (Window.window?.visible ?? false)
    idleOffset: height * (motionType === "tray" ? .012 * trayY : gesture[0]) * wave
    idleRotation: gesture[1] * wave
    idleScale: gesture[2] * wave
    horizontalOffset: width * (direction * (.065 * hoverAmount + .008 * wave)
        + (motionType === "tray" ? trayX * (.03 * hoverAmount + .06 * bounce + .012 * wave) : 0) + gesture[9] * bounce
        + (motionType === "speaker" ? .035 * clickWave : 0))
    lean: (motionType === "tray" && selected ? 180 : 0) + gesture[4] * hoverAmount
    rotation: lean + idleRotation + gesture[7] * bounce
        + (motionType === "bluetooth" ? 7 * clickWave : 0)
    scale: 1 + idleScale + gesture[5] * hoverAmount + gesture[8] * bounce
    transform: [
        Translate {
            x: root.horizontalOffset
            y: root.idleOffset + root.height * ((root.motionType === "tray" ? root.trayY * (.03 * root.hoverAmount + .06 * root.bounce)
                : root.gesture[3] * root.hoverAmount + root.gesture[6] * root.bounce) + .025 * root.pressAmount)
        },
        Scale {
            origin.x: root.width / 2; origin.y: root.height / 2
            xScale: 1 + root.gesture[10] * root.bounce + .035 * root.pressAmount
            yScale: 1 - root.gesture[10] * root.bounce - .07 * root.pressAmount
        }
    ]
    Behavior on idleAmount { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
    ThemedIcon {
        anchors.fill: parent
        visible: root.imageStyle && root.path !== ""
        iconSource: root.path ? Directories.assetsPath + "/" + root.path.replace(/^\/+/, "") : ""
    }
    IconText {
        anchors.centerIn: parent
        visible: !root.imageStyle || root.path === ""
        name: root.name
        textColor: root.iconColor
        font.pixelSize: Math.min(root.width, root.height)
    }
}
