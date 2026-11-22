import QtQuick
import QtQuick.Layouts
import QtQuick.Window
import qs.commons
import qs.services

Item {
    id: root
    property bool vertical: false
    property real animationProgress: 0
    property real idlePhase: 0
    readonly property bool animationsEnabled: visible && animationProgress > 0.98 && (Window.window?.visible ?? false)
    anchors.fill: parent
    NumberAnimation on animationProgress { from: 0; to: 1; duration: 500; easing.type: Easing.Linear }
    NumberAnimation {
        target: root; property: "idlePhase"; from: 0; to: 1; duration: 6200
        loops: Animation.Infinite; running: root.animationsEnabled
    }
    GridLayout {
        objectName: "style1-sections"
        anchors.fill: parent
        columns: root.vertical ? 1 : 13
        columnSpacing: ScalerService.s(5)
        rowSpacing: ScalerService.s(5)
        Item { Layout.fillWidth: !root.vertical; Layout.fillHeight: root.vertical }
        LauncherSection {
            objectName: "style1-launcher"
            Layout.minimumWidth: 0
            Layout.minimumHeight: 0
            Layout.preferredWidth: root.vertical ? ScalerService.s(40) : ScalerService.s(60)
            Layout.preferredHeight: root.vertical ? ScalerService.s(40) : ScalerService.s(50)
            Layout.fillWidth: root.vertical
            Layout.fillHeight: !root.vertical
            vertical: root.vertical
            idlePhase: root.idlePhase
            animationsEnabled: root.animationsEnabled
            animationProgress: root.animationProgress
        }
        Item { Layout.fillWidth: !root.vertical; Layout.fillHeight: root.vertical }
        WorkspaceSection {
            objectName: "style1-workspaces"
            Layout.minimumWidth: 0
            Layout.minimumHeight: 0
            Layout.preferredWidth: root.vertical ? ScalerService.s(40) : Settings.bar.workspaceCount * ScalerService.s(38)
            Layout.preferredHeight: root.vertical ? Settings.bar.workspaceCount * ScalerService.s(34) : ScalerService.s(50)
            Layout.fillWidth: root.vertical
            Layout.fillHeight: !root.vertical
            vertical: root.vertical
            idlePhase: root.idlePhase
            animationsEnabled: root.animationsEnabled
            animationProgress: root.animationProgress
        }
        Item { Layout.fillWidth: !root.vertical; Layout.fillHeight: root.vertical }
        MediaSection {
            objectName: "style1-media"
            Layout.minimumWidth: 0
            Layout.minimumHeight: 0
            Layout.preferredWidth: root.vertical ? ScalerService.s(40) : ScalerService.s(340)
            Layout.preferredHeight: root.vertical ? ScalerService.s(160) : ScalerService.s(50)
            Layout.fillWidth: root.vertical
            Layout.fillHeight: !root.vertical
            vertical: root.vertical
            idlePhase: root.idlePhase
            animationsEnabled: root.animationsEnabled
            animationProgress: root.animationProgress
        }
        Item { Layout.fillWidth: !root.vertical; Layout.fillHeight: root.vertical }
        InfoSection {
            objectName: "style1-info"
            Layout.minimumWidth: 0
            Layout.minimumHeight: 0
            Layout.preferredWidth: root.vertical ? ScalerService.s(40) : ScalerService.s(400)
            Layout.preferredHeight: root.vertical ? ScalerService.s(150) : ScalerService.s(50)
            Layout.fillWidth: root.vertical
            Layout.fillHeight: !root.vertical
            vertical: root.vertical
            idlePhase: root.idlePhase
            animationsEnabled: root.animationsEnabled
            animationProgress: root.animationProgress
        }
        Item { Layout.fillWidth: !root.vertical; Layout.fillHeight: root.vertical }
        SystemStatsSection {
            objectName: "style1-system"
            Layout.minimumWidth: 0
            Layout.minimumHeight: 0
            Layout.preferredWidth: root.vertical ? ScalerService.s(40) : ScalerService.s(200)
            Layout.preferredHeight: root.vertical ? ScalerService.s(100) : ScalerService.s(50)
            Layout.fillWidth: root.vertical
            Layout.fillHeight: !root.vertical
            vertical: root.vertical
            idlePhase: root.idlePhase
            animationsEnabled: root.animationsEnabled
            animationProgress: root.animationProgress
            visible: hasStats
        }
        Item { Layout.fillWidth: !root.vertical; Layout.fillHeight: root.vertical }
        StatusTraySection {
            objectName: "style1-status"
            Layout.minimumWidth: 0
            Layout.minimumHeight: 0
            Layout.preferredWidth: root.vertical ? ScalerService.s(40) : ScalerService.s(430)
            Layout.preferredHeight: root.vertical ? ScalerService.s(220) : ScalerService.s(50)
            Layout.fillWidth: root.vertical
            Layout.fillHeight: !root.vertical
            vertical: root.vertical
            idlePhase: root.idlePhase
            animationsEnabled: root.animationsEnabled
            animationProgress: root.animationProgress
        }
        Item { Layout.fillWidth: !root.vertical; Layout.fillHeight: root.vertical }
    }
}
