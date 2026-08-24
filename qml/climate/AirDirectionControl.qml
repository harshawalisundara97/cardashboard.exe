import QtQuick
import QtQuick.Layouts
import "../theme"
import "../components"

Card {
    id: root

    property string airDirection: "face"
    signal directionSelected(string direction)

    implicitWidth: 320
    implicitHeight: 100

    readonly property var options: [
        { label: "Face", value: "face" },
        { label: "Feet", value: "feet" },
        { label: "Face+Feet", value: "both" }
    ]

    ColumnLayout {
        anchors.fill: parent
        spacing: Theme.dimensions.spacingSm

        Text {
            text: "AIR DIRECTION"
            color: Theme.secondaryText
            font.pixelSize: Theme.typography.sizeCaption
            font.family: Theme.typography.fontFamily
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: Theme.dimensions.spacingSm

            Repeater {
                model: root.options

                delegate: Rectangle {
                    required property var modelData
                    Layout.fillWidth: true
                    Layout.preferredHeight: 36
                    radius: Theme.dimensions.radiusSm
                    color: root.airDirection === modelData.value ? Theme.glow : Theme.surfaceElevated
                    border.color: root.airDirection === modelData.value ? Theme.accent : Theme.border
                    border.width: 1

                    Text {
                        anchors.centerIn: parent
                        text: modelData.label
                        color: root.airDirection === modelData.value ? Theme.accent : Theme.text
                        font.pixelSize: Theme.typography.sizeCaption
                        font.family: Theme.typography.fontFamily
                    }

                    MouseArea {
                        anchors.fill: parent
                        onClicked: root.directionSelected(modelData.value)
                    }
                }
            }
        }
    }
}
