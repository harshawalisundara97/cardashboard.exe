import QtQuick
import QtQuick.Layouts
import "../theme"
import "../components"

Card {
    id: root

    property int fanSpeed: 0
    signal fanSpeedChangeRequested(int speed)

    implicitWidth: 320
    implicitHeight: 120

    ColumnLayout {
        anchors.fill: parent
        spacing: Theme.dimensions.spacingSm

        Text {
            text: "FAN SPEED"
            color: Theme.secondaryText
            font.pixelSize: Theme.typography.sizeCaption
            font.family: Theme.typography.fontFamily
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: Theme.dimensions.spacingXs

            Repeater {
                model: 8

                delegate: Rectangle {
                    required property int index
                    Layout.fillWidth: true
                    Layout.preferredHeight: 28
                    radius: Theme.dimensions.radiusSm
                    color: index <= root.fanSpeed ? Theme.accent : Theme.surfaceElevated
                    border.color: Theme.border
                    border.width: 1

                    MouseArea {
                        anchors.fill: parent
                        onClicked: root.fanSpeedChangeRequested(index)
                    }
                }
            }
        }

        Text {
            text: root.fanSpeed === 0 ? "OFF" : "Level " + root.fanSpeed
            color: Theme.text
            font.pixelSize: Theme.typography.sizeBody
            font.family: Theme.typography.fontFamily
        }
    }
}
