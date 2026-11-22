import QtQuick
import qs.commons
import qs.services
import "../../widget/" as Com

BarSection {
    id: root
    readonly property real slot: ScalerService.s(32)
    implicitWidth: workspaces.implicitWidth + padding * 2
    implicitHeight: vertical ? workspaces.implicitHeight + padding * 2 : ScalerService.s(50)
    Loader {
        id: workspaces
        anchors.centerIn: parent
        sourceComponent: root.vertical ? verticalContent : horizontalContent
    }
    Component {
        id: horizontalContent
        Com.WorkspaceSectionHorizontal { slotSizeOverride: root.slot; animationProgress: root.animationProgress }
    }
    Component {
        id: verticalContent
        Com.WorkspaceSectionVertical { slotSizeOverride: root.slot; animationProgress: root.animationProgress }
    }
}
