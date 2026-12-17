import QtQuick
import QtQuick.Controls.Basic
import "../theme"

Slider {
    id: root

    property color fillColor: Theme.accent
    property color fillColorEnd: Qt.lighter(fillColor, 1.25)

    implicitHeight: 32
    Accessible.name: qsTr("Slider")

    background: Rectangle {
        x: root.leftPadding
        y: root.topPadding + root.availableHeight / 2 - height / 2
        width: root.availableWidth
        height: 6
        radius: 3
        color: Theme.glassHover

        Rectangle {
            width: root.visualPosition * parent.width
            height: parent.height
            radius: 3
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0.0; color: Theme.alpha(root.fillColor, 0.6) }
                GradientStop { position: 1.0; color: root.fillColorEnd }
            }
        }
    }

    handle: Rectangle {
        x: root.leftPadding + root.visualPosition * (root.availableWidth - width)
        y: root.topPadding + root.availableHeight / 2 - height / 2
        width: 22
        height: 22
        radius: 11
        color: "#FFFFFF"
        scale: root.pressed ? 1.15 : 1.0
        Behavior on scale { NumberAnimation { duration: Theme.durFast } }

        Rectangle {
            anchors.centerIn: parent
            width: parent.width + 12
            height: width
            radius: width / 2
            color: Theme.alpha(root.fillColor, root.pressed ? 0.25 : 0.0)
            Behavior on color { ColorAnimation { duration: Theme.durFast } }
        }
    }
}
