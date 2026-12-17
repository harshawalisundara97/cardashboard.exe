import QtQuick
import QtQuick.Layouts
import "../theme"
import "../components"

Item {
    id: root

    implicitHeight: Theme.statusBarHeight

    property date now: new Date()
    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: root.now = new Date()
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: Theme.spacingXl
        anchors.rightMargin: Theme.spacingXl
        spacing: Theme.spacingLg

        Text {
            text: Qt.formatTime(root.now, settingsViewModel.clock24h ? "HH:mm" : "h:mm AP")
            color: Theme.text
            font.family: Theme.numberFamily
            font.pixelSize: 20
            font.weight: Font.Normal
        }
        Text {
            text: Qt.formatDate(root.now, "ddd d MMM")
            color: Theme.textSecondary
            font.family: Theme.fontFamily
            font.pixelSize: Theme.sizeCaption + 1
            font.weight: Font.Medium
        }

        Item { Layout.fillWidth: true }

        // Centre: drive state
        Row {
            spacing: Theme.spacingSm
            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: 8; height: 8; radius: 4
                color: vehicle.charging ? Theme.charge : Theme.accent
                SequentialAnimation on opacity {
                    running: vehicle.charging
                    loops: Animation.Infinite
                    NumberAnimation { to: 0.25; duration: 700 }
                    NumberAnimation { to: 1.0; duration: 700 }
                }
            }
            Text {
                text: vehicle.charging ? qsTr("CHARGING") : (vehicle.gear === "P" ? qsTr("PARKED") : qsTr("READY"))
                color: Theme.text
                font.family: Theme.fontFamily
                font.pixelSize: Theme.sizeCaption
                font.weight: Font.Bold
                font.letterSpacing: 2
            }
            Text {
                text: "·  " + vehicle.driveMode.toUpperCase()
                color: Theme.accent
                font.family: Theme.fontFamily
                font.pixelSize: Theme.sizeCaption
                font.weight: Font.Bold
                font.letterSpacing: 2
            }
        }

        Item { Layout.fillWidth: true }

        SimBadge { label: qsTr("Simulation") }

        Row {
            spacing: 6
            Icon { name: "thermometer"; size: 18; color: Theme.textSecondary; anchors.verticalCenter: parent.verticalCenter }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("%1°").arg(vehicle.outsideTemp.toFixed(0))
                color: Theme.text
                font.family: Theme.numberFamily
                font.pixelSize: 16
            }
        }
        Icon { name: vehicleControls.locked ? "lock" : "unlock"; size: 18; color: vehicleControls.locked ? Theme.textSecondary : Theme.warning }
        Icon { name: "bluetooth"; size: 18; visible: settingsViewModel.bluetooth; color: Theme.textSecondary }
        Icon { name: "signal"; size: 18; visible: settingsViewModel.mobileData; color: Theme.textSecondary }
        Icon { name: "wifi"; size: 18; visible: settingsViewModel.wifi; color: Theme.textSecondary }

        Row {
            spacing: 8
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("%1%").arg(vehicle.batteryPercent.toFixed(0))
                color: Theme.text
                font.family: Theme.numberFamily
                font.pixelSize: 16
            }
            BatteryBar {
                anchors.verticalCenter: parent.verticalCenter
                width: 36; height: 16
                percent: vehicle.batteryPercent
                charging: vehicle.charging
            }
        }
    }
}
