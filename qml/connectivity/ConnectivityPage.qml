import QtQuick
import "../theme"
import "../components"

Item {
    PageBackground {}
    Text {
        anchors.centerIn: parent
        text: qsTr("Connectivity — Coming Soon")
        color: Theme.secondaryText
        font.pixelSize: Theme.typography.sizeHeading
        font.family: Theme.typography.fontFamily
    }
}
