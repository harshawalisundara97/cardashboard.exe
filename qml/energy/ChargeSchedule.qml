import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import "../theme"
import "../components"

GlassPanel {
    id: root

    readonly property var dayNames: [qsTr("M"), qsTr("T"), qsTr("W"), qsTr("T"), qsTr("F"), qsTr("S"), qsTr("S")]

    component TimeStepper: RowLayout {
        id: stepper
        property string label
        property string value
        signal step(int minutes)
        spacing: Theme.spacingMd
        Text { Layout.fillWidth: true; text: stepper.label; color: Theme.text; font.family: Theme.fontFamily; font.pixelSize: Theme.sizeBody; font.weight: Font.Medium }
        IconButton { iconName: "minus"; text: qsTr("Earlier"); implicitWidth: 40; implicitHeight: 40; iconSize: 18; onClicked: stepper.step(-15) }
        Text {
            Layout.preferredWidth: 76
            horizontalAlignment: Text.AlignHCenter
            text: stepper.value
            color: Theme.text
            font.family: Theme.numberFamily
            font.pixelSize: 26
            renderType: Theme.displayTextRenderType
            font.weight: Font.Light
        }
        IconButton { iconName: "plus"; text: qsTr("Later"); implicitWidth: 40; implicitHeight: 40; iconSize: 18; onClicked: stepper.step(15) }
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: Theme.spacingLg

        RowLayout {
            Layout.fillWidth: true
            Icon { name: "calendar"; size: 18; color: Theme.accent }
            SectionLabel { text: qsTr("Scheduled charging") }
            SimBadge {}
            Item { Layout.fillWidth: true }
            ToggleSwitch {
                text: qsTr("Scheduled charging")
                checked: chargingViewModel.scheduleEnabled
                onToggled: chargingViewModel.scheduleEnabled = checked
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: Theme.spacingLg
            opacity: chargingViewModel.scheduleEnabled ? 1 : 0.35
            enabled: chargingViewModel.scheduleEnabled
            Behavior on opacity { NumberAnimation { duration: Theme.durMed } }

            TimeStepper {
                Layout.fillWidth: true
                label: qsTr("Start charging at")
                value: chargingViewModel.formatMinutes(chargingViewModel.scheduleStartMinutes)
                onStep: function (m) { chargingViewModel.adjustScheduleStart(m) }
            }
            TimeStepper {
                Layout.fillWidth: true
                label: qsTr("Ready by")
                value: chargingViewModel.formatMinutes(chargingViewModel.departureMinutes)
                onStep: function (m) { chargingViewModel.adjustDeparture(m) }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: Theme.spacingSm
                Repeater {
                    model: 7
                    delegate: AbstractButton {
                        id: day
                        required property int index
                        readonly property bool on: chargingViewModel.scheduleDays[index] === true
                        Layout.fillWidth: true
                        Layout.preferredWidth: 40   // equal shares, not sized by the letter
                        Layout.preferredHeight: 42
                        text: root.dayNames[index]
                        Accessible.name: text
                        onClicked: chargingViewModel.toggleScheduleDay(index)
                        scale: pressed ? 0.92 : 1
                        Behavior on scale { NumberAnimation { duration: Theme.durFast } }
                        background: Rectangle {
                            radius: 21
                            color: day.on ? Theme.alpha(Theme.accent, 0.18) : Theme.glassFill
                            border.width: 1
                            border.color: day.on ? Theme.alpha(Theme.accent, 0.6) : Theme.glassStroke
                            Behavior on color { ColorAnimation { duration: Theme.durFast } }
                        }
                        contentItem: Text {
                            text: day.text
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                            color: day.on ? Theme.text : Theme.textSecondary
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.sizeBody - 1
                            font.weight: Font.DemiBold
                        }
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                Text { Layout.fillWidth: true; text: qsTr("Off-peak electricity only"); color: Theme.text; font.family: Theme.fontFamily; font.pixelSize: Theme.sizeBody }
                ToggleSwitch { text: qsTr("Off-peak only"); checked: chargingViewModel.offPeakOnly; onToggled: chargingViewModel.offPeakOnly = checked }
            }
            RowLayout {
                Layout.fillWidth: true
                Text { Layout.fillWidth: true; text: qsTr("Precondition cabin & battery"); color: Theme.text; font.family: Theme.fontFamily; font.pixelSize: Theme.sizeBody }
                ToggleSwitch { text: qsTr("Precondition"); checked: chargingViewModel.preconditionCabin; onToggled: chargingViewModel.preconditionCabin = checked }
            }
        }
        Item { Layout.fillHeight: true }
    }
}
