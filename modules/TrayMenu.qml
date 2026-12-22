import QtQuick
import Quickshell
import Quickshell.Wayland
import "../config" as Cfg

// Menu of a tray icon, ported from ATG. The window covers the whole screen so
// that a click anywhere else closes it. Submenus replace the list, with an
// entry to go back.
PanelWindow {
    id: menu

    property real center: 0
    // One opener per open level, from the icon's own menu to the current
    // submenu. The parents have to stay open: closing one frees its entries,
    // and the submenu with them.
    property var levels: []
    readonly property var current: levels.length ? levels[levels.length - 1] : null

    function openFor(item, output, position) {
        screen = output
        center = position
        reset()
        enter(item.menu)
        visible = true
        box.forceActiveFocus()
    }
    function close() {
        visible = false
        reset()
    }
    function enter(handle) {
        levels = levels.concat([level.createObject(menu, { menu: handle })])
    }
    function back() {
        const last = current
        levels = levels.slice(0, -1)
        last.destroy()
    }
    function reset() {
        const old = levels
        levels = []
        for (let i = old.length - 1; i >= 0; i--) old[i].destroy()
    }

    visible: false
    color: "transparent"

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "utumno-tray-menu"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
    // Cover the bar too, so a click on it closes the menu.
    exclusionMode: ExclusionMode.Ignore

    // An application that quits takes its menu with it.
    readonly property bool alive: current !== null && current.menu !== null
    onAliveChanged: if (visible && !alive) Qt.callLater(close)

    Component {
        id: level
        QsMenuOpener {}
    }

    component Entry: Rectangle {
        id: entry
        property string label: ""
        property string mark: ""
        property bool active: true
        signal chosen

        width: entries.width
        height: 30
        radius: 6
        color: active && entryMa.containsMouse ? Cfg.Colors.bgHighlight : "transparent"
        opacity: active ? 1 : 0.45

        Text {
            anchors.fill: parent
            anchors.leftMargin: 10
            anchors.rightMargin: 28
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
            text: entry.label
            textFormat: Text.PlainText
            color: Cfg.Colors.fg
            font.family: Cfg.Colors.font
            font.pixelSize: Cfg.Colors.fsize
        }
        Text {
            anchors.right: parent.right
            anchors.rightMargin: 10
            anchors.verticalCenter: parent.verticalCenter
            text: entry.mark
            color: Cfg.Colors.magenta
            font.family: Cfg.Colors.font
            font.pixelSize: Cfg.Colors.fsize
        }
        MouseArea {
            id: entryMa
            anchors.fill: parent
            enabled: entry.active
            hoverEnabled: true
            onClicked: entry.chosen()
        }
    }

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
        onPressed: menu.close()
    }

    Rectangle {
        id: box

        x: Math.max(Cfg.Colors.gap, Math.min(menu.center - width / 2, menu.width - width - Cfg.Colors.gap))
        y: Cfg.Colors.barHeight + Cfg.Colors.gap * 2
        width: 260
        height: Math.min(entries.implicitHeight + 16, menu.height - y - Cfg.Colors.gap)
        radius: Cfg.Colors.radius
        color: Cfg.Colors.bg
        border.width: 1
        border.color: Cfg.Colors.magenta
        focus: true
        Keys.onEscapePressed: menu.close()

        // Clicks on the padding, separators and disabled entries stay here.
        MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons }

        Flickable {
            anchors.fill: parent
            anchors.margins: 8
            clip: true
            contentHeight: entries.implicitHeight
            boundsBehavior: Flickable.StopAtBounds

            Column {
                id: entries
                width: parent.width

                Entry {
                    visible: menu.levels.length > 1
                    label: "‹ Back"
                    onChosen: menu.back()
                }

                Repeater {
                    model: menu.current ? menu.current.children : null

                    Loader {
                        id: row
                        required property var modelData
                        sourceComponent: modelData.isSeparator ? line : action

                        Component {
                            id: line
                            Item {
                                width: entries.width
                                height: 9
                                Rectangle {
                                    anchors.centerIn: parent
                                    width: parent.width - 12
                                    height: 1
                                    color: Cfg.Colors.muted
                                }
                            }
                        }
                        Component {
                            id: action
                            Entry {
                                label: row.modelData.text
                                active: row.modelData.enabled
                                mark: row.modelData.hasChildren ? "›"
                                    : row.modelData.checkState === Qt.Checked ? "✓" : ""
                                onChosen: {
                                    if (row.modelData.hasChildren) {
                                        menu.enter(row.modelData)
                                    } else {
                                        row.modelData.triggered()
                                        menu.close()
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
