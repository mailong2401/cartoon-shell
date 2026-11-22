import QtQuick
import QtQuick.Layouts
import qs.commons
import qs.services

BarSection {
    id: root
    readonly property var weather: WeatherService.dataModel?.current
    readonly property bool hasWeather: Boolean(weather?.condition)
    implicitWidth: ScalerService.s(vertical ? 40 : 400)
    implicitHeight: ScalerService.s(vertical ? 150 : 50)
    GridLayout {
        anchors.fill: parent
        anchors.leftMargin: root.vertical ? root.padding : ScalerService.s(10)
        anchors.rightMargin: root.vertical ? root.padding : ScalerService.s(10)
        anchors.topMargin: root.padding
        anchors.bottomMargin: root.padding
        columns: root.vertical ? 1 : 3
        columnSpacing: ScalerService.s(4)
        rowSpacing: ScalerService.s(2)
        BarIconButton {
            objectName: "bar-calendar"
            Layout.fillWidth: true
            Layout.fillHeight: true
            panelName: "calendar"
            text: DateTimeService.currentTime + ", " + DateTimeService.currentDate
            name: "calendar_month"
            motionType: "clock"
            path: "settings/clock.png"
            label: root.vertical ? DateTimeService.currentHour + "\n" + DateTimeService.currentMinus : DateTimeService.currentTime
            secondaryLabel: !root.vertical ? DateTimeService.currentDate : ""
            textOnly: true
            readoutWidth: !root.vertical ? ScalerService.s(52) : 0
            readoutSize: ScalerService.s(root.vertical ? 14 : 15)
            padding: root.vertical ? 0 : ScalerService.s(4)
            iconSize: ScalerService.s(32)
            idlePhase: root.idlePhase
            idleIndex: 3
            animationsEnabled: root.animationsEnabled
        }
        BarIconButton {
            objectName: "bar-weather"
            Layout.fillHeight: true
            Layout.fillWidth: root.vertical
            panelName: "weather"
            text: root.hasWeather ? (root.weather.temp_c + "°C, " + root.weather.condition.text) : "Weather unavailable"
            path: root.hasWeather ? WeatherService.getWeatherIcon(root.weather.condition.code, root.weather.is_day) : ""
            name: "cloud_off"
            motionType: path.endsWith("/sun.png") ? "sun" : "weather"
            label: !root.vertical ? (root.hasWeather ? root.weather.temp_c + "°C" : "—") : ""
            secondaryLabel: !root.vertical && root.hasWeather ? root.weather.condition.text.slice(0, 15) : ""
            imageStyle: path !== ""
            padding: root.vertical ? 0 : ScalerService.s(4)
            iconSize: ScalerService.s(32)
            idlePhase: root.idlePhase
            idleIndex: 4
            animationsEnabled: root.animationsEnabled
        }
        BarIconButton {
            objectName: "bar-flag"
            Layout.fillHeight: true
            Layout.fillWidth: root.vertical
            panelName: "flag"
            text: "Country: " + Settings.appearance.countryFlag
            path: "flags/" + Settings.appearance.countryFlag + ".png"
            motionType: "flag"
            padding: root.vertical ? 0 : ScalerService.s(4)
            iconSize: ScalerService.s(32)
            idlePhase: root.idlePhase
            idleIndex: 5
            animationsEnabled: root.animationsEnabled
        }
    }
}
