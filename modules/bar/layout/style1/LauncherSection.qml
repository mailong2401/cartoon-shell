import QtQuick
import qs.components
import qs.services

BarSection {
    id: root
    implicitWidth: ScalerService.s(52)
    implicitHeight: ScalerService.s(46)
    LauncherButton {
        anchors.centerIn: parent
        iconSize: ScalerService.s(40)
    }
}
