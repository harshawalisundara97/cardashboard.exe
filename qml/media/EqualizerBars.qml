import QtQuick
import "../theme"

Row {
    id: root

    property bool playing: true
    property color color: Theme.accent

    spacing: 2
    height: 14

    Repeater {
        model: [ 420, 300, 520 ]
        delegate: Rectangle {
            id: bar
            required property int modelData
            anchors.bottom: parent.bottom
            width: 3
            height: 4
            radius: 1.5
            color: root.color
            SequentialAnimation on height {
                running: root.playing && root.visible
                loops: Animation.Infinite
                NumberAnimation { to: 14; duration: bar.modelData; easing.type: Easing.InOutSine }
                NumberAnimation { to: 4; duration: bar.modelData; easing.type: Easing.InOutSine }
            }
        }
    }
}
