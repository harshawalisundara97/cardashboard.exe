import QtQuick
import QtQuick.Layouts
import "../theme"
import "../components"

Item {
    id: root

    PageBackground { id: background }

    // Drive-mode change: brief accent bloom across the cockpit.
    readonly property string driveMode: vehicle.driveMode
    onDriveModeChanged: modeFlash.restart()

    Glow {
        id: bloom
        anchors.centerIn: parent
        width: parent.width * 1.1
        height: parent.height * 1.2
        color: Theme.accent
        intensity: 0
        SequentialAnimation {
            id: modeFlash
            NumberAnimation { target: bloom; property: "intensity"; to: 0.22; duration: 220; easing.type: Easing.OutQuad }
            NumberAnimation { target: bloom; property: "intensity"; to: 0.0; duration: 900; easing.type: Easing.InOutQuad }
        }
    }

    RowLayout {
        anchors.fill: parent
        anchors.margins: Theme.spacingXl
        anchors.topMargin: Theme.spacingSm
        spacing: Theme.spacingXl

        // Left: speed, gear, power, modes, pedals
        ColumnLayout {
            Layout.preferredWidth: root.width * 0.29
            Layout.fillWidth: false   // nested layouts fill by default and would starve the centre column
            Layout.fillHeight: true
            spacing: Theme.spacingLg

            GearSelector { Layout.alignment: Qt.AlignLeft }

            Item { Layout.fillHeight: true; Layout.maximumHeight: 30 }

            Item {
                id: speedBlock
                Layout.fillWidth: true
                Layout.preferredHeight: speedText.implicitHeight * 0.82
                property real displaySpeed: vehicle.speed
                Behavior on displaySpeed { SmoothedAnimation { velocity: 90 } }

                Text {
                    id: speedText
                    anchors.left: parent.left
                    anchors.leftMargin: -8
                    anchors.verticalCenter: parent.verticalCenter
                    text: Math.round(speedBlock.displaySpeed)
                    color: Theme.text
                    font.family: Theme.numberFamily
                    font.pixelSize: Math.min(Theme.sizeHero, root.height * 0.2)
                    renderType: Theme.displayTextRenderType
                    font.weight: Font.Thin
                    font.letterSpacing: -4
                }
                Column {
                    anchors.left: speedText.right
                    anchors.leftMargin: Theme.spacingMd
                    anchors.bottom: speedText.baseline
                    spacing: 2
                    Text {
                        text: qsTr("km/h")
                        color: Theme.textSecondary
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.sizeBody
                        font.weight: Font.DemiBold
                    }
                    Text {
                        text: vehicle.gear === "R" ? qsTr("Reverse") : qsTr("max %1").arg(vehicle.topSpeed.toFixed(0))
                        color: Theme.textTertiary
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.sizeCaption
                    }
                }
            }

            PowerMeter { Layout.fillWidth: true }

            Item { Layout.fillHeight: true }

            SectionLabel { text: qsTr("Drive mode") }
            DriveModeSelector { Layout.fillWidth: true }

            PedalControls { Layout.fillWidth: true }
        }

        // Centre: vehicle on the road
        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true

            RoadScene {
                anchors.fill: parent
                speedKmh: vehicle.gear === "R" ? 0 : vehicle.speed
            }

            CarTopView {
                anchors.fill: parent
                anchors.topMargin: 40
                anchors.bottomMargin: 70
                headlightsOn: vehicleControls.headlightsOn
                highBeam: vehicleControls.highBeam
                hazards: vehicleControls.hazards
                braking: vehicle.brake > 0.05 || vehicle.regenPowerKw > 25
                doorsOpen: vehicleControls.doors
                frunkOpen: vehicleControls.frunkOpen
                trunkOpen: vehicleControls.trunkOpen
                chargePortOpen: vehicle.chargePortOpen
                plugged: vehicle.plugged
                charging: vehicle.charging
                ambientOn: vehicleControls.ambientLighting
                ambientColor: vehicleControls.ambientColor
            }

            NextTurnCard {
                anchors.top: parent.top
                anchors.horizontalCenter: parent.horizontalCenter
                width: Math.min(parent.width, 380)
            }

            MiniPlayer {
                anchors.bottom: parent.bottom
                anchors.horizontalCenter: parent.horizontalCenter
                width: Math.min(parent.width, 380)
            }
        }

        // Right: battery, energy & trip
        EnergySummary {
            Layout.preferredWidth: root.width * 0.27
            Layout.fillHeight: true
        }
    }
}
