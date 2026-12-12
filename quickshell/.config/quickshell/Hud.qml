import Quickshell
import Quickshell.Services.Mpris
import QtQuick

Column {
    id: hud
    spacing: 16

    SystemClock { id: clock; precision: SystemClock.Seconds }

    // active media player, if any
    property var player: {
        var ps = Mpris.players ? Mpris.players.values : [];
        if (!ps || ps.length === 0)
            return null;
        for (var i = 0; i < ps.length; i++)
            if (ps[i].isPlaying)
                return ps[i];
        return ps[0];
    }
    function artistOf(p) {
        if (!p) return "";
        if (p.trackArtist !== undefined && p.trackArtist !== null && p.trackArtist !== "")
            return p.trackArtist;
        if (p.trackArtists)
            return Array.isArray(p.trackArtists) ? p.trackArtists.join(", ") : p.trackArtists;
        return "";
    }

    // ── Header ──
    Column {
        width: parent.width
        spacing: -2
        Text {
            text: Qt.formatDateTime(clock.date, "HH:mm")
            color: Theme.title
            font.family: Theme.font
            font.pixelSize: 38
            font.bold: true
        }
        Text {
            text: Qt.formatDateTime(clock.date, "ddd d MMM") + "  ·  desktop"
            color: Theme.fgDim
            font.family: Theme.font
            font.pixelSize: 11
        }
    }

    Rectangle { width: parent.width; height: 1; color: Theme.line }

    // ── System: CPU + GPU rings ──
    Section {
        title: "System"
        Row {
            width: parent.width
            Column {
                width: parent.width / 2
                spacing: 4
                Gauge {
                    anchors.horizontalCenter: parent.horizontalCenter
                    value: Sys.cpu
                    color: Theme.tempColor(Sys.cpuTemp)
                    big: Math.round(Sys.cpu) + "%"
                    sub: Sys.cpuTemp + "°C"
                }
                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: "CPU"
                    color: Theme.fgDim
                    font.family: Theme.font
                    font.pixelSize: 10
                    font.bold: true
                }
            }
            Column {
                width: parent.width / 2
                spacing: 4
                Gauge {
                    anchors.horizontalCenter: parent.horizontalCenter
                    value: Sys.gpuUtil
                    color: Theme.tempColor(Sys.gpuTemp)
                    big: Math.round(Sys.gpuUtil) + "%"
                    sub: Sys.gpuTemp + "°C"
                }
                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: "GPU · " + Sys.gpuPower + "W"
                    color: Theme.fgDim
                    font.family: Theme.font
                    font.pixelSize: 10
                    font.bold: true
                }
            }
        }
    }

    // ── Memory ──
    Section {
        title: "Memory"
        StatBar {
            label: "RAM"
            value: Sys.memTotal > 0 ? Sys.memUsed / Sys.memTotal * 100 : 0
            color: Theme.loadColor(value)
            text: Theme.gib(Sys.memUsed) + " / " + Theme.gib(Sys.memTotal) + " GiB"
        }
        StatBar {
            label: "VRAM"
            value: Sys.vramTotal > 0 ? Sys.vramUsed / Sys.vramTotal * 100 : 0
            color: Theme.loadColor(value)
            text: Theme.mibToGib(Sys.vramUsed) + " / " + Theme.mibToGib(Sys.vramTotal) + " GiB"
        }
    }

    // ── Disk ──
    Section {
        title: "Disk"
        StatBar {
            label: "root"
            visible: Sys.disk.root !== undefined
            value: visible ? Sys.disk.root.u / Sys.disk.root.t * 100 : 0
            color: Theme.loadColor(value)
            text: visible ? Theme.gib(Sys.disk.root.u) + " / " + Theme.gib(Sys.disk.root.t) + " GiB" : ""
        }
        StatBar {
            label: "innovation"
            visible: Sys.disk.inno !== undefined
            value: visible ? Sys.disk.inno.u / Sys.disk.inno.t * 100 : 0
            color: Theme.loadColor(value)
            text: visible ? Theme.gib(Sys.disk.inno.u) + " / " + Theme.gib(Sys.disk.inno.t) + " GiB" : ""
        }
        StatBar {
            label: "samsung"
            visible: Sys.disk.sam !== undefined
            value: visible ? Sys.disk.sam.u / Sys.disk.sam.t * 100 : 0
            color: Theme.loadColor(value)
            text: visible ? Theme.gib(Sys.disk.sam.u) + " / " + Theme.gib(Sys.disk.sam.t) + " GiB" : ""
        }
    }

    // ── Network ──
    Section {
        title: "Network"
        Row {
            width: parent.width
            Column {
                width: parent.width / 2
                Text {
                    text: "↓  " + Theme.rate(Sys.netRx)
                    color: Theme.cyan
                    font.family: Theme.font
                    font.pixelSize: 13
                    font.bold: true
                }
                Text {
                    text: "download"
                    color: Theme.fgDim
                    font.family: Theme.font
                    font.pixelSize: 9
                }
            }
            Column {
                width: parent.width / 2
                Text {
                    text: "↑  " + Theme.rate(Sys.netTx)
                    color: Theme.blue
                    font.family: Theme.font
                    font.pixelSize: 13
                    font.bold: true
                }
                Text {
                    text: "upload"
                    color: Theme.fgDim
                    font.family: Theme.font
                    font.pixelSize: 9
                }
            }
        }
    }

    // ── Status: tailscale + backup ──
    Section {
        title: "Status"
        Item {
            width: parent.width
            height: 16
            Row {
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                spacing: 8
                Rectangle {
                    width: 8; height: 8; radius: 4
                    anchors.verticalCenter: parent.verticalCenter
                    color: Sys.tsState === "Running" ? Theme.green : Theme.fgDim
                }
                Text {
                    text: "Tailscale"
                    color: Theme.fg
                    font.family: Theme.font
                    font.pixelSize: 11
                }
            }
            Text {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                text: Sys.tsState === "Running" ? Sys.tsIp : Sys.tsState
                color: Theme.fgDim
                font.family: Theme.font
                font.pixelSize: 11
            }
        }
        Item {
            width: parent.width
            height: 16
            Row {
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                spacing: 8
                Rectangle {
                    width: 8; height: 8; radius: 4
                    anchors.verticalCenter: parent.verticalCenter
                    color: Sys.backupResult === "success" ? Theme.green : (Sys.backupResult === "?" ? Theme.fgDim : Theme.red)
                }
                Text {
                    text: "Backup"
                    color: Theme.fg
                    font.family: Theme.font
                    font.pixelSize: 11
                }
            }
            Text {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                text: Theme.stamp(Sys.backupWhen)
                color: Theme.fgDim
                font.family: Theme.font
                font.pixelSize: 11
            }
        }
    }

    // ── Now playing (only when a player is present) ──
    Section {
        title: "Now Playing"
        visible: hud.player !== null

        Text {
            width: parent.width
            text: hud.player ? (hud.player.trackTitle || "—") : ""
            color: Theme.title
            font.family: Theme.font
            font.pixelSize: 12
            font.bold: true
            elide: Text.ElideRight
        }
        Text {
            width: parent.width
            text: hud.artistOf(hud.player)
            color: Theme.fgDim
            font.family: Theme.font
            font.pixelSize: 10
            elide: Text.ElideRight
            visible: text !== ""
        }
        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 22
            topPadding: 2

            Text {
                text: "⏮"
                color: ma_prev.containsMouse ? Theme.blue : Theme.fg
                font.family: Theme.font
                font.pixelSize: 16
                MouseArea {
                    id: ma_prev
                    anchors.fill: parent
                    anchors.margins: -6
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: if (hud.player) hud.player.previous()
                }
            }
            Text {
                text: (hud.player && hud.player.isPlaying) ? "⏸" : "▶"
                color: ma_play.containsMouse ? Theme.blue : Theme.title
                font.family: Theme.font
                font.pixelSize: 18
                MouseArea {
                    id: ma_play
                    anchors.fill: parent
                    anchors.margins: -6
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: if (hud.player) hud.player.togglePlaying()
                }
            }
            Text {
                text: "⏭"
                color: ma_next.containsMouse ? Theme.blue : Theme.fg
                font.family: Theme.font
                font.pixelSize: 16
                MouseArea {
                    id: ma_next
                    anchors.fill: parent
                    anchors.margins: -6
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: if (hud.player) hud.player.next()
                }
            }
        }
    }
}
