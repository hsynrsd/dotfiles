pragma Singleton
import Quickshell
import QtQuick

// Steel palette — matches the starship prompt, btop "steel" theme and the
// Catppuccin-Mocha-Steel Plasma scheme used across this dotfiles repo.
Singleton {
    readonly property color bg:     "#13151f"
    readonly property color panel:  "#181b29"
    readonly property color panel2: "#1d2132"
    readonly property color box:    "#262b3f"
    readonly property color line:   "#2f354d"
    readonly property color border: "#3b4261"
    readonly property color fg:     "#a9b1d6"
    readonly property color fgDim:  "#565f89"
    readonly property color title:  "#c0caf5"
    readonly property color blue:   "#7aa2f7"
    readonly property color cyan:   "#73b8c9"
    readonly property color green:  "#8fb39a"
    readonly property color amber:  "#d8a657"
    readonly property color red:    "#e06c75"

    readonly property string font:     "JetBrainsMono Nerd Font Propo"
    readonly property string fontMono: "JetBrainsMono Nerd Font"

    // colour a 0..100 load value
    function loadColor(v) {
        if (v < 50) return blue;
        if (v < 75) return cyan;
        if (v < 90) return amber;
        return red;
    }
    // colour a temperature in °C
    function tempColor(t) {
        if (t < 55) return blue;
        if (t < 70) return cyan;
        if (t < 82) return amber;
        return red;
    }

    function gib(bytes) { return (bytes / 1073741824).toFixed(1); }
    function mibToGib(mib) { return (mib / 1024).toFixed(1); }

    // bytes/sec -> human rate
    function rate(bps) {
        if (bps < 1024) return bps + " B/s";
        if (bps < 1048576) return (bps / 1024).toFixed(0) + " KB/s";
        return (bps / 1048576).toFixed(1) + " MB/s";
    }

    // systemd timestamp "Sat 2026-12-12 01:26:30 CET" -> "12-12 01:26"
    function stamp(s) {
        if (!s) return "—";
        var p = s.split(" ");
        if (p.length < 3) return s;
        return p[1].slice(5) + " " + p[2].slice(0, 5);
    }
}
