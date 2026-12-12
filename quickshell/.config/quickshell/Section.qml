import QtQuick

// A titled block. Children are placed in the inner column below an accent title.
Column {
    id: s
    property string title: ""
    default property alias content: inner.data

    width: parent ? parent.width : 200
    spacing: 9

    Row {
        spacing: 6
        Rectangle {
            width: 3
            height: 12
            radius: 2
            color: Theme.blue
            anchors.verticalCenter: parent.verticalCenter
        }
        Text {
            text: s.title.toUpperCase()
            color: Theme.blue
            font.family: Theme.font
            font.pixelSize: 10
            font.bold: true
            font.letterSpacing: 1.5
        }
    }

    Column {
        id: inner
        width: parent.width
        spacing: 9
    }
}
