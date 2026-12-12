import QtQuick

// Circular ring gauge: arc length = value (0..100), with a big centre label
// and a small sub label underneath.
Item {
    id: g
    property real value: 0
    property color color: Theme.blue
    property string big: ""
    property string sub: ""

    implicitWidth: 74
    implicitHeight: 74

    onValueChanged: cv.requestPaint()
    onColorChanged: cv.requestPaint()

    Canvas {
        id: cv
        anchors.fill: parent
        onPaint: {
            var ctx = getContext("2d");
            ctx.reset();
            var cx = width / 2, cy = height / 2;
            var r = Math.min(width, height) / 2 - 6;
            var start = Math.PI * 0.75;
            var span = Math.PI * 1.5;
            ctx.lineWidth = 6;
            ctx.lineCap = "round";
            // track
            ctx.beginPath();
            ctx.strokeStyle = Theme.box;
            ctx.arc(cx, cy, r, start, start + span);
            ctx.stroke();
            // value
            var frac = Math.max(0, Math.min(1, g.value / 100));
            if (frac > 0) {
                ctx.beginPath();
                ctx.strokeStyle = g.color;
                ctx.arc(cx, cy, r, start, start + span * frac);
                ctx.stroke();
            }
        }
    }

    Column {
        anchors.centerIn: parent
        spacing: -1
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: g.big
            color: Theme.title
            font.family: Theme.font
            font.pixelSize: 16
            font.bold: true
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: g.sub
            color: Theme.fgDim
            font.family: Theme.font
            font.pixelSize: 9
        }
    }
}
