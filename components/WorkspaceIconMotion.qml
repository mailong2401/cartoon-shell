import QtQuick

// Animate the artwork without moving its input target or workspace position.
Item {
    id: root
    property bool hovered: false
    property bool pressed: false
    property bool motionEnabled: true
    property real pointerX: 0
    property real hoverAmount: hovered && motionEnabled ? 1 : 0
    property real pressAmount: pressed && motionEnabled ? 1 : 0
    property real clickProgress: 1
    property real idleOffset: 0
    property real idleRotation: 0
    property real idleScale: 0
    property real horizontalOffset: 0
    property real lean: hoverAmount * Math.max(-1, Math.min(1, pointerX)) * 3
    readonly property real bounce: Math.sin(clickProgress * Math.PI)

    function playClick() {
        if (motionEnabled) clickAnimation.restart();
    }

    Behavior on hoverAmount { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
    Behavior on pressAmount { NumberAnimation { duration: 65; easing.type: Easing.OutQuad } }
    Behavior on lean { NumberAnimation { duration: 90; easing.type: Easing.OutCubic } }
    rotation: lean + idleRotation
    scale: 1 + hoverAmount * 0.065 + bounce * 0.07 + idleScale
    transform: [
        Translate {
            x: root.horizontalOffset
            y: root.idleOffset + root.height * (-0.045 * root.hoverAmount - 0.055 * root.bounce + 0.035 * root.pressAmount)
        },
        Scale {
            origin.x: root.width / 2
            origin.y: root.height / 2
            xScale: 1 + root.pressAmount * 0.07
            yScale: 1 - root.pressAmount * 0.14
        }
    ]

    NumberAnimation {
        id: clickAnimation
        target: root
        property: "clickProgress"
        from: 0
        to: 1
        duration: 300
        easing.type: Easing.OutCubic
    }
    onMotionEnabledChanged: {
        if (!motionEnabled) {
            clickAnimation.stop();
            clickProgress = 1;
        }
    }
}
