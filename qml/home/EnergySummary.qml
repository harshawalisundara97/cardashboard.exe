import QtQuick
import QtQuick.Layouts
import "../theme"
import "../components"

GlassPanel {
    id: root

    readonly property real percent: vehicle.batteryPercent
    readonly property color levelColor: vehicle.charging ? Theme.charge
                                        : (percent < 10 ? Theme.danger : (percent < 20 ? Theme.warning : Theme.text))
    readonly property var regenLabels: [qsTr("Off"), qsTr("Low"), qsTr("Standard"), qsTr("High")]

    ColumnLayout {
        anchors.fill: parent
        spacing: Theme.spacingLg

        RowLayout {
            Layout.fillWidth: true
            SectionLabel { text: qsTr("Battery") }
            Item { Layout.fillWidth: true }
            Row {
                spacing: 6
                visible: vehicle.charging || dashboardViewModel.lowBatteryWarning
                Icon {
                    name: vehicle.charging ? "energy" : "warning"
                    size: 14
                    color: vehicle.charging ? Theme.charge : Theme.warning
                    anchors.verticalCenter: parent.verticalCenter
                }
                Text {
                    text: vehicle.charging ? qsTr("Charging · %1 kW").arg(vehicle.chargePowerKw.toFixed(0)) : qsTr("Low battery")
                    color: vehicle.charging ? Theme.charge : Theme.warning
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.sizeCaption
                    font.weight: Font.DemiBold
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: Theme.spacingXs
            Text {
                text: root.percent.toFixed(0)
                color: root.levelColor
                font.family: Theme.numberFamily
                font.pixelSize: 64
                renderType: Theme.displayTextRenderType
                font.weight: Font.Thin
                Behavior on color { ColorAnimation { duration: Theme.durMed } }
            }
            Text {
                Layout.alignment: Qt.AlignBaseline
                text: "%"
                color: Theme.textSecondary
                font.family: Theme.numberFamily
                font.pixelSize: 24
                renderType: Theme.displayTextRenderType
                font.weight: Font.Light
            }
            Item { Layout.fillWidth: true }
            ColumnLayout {
                spacing: 0
                Text {
                    Layout.alignment: Qt.AlignRight
                    text: vehicle.range.toFixed(0)
                    color: Theme.text
                    font.family: Theme.numberFamily
                    font.pixelSize: 34
                    renderType: Theme.displayTextRenderType
                    font.weight: Font.Light
                }
                Text {
                    Layout.alignment: Qt.AlignRight
                    text: qsTr("km range")
                    color: Theme.textSecondary
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.sizeCaption
                }
            }
        }

        BatteryBar {
            Layout.fillWidth: true
            Layout.preferredHeight: 26
            percent: root.percent
            charging: vehicle.charging
            limit: vehicle.chargeLimit
        }

        Rectangle { Layout.fillWidth: true; Layout.preferredHeight: 1; color: Theme.divider }

        RowLayout {
            Layout.fillWidth: true
            SectionLabel { text: qsTr("Energy") }
            Item { Layout.fillWidth: true }
            Text {
                text: qsTr("last 60 s")
                color: Theme.textTertiary
                font.family: Theme.fontFamily
                font.pixelSize: Theme.sizeMicro
            }
        }

        Sparkline {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.minimumHeight: 50
            values: dashboardViewModel.powerHistory
            minValue: -100
            maxValue: Math.max(120, vehicle.maxPowerKw * 0.6)
            color: Theme.accent
            showZeroLine: true
        }

        GridLayout {
            Layout.fillWidth: true
            columns: 2
            columnSpacing: Theme.spacingLg
            rowSpacing: Theme.spacingMd

            StatTile {
                Layout.fillWidth: true
                label: qsTr("Consumption")
                value: vehicle.avgConsumption.toFixed(1)
                unit: qsTr("kWh/100km")
                valueSize: 24
            }
            StatTile {
                Layout.fillWidth: true
                label: qsTr("Regen · %1").arg(root.regenLabels[vehicle.regenLevel])
                value: vehicle.regenActive ? vehicle.regenPowerKw.toFixed(0) : "—"
                unit: vehicle.regenActive ? qsTr("kW") : ""
                valueColor: vehicle.regenActive ? Theme.regen : Theme.text
                valueSize: 24
            }
            StatTile {
                Layout.fillWidth: true
                label: qsTr("Trip")
                value: vehicle.tripKm.toFixed(1)
                unit: qsTr("km")
                valueSize: 24
            }
            StatTile {
                Layout.fillWidth: true
                label: qsTr("Recovered")
                value: vehicle.tripRegenKwh.toFixed(2)
                unit: qsTr("kWh")
                valueColor: Theme.regen
                valueSize: 24
            }
        }
    }
}
