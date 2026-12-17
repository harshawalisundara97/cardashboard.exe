import QtQuick
import QtQuick.Layouts
import "../theme"
import "../components"

Item {
    id: root

    property string tab: "charge"

    component TabPane: Item {
        property string name
        anchors.fill: parent
        visible: opacity > 0.01
        opacity: root.tab === name ? 1 : 0
        scale: root.tab === name ? 1 : 0.98
        Behavior on opacity { NumberAnimation { duration: Theme.durMed } }
        Behavior on scale { NumberAnimation { duration: Theme.durMed; easing.type: Easing.OutCubic } }
    }

    PageBackground { glowColor: vehicle.charging ? Theme.charge : Theme.accent }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: Theme.spacingXl
        anchors.topMargin: Theme.spacingMd
        spacing: Theme.spacingXl

        RowLayout {
            Layout.fillWidth: true
            SegmentedControl {
                Layout.preferredWidth: 480
                Layout.preferredHeight: 44
                options: [ { label: qsTr("Charging"), value: "charge", icon: "energy" },
                           { label: qsTr("Schedule & history"), value: "history", icon: "calendar" },
                           { label: qsTr("Consumption"), value: "usage", icon: "gauge" } ]
                showIcons: true
                currentValue: root.tab
                onSelected: function (value) { root.tab = value }
            }
            Item { Layout.fillWidth: true }
            Text {
                text: qsTr("%1 of %2 kWh").arg(vehicle.batteryEnergyKwh.toFixed(1)).arg(vehicle.batteryCapacityKwh.toFixed(0))
                color: Theme.textSecondary
                font.family: Theme.numberFamily
                font.pixelSize: Theme.sizeBody
            }
            Text {
                text: qsTr("·  Pack %1°C").arg(vehicle.batteryTemp.toFixed(0))
                color: dashboardViewModel.batteryTempWarning ? Theme.warning : Theme.textSecondary
                font.family: Theme.numberFamily
                font.pixelSize: Theme.sizeBody
            }
        }

        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true

            TabPane {
                name: "charge"
                RowLayout {
                    anchors.fill: parent
                    spacing: Theme.spacingXxl
                    ChargingRing {
                        Layout.preferredWidth: Math.min(parent.height, parent.width * 0.48)
                        Layout.preferredHeight: Layout.preferredWidth
                        Layout.alignment: Qt.AlignCenter
                    }
                    GlassPanel {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        ChargeControls { anchors.fill: parent }
                    }
                }
            }

            TabPane {
                name: "history"
                RowLayout {
                    anchors.fill: parent
                    spacing: Theme.spacingXl
                    ChargeSchedule { Layout.preferredWidth: parent.width * 0.42; Layout.fillHeight: true }
                    ChargeHistory { Layout.fillWidth: true; Layout.fillHeight: true }
                }
            }

            TabPane {
                name: "usage"
                ConsumptionPanel { anchors.fill: parent }
            }
        }
    }
}
