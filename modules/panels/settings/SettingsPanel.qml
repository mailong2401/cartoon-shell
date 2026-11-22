// components/Settings/SettingsPanel.qml
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "." as Com
import qs.services
import qs.commons
import qs.components

Item {
  id: rootSettings
  objectName: "settings-panel"
  property var launcherPanel: null  // Reference to LauncherPanel
  property int currentTab: 0
  signal backRequested

  RowLayout {
    id: windowControls
    anchors.top: parent.top
    anchors.left: parent.left
    anchors.right: parent.right
    height: ScalerService.s(40)
    CustomText {
      name: lang.settings.title
      size: "small"
      isBold: true
      Layout.fillWidth: true
    }
    SettingsIconButton {
      objectName: "settings-maximize"
      name: VisibleService.fullsetting ? "close_fullscreen" : "open_in_full"
      text: Settings.general.lang === "vi" ? (VisibleService.fullsetting ? "Thu nhỏ (F11)" : "Toàn màn hình (F11)") : (VisibleService.fullsetting ? "Restore (F11)" : "Full screen (F11)")
      onClicked: VisibleService.togglePanel("fullsetting")
    }
    SettingsIconButton {
      objectName: "settings-close"
      name: "close"
      text: Settings.general.lang === "vi" ? "Đóng cài đặt" : "Close settings"
      onClicked: VisibleService.closeAllPanels()
    }
  }

  Shortcut {
    sequence: "F11"
    enabled: VisibleService.setting && VisibleService.launcher
    onActivated: VisibleService.togglePanel("fullsetting")
  }

  RowLayout {
    anchors.fill: parent
    anchors.topMargin: windowControls.height + ScalerService.s(12)
    spacing: ScalerService.s(20)

    // Sidebar
    Com.Sidebar {
      onCategoryChanged: function (index) {
        rootSettings.currentTab = 0;
        settingsStack.currentIndex = index;
      }
      onBackRequested: function () {
        rootSettings.backRequested();
      }
      Layout.fillHeight: true
    }

    // Content Area
    Rectangle {
      Layout.fillWidth: true
      Layout.fillHeight: true
      color: StyleService.retro ? theme.primary.dim_background : Qt.alpha(theme.primary.dim_background,0.6)
      radius: ScalerService.s(Settings.appearance.radius2)
      RetroFrame {}
      border {
        color: theme.button.border
        width: Settings.appearance.enableBorder ? StyleService.borderWidth(2) : 0
      }
      StackLayout {
        id: settingsStack
        objectName: "settings-categories"
        anchors.fill: parent
        anchors.margins: ScalerService.s(8)
        currentIndex: 0
        Loader {
          id: settingsGeneral
          Layout.fillWidth: true
          Layout.fillHeight: true
          active: settingsStack.currentIndex === 0
          source: "./General.qml"
          onLoaded: {
            item.visible = Qt.binding(function () {
                return settingsStack.currentIndex === 0;
            });
            item.currentTab = Qt.binding(() => rootSettings.currentTab);
          }
        }
        Loader {
          id: settingsAppearance
          Layout.fillWidth: true
          Layout.fillHeight: true
          active: settingsStack.currentIndex === 1
          source: "./Appearance.qml"
          onLoaded: {
            item.visible = Qt.binding(function () {
                return settingsStack.currentIndex === 1;
            });
            item.currentTab = Qt.binding(() => rootSettings.currentTab);
          }
        }

        // Network Settings
        Loader { active: settingsStack.currentIndex === 2; source: "./Network.qml" }

        // Audio Settings
        Loader { active: settingsStack.currentIndex === 3; source: "./Audio.qml" }

        // Performance Settings
        Loader { active: settingsStack.currentIndex === 4; source: "./Performance.qml" }

        // Shortcuts Settings
        Loader { active: settingsStack.currentIndex === 5; source: "./Shortcuts.qml" }

        // System Settings
        Loader { active: settingsStack.currentIndex === 6; source: "./System.qml" }
      }
    }
  }
}
