import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Window
import qs.components
import qs.services

AbstractButton {
    id: root
    property string panelName: ""
    property string path: ""
    property string name: ""
    property string label: ""
    property string secondaryLabel: ""
    property bool labelBefore: false
    property bool stacked: false
    property bool textOnly: false
    property real readoutWidth: 0
    property real readoutSize: ScalerService.s(15)
    property bool imageStyle: true
    property string motionType: "breathe"
    property bool animationsEnabled: true
    wheelEnabled: false
    property bool secondaryEnabled: false
    property real idlePhase: 0
    property int idleIndex: 0
    property real activity: 0
    property real iconSize: ScalerService.s(28)
    property color iconColor: ThemeService.theme.button.text
    readonly property bool panelOpen: panelName !== "" && VisibleService.getPanelVisible(panelName)
    readonly property alias iconMotion: artwork
    signal wheel(var event)
    signal secondaryClicked()

    implicitWidth: Math.max(ScalerService.s(36), (stacked ? Math.max(iconSize, readout.implicitWidth)
        : (textOnly ? 0 : iconSize) + (label || secondaryLabel ? Math.max(readoutWidth, readout.implicitWidth) + ScalerService.s(6) : 0)) + ScalerService.s(8))
    implicitHeight: stacked ? iconSize + (label ? readout.implicitHeight : 0) + ScalerService.s(8) : ScalerService.s(38)
    padding: ScalerService.s(4)
    hoverEnabled: true
    focusPolicy: Qt.StrongFocus
    opacity: enabled ? 1 : 0.4
    Accessible.name: text
    Accessible.description: accessibleDescription
    property string accessibleDescription: ""
    Accessible.checked: panelOpen
    Accessible.onPressAction: root.clicked()

    HoverHandler { id: pointer; cursorShape: root.enabled ? Qt.PointingHandCursor : Qt.ArrowCursor }
    MouseArea {
        id: auxiliaryInput
        anchors.fill: parent
        acceptedButtons: root.secondaryEnabled ? Qt.RightButton : Qt.NoButton
        onClicked: {
            artwork.playClick();
            root.secondaryClicked();
        }
        onWheel: event => {
            if (!root.wheelEnabled || !root.enabled) { event.accepted = false; return; }
            if (event.angleDelta.x === 0 && event.angleDelta.y === 0
                && (event.pixelDelta?.x || 0) === 0 && (event.pixelDelta?.y || 0) === 0) { event.accepted = false; return; }
            artwork.playClick();
            root.wheel(event);
        }
    }
    onClicked: {
        artwork.playClick();
        SoundService.playSound("pick");
        if (panelName !== "") VisibleService.togglePanel(panelName);
    }
    Keys.onReturnPressed: if (enabled) clicked()
    background: Rectangle {
        color: "transparent"
        radius: ScalerService.s(4)
        border.color: ThemeService.theme.button.border_select
        border.width: root.visualFocus ? ScalerService.s(1) : 0
    }
    contentItem: GridLayout {
        columns: root.stacked ? 1 : 2
        rowSpacing: 0
        columnSpacing: ScalerService.s(4)
        layoutDirection: root.labelBefore ? Qt.RightToLeft : Qt.LeftToRight
        BarIcon {
            id: artwork
            objectName: "bar-icon-motion"
            visible: !root.textOnly
            Layout.preferredWidth: root.iconSize
            Layout.preferredHeight: root.iconSize
            Layout.alignment: Qt.AlignCenter
            path: root.path
            name: root.name
            imageStyle: root.imageStyle
            motionType: root.motionType
            iconColor: root.iconColor
            hovered: root.hovered || root.visualFocus
            pressed: root.down || auxiliaryInput.pressed
            selected: root.panelOpen
            idlePhase: root.idlePhase
            idleIndex: root.idleIndex
            activity: root.activity
            animationsEnabled: root.animationsEnabled && root.enabled
            pointerX: root.hovered ? (pointer.point.position.x / Math.max(1, root.width) - 0.5) * 2 : 0
        }
        ColumnLayout {
            id: readout
            visible: root.label !== "" || root.secondaryLabel !== ""
            Layout.minimumWidth: root.readoutWidth
            Layout.fillWidth: true
            spacing: 0
            Text {
                Layout.fillWidth: true
                text: root.label
                color: ThemeService.theme.primary.foreground
                font.family: FontService.family
                font.pixelSize: root.readoutSize * (StyleService.retro ? 1.4 : 1)
                font.bold: true
                horizontalAlignment: root.stacked || root.textOnly ? Text.AlignHCenter : Text.AlignLeft
                elide: Text.ElideRight
                renderType: Text.NativeRendering
            }
            Text {
                Layout.fillWidth: true
                visible: root.secondaryLabel !== ""
                text: root.secondaryLabel
                color: ThemeService.theme.primary.dim_foreground
                font.family: FontService.family
                font.pixelSize: FontService.pixelSize(11, FontService.family)
                horizontalAlignment: root.stacked || root.textOnly ? Text.AlignHCenter : Text.AlignLeft
                elide: Text.ElideRight
                renderType: Text.NativeRendering
            }
        }
    }
}
