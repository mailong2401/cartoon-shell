import QtQuick
import QtQuick.Layouts
import qs.commons
import qs.services
import qs.services.cpu
import qs.services.ram

BarSection {
    id: root
    readonly property bool hasStats: Settings.bar.cpu.active !== false || Settings.bar.ram.active !== false
    implicitWidth: vertical ? ScalerService.s(40) : stats.implicitWidth + padding * 2
    implicitHeight: vertical ? stats.implicitHeight + padding * 2 : ScalerService.s(50)
    GridLayout {
        id: stats
        anchors.fill: parent
        anchors.margins: root.padding
        columns: root.vertical ? 1 : 2
        rowSpacing: ScalerService.s(4)
        columnSpacing: ScalerService.s(4)
        Repeater {
            model: 2
            BarIconButton {
                required property int index
                readonly property bool cpu: index === 0
                readonly property var preference: cpu ? Settings.bar.cpu : Settings.bar.ram
                readonly property real percent: Math.max(0, Math.min(100, cpu ? CpuSimpleService.cpuPercent : RamSimpleService.ramPercent))
                objectName: cpu ? "bar-cpu" : "bar-ram"
                visible: preference.active !== false
                Layout.fillWidth: true
                Layout.fillHeight: true
                panelName: cpu ? "cpu" : "ram"
                text: (cpu ? "CPU: " : "RAM: ") + Math.round(percent) + "%"
                path: cpu ? "cpu/cpu.png" : "panel/memory.png"
                name: cpu ? "memory" : "memory_alt"
                imageStyle: [1, 3, 5, 7].includes(preference.style)
                motionType: cpu ? "cpu" : "ram"
                activity: percent / 100
                label: root.vertical ? (cpu ? "CPU" : "RAM") : Math.round(percent) + "%"
                secondaryLabel: root.vertical ? Math.round(percent) + "%" : ![3, 4, 7, 8].includes(preference.style) ? (cpu ? "CPU" : "RAM") : ""
                labelBefore: !root.vertical && preference.style <= 4
                padding: root.vertical ? 0 : ScalerService.s(4)
                textOnly: root.vertical
                stacked: root.vertical
                readoutWidth: !root.vertical ? ScalerService.s(38) : 0
                readoutSize: ScalerService.s(root.vertical ? 12 : 15)
                iconSize: ScalerService.s(32)
                idlePhase: root.idlePhase
                idleIndex: 6 + index
                animationsEnabled: root.animationsEnabled
            }
        }
    }
}
