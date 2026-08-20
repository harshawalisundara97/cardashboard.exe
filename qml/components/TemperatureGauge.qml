import QtQuick
import "../theme"

Card {
    id: root
    property real value: 0

    readonly property real minValue: 0
    readonly property real maxValue: 150
    readonly property real warningValue: 115

    implicitWidth: Theme.dimensions.gaugeSizeSmall * 1.4
    implicitHeight: Theme.dimensions.gaugeSizeSmall * 0.6

    Column {
        anchors.fill: parent
        spacing: Theme.dimensions.spacingXs

        Text {
            text: "ENGINE TEMP"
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
                width: parent.width * Math.max(0, Math.min(1, (root.value - root.minValue) / (root.maxValue - root.minValue)))
                height: parent.height
                radius: height / 2
                color: root.value >= root.warningValue ? Theme.danger : Theme.primary

                Behavior on width {
                    NumberAnimation { duration: 300 }
                }
            }
        }

        Text {
            text: Math.round(root.value) + "°C"
            color: Theme.text
            font.pixelSize: Theme.typography.sizeBody
            font.bold: true
            font.family: Theme.typography.fontFamily
        }
    }
}
