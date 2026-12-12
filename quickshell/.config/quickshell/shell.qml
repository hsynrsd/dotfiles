import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick

// Steel HUD — a right-edge glance panel (CPU/GPU rings, memory, disk, network,
// Tailscale + backup status, media controls). Toggle with:  qs ipc call hud toggle
ShellRoot {
    id: root
    property bool shown: false   // summon-only: hidden at login, Meta+Shift+H to toggle

    IpcHandler {
        target: "hud"
        function toggle(): void { root.shown = !root.shown }
        function show(): void { root.shown = true }
        function hide(): void { root.shown = false }
    }

    PanelWindow {
        id: win
        visible: root.shown
        color: "transparent"
        exclusiveZone: 0

        anchors.right: true
        margins.right: 14

        implicitWidth: 252
        implicitHeight: body.implicitHeight

        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.namespace: "steel-hud"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

        Rectangle {
            id: body
            anchors.fill: parent
            radius: 16
            color: Qt.rgba(Theme.panel.r, Theme.panel.g, Theme.panel.b, 0.93)
            border.color: Theme.border
            border.width: 1
            implicitHeight: hud.implicitHeight + 28

            // subtle accent hairline down the left edge
            Rectangle {
                width: 2
                height: parent.height - 24
                anchors.left: parent.left
                anchors.leftMargin: 1
                anchors.verticalCenter: parent.verticalCenter
                radius: 1
                gradient: Gradient {
                    GradientStop { position: 0.0; color: "transparent" }
                    GradientStop { position: 0.5; color: Theme.blue }
                    GradientStop { position: 1.0; color: "transparent" }
                }
            }

            Hud {
                id: hud
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.margins: 14
            }
        }
    }
}
