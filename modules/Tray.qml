import QtQuick
import Quickshell.Services.SystemTray
import "../config" as Cfg

// StatusNotifier icons, ported from ATG. Left click activates, middle click
// runs the secondary action, right click opens the menu and the wheel is
// passed on.
Row {
    id: tray

    // center: middle of the icon, in the bar window's coordinates.
    signal menuRequested(var item, real center)

    spacing: 8
    visible: icons.count > 0

    Repeater {
        id: icons
        model: SystemTray.items

        Rectangle {
            id: icon

            required property var modelData

            function openMenu() {
                tray.menuRequested(modelData, icon.mapToItem(null, width / 2, 0).x)
            }

            width: 24
            height: 24
            radius: 6
            color: iconMa.containsMouse ? Cfg.Colors.bgHighlight : "transparent"

            Accessible.role: Accessible.Button
            Accessible.name: modelData.tooltipTitle || modelData.title || modelData.id

            Image {
                anchors.centerIn: parent
                width: 18
                height: 18
                sourceSize: Qt.size(36, 36)
                source: icon.modelData.icon
            }

            MouseArea {
                id: iconMa
                anchors.fill: parent
                acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: mouse => {
                    if (mouse.button === Qt.MiddleButton)
                        icon.modelData.secondaryActivate()
                    else if (mouse.button === Qt.LeftButton && !icon.modelData.onlyMenu)
                        icon.modelData.activate()
                    else if (icon.modelData.hasMenu)
                        icon.openMenu()
                }
                onWheel: wheel => icon.modelData.scroll(wheel.angleDelta.y, false)
            }
        }
    }
}
