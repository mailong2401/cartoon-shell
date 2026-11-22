import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import qs.services
import qs.components
import qs.commons

Rectangle {
    id: root
    property real iconIdlePhase: 0
    property bool iconMotionEnabled: true
    Layout.fillWidth: true
    Layout.preferredHeight: ScalerService.s(45)
    radius: ScalerService.s(Settings.appearance.radius2)
    color: Qt.alpha(theme.primary.dim_background, 0.6)
    border.color: theme.button.border
    border.width: Settings.appearance.enableBorder ? ScalerService.s(2) : 0

    signal searchChanged(string text) // phát ra khi cần tìm (sau debounce)
    signal accepted(string text)      // khi nhấn Enter

    property alias searchField: searchField  // Expose searchField để có thể focus từ bên ngoài

    RowLayout {
        anchors.fill: parent
        anchors.margins: ScalerService.s(8)
        spacing: ScalerService.s(8)

        Item {
            Layout.preferredWidth: ScalerService.s(32)
            Layout.preferredHeight: ScalerService.s(32)
            LauncherPanelIcon {
                id: searchIcon
                objectName: "launcher-search-icon"
                anchors.fill: parent
                path: "launcher/search.png"
                name: "search"
                idlePhase: root.iconIdlePhase
                idleIndex: 8
                animationsEnabled: root.iconMotionEnabled
                hovered: iconHit.containsMouse || searchField.hovered
                pressed: iconHit.pressed
                pointerX: iconHit.containsMouse ? (iconHit.mouseX / iconHit.width - 0.5) * 2 : 0
            }
            MouseArea {
                id: iconHit
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: { searchIcon.playClick(); searchField.forceActiveFocus(); }
            }
        }

        TextField {
            id: searchField
            objectName: "launcher-search-field"
            hoverEnabled: true
            Layout.fillWidth: true
            placeholderText: "Tìm kiếm ứng dụng..."
            palette.text: theme.primary.foreground       // màu chữ chính
            palette.placeholderText: theme.primary.dim_foreground  // sửa thành dim_foreground
            font.pixelSize: FontService.pixelSize(14)
            font.family: FontService.family
            background: Rectangle {
                color: "transparent"
            }
            selectByMouse: true

            onTextChanged: {
                // restart debounce timer mỗi khi gõ
                debounce.running = false;
                debounce.start();
            }

            Keys.onReturnPressed: {
                searchIcon.playClick();
                root.accepted(text);
                // gọi ngay (bỏ qua debounce) khi nhấn Enter
                debounce.running = false;
                root.searchChanged(text);
            }

            Keys.onEscapePressed: {
                // Khi nhấn Escape trong search field, đóng panel
                if (typeof root.parent !== 'undefined' && root.parent.parent) {
                    // Tìm LauncherPanel để gọi closePanel
                    var panel = findLauncherPanel(root);
                    if (panel && typeof panel.closePanel === 'function') {
                        panel.closePanel();
                    }
                }
            }

            // Helper function để tìm LauncherPanel
            function findLauncherPanel(item) {
                while (item && item.objectName !== "launcherPanel") {
                    item = item.parent;
                    if (!item)
                        return null;
                }
                return item;
            }
        }

        Timer {
            id: debounce
            interval: 100
            repeat: false
            running: false
            onTriggered: root.searchChanged(searchField.text)
        }
    }

    // Function để clear search field
    function clear() {
        searchField.text = "";
    }
}
