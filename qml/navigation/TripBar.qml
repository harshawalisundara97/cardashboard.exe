import QtQuick
import QtQuick.Layouts
import "../theme"
import "../components"

// Arrival summary: ETA, time, distance and predicted arrival charge.
GlassPanel {
    id: root

    readonly property real arrivalBattery: navigationViewModel.arrivalBattery
    padding: Theme.spacingLg
    radius: Theme.radiusLg
    implicitHeight: 92

    RowLayout {
        anchors.fill: parent
        spacing: Theme.spacingXl

        StatTile { label: qsTr("Arrival"); value: navigationViewModel.arrivalTime; unit: ""; valueSize: 28 }
        StatTile { label: qsTr("Time"); value: navigationViewModel.remainingMinutes; unit: qsTr("min"); valueSize: 28 }
        StatTile { label: qsTr("Distance"); value: navigationViewModel.remainingKm.toFixed(1); unit: qsTr("km"); valueSize: 28 }
        StatTile {
            label: qsTr("Battery on arrival")
            value: root.arrivalBattery.toFixed(0)
            unit: "%"
            valueSize: 28
            valueColor: root.arrivalBattery < 10 ? Theme.danger : (root.arrivalBattery < 20 ? Theme.warning : Theme.charge)
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 8
            Text {
                Layout.fillWidth: true
                elide: Text.ElideRight
                text: navigationViewModel.destinationName
                color: Theme.text
                font.family: Theme.fontFamily
                font.pixelSize: Theme.sizeBody
                font.weight: Font.DemiBold
            }
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 4
                radius: 2
                color: Theme.glassHover
                Rectangle {
                    width: parent.width * navigationViewModel.routeProgress
                    height: parent.height
                    radius: 2
                    color: Theme.accent
                    Behavior on width { NumberAnimation { duration: 200 } }
                }
            }
        }

        PillButton {
            text: qsTr("End")
            iconName: "close"
            onClicked: navigationViewModel.cancelRoute()
        }
    }
}
