import QtQuick
import QtQuick.Window
import qs.services

Item {
    id: root
    objectName: "pacman-workspaces"

    property var workspaces: []
    property bool vertical: false
    property real slotSize: ScalerService.s(32)
    property real spacing: ScalerService.s(vertical ? 0 : 4)
    property real animationProgress: 1
    readonly property int count: workspaces.length
    readonly property real pitch: slotSize + spacing
    readonly property real spriteSize: slotSize * 0.92
    readonly property int activeIndex: workspaces.findIndex(workspace => workspace.isActive)
    readonly property bool moving: travel.running
    readonly property bool motionEnabled: visible && enabled && animationProgress > 0.2
        && (Window.window?.visible ?? false)
    readonly property bool ghostsAnimating: motionEnabled
        && workspaces.some((workspace, index) => workspace.exists && !consumed(index))
    readonly property bool emptyAnimating: motionEnabled
        && workspaces.some((workspace, index) => !workspace.exists && !consumed(index))
    property real ghostPhase: 0
    property int hoveredIndex: -1
    property int pressedIndex: -1
    property int focusedIndex: -1
    property real pointerX: 0

    // Position is measured in slots, so scaling or rotating the bar stays aligned.
    property real position: 0
    property int direction: 1
    property bool initialized: false
    property bool ready: false
    readonly property int facing: vertical ? (direction > 0 ? 90 : 270) : (direction > 0 ? 0 : 180)

    signal workspaceRequested(string workspaceId)
    signal wheel(var event)

    implicitWidth: vertical ? slotSize : Math.max(0, count * pitch - spacing)
    implicitHeight: vertical ? Math.max(0, count * pitch - spacing) : slotSize
    opacity: animationProgress > 0.2 ? 1 : 0

    function settle() {
        travel.stop();
        position = Math.max(0, activeIndex);
        initialized = activeIndex >= 0;
    }

    function followWorkspace() {
        if (!ready) return;
        if (!initialized || !motionEnabled || activeIndex < 0 || position > count - 1) {
            settle();
            return;
        }
        const target = activeIndex;
        const distance = Math.abs(target - position);
        if (moving && Number(travel.to) === target) return;
        if (distance < 0.001) {
            settle();
            return;
        }

        // Retarget from the current on-screen position, including rapid reversals.
        travel.stop();
        direction = target > position ? 1 : -1;
        travel.from = position;
        travel.to = target;
        travel.duration = Math.min(680, 180 + distance * 80);
        travel.start();
    }

    function consumed(at) {
        // Only hide the icon under Pacman; passed workspaces return immediately.
        return activeIndex >= 0 && Math.abs(at - position) < 0.42;
    }

    function activate(index) {
        if (!enabled || !visible || index < 0 || index >= count) return;
        workspaceSlots.itemAt(index)?.playClick();
        playerMotion.playClick();
        SoundService.playSound("pick");
        workspaceRequested(String(workspaces[index].id));
    }

    onActiveIndexChanged: followWorkspace()
    onCountChanged: {
        if (hoveredIndex >= count) hoveredIndex = -1;
        if (pressedIndex >= count) pressedIndex = -1;
        if (focusedIndex >= count) focusedIndex = -1;
        if (ready) Qt.callLater(followWorkspace);
    }
    onMotionEnabledChanged: if (ready && !motionEnabled) settle()
    onVerticalChanged: if (ready) settle()
    Component.onCompleted: {
        ready = true;
        settle();
    }

    NumberAnimation {
        id: travel
        target: root
        property: "position"
        easing.type: Easing.InOutSine
    }

    // One shared clock for idle ghosts and empty-workspace power pellets.
    NumberAnimation {
        target: root
        property: "ghostPhase"
        from: 0
        to: 1
        duration: 1400
        loops: Animation.Infinite
        running: root.ghostsAnimating || root.emptyAnimating
    }

    // A numeric model keeps the input targets alive when compositor data refreshes.
    Repeater {
        id: workspaceSlots
        model: root.count
        Item {
            id: slot
            required property int index
            objectName: "workspace-slot-" + index
            readonly property var workspace: root.workspaces[index]
            readonly property bool eaten: root.consumed(index)
            width: root.slotSize
            height: root.slotSize
            x: root.vertical ? (root.width - width) / 2 : index * root.pitch
            y: root.vertical ? index * root.pitch : (root.height - height) / 2

            activeFocusOnTab: true
            onActiveFocusChanged: {
                if (activeFocus) root.focusedIndex = index;
                else if (root.focusedIndex === index) root.focusedIndex = -1;
            }
            function playClick() { iconMotion.playClick(); }
            Accessible.role: Accessible.Button
            Accessible.name: "Workspace " + workspace?.id
            Accessible.checked: !!workspace?.isActive
            Accessible.onPressAction: root.activate(index)
            Keys.onReturnPressed: root.activate(index)
            Keys.onSpacePressed: root.activate(index)

            WorkspaceIconMotion {
                id: iconMotion
                objectName: "workspace-icon-motion-" + slot.index
                anchors.centerIn: parent
                width: root.spriteSize
                height: width
                hovered: hit.containsMouse || slot.activeFocus
                pressed: hit.pressed
                motionEnabled: root.motionEnabled
                pointerX: hit.containsMouse ? (hit.mouseX / slot.width - 0.5) * 2 : 0

                PacmanPellet {
                    objectName: "workspace-empty-" + slot.index
                    anchors.centerIn: parent
                    width: root.spriteSize
                    height: width
                    phase: root.ghostPhase + slot.index * 0.14
                    eaten: slot.eaten
                    hoverAmount: iconMotion.hoverAmount
                    visible: !slot.workspace?.exists
                }

                PacmanGhost {
                    objectName: "workspace-ghost-" + slot.index
                    anchors.centerIn: parent
                    width: root.spriteSize
                    height: width
                    phase: root.ghostPhase + slot.index * 0.17
                    lookX: hit.containsMouse ? (hit.mouseX / slot.width - 0.5) * 2
                        : root.moving ? (root.vertical ? 0 : root.position - slot.index)
                        : Math.sin(phase * Math.PI * 2) * 0.65
                    lookY: hit.containsMouse ? (hit.mouseY / slot.height - 0.5) * 2
                        : root.moving && root.vertical ? root.position - slot.index : 0
                    transform: Translate {
                        y: root.slotSize * 0.035 * Math.sin((root.ghostPhase + slot.index * 0.17) * Math.PI * 2)
                    }
                    visible: !!slot.workspace?.exists
                    opacity: slot.eaten ? 0 : 1
                    scale: slot.eaten ? 0.7 : 1
                    Behavior on opacity {
                        enabled: targetValue < 1
                        NumberAnimation { duration: 100 }
                    }
                    Behavior on scale {
                        enabled: targetValue < 1
                        NumberAnimation { duration: 160; easing.type: Easing.OutCubic }
                    }
                }
            }

            MouseArea {
                id: hit
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onEntered: { root.hoveredIndex = slot.index; root.pointerX = (mouseX / width - 0.5) * 2; }
                onExited: if (root.hoveredIndex === slot.index) root.hoveredIndex = -1
                onPositionChanged: root.pointerX = (mouseX / width - 0.5) * 2
                onPressedChanged: {
                    if (pressed) root.pressedIndex = slot.index;
                    else if (root.pressedIndex === slot.index) root.pressedIndex = -1;
                }
                onClicked: root.activate(slot.index)
                onWheel: event => root.wheel(event)
            }
        }
    }

    WorkspaceIconMotion {
        id: playerMotion
        objectName: "workspace-player-motion"
        z: 2
        width: root.spriteSize
        height: width
        x: root.vertical ? (root.width - width) / 2 : root.slotSize / 2 + root.position * root.pitch - width / 2
        y: root.vertical ? root.slotSize / 2 + root.position * root.pitch - height / 2 : (root.height - height) / 2
        hovered: !root.moving && (root.hoveredIndex === root.activeIndex || root.focusedIndex === root.activeIndex)
        pressed: !root.moving && root.pressedIndex === root.activeIndex
        motionEnabled: root.motionEnabled
        pointerX: root.hoveredIndex === root.activeIndex ? root.pointerX : 0
        visible: root.activeIndex >= 0

        PacmanSprite {
            id: pacman
            objectName: "workspace-pacman"
            anchors.fill: parent
            facing: root.facing
        }
    }

    SequentialAnimation {
        running: root.moving && root.motionEnabled
        loops: Animation.Infinite
        NumberAnimation { target: pacman; property: "mouth"; from: 0.08; to: 0.78; duration: 85 }
        NumberAnimation { target: pacman; property: "mouth"; from: 0.78; to: 0.08; duration: 85 }
        onRunningChanged: if (!running) pacman.mouth = 0.32
    }
}
