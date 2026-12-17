import QtQuick
import "../theme"

// Marks controls that drive the simulator rather than real vehicle hardware.
Rectangle {
    property string label: qsTr("Simulated")

    implicitWidth: badgeText.implicitWidth + 14
    implicitHeight: 18
    radius: 9
    color: Theme.alpha(Theme.warning, 0.12)
    border.width: 1
    border.color: Theme.alpha(Theme.warning, 0.35)

    Text {
        id: badgeText
        anchors.centerIn: parent
        text: parent.label
        color: Theme.warning
        font.family: Theme.fontFamily
        font.pixelSize: 9
        font.weight: Font.DemiBold
        font.letterSpacing: 1.0
        font.capitalization: Font.AllUppercase
    }
}
