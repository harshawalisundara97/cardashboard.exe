import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../theme"
import "../components"

ColumnLayout {
    id: root

    readonly property string status: vehicle.chargeStatus
    readonly property color statusColor: status === "Charging" || status === "Complete" ? Theme.charge
                                         : status === "Connected" ? Theme.accent
                                         : status === "Stopped" ? Theme.warning : Theme.textSecondary
    readonly property real rateKmPerHour: vehicle.chargePowerKw / Math.max(1, vehicle.avgConsumption) * 100
    function formatDuration(minutes) {
        if (minutes <= 0) return "—"
        const h = Math.floor(minutes / 60), m = minutes % 60
        return h > 0 ? qsTr("%1 h %2 min").arg(h).arg(m) : qsTr("%1 min").arg(m)
    }

    spacing: Theme.spacingLg

    RowLayout {
        Layout.fillWidth: true
        spacing: Theme.spacingMd
        Rectangle {
            Layout.preferredHeight: 34
            Layout.preferredWidth: statusText.implicitWidth + 40
            radius: 17
            color: Theme.alpha(root.statusColor, 0.14)
            border.width: 1
            border.color: Theme.alpha(root.statusColor, 0.5)
            Behavior on color { ColorAnimation { duration: Theme.durMed } }
            Row {
                anchors.centerIn: parent
                spacing: 8
                Rectangle { width: 8; height: 8; radius: 4; color: root.statusColor; anchors.verticalCenter: parent.verticalCenter }
                Text {
                    id: statusText
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.status === "Charging" ? qsTr("Charging") : root.status === "Complete" ? qsTr("Charge complete")
                          : root.status === "Connected" ? qsTr("Cable connected") : root.status === "Stopped" ? qsTr("Charging stopped")
                          : qsTr("Not connected")
                    color: Theme.text
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.sizeBody - 1
                    font.weight: Font.DemiBold
                }
            }
        }
        Text {
            text: vehicle.chargePortOpen ? qsTr("Port open") : qsTr("Port closed")
            color: Theme.textSecondary
            font.family: Theme.fontFamily
            font.pixelSize: Theme.sizeCaption + 1
        }
        Item { Layout.fillWidth: true }
        SimBadge { label: qsTr("Simulated · time ×%1").arg(vehicle.chargeTimeScale.toFixed(0)) }
    }

    GridLayout {
        Layout.fillWidth: true
        columns: 2
        columnSpacing: Theme.spacingXl
        rowSpacing: Theme.spacingLg

        StatTile { label: qsTr("Charging power"); value: vehicle.chargePowerKw.toFixed(vehicle.chargePowerKw < 20 ? 1 : 0); unit: qsTr("kW"); valueColor: vehicle.charging ? Theme.charge : Theme.text; Layout.fillWidth: true }
        StatTile { label: qsTr("Charging speed"); value: vehicle.charging ? "+" + root.rateKmPerHour.toFixed(0) : "—"; unit: vehicle.charging ? qsTr("km/h") : ""; Layout.fillWidth: true }
        StatTile { label: qsTr("Time to %1%").arg(vehicle.chargeLimit); value: vehicle.plugged ? root.formatDuration(vehicle.chargeMinutesRemaining) : "—"; unit: ""; valueSize: 26; Layout.fillWidth: true }
        StatTile { label: qsTr("Added this session"); value: vehicle.chargeAddedKwh.toFixed(1); unit: qsTr("kWh · +%1 km").arg(vehicle.chargeAddedRange.toFixed(0)); Layout.fillWidth: true }
    }

    Rectangle { Layout.fillWidth: true; Layout.preferredHeight: 1; color: Theme.divider }

    SectionLabel { text: qsTr("Charger") }
    SegmentedControl {
        Layout.fillWidth: true
        Layout.preferredHeight: 44
        options: [ { label: qsTr("Home AC · 11 kW"), value: "Home AC" },
                   { label: qsTr("DC · 150 kW"), value: "DC Fast" },
                   { label: qsTr("Ultra DC · 270 kW"), value: "Ultra-Fast DC" } ]
        currentValue: vehicle.chargerType
        highlightColor: Theme.charge
        onSelected: function (value) { chargingViewModel.setChargerType(value) }
    }

    RowLayout {
        Layout.fillWidth: true
        SectionLabel { text: qsTr("Charge limit") }
        Item { Layout.fillWidth: true }
        Text {
            text: qsTr("%1%  ·  %2").arg(limitSlider.value.toFixed(0)).arg(limitSlider.value > 90 ? qsTr("Trip") : qsTr("Daily"))
            color: Theme.text
            font.family: Theme.numberFamily
            font.pixelSize: Theme.sizeBody
        }
    }
    ThemedSlider {
        id: limitSlider
        Layout.fillWidth: true
        from: 50; to: 100; stepSize: 5
        snapMode: Slider.SnapAlways
        value: vehicle.chargeLimit
        fillColor: Theme.charge
        onMoved: chargingViewModel.setChargeLimit(value)
    }

    Item { Layout.fillHeight: true }

    RowLayout {
        Layout.fillWidth: true
        spacing: Theme.spacingMd
        PillButton {
            Layout.fillWidth: true
            text: vehicle.chargePortOpen ? qsTr("Close port") : qsTr("Open port")
            iconName: "charger"
            onClicked: chargingViewModel.setChargePortOpen(!vehicle.chargePortOpen)
        }
        PillButton {
            Layout.fillWidth: true
            text: vehicle.plugged ? qsTr("Unplug") : qsTr("Plug in")
            iconName: "plug"
            onClicked: chargingViewModel.setPlugged(!vehicle.plugged)
        }
        PillButton {
            Layout.fillWidth: true
            primary: true
            tint: vehicle.charging ? Theme.danger : Theme.charge
            enabled: vehicle.plugged
            text: vehicle.charging ? qsTr("Stop") : qsTr("Start charging")
            iconName: vehicle.charging ? "pause" : "energy"
            onClicked: vehicle.charging ? chargingViewModel.stopCharging() : chargingViewModel.startCharging()
        }
    }
}
