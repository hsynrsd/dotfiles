pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

// Live system metrics, fed by scripts/stats.sh (one JSON line every 2s).
Singleton {
    id: root

    property real   cpu: 0
    property int    cpuTemp: 0
    property real   memUsed: 0
    property real   memTotal: 1
    property real   gpuUtil: 0
    property int    gpuTemp: 0
    property real   vramUsed: 0
    property real   vramTotal: 1
    property int    gpuPower: 0
    property real   netRx: 0
    property real   netTx: 0
    property var    disk: ({})
    property string tsState: "Unknown"
    property string tsIp: ""
    property string backupResult: "?"
    property string backupWhen: ""
    property bool   ok: false

    Process {
        id: proc
        running: true
        command: ["bash", Quickshell.env("HOME") + "/.config/quickshell/scripts/stats.sh"]
        stdout: SplitParser {
            onRead: function (line) {
                try {
                    var d = JSON.parse(line);
                    root.cpu = d.cpu;
                    root.cpuTemp = d.cpuTemp;
                    root.memUsed = d.mem.u;
                    root.memTotal = d.mem.t;
                    root.gpuUtil = d.gpu.util;
                    root.gpuTemp = d.gpu.temp;
                    root.vramUsed = d.gpu.vu;
                    root.vramTotal = d.gpu.vt;
                    root.gpuPower = d.gpu.pw;
                    root.netRx = d.net.rx;
                    root.netTx = d.net.tx;
                    root.disk = d.disk;
                    root.tsState = d.ts.state;
                    root.tsIp = d.ts.ip;
                    root.backupResult = d.backup.result;
                    root.backupWhen = d.backup.when;
                    root.ok = true;
                } catch (e) {
                    // ignore a malformed line
                }
            }
        }
    }
}
