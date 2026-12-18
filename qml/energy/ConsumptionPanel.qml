import QtQuick
import QtQuick.Layouts
import "../theme"
import "../components"

// Live energy flow, trip efficiency and predicted range per drive mode.
RowLayout {
    id: root

    spacing: Theme.spacingXl

    readonly property real drivePower: Math.max(0, vehicle.powerKw - vehicle.auxiliaryLoadKw)
    readonly property real auxPower: vehicle.auxiliaryLoadKw
    readonly property real regenPower: vehicle.regenPowerKw
    readonly property real flowMax: Math.max(20, drivePower + auxPower + regenPower)
    // Re-read the predictions with the 1 s power sample so they stay current.
    readonly property var modeRanges: {
        dashboardViewModel.powerHistory
        return ["Eco", "Comfort", "Sport", "Performance"].map(m => ({ mode: m, km: dashboardViewModel.rangeForMode(m) }))
    }
    readonly property real maxModeRange: Math.max.apply(null, modeRanges.map(r => r.km))

    GlassPanel {
        Layout.fillWidth: true
        Layout.fillHeight: true

        ColumnLayout {
            anchors.fill: parent
            spacing: Theme.spacingLg

            RowLayout {
                Layout.fillWidth: true
                SectionLabel { text: qsTr("Power · last 60 seconds") }
                Item { Layout.fillWidth: true }
                Text { text: qsTr("%1 kW").arg(vehicle.powerKw.toFixed(1)); color: Theme.text; font.family: Theme.numberFamily; font.pixelSize: Theme.sizeHeading }
            }
            Item {
                Layout.fillWidth: true
                Layout.fillHeight: true
                Repeater {
                    model: [200, 100, 0, -100]
                    delegate: Text {
                        required property int modelData
                        y: (200 - modelData) / 300 * (parent.height - 10)
                        text: modelData
                        color: Theme.textTertiary
                        font.family: Theme.numberFamily
                        font.pixelSize: Theme.sizeMicro
                    }
                }
                Sparkline {
                    anchors.fill: parent
                    anchors.leftMargin: 34
                    values: dashboardViewModel.powerHistory
                    minValue: -100
                    maxValue: 200
                    showZeroLine: true
                    color: Theme.accent
                }
            }

            SectionLabel { text: qsTr("Energy flow now") }
            Repeater {
                // Static model so the rows persist (and animate) while the values update.
                model: [ { label: qsTr("Drive motors"), key: "drivePower", color: Theme.accent },
                         { label: qsTr("Climate & electronics"), key: "auxPower", color: Theme.warm },
                         { label: qsTr("Regeneration"), key: "regenPower", color: Theme.regen } ]
                delegate: RowLayout {
                    required property var modelData
                    readonly property real value: root[modelData.key]
                    Layout.fillWidth: true
                    spacing: Theme.spacingMd
                    Text { Layout.preferredWidth: 170; text: modelData.label; color: Theme.textSecondary; font.family: Theme.fontFamily; font.pixelSize: Theme.sizeCaption + 1 }
                    Item {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 8
                        Rectangle { anchors.fill: parent; radius: 4; color: Theme.glassFill }
                        Rectangle {
                            width: parent.width * Math.min(1, value / root.flowMax)
                            height: parent.height
                            radius: 4
                            color: modelData.color
                            Behavior on width { SmoothedAnimation { velocity: 300 } }
                        }
                    }
                    Text { Layout.preferredWidth: 70; horizontalAlignment: Text.AlignRight; text: qsTr("%1 kW").arg(value.toFixed(1)); color: Theme.text; font.family: Theme.numberFamily; font.pixelSize: Theme.sizeCaption + 1 }
                }
            }
        }
    }

    ColumnLayout {
        Layout.preferredWidth: Math.max(340, root.width * 0.36)
        Layout.fillWidth: false   // nested layouts fill by default and would starve the power panel
        Layout.fillHeight: true
        spacing: Theme.spacingXl

        GlassPanel {
            Layout.fillWidth: true
            Layout.preferredHeight: 220
            GridLayout {
                anchors.fill: parent
                columns: 2
                rowSpacing: Theme.spacingLg
                columnSpacing: Theme.spacingXl
                StatTile { label: qsTr("Trip distance"); value: vehicle.tripKm.toFixed(1); unit: qsTr("km"); Layout.fillWidth: true }
                StatTile { label: qsTr("Energy used"); value: vehicle.tripEnergyKwh.toFixed(2); unit: qsTr("kWh"); Layout.fillWidth: true }
                StatTile { label: qsTr("Average"); value: vehicle.avgConsumption.toFixed(1); unit: qsTr("kWh/100km"); Layout.fillWidth: true }
                StatTile { label: qsTr("Recovered"); value: vehicle.tripRegenKwh.toFixed(2); unit: qsTr("kWh"); valueColor: Theme.regen; Layout.fillWidth: true }
            }
        }

        GlassPanel {
            Layout.fillWidth: true
            Layout.fillHeight: true
            ColumnLayout {
                anchors.fill: parent
                spacing: Theme.spacingMd
                SectionLabel { text: qsTr("Predicted range by mode") }
                Repeater {
                    model: root.modeRanges
                    delegate: ColumnLayout {
                        required property var modelData
                        readonly property bool current: modelData.mode === vehicle.driveMode
                        readonly property color modeColor: Theme.accentFor(modelData.mode)
                        Layout.fillWidth: true
                        spacing: 4
                        RowLayout {
                            Layout.fillWidth: true
                            Text { text: modelData.mode; color: current ? Theme.text : Theme.textSecondary; font.family: Theme.fontFamily; font.pixelSize: Theme.sizeBody - 1; font.weight: current ? Font.Bold : Font.Medium }
                            Item { Layout.fillWidth: true }
                            Text { text: qsTr("%1 km").arg(modelData.km.toFixed(0)); color: Theme.text; font.family: Theme.numberFamily; font.pixelSize: Theme.sizeBody }
                        }
                        Item {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 6
                            Rectangle { anchors.fill: parent; radius: 3; color: Theme.glassFill }
                            Rectangle {
                                width: parent.width * modelData.km / Math.max(1, root.maxModeRange)
                                height: parent.height
                                radius: 3
                                color: current ? modeColor : Theme.alpha(modeColor, 0.45)
                                Behavior on width { NumberAnimation { duration: Theme.durSlow } }
                            }
                        }
                    }
                }
                Item { Layout.fillHeight: true }
            }
        }
    }
}
