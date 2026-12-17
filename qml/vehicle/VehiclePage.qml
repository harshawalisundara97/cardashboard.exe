import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import "../theme"
import "../components"

Item {
    id: root

    readonly property var doorNames: [qsTr("Front left"), qsTr("Front right"), qsTr("Rear left"), qsTr("Rear right")]
    readonly property var windowNames: [qsTr("FL"), qsTr("FR"), qsTr("RL"), qsTr("RR")]
    readonly property var ambientColors: ["#5EEAD4", "#6FD3FF", "#A78BFA", "#FF7AB6", "#FFB04A"]

    PageBackground {}

    RowLayout {
        anchors.fill: parent
        anchors.margins: Theme.spacingXl
        anchors.topMargin: Theme.spacingMd
        spacing: Theme.spacingXl

        // Access & body
        GlassPanel {
            Layout.preferredWidth: 330
            Layout.fillHeight: true

            ColumnLayout {
                anchors.fill: parent
                spacing: Theme.spacingLg

                RowLayout {
                    Layout.fillWidth: true
                    SectionLabel { text: qsTr("Access") }
                    Item { Layout.fillWidth: true }
                    SimBadge {}
                }

                AbstractButton {
                    id: lockButton
                    Layout.alignment: Qt.AlignHCenter
                    implicitWidth: 120
                    implicitHeight: 120
                    Accessible.name: vehicleControls.locked ? qsTr("Unlock") : qsTr("Lock")
                    onClicked: vehicleControls.toggleLock()
                    scale: pressed ? 0.94 : 1
                    Behavior on scale { NumberAnimation { duration: Theme.durFast; easing.type: Easing.OutBack } }
                    background: Item {
                        Glow {
                            anchors.centerIn: parent
                            width: 200; height: 200
                            color: vehicleControls.locked ? Theme.accent : Theme.warning
                            intensity: 0.25
                            Behavior on color { ColorAnimation { duration: Theme.durMed } }
                        }
                        Rectangle {
                            anchors.fill: parent
                            radius: width / 2
                            color: Theme.glassFill
                            border.width: 2
                            border.color: vehicleControls.locked ? Theme.accent : Theme.warning
                            Behavior on border.color { ColorAnimation { duration: Theme.durMed } }
                        }
                    }
                    contentItem: Item {
                        Icon {
                            anchors.centerIn: parent
                            name: vehicleControls.locked ? "lock" : "unlock"
                            size: 44
                            color: vehicleControls.locked ? Theme.accent : Theme.warning
                        }
                    }
                }
                Text {
                    Layout.alignment: Qt.AlignHCenter
                    text: vehicleControls.locked ? qsTr("Locked · mirrors folded") : qsTr("Unlocked")
                    color: Theme.textSecondary
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.sizeBody - 1
                }

                GridLayout {
                    Layout.fillWidth: true
                    columns: 3
                    rowSpacing: Theme.spacingSm
                    columnSpacing: Theme.spacingSm
                    ToggleTile { Layout.fillWidth: true; text: qsTr("Frunk"); iconName: "trunk"; active: vehicleControls.frunkOpen; activeColor: Theme.warning; onClicked: vehicleControls.toggleFrunk() }
                    ToggleTile { Layout.fillWidth: true; text: qsTr("Trunk"); iconName: "trunk"; active: vehicleControls.trunkOpen; activeColor: Theme.warning; onClicked: vehicleControls.toggleTrunk() }
                    ToggleTile { Layout.fillWidth: true; text: qsTr("Charge port"); iconName: "charger"; active: vehicle.chargePortOpen; activeColor: Theme.charge; onClicked: chargingViewModel.setChargePortOpen(!vehicle.chargePortOpen) }
                    ToggleTile { Layout.fillWidth: true; text: qsTr("Mirrors"); iconName: "mirror"; subtitle: vehicleControls.mirrorsFolded ? qsTr("Folded") : qsTr("Open"); active: vehicleControls.mirrorsFolded; onClicked: vehicleControls.mirrorsFolded = !vehicleControls.mirrorsFolded }
                    ToggleTile { Layout.fillWidth: true; text: qsTr("Child lock"); iconName: "lock"; active: vehicleControls.childLock; onClicked: vehicleControls.childLock = !vehicleControls.childLock }
                    ToggleTile { Layout.fillWidth: true; text: qsTr("Sentry"); iconName: "eye"; active: vehicleControls.sentryMode; activeColor: Theme.danger; onClicked: vehicleControls.sentryMode = !vehicleControls.sentryMode }
                }

                SectionLabel { text: qsTr("Doors") }
                GridLayout {
                    Layout.fillWidth: true
                    columns: 2
                    rowSpacing: Theme.spacingSm
                    columnSpacing: Theme.spacingSm
                    Repeater {
                        model: 4
                        delegate: PillButton {
                            required property int index
                            readonly property bool open: vehicleControls.doors[index] === true
                            Layout.fillWidth: true
                            implicitHeight: 40
                            text: root.doorNames[index] + (open ? qsTr(" · open") : "")
                            primary: open
                            tint: Theme.warning
                            onClicked: vehicleControls.toggleDoor(index)
                        }
                    }
                }
                Item { Layout.fillHeight: true }
            }
        }

        // Interactive vehicle
        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true

            Column {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 4
                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: settingsViewModel.vehicleName
                    color: Theme.text
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.sizeTitle
                    font.weight: Font.DemiBold
                }
                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: qsTr("%1 km  ·  %2% · %3 km range").arg(vehicle.odometer.toFixed(0)).arg(vehicle.batteryPercent.toFixed(0)).arg(vehicle.range.toFixed(0))
                    color: Theme.textSecondary
                    font.family: Theme.numberFamily
                    font.pixelSize: Theme.sizeBody
                }
            }

            CarTopView {
                anchors.fill: parent
                anchors.topMargin: 70
                anchors.bottomMargin: 30
                interactive: true
                showBeams: true
                headlightsOn: vehicleControls.headlightsOn
                highBeam: vehicleControls.highBeam
                hazards: vehicleControls.hazards
                braking: vehicle.brake > 0.05
                doorsOpen: vehicleControls.doors
                frunkOpen: vehicleControls.frunkOpen
                trunkOpen: vehicleControls.trunkOpen
                chargePortOpen: vehicle.chargePortOpen
                plugged: vehicle.plugged
                charging: vehicle.charging
                ambientOn: vehicleControls.ambientLighting
                ambientColor: vehicleControls.ambientColor
                onDoorClicked: function (index) { vehicleControls.toggleDoor(index) }
                onFrunkClicked: vehicleControls.toggleFrunk()
                onTrunkClicked: vehicleControls.toggleTrunk()
                onChargePortClicked: chargingViewModel.setChargePortOpen(!vehicle.chargePortOpen)
            }

            // Tyre pressures at the four corners
            Repeater {
                model: [ { ax: 0.18, ay: 0.32 }, { ax: 0.82, ay: 0.32 }, { ax: 0.18, ay: 0.78 }, { ax: 0.82, ay: 0.78 } ]
                delegate: Column {
                    required property var modelData
                    required property int index
                    x: parent.width * modelData.ax - width / 2
                    y: parent.height * modelData.ay
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: vehicleControls.tyrePressures[index].toFixed(1)
                        color: Theme.text
                        font.family: Theme.numberFamily
                        font.pixelSize: 22
                        font.weight: Font.Light
                    }
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: qsTr("bar")
                        color: Theme.textTertiary
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.sizeCaption
                    }
                }
            }

            Text {
                anchors.bottom: parent.bottom
                anchors.horizontalCenter: parent.horizontalCenter
                text: qsTr("Tap doors, frunk, trunk or the charge port on the car")
                color: Theme.textTertiary
                font.family: Theme.fontFamily
                font.pixelSize: Theme.sizeCaption
            }
        }

        // Lighting & windows
        Flickable {
            Layout.preferredWidth: 360
            Layout.fillHeight: true
            contentHeight: rightColumn.implicitHeight
            clip: true
            boundsBehavior: Flickable.StopAtBounds

            ColumnLayout {
                id: rightColumn
                width: parent.width
                spacing: Theme.spacingXl

                GlassPanel {
                    Layout.fillWidth: true
                    Layout.preferredHeight: lights.implicitHeight + 2 * padding
                    ColumnLayout {
                        id: lights
                        anchors.left: parent.left
                        anchors.right: parent.right
                        spacing: Theme.spacingLg
                        RowLayout {
                            Layout.fillWidth: true
                            SectionLabel { text: qsTr("Lighting") }
                            Item { Layout.fillWidth: true }
                            Text { text: vehicleControls.headlightsOn ? qsTr("Headlights on") : qsTr("Headlights off"); color: Theme.textSecondary; font.family: Theme.fontFamily; font.pixelSize: Theme.sizeCaption }
                        }
                        SegmentedControl {
                            Layout.fillWidth: true
                            options: [ { label: qsTr("Off"), value: "Off" }, { label: qsTr("Auto"), value: "Auto" }, { label: qsTr("On"), value: "On" } ]
                            currentValue: vehicleControls.headlightMode
                            onSelected: function (value) { vehicleControls.headlightMode = value }
                        }
                        RowLayout {
                            Layout.fillWidth: true
                            spacing: Theme.spacingSm
                            ToggleTile { Layout.fillWidth: true; implicitHeight: 84; text: qsTr("High beam"); iconName: "highbeam"; active: vehicleControls.highBeam; onClicked: vehicleControls.highBeam = !vehicleControls.highBeam }
                            ToggleTile { Layout.fillWidth: true; implicitHeight: 84; text: qsTr("Fog"); iconName: "fog"; active: vehicleControls.fogLights; onClicked: vehicleControls.fogLights = !vehicleControls.fogLights }
                            ToggleTile { Layout.fillWidth: true; implicitHeight: 84; text: qsTr("Hazards"); iconName: "hazard"; active: vehicleControls.hazards; activeColor: Theme.warning; onClicked: vehicleControls.hazards = !vehicleControls.hazards }
                        }
                        RowLayout {
                            Layout.fillWidth: true
                            Text { Layout.fillWidth: true; text: qsTr("Ambient lighting"); color: Theme.text; font.family: Theme.fontFamily; font.pixelSize: Theme.sizeBody }
                            ToggleSwitch { text: qsTr("Ambient lighting"); checked: vehicleControls.ambientLighting; onToggled: vehicleControls.ambientLighting = checked }
                        }
                        Row {
                            spacing: Theme.spacingMd
                            opacity: vehicleControls.ambientLighting ? 1 : 0.35
                            Repeater {
                                model: root.ambientColors
                                delegate: AbstractButton {
                                    id: swatch
                                    required property string modelData
                                    readonly property bool current: vehicleControls.ambientColor.toLowerCase() === modelData.toLowerCase()
                                    width: 34; height: 34
                                    Accessible.name: qsTr("Ambient colour %1").arg(modelData)
                                    onClicked: { vehicleControls.ambientColor = modelData; vehicleControls.ambientLighting = true }
                                    background: Rectangle {
                                        radius: 17
                                        color: swatch.modelData
                                        border.width: swatch.current ? 3 : 0
                                        border.color: Theme.text
                                        scale: swatch.current ? 1.08 : 1
                                        Behavior on scale { NumberAnimation { duration: Theme.durFast } }
                                    }
                                }
                            }
                        }
                    }
                }

                GlassPanel {
                    Layout.fillWidth: true
                    Layout.preferredHeight: windows.implicitHeight + 2 * padding
                    ColumnLayout {
                        id: windows
                        anchors.left: parent.left
                        anchors.right: parent.right
                        spacing: Theme.spacingMd
                        SectionLabel { text: qsTr("Windows") }
                        Repeater {
                            model: 4
                            delegate: RowLayout {
                                required property int index
                                Layout.fillWidth: true
                                spacing: Theme.spacingMd
                                Text { Layout.preferredWidth: 28; text: root.windowNames[index]; color: Theme.textSecondary; font.family: Theme.fontFamily; font.pixelSize: Theme.sizeCaption + 1; font.weight: Font.DemiBold }
                                ThemedSlider {
                                    id: windowSlider
                                    Layout.fillWidth: true
                                    from: 0; to: 100
                                    Binding on value { value: vehicleControls.windows[index]; when: !windowSlider.pressed; restoreMode: Binding.RestoreNone }
                                    onMoved: vehicleControls.setWindow(index, Math.round(value))
                                }
                                Text {
                                    Layout.preferredWidth: 52
                                    horizontalAlignment: Text.AlignRight
                                    text: vehicleControls.windows[index] === 0 ? qsTr("Closed") : qsTr("%1%").arg(vehicleControls.windows[index])
                                    color: Theme.text
                                    font.family: Theme.numberFamily
                                    font.pixelSize: Theme.sizeCaption + 1
                                }
                            }
                        }
                        RowLayout {
                            Layout.fillWidth: true
                            spacing: Theme.spacingSm
                            PillButton { Layout.fillWidth: true; implicitHeight: 40; text: qsTr("Vent"); iconName: "window"; onClicked: vehicleControls.ventWindows() }
                            PillButton { Layout.fillWidth: true; implicitHeight: 40; text: qsTr("Close all"); iconName: "close"; onClicked: vehicleControls.closeWindows() }
                        }
                    }
                }
            }
        }
    }
}
