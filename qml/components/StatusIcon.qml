import QtQuick
import "../theme"

Column {
    id: root
    property string label: ""
    property string value: ""

    spacing: 2

    Text {
        text: root.value
        color: Theme.text
        font.pixelSize: Theme.typography.sizeHeading
        font.bold: true
        font.family: Theme.typography.fontFamily
        anchors.horizontalCenter: parent.horizontalCenter
    }
    Text {
        text: root.label
        color: Theme.secondaryText
        font.pixelSize: Theme.typography.sizeCaption
        font.family: Theme.typography.fontFamily
        anchors.horizontalCenter: parent.horizontalCenter
    }
}
