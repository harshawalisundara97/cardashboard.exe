import QtQuick
import QtQuick.Layouts
import "../theme"
import "../components"

Card {
    id: root

    property string zoneLabel: ""
    property real temperature: 22.0
    signal incrementRequested()
    signal decrementRequested()

    implicitWidth: 220
    implicitHeight: 160

    ColumnLayout {
        anchors.fill: parent
        spacing: Theme.dimensions.spacingSm

        Text {
            text: root.zoneLabel
            color: Theme.secondaryText
            font.pixelSize: Theme.typography.sizeCaption
            font.family: Theme.typography.fontFamily
            Layout.alignment: Qt.AlignHCenter
        }

        RowLayout {
            Layout.alignment: Qt.AlignHCenter
            spacing: Theme.dimensions.spacingMd

            Rectangle {
                width: 44
                height: 44
                radius: 22
                color: Theme.surfaceElevated
                border.color: Theme.border
                border.width: 1

                Text {
                    anchors.centerIn: parent
                    text: "-"
                    color: Theme.text
                    font.pixelSize: Theme.typography.sizeHeading
                    font.family: Theme.typography.fontFamily
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: root.decrementRequested()
                }
            }

            Text {
                text: root.temperature.toFixed(1) + "°C"
                color: Theme.text
                font.pixelSize: Theme.typography.sizeTitle
                font.bold: true
                font.family: Theme.typography.fontFamily
                Layout.preferredWidth: 100
                horizontalAlignment: Text.AlignHCenter
            }

            Rectangle {
                width: 44
                height: 44
                radius: 22
                color: Theme.surfaceElevated
                border.color: Theme.border
                border.width: 1

                Text {
                    anchors.centerIn: parent
                    text: "+"
                    color: Theme.text
                    font.pixelSize: Theme.typography.sizeHeading
                    font.family: Theme.typography.fontFamily
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: root.incrementRequested()
                }
            }
        }
    }
}
