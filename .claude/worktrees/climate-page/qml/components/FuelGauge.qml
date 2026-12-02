import QtQuick
import "../theme"

Card {
    id: root
    property real value: 0

    implicitWidth: Theme.dimensions.gaugeSizeSmall * 1.4
    implicitHeight: Theme.dimensions.gaugeSizeSmall * 0.6

    Column {
        anchors.fill: parent
        spacing: Theme.dimensions.spacingXs

        Text {
            text: "FUEL"
            color: Theme.secondaryText
            font.pixelSize: Theme.typography.sizeCaption
            font.family: Theme.typography.fontFamily
        }

        Rectangle {
            width: parent.width
            height: 10
            radius: height / 2
            color: Theme.border

            Rectangle {
                width: parent.width * Math.max(0, Math.min(1, root.value / 100))
                height: parent.height
                radius: height / 2
                color: root.value <= 15 ? Theme.danger : Theme.accent

                Behavior on width {
                    NumberAnimation { duration: 300 }
                }
            }
        }

        Text {
            text: Math.round(root.value) + "%"
            color: Theme.text
            font.pixelSize: Theme.typography.sizeBody
            font.bold: true
            font.family: Theme.typography.fontFamily
        }
    }
}
