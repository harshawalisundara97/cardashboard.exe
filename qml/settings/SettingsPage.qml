import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import "../theme"
import "../components"

Item {
    id: root

    property string section: "driving"
    readonly property var sections: [
        { id: "driving", label: qsTr("Driving"), icon: "steering" },
        { id: "assist", label: qsTr("Safety & assistance"), icon: "shield" },
        { id: "display", label: qsTr("Display"), icon: "display" },
        { id: "connectivity", label: qsTr("Connectivity"), icon: "bluetooth" },
        { id: "simulation", label: qsTr("Simulation"), icon: "sliders" },
        { id: "software", label: qsTr("Software"), icon: "info" }
    ]

    component Section: Flickable {
        property string name
        default property alias rows: column.data
        anchors.fill: parent
        contentHeight: column.implicitHeight
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        visible: opacity > 0.01
        opacity: root.section === name ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Theme.durMed } }
        ColumnLayout {
            id: column
            width: parent.width
            spacing: 0
        }
    }

    component InfoRow: SettingRow {
        id: info
        property string value
        Layout.fillWidth: true
        Text { text: info.value; color: Theme.textSecondary; font.family: Theme.numberFamily; font.pixelSize: Theme.sizeBody }
    }

    PageBackground {}

    RowLayout {
        anchors.fill: parent
        anchors.margins: Theme.spacingXl
        anchors.topMargin: Theme.spacingMd
        spacing: Theme.spacingXl

        // Category list
        GlassPanel {
            Layout.preferredWidth: 280
            Layout.fillHeight: true
            padding: Theme.spacingMd

            Item {
                anchors.fill: parent

                Rectangle {
                    id: selection
                    width: parent.width
                    height: 56
                    radius: Theme.radiusMd
                    y: {
                        for (let i = 0; i < root.sections.length; ++i)
                            if (root.sections[i].id === root.section)
                                return i * 60
                        return 0
                    }
                    color: Theme.alpha(Theme.accent, 0.12)
                    border.width: 1
                    border.color: Theme.alpha(Theme.accent, 0.35)
                    Behavior on y { NumberAnimation { duration: Theme.durMed; easing.type: Easing.OutCubic } }
                }

                Column {
                    width: parent.width
                    spacing: 4
                    Repeater {
                        model: root.sections
                        delegate: AbstractButton {
                            id: entry
                            required property var modelData
                            readonly property bool current: root.section === modelData.id
                            width: parent.width
                            height: 56
                            text: modelData.label
                            Accessible.name: text
                            onClicked: root.section = modelData.id
                            background: Item {}
                            contentItem: RowLayout {
                                spacing: Theme.spacingMd
                                Icon { Layout.leftMargin: 14; name: entry.modelData.icon; size: 20; color: entry.current ? Theme.accent : Theme.textSecondary }
                                Text {
                                    Layout.fillWidth: true
                                    text: entry.text
                                    color: entry.current ? Theme.text : (entry.hovered ? Theme.text : Theme.textSecondary)
                                    font.family: Theme.fontFamily
                                    font.pixelSize: Theme.sizeBody
                                    font.weight: entry.current ? Font.DemiBold : Font.Medium
                                }
                            }
                        }
                    }
                }
            }
        }

        GlassPanel {
            Layout.fillWidth: true
            Layout.fillHeight: true
            padding: Theme.spacingXl

            Item {
                anchors.fill: parent

                Section {
                    name: "driving"
                    SettingRow {
                        Layout.fillWidth: true
                        title: qsTr("Drive mode"); description: qsTr("Changes power delivery, top speed and energy use"); iconName: "gauge"
                        SegmentedControl {
                            width: 420; height: 40
                            options: ["Eco", "Comfort", "Sport", "Performance"]
                            currentValue: vehicle.driveMode
                            onSelected: function (v) { dashboardViewModel.setDriveMode(v) }
                        }
                    }
                    SettingRow {
                        Layout.fillWidth: true
                        title: qsTr("Regenerative braking"); description: qsTr("How strongly the motors slow the car and recover energy when you lift off"); iconName: "regen"; simulated: true
                        SegmentedControl {
                            width: 340; height: 40
                            highlightColor: Theme.regen
                            options: [ { label: qsTr("Off"), value: 0 }, { label: qsTr("Low"), value: 1 }, { label: qsTr("Standard"), value: 2 }, { label: qsTr("High"), value: 3 } ]
                            currentValue: vehicle.regenLevel
                            onSelected: function (v) { dashboardViewModel.setRegenLevel(v) }
                        }
                    }
                    SettingRow {
                        Layout.fillWidth: true
                        title: qsTr("Steering feel"); iconName: "steering"; simulated: true
                        SegmentedControl {
                            width: 300; height: 40
                            options: ["Comfort", "Standard", "Sport"]
                            currentValue: settingsViewModel.steeringMode
                            onSelected: function (v) { settingsViewModel.steeringMode = v }
                        }
                    }
                    SettingRow {
                        Layout.fillWidth: true
                        title: qsTr("Creep mode"); description: qsTr("Move slowly forward when the brake is released"); iconName: "chevronUp"; simulated: true
                        ToggleSwitch { checked: settingsViewModel.creepMode; onToggled: settingsViewModel.creepMode = checked }
                    }
                    SettingRow {
                        Layout.fillWidth: true
                        title: qsTr("Auto hold"); description: qsTr("Hold the brakes at a standstill"); iconName: "pause"; simulated: true
                        ToggleSwitch { checked: settingsViewModel.autoHold; onToggled: settingsViewModel.autoHold = checked }
                    }
                }

                Section {
                    name: "assist"
                    SettingRow { Layout.fillWidth: true; title: qsTr("Lane keeping assist"); description: qsTr("Gentle steering correction near lane markings"); iconName: "steering"; simulated: true
                        ToggleSwitch { checked: settingsViewModel.laneKeepAssist; onToggled: settingsViewModel.laneKeepAssist = checked } }
                    SettingRow { Layout.fillWidth: true; title: qsTr("Forward collision warning"); iconName: "warning"; simulated: true
                        ToggleSwitch { checked: settingsViewModel.collisionWarning; onToggled: settingsViewModel.collisionWarning = checked } }
                    SettingRow { Layout.fillWidth: true; title: qsTr("Blind spot monitoring"); iconName: "eye"; simulated: true
                        ToggleSwitch { checked: settingsViewModel.blindSpotMonitor; onToggled: settingsViewModel.blindSpotMonitor = checked } }
                    SettingRow { Layout.fillWidth: true; title: qsTr("Adaptive cruise control"); iconName: "speed"; simulated: true
                        ToggleSwitch { checked: settingsViewModel.adaptiveCruise; onToggled: settingsViewModel.adaptiveCruise = checked } }
                    SettingRow { Layout.fillWidth: true; title: qsTr("Speed limit warning"); description: qsTr("Chime when exceeding the limit by %1 km/h").arg(settingsViewModel.speedLimitOffset); iconName: "info"; simulated: true
                        ToggleSwitch { checked: settingsViewModel.speedLimitWarning; onToggled: settingsViewModel.speedLimitWarning = checked } }
                    SettingRow { Layout.fillWidth: true; title: qsTr("Driver attention monitor"); iconName: "eye"; simulated: true
                        ToggleSwitch { checked: settingsViewModel.driverAttention; onToggled: settingsViewModel.driverAttention = checked } }
                    Text {
                        Layout.fillWidth: true
                        Layout.topMargin: Theme.spacingLg
                        wrapMode: Text.WordWrap
                        text: qsTr("These are preferences only. No driver-assistance hardware is connected in this build, and none of these settings affect real vehicle behaviour.")
                        color: Theme.textTertiary
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.sizeCaption
                    }
                }

                Section {
                    name: "display"
                    SettingRow { Layout.fillWidth: true; title: qsTr("Brightness"); iconName: "sun"
                        Row {
                            spacing: Theme.spacingMd
                            ThemedSlider { width: 260; from: 20; to: 100; value: settingsViewModel.brightness; onMoved: settingsViewModel.brightness = Math.round(value) }
                            Text { anchors.verticalCenter: parent.verticalCenter; width: 40; text: settingsViewModel.brightness + "%"; color: Theme.text; font.family: Theme.numberFamily; font.pixelSize: Theme.sizeBody }
                        }
                    }
                    SettingRow { Layout.fillWidth: true; title: qsTr("Automatic brightness"); iconName: "sun"; simulated: true
                        ToggleSwitch { checked: settingsViewModel.autoBrightness; onToggled: settingsViewModel.autoBrightness = checked } }
                    SettingRow { Layout.fillWidth: true; title: qsTr("Reduce motion"); description: qsTr("Shorter, calmer animations across the cockpit"); iconName: "sliders"
                        ToggleSwitch { checked: settingsViewModel.reduceMotion; onToggled: settingsViewModel.reduceMotion = checked } }
                    SettingRow { Layout.fillWidth: true; title: qsTr("24-hour clock"); iconName: "clock"
                        ToggleSwitch { checked: settingsViewModel.clock24h; onToggled: settingsViewModel.clock24h = checked } }
                }

                Section {
                    name: "connectivity"
                    SettingRow { Layout.fillWidth: true; title: qsTr("Bluetooth"); description: settingsViewModel.bluetooth ? qsTr("Phone (simulated) connected") : qsTr("Off"); iconName: "bluetooth"; simulated: true
                        ToggleSwitch { checked: settingsViewModel.bluetooth; onToggled: settingsViewModel.bluetooth = checked } }
                    SettingRow { Layout.fillWidth: true; title: qsTr("Wi-Fi"); description: settingsViewModel.wifi ? qsTr("Home network (simulated)") : qsTr("Off"); iconName: "wifi"; simulated: true
                        ToggleSwitch { checked: settingsViewModel.wifi; onToggled: settingsViewModel.wifi = checked } }
                    SettingRow { Layout.fillWidth: true; title: qsTr("Mobile data"); iconName: "signal"; simulated: true
                        ToggleSwitch { checked: settingsViewModel.mobileData; onToggled: settingsViewModel.mobileData = checked } }
                }

                Section {
                    name: "simulation"
                    SettingRow { Layout.fillWidth: true; title: qsTr("Demo drive"); description: qsTr("Autopilot loop that accelerates, cruises and brakes on its own"); iconName: "speed"; simulated: true
                        ToggleSwitch { checked: vehicle.demoDrive; onToggled: dashboardViewModel.setDemoDrive(checked) } }
                    SettingRow { Layout.fillWidth: true; title: qsTr("Driving energy speed-up"); description: qsTr("Multiplies energy use so the battery visibly drains (×%1)").arg(settingsViewModel.driveEnergyScale.toFixed(0)); iconName: "battery"; simulated: true
                        SegmentedControl { width: 280; height: 40; options: [ { label: "×1", value: 1 }, { label: "×3", value: 3 }, { label: "×10", value: 10 } ]
                            currentValue: settingsViewModel.driveEnergyScale; onSelected: function (v) { settingsViewModel.driveEnergyScale = v } } }
                    SettingRow { Layout.fillWidth: true; title: qsTr("Charging time speed-up"); description: qsTr("Charging sessions run ×%1 faster than real time").arg(settingsViewModel.chargeTimeScale.toFixed(0)); iconName: "energy"; simulated: true
                        SegmentedControl { width: 280; height: 40; options: [ { label: "×1", value: 1 }, { label: "×30", value: 30 }, { label: "×120", value: 120 } ]
                            currentValue: settingsViewModel.chargeTimeScale; onSelected: function (v) { settingsViewModel.chargeTimeScale = v } } }
                    InfoRow { title: qsTr("Data source"); iconName: "info"; value: settingsViewModel.dataSourceName }
                }

                Section {
                    name: "software"
                    InfoRow { title: qsTr("Vehicle"); iconName: "vehicle"; value: settingsViewModel.vehicleName }
                    InfoRow { title: qsTr("VIN"); iconName: "info"; value: settingsViewModel.vin }
                    InfoRow { title: qsTr("Odometer"); iconName: "speed"; value: qsTr("%1 km").arg(vehicle.odometer.toFixed(0)) }
                    InfoRow { title: qsTr("Battery"); iconName: "battery"; value: qsTr("%1 kWh usable").arg(vehicle.batteryCapacityKwh.toFixed(0)) }
                    InfoRow { title: qsTr("Software version"); iconName: "display"; value: settingsViewModel.softwareVersion }
                    InfoRow { title: qsTr("Qt runtime"); iconName: "sliders"; value: settingsViewModel.qtVersion }
                    SettingRow { Layout.fillWidth: true; title: qsTr("Software update"); description: qsTr("No update server is configured; the check is simulated"); iconName: "regen"; simulated: true
                        PillButton { text: qsTr("Check for updates"); onClicked: settingsViewModel.checkForUpdates() } }
                }
            }
        }
    }
}
