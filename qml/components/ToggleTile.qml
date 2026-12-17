import QtQuick
import QtQuick.Controls.Basic
import "../theme"

// Large square-ish toggle with icon, label and optional level dots.
AbstractButton {
    id: root

    property string iconName
    property bool active: false
    property string subtitle
    property color activeColor: Theme.accent
    property int levels: 0      // 0 = plain toggle, otherwise number of dots
    property int level: 0

    implicitWidth: 112
    implicitHeight: 96
    Accessible.name: text
    Accessible.checkable: true
    Accessible.checked: active
    scale: pressed ? 0.95 : 1.0
    Behavior on scale { NumberAnimation { duration: Theme.durFast; easing.type: Easing.OutCubic } }

    background: Rectangle {
        radius: Theme.radiusMd
        color: root.active ? Theme.alpha(root.activeColor, 0.14) : (root.hovered ? Theme.glassHover : Theme.glassFill)
        border.width: 1
        border.color: root.active ? Theme.alpha(root.activeColor, 0.55) : Theme.glassStroke
        Behavior on color { ColorAnimation { duration: Theme.durMed } }
        Behavior on border.color { ColorAnimation { duration: Theme.durMed } }
    }

    contentItem: Item {
        Column {
            anchors.centerIn: parent
            spacing: 7

            Icon {
                anchors.horizontalCenter: parent.horizontalCenter
                name: root.iconName
                size: 26
                color: root.active ? root.activeColor : Theme.text
                Behavior on color { ColorAnimation { duration: Theme.durMed } }
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: root.text
                color: root.active ? Theme.text : Theme.textSecondary
                font.family: Theme.fontFamily
                font.pixelSize: Theme.sizeCaption
                font.weight: Font.DemiBold
            }
            Row {
                visible: root.levels > 0
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 4
                Repeater {
                    model: root.levels
                    delegate: Rectangle {
                        required property int index
                        width: 12
                        height: 3
                        radius: 1.5
                        color: index < root.level ? root.activeColor : Theme.glassStroke
                        Behavior on color { ColorAnimation { duration: Theme.durFast } }
                    }
                }
            }
            Text {
                visible: root.subtitle.length > 0 && root.levels === 0
                anchors.horizontalCenter: parent.horizontalCenter
                text: root.subtitle
                color: Theme.textTertiary
                font.family: Theme.fontFamily
                font.pixelSize: Theme.sizeMicro
            }
        }
    }
}
