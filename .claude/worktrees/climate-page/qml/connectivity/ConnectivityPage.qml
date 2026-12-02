import QtQuick
import "../theme"

Item {
    Rectangle {
        anchors.fill: parent
        color: Theme.background
    }
    Text {
        anchors.centerIn: parent
        text: qsTr("Connectivity — Coming Soon")
        color: Theme.secondaryText
        font.pixelSize: Theme.typography.sizeHeading
        font.family: Theme.typography.fontFamily
    }
}
