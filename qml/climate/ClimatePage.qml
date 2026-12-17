import QtQuick
import QtQuick.Layouts
import "../theme"
import "../components"

Item {
    id: root

    PageBackground { glowColor: Theme.temperatureColor(climateViewModel.driverTemp) }

    component SeatTiles: RowLayout {
        property bool driver: true
        spacing: Theme.spacingSm
        ToggleTile {
            Layout.preferredWidth: 104
            text: qsTr("Seat heat")
            iconName: "seat"
            activeColor: Theme.warm
            levels: 3
            level: parent.driver ? climateViewModel.driverSeatHeat : climateViewModel.passengerSeatHeat
            active: level > 0
            onClicked: climateViewModel.cycleSeatHeat(parent.driver)
        }
        ToggleTile {
            Layout.preferredWidth: 104
            text: qsTr("Ventilate")
            iconName: "seat"
            activeColor: Theme.cool
            levels: 3
            level: parent.driver ? climateViewModel.driverSeatVent : climateViewModel.passengerSeatVent
            active: level > 0
            onClicked: climateViewModel.cycleSeatVent(parent.driver)
        }
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: Theme.spacingXl
        anchors.topMargin: Theme.spacingMd
        spacing: Theme.spacingXl

        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: Theme.spacingXl

            ColumnLayout {
                Layout.preferredWidth: 240
                spacing: Theme.spacingXl
                TemperatureDial {
                    Layout.alignment: Qt.AlignHCenter
                    zoneLabel: qsTr("Driver")
                    temperature: climateViewModel.driverTemp
                    enabledZone: climateViewModel.powerOn
                    onAdjust: function (delta) { climateViewModel.adjustDriverTemp(delta) }
                }
                SeatTiles { driver: true; Layout.alignment: Qt.AlignHCenter }
            }

            CabinAirflow {
                Layout.fillWidth: true
                Layout.fillHeight: true
            }

            ColumnLayout {
                Layout.preferredWidth: 240
                spacing: Theme.spacingXl
                TemperatureDial {
                    Layout.alignment: Qt.AlignHCenter
                    zoneLabel: climateViewModel.syncZones ? qsTr("Passenger · synced") : qsTr("Passenger")
                    temperature: climateViewModel.passengerTemp
                    enabledZone: climateViewModel.powerOn
                    onAdjust: function (delta) { climateViewModel.adjustPassengerTemp(delta) }
                }
                SeatTiles { driver: false; Layout.alignment: Qt.AlignHCenter }
            }
        }

        GlassPanel {
            Layout.fillWidth: true
            Layout.preferredHeight: 230

            ColumnLayout {
                anchors.fill: parent
                spacing: Theme.spacingLg

                RowLayout {
                    Layout.fillWidth: true
                    spacing: Theme.spacingXxl
                    FanControl { Layout.fillWidth: true }
                    ColumnLayout {
                        spacing: 6
                        SectionLabel { text: qsTr("Airflow") }
                        SegmentedControl {
                            Layout.preferredWidth: 330
                            Layout.preferredHeight: 44
                            showIcons: true
                            options: [ { label: qsTr("Face"), value: "face", icon: "airFace" },
                                       { label: qsTr("Feet"), value: "feet", icon: "airFeet" },
                                       { label: qsTr("Both"), value: "both", icon: "airBoth" } ]
                            currentValue: climateViewModel.airflow
                            onSelected: function (value) { climateViewModel.airflow = value }
                        }
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    spacing: Theme.spacingMd

                    ToggleTile { Layout.fillWidth: true; Layout.fillHeight: true; text: qsTr("Climate"); iconName: "power"; active: climateViewModel.powerOn; onClicked: climateViewModel.powerOn = !climateViewModel.powerOn }
                    ToggleTile { Layout.fillWidth: true; Layout.fillHeight: true; text: qsTr("A/C"); iconName: "snowflake"; active: climateViewModel.acOn; activeColor: Theme.cool; onClicked: climateViewModel.acOn = !climateViewModel.acOn }
                    ToggleTile { Layout.fillWidth: true; Layout.fillHeight: true; text: qsTr("Auto"); iconName: "sliders"; active: climateViewModel.autoMode; onClicked: climateViewModel.autoMode = !climateViewModel.autoMode }
                    ToggleTile { Layout.fillWidth: true; Layout.fillHeight: true; text: qsTr("Recirculate"); iconName: "recirculate"; active: climateViewModel.recirculation; onClicked: climateViewModel.recirculation = !climateViewModel.recirculation }
                    ToggleTile { Layout.fillWidth: true; Layout.fillHeight: true; text: qsTr("Front defrost"); iconName: "defrostFront"; active: climateViewModel.frontDefrost; activeColor: Theme.warm; onClicked: climateViewModel.frontDefrost = !climateViewModel.frontDefrost }
                    ToggleTile { Layout.fillWidth: true; Layout.fillHeight: true; text: qsTr("Rear defrost"); iconName: "defrostRear"; active: climateViewModel.rearDefrost; activeColor: Theme.warm; onClicked: climateViewModel.rearDefrost = !climateViewModel.rearDefrost }
                    ToggleTile { Layout.fillWidth: true; Layout.fillHeight: true; text: qsTr("Wheel heat"); iconName: "steering"; active: climateViewModel.steeringHeat; activeColor: Theme.warm; onClicked: climateViewModel.steeringHeat = !climateViewModel.steeringHeat }
                    ToggleTile { Layout.fillWidth: true; Layout.fillHeight: true; text: qsTr("Sync zones"); iconName: "check"; active: climateViewModel.syncZones; onClicked: { climateViewModel.syncZones = !climateViewModel.syncZones; if (climateViewModel.syncZones) climateViewModel.adjustDriverTemp(0) } }
                }
            }
        }
    }
}
