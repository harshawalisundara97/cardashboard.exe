import QtQuick
import QtQuick.Controls.Basic
import "../theme"

AbstractButton {
    id: root

    property string iconName
    property int iconSize: 22
    property bool active: false
    property bool filledIcon: false
    property bool round: true
    property color activeColor: Theme.accent
    property color iconColor: Theme.text
    property bool showBackground: true

    implicitWidth: 52
    implicitHeight: 52
    Accessible.name: text || iconName
    scale: pressed ? 0.92 : 1.0
    Behavior on scale { NumberAnimation { duration: Theme.durFast; easing.type: Easing.OutCubic } }

    background: Rectangle {
        visible: root.showBackground || root.active
        radius: root.round ? height / 2 : Theme.radiusMd
        color: root.active ? Theme.alpha(root.activeColor, 0.16)
                           : (root.hovered ? Theme.glassHover : Theme.glassFill)
        border.width: 1
        border.color: root.active ? Theme.alpha(root.activeColor, 0.5) : Theme.glassStroke
        Behavior on color { ColorAnimation { duration: Theme.durFast } }
    }

    contentItem: Item {
        Icon {
            anchors.centerIn: parent
            name: root.iconName
            size: root.iconSize
            filled: root.filledIcon
            color: !root.enabled ? Theme.textTertiary : (root.active ? root.activeColor : root.iconColor)
            Behavior on color { ColorAnimation { duration: Theme.durFast } }
        }
    }
}
