import QtQuick
import QtQuick.Layouts
import "../theme"
import "../components"

Item {
    id: root

    Rectangle {
        anchors.fill: parent
        color: Theme.background
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: Theme.dimensions.spacingLg
        spacing: Theme.dimensions.spacingMd

        WarningPanel {
            Layout.fillWidth: true
            lowFuelWarning: dashboardViewModel.lowFuelWarning
            highTempWarning: dashboardViewModel.highTempWarning
            lowBatteryWarning: dashboardViewModel.lowBatteryWarning
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: Theme.dimensions.spacingXl

            Item { Layout.fillWidth: true }

            RpmMeter {
                Layout.alignment: Qt.AlignVCenter
                value: dashboardViewModel.rpm
            }

            Speedometer {
                Layout.alignment: Qt.AlignVCenter
                value: dashboardViewModel.speed
            }

            Item { Layout.fillWidth: true }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: Theme.dimensions.spacingMd

            FuelGauge {
                value: dashboardViewModel.fuelLevel
            }
            TemperatureGauge {
                value: dashboardViewModel.engineTemperature
            }
            VehicleStatus {
                Layout.fillWidth: true
                gear: dashboardViewModel.gear
                odometer: dashboardViewModel.odometer
                batteryVoltage: dashboardViewModel.batteryVoltage
            }
        }
    }
}
