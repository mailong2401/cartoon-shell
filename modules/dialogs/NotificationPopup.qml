import QtQuick
import QtQuick.Window
import Quickshell
import Quickshell.Services.Notifications
import qs.services
import qs.commons

PanelWindow {
  id: root

  implicitWidth: ScalerService.s(430)
  anchors {
    top: true
  }
  margins {
    top: ScalerService.s(10)
  }
  exclusiveZone: 0
  visible: notificationModel.count > 0
  color: "transparent"

  // Cấu hình kích thước cố định
  property int maxNotifications: 4
  property int notificationHeight: ScalerService.s(100)
  property int notificationSpacing: ScalerService.s(10)
  property int containerMargin: ScalerService.s(10)

  // Tính toán chiều cao dựa trên số lượng thông báo
  implicitHeight: containerMargin * 2 + notificationList.contentHeight

  Behavior on implicitHeight {
    NumberAnimation {
      duration: 10
      easing.type: Easing.OutCubic
    }
  }

  // Container chính cho popup
  Rectangle {
    anchors.fill: parent
    color: "transparent"

    // Danh sách notification
    ListView {
      id: notificationList
      anchors.fill: parent
      anchors.margins: ScalerService.s(10)
      spacing: ScalerService.s(10)
      clip: true
      model: ListModel {
        id: notificationModel
      }
      interactive: false

      // Giới hạn chiều cao tối đa
      property int maxHeight: maxNotifications * (notificationHeight + notificationSpacing)
      height: Math.min(contentHeight, maxHeight)

      Behavior on height {
        NumberAnimation {
          duration: 10
          easing.type: Easing.OutCubic
        }
      }

      delegate: Rectangle {
        id: notificationDelegate
        width: notificationList.width
        height: isExpanded ? contentColumn.implicitHeight + ScalerService.s(24) : notificationHeight
        border.color: theme.button.border
        radius: ScalerService.s(Settings.appearance.radius1)
        border.width: Settings.appearance.enableBorder ? ScalerService.s(3) : 0
        color: theme.primary.background

        property bool isExpanded: false
        property bool hasLongContent: false
        readonly property var notificationActions: model.notificationObject?.actions || []
        readonly property int notificationUrgency: model.urgency
        property bool expired: false

        Behavior on height {
          NumberAnimation {
            duration: 20
            easing.type: Easing.OutCubic
          }
        }

        // Hiệu ứng mờ dần khi xóa
        opacity: 1
        Behavior on opacity {
          NumberAnimation {
            duration: 200
          }
        }

        // Timer tự động xóa
        Timer {
          id: autoDismiss
          interval: model.timeout > 0 ? model.timeout * 1000 : 10000
          onTriggered: removeNotification(true)
        }

        Column {
          id: contentColumn
          anchors.fill: parent
          anchors.margins: ScalerService.s(12)
          spacing: ScalerService.s(6)

          // Header với app icon và tên
          Row {
            width: parent.width
            spacing: ScalerService.s(8)
            height: ScalerService.s(24)

            Rectangle {
              width: ScalerService.s(24)
              height: ScalerService.s(24)
              radius: StyleService.radius(12)
              color: {
                switch (model.urgency) {
                  case NotificationUrgency.Critical:
                  return theme.normal.red;
                  case NotificationUrgency.Normal:
                  return theme.normal.blue;
                  case NotificationUrgency.Low:
                  return theme.normal.green;
                  default:
                  return theme.button.background;
                }
              }

              Text {
                anchors.centerIn: parent
                text: model.appName ? model.appName.charAt(0).toUpperCase() : "N"
                font.bold: true
                color: theme.primary.background
                font.pixelSize: ScalerService.s(12)
              }
            }

            Text {
              text: model.appName || "Unknown App"
              font.bold: true
              color: theme.button.text
              elide: Text.ElideRight
              width: parent.width - (hasLongContent ? ScalerService.s(104) : ScalerService.s(80))
              font.pixelSize: ScalerService.s(12)
            }

            // Expand button (only show if content is long)
            MouseArea {
              width: ScalerService.s(24)
              height: ScalerService.s(24)
              anchors.verticalCenter: parent.verticalCenter
              hoverEnabled: true
              cursorShape: Qt.PointingHandCursor
              visible: hasLongContent
              onClicked: isExpanded = !isExpanded

              Rectangle {
                anchors.fill: parent
                radius: StyleService.radius(12)
                color: parent.containsMouse ? theme.button.background_select : "transparent"

                Text {
                  anchors.centerIn: parent
                  text: isExpanded ? "▲" : "▼"
                  font.pixelSize: ScalerService.s(10)
                  color: parent.parent.containsMouse ? theme.primary.foreground : theme.primary.dim_foreground
                  font.bold: true
                }
              }
            }

            // Close button
            MouseArea {
              width: ScalerService.s(24)
              height: ScalerService.s(24)
              anchors.verticalCenter: parent.verticalCenter
              hoverEnabled: true
              cursorShape: Qt.PointingHandCursor
              onClicked: removeNotification()

              Rectangle {
                anchors.fill: parent
                radius: StyleService.radius(12)
                color: parent.containsMouse ? theme.normal.red : "transparent"

                Text {
                  anchors.centerIn: parent
                  text: "×"
                  font.pixelSize: ScalerService.s(16)
                  color: parent.parent.containsMouse ? theme.primary.foreground : theme.primary.dim_foreground
                  font.bold: true
                }
              }
            }
          }

          // Tiêu đề
          Text {
            id: summaryText
            width: parent.width
            text: model.summary
            font.bold: true
            font.pixelSize: ScalerService.s(14)
            wrapMode: Text.WordWrap
            color: theme.primary.foreground
            maximumLineCount: isExpanded ? 2 : 1
            elide: Text.ElideRight
          }

          // Nội dung
          Text {
            id: bodyText
            width: parent.width
            text: model.body
            font.pixelSize: ScalerService.s(12)
            wrapMode: Text.WordWrap
            color: theme.primary.foreground
            maximumLineCount: isExpanded ? 5 : 2
            elide: Text.ElideRight

            onTruncatedChanged: {
              if (!isExpanded) {
                hasLongContent = truncated;
              }
            }

            Component.onCompleted: {
              Qt.callLater(function () {
                  if (!isExpanded) {
                    hasLongContent = truncated;
                  }
              });
            }
          }

          // Actions (nếu có)
          Flow {
            width: parent.width
            spacing: ScalerService.s(5)
            visible: notificationDelegate.notificationActions.length > 0

            Repeater {
              model: notificationDelegate.notificationActions

              Rectangle {
                id: actionButton
                required property var modelData
                height: ScalerService.s(26)
                width: Math.min(actionText.width + ScalerService.s(16), ScalerService.s(120))
                radius: StyleService.radius(5)
                color: {
                  switch (notificationDelegate.notificationUrgency) {
                    case NotificationUrgency.Critical:
                    return theme.normal.red;
                    case NotificationUrgency.Normal:
                    return theme.normal.blue;
                    case NotificationUrgency.Low:
                    return theme.normal.green;
                    default:
                    return theme.button.background;
                  }
                }

                Text {
                  id: actionText
                  anchors.centerIn: parent
                  text: actionButton.modelData.text || actionButton.modelData.identifier
                  color: theme.primary.foreground
                  font.pixelSize: ScalerService.s(10)
                  font.bold: true
                  elide: Text.ElideRight
                }

                MouseArea {
                  anchors.fill: parent
                  cursorShape: Qt.PointingHandCursor
                  onClicked: {
                    actionButton.modelData.invoke();
                    removeNotification();
                  }
                }
              }
            }
          }
        }

        function removeNotification(timedOut = false) {
          expired = timedOut;
          notificationDelegate.opacity = 0;
          notificationTimer.start();
        }

        Timer {
          id: notificationTimer
          interval: 200
          onTriggered: {
            const notification = model.notificationObject;
            const timedOut = notificationDelegate.expired;
            notificationModel.remove(index);
            if (notification) {
              if (timedOut) notification.expire();
              else notification.dismiss();
            }
          }
        }

        Component.onCompleted: {
          if (model.timeout !== 0) autoDismiss.restart();
        }
      }
    }
  }

  NotificationServer {
    id: server
    actionsSupported: true
    imageSupported: true
    inlineReplySupported: true

    onNotification: function (notification) {
      notificationModel.insert(0, {
          id: notification.id,
          appName: notification.appName || "",
          summary: notification.summary,
          body: notification.body,
          urgency: notification.urgency,
          timeout: notification.expireTimeout,
          notificationObject: notification
      });

      // Giữ tối đa 4 notification
      if (notificationModel.count > maxNotifications) {
        // Xóa notification cũ nhất
        const previous = notificationModel.get(maxNotifications).notificationObject;
        notificationModel.remove(maxNotifications);
        if (previous) previous.expire();
      }

      // Giữ thông báo
      notification.tracked = true;
    }
  }
}
