import QtQuick
import "../theme"

Rectangle {
    id: root

    property string label: ""
    property bool active: false
    signal toggled()

    implicitWidth: labelText.implicitWidth + Theme.dimensions.spacingLg
    implicitHeight: 40
    radius: height / 2
    color: active ? Theme.glow : Theme.surfaceElevated
    border.color: active ? Theme.accent : Theme.border
    border.width: 1

    Text {
        id: labelText
        anchors.centerIn: parent
        text: root.label
        color: root.active ? Theme.accent : Theme.text
        font.pixelSize: Theme.typography.sizeBody
        font.family: Theme.typography.fontFamily
    }

    MouseArea {
        anchors.fill: parent
        onClicked: root.toggled()
    }
}
