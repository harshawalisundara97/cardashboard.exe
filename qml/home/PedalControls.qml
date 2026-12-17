import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import "../theme"
import "../components"

// Press-and-hold accelerator / brake for driving the simulator by hand.
ColumnLayout {
    id: root

    spacing: Theme.spacingMd

    component Pedal: AbstractButton {
        id: pedal
        property string iconName
        property real level: 0
        property color levelColor: Theme.accent
        property real amount: 0.8
        signal engaged(real amount)

        Layout.fillWidth: true
        Layout.preferredHeight: 64
        Accessible.name: text
        onPressed: engaged(amount)
        onReleased: engaged(0)
        onCanceled: engaged(0)
        scale: pressed ? 0.96 : 1.0
        Behavior on scale { NumberAnimation { duration: Theme.durFast } }

        background: Rectangle {
            radius: Theme.radiusMd
            color: Theme.glassFill
            border.width: 1
            border.color: pedal.pressed ? Theme.alpha(pedal.levelColor, 0.7) : Theme.glassStroke
            clip: true

            Rectangle {
                anchors.bottom: parent.bottom
                width: parent.width
                height: parent.height * pedal.level
                radius: Theme.radiusMd
                color: Theme.alpha(pedal.levelColor, 0.22)
            }
        }
        contentItem: Item {
            Row {
                anchors.centerIn: parent
                spacing: 10
                Icon { name: pedal.iconName; size: 20; color: pedal.pressed ? pedal.levelColor : Theme.text; anchors.verticalCenter: parent.verticalCenter }
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: pedal.text
                    color: Theme.text
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.sizeBody
                    font.weight: Font.DemiBold
                }
            }
        }
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: Theme.spacingMd

        Pedal {
            text: qsTr("Brake")
            iconName: "chevronDown"
            level: vehicle.brake
            levelColor: Theme.danger
            amount: 0.7
            onEngaged: function (amount) { dashboardViewModel.setBrake(amount) }
        }
        Pedal {
            text: qsTr("Accelerate")
            iconName: "chevronUp"
            level: vehicle.throttle
            levelColor: Theme.accent
            amount: 0.85
            onEngaged: function (amount) { dashboardViewModel.setThrottle(amount) }
        }
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: Theme.spacingSm
        Text {
            text: qsTr("Demo drive")
            color: Theme.text
            font.family: Theme.fontFamily
            font.pixelSize: Theme.sizeBody - 1
            font.weight: Font.Medium
        }
        SimBadge {}
        Item { Layout.fillWidth: true }
        Text {
            text: qsTr("↑ ↓ keys")
            color: Theme.textTertiary
            font.family: Theme.fontFamily
            font.pixelSize: Theme.sizeCaption
        }
        ToggleSwitch {
            text: qsTr("Demo drive")
            checked: vehicle.demoDrive
            onToggled: dashboardViewModel.setDemoDrive(checked)
        }
    }
}
