import QtQuick
import Quickshell.Io
import "../config" as Cfg

Item {
    id: root
    // Osd instance, wired from Bar.qml — click toggles mute through the
    // OSD so the change is shown on screen (same pattern as Battery.qml).
    property var osd
    implicitWidth: label.implicitWidth + Cfg.Colors.gap * 2
    implicitHeight: parent ? parent.height : Cfg.Colors.barHeight

    property int volume: 0
    property bool muted: false
    property bool hovered: false

    // Nerd Font (Material Design) speaker glyphs, by codepoint to avoid
    // encoding issues — same thresholds as the OSD icon.
    function icon() {
        if (root.muted) return String.fromCodePoint(0xf075f);       // volume-off
        if (root.volume > 50) return String.fromCodePoint(0xf057e); // volume-high
        if (root.volume > 0) return String.fromCodePoint(0xf0580);  // volume-medium
        return String.fromCodePoint(0xf057f);                       // volume-low
    }

    function toggleMute() {
        if (root.osd) {
            root.osd.volumeMuteToggle();
        } else {
            toggleProc.running = true;
        }
    }

    Process {
        id: proc
        command: ["amixer", "get", "Master"]
        stdout: StdioCollector {
            onStreamFinished: {
                const pct = text.match(/\[(\d+)%\]/);
                const state = text.match(/\[(on|off)\]/);
                if (pct) root.volume = Number(pct[1]);
                if (state) root.muted = state[1] === "off";
            }
        }
    }

    // Fallback when no OSD is wired: toggle directly, then re-read.
    Process {
        id: toggleProc
        command: ["amixer", "set", "Master", "toggle"]
        onExited: proc.running = true
    }

    // Follow the OSD's state so the bar updates right after a click or
    // a media key, instead of waiting for the next poll.
    Connections {
        target: root.osd
        ignoreUnknownSignals: true
        function onVolMutedChanged() { root.muted = root.osd.volMuted; }
        function onVolLevelChanged() { root.volume = root.osd.volLevel; }
    }

    Timer {
        interval: 2000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: proc.running = true
    }

    Text {
        id: label
        anchors.centerIn: parent
        color: root.muted ? Cfg.Colors.red : Cfg.Colors.fg
        opacity: root.hovered ? 0.75 : 1
        font.family: "monospace"
        font.pixelSize: Cfg.Colors.fsize
        text: root.icon() + " " + (root.muted ? "mute" : root.volume + "%")
    }

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.toggleMute()
        onEntered: root.hovered = true
        onExited: root.hovered = false
    }
}
