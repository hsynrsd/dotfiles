import QtQuick

// A labelled horizontal meter: label on the left, value text on the right,
// animated fill below.
Item {
    id: b
    property string label: ""
    property string text: ""
    property real value: 0          // 0..100
    property color color: Theme.blue

    width: parent ? parent.width : 200
    implicitHeight: 32

    Column {
        anchors.fill: parent
        spacing: 4
        Row {
            width: parent.width
            Text {
                width: parent.width * 0.4
                text: b.label
                color: Theme.fg
                font.family: Theme.font
                font.pixelSize: 11
                elide: Text.ElideRight
            }
            Text {
                width: parent.width * 0.6
                text: b.text
                color: Theme.fgDim
                font.family: Theme.font
                font.pixelSize: 11
                horizontalAlignment: Text.AlignRight
                elide: Text.ElideLeft
            }
        }
        Rectangle {
            width: parent.width
            height: 5
            radius: 3
            color: Theme.box
            Rectangle {
                height: parent.height
                radius: 3
                color: b.color
                width: parent.width * Math.max(0, Math.min(1, b.value / 100))
                Behavior on width {
                    NumberAnimation { duration: 450; easing.type: Easing.OutCubic }
                }
            }
        }
    }
}
