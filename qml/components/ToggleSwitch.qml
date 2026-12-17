import QtQuick
import QtQuick.Controls.Basic
import "../theme"

Switch {
    id: root

    property color activeColor: Theme.accent

    implicitWidth: 50
    implicitHeight: 30
    padding: 0
    Accessible.name: text

    indicator: Rectangle {
        implicitWidth: 50
        implicitHeight: 30
        x: root.leftPadding
        anchors.verticalCenter: parent.verticalCenter
        radius: height / 2
        color: root.checked ? Theme.alpha(root.activeColor, 0.85) : Theme.glassHover
        border.width: 1
        border.color: root.checked ? "transparent" : Theme.glassStroke
        Behavior on color { ColorAnimation { duration: Theme.durMed } }

        Rectangle {
            x: root.checked ? parent.width - width - 3 : 3
            anchors.verticalCenter: parent.verticalCenter
            width: 24
            height: 24
            radius: 12
            color: root.checked ? "#FFFFFF" : Theme.textSecondary
            Behavior on x { NumberAnimation { duration: Theme.durMed; easing.type: Easing.OutBack; easing.overshoot: 1.4 } }
            Behavior on color { ColorAnimation { duration: Theme.durMed } }
        }
    }
    contentItem: Item {}
}
