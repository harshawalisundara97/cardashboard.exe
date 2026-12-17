import QtQuick
import QtQuick.Controls.Basic
import "../theme"

AbstractButton {
    id: root

    property string iconName
    property bool primary: false
    property color tint: Theme.accent

    implicitHeight: 46
    implicitWidth: row.implicitWidth + 40
    Accessible.name: text
    scale: pressed ? 0.96 : 1.0
    Behavior on scale { NumberAnimation { duration: Theme.durFast; easing.type: Easing.OutCubic } }

    background: Rectangle {
        radius: height / 2
        color: root.primary ? (root.hovered ? Qt.lighter(root.tint, 1.08) : root.tint)
                            : (root.hovered ? Theme.glassHover : Theme.glassFill)
        border.width: root.primary ? 0 : 1
        border.color: Theme.glassStroke
        opacity: root.enabled ? 1.0 : 0.4
        Behavior on color { ColorAnimation { duration: Theme.durFast } }
    }

    contentItem: Item {
        Row {
            id: row
            anchors.centerIn: parent
            spacing: Theme.spacingSm
            Icon {
                visible: root.iconName.length > 0
                anchors.verticalCenter: parent.verticalCenter
                name: root.iconName
                size: 18
                color: root.primary ? Theme.background : Theme.text
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: root.text
                color: root.primary ? Theme.background : Theme.text
                font.family: Theme.fontFamily
                font.pixelSize: Theme.sizeBody
                font.weight: Font.DemiBold
            }
        }
    }
}
