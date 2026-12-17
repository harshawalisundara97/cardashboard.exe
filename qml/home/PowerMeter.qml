import QtQuick
import "../theme"
import "../components"

// Bi-directional power bar: regeneration to the left, drive power to the right.
Item {
    id: root

    property real powerKw: vehicle.powerKw
    property real regenKw: vehicle.regenPowerKw
    property real maxRegenKw: 150
    property real maxPowerKw: vehicle.maxPowerKw
    readonly property real drive: Math.max(0, powerKw)
    readonly property real regen: regenKw > 1 ? regenKw : 0

    implicitHeight: 52

    Item {
        id: track
        width: parent.width
        height: 6
        y: 22

        Rectangle { anchors.fill: parent; radius: 3; color: Theme.glassHover }

        Rectangle {
            id: regenFill
            anchors.right: zero.horizontalCenter
            height: parent.height
            radius: 3
            width: (track.width * 0.3) * Math.min(1, root.regen / root.maxRegenKw)
            color: Theme.regen
            Behavior on width { SmoothedAnimation { velocity: 400 } }
        }
        Rectangle {
            anchors.left: zero.horizontalCenter
            height: parent.height
            radius: 3
            width: (track.width * 0.7) * Math.min(1, root.drive / root.maxPowerKw)
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0.0; color: Theme.alpha(Theme.accent, 0.5) }
                GradientStop { position: 1.0; color: Theme.accent }
            }
            Behavior on width { SmoothedAnimation { velocity: 400 } }
        }
        Rectangle {
            id: zero
            x: track.width * 0.3 - 1
            y: -5
            width: 2
            height: 16
            radius: 1
            color: Theme.text
        }
    }

    Text {
        anchors.left: parent.left
        text: qsTr("REGEN")
        color: root.regen > 0 ? Theme.regen : Theme.textTertiary
        font.family: Theme.fontFamily
        font.pixelSize: Theme.sizeMicro
        font.weight: Font.Bold
        font.letterSpacing: 1.4
    }
    Text {
        anchors.right: parent.right
        text: qsTr("POWER")
        color: Theme.textTertiary
        font.family: Theme.fontFamily
        font.pixelSize: Theme.sizeMicro
        font.weight: Font.Bold
        font.letterSpacing: 1.4
    }
    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.horizontalCenterOffset: parent.width * 0.2
        anchors.bottom: parent.bottom
        text: root.regen > 0 ? qsTr("−%1 kW").arg(root.regen.toFixed(0)) : qsTr("%1 kW").arg(root.drive.toFixed(0))
        color: root.regen > 0 ? Theme.regen : Theme.text
        font.family: Theme.numberFamily
        font.pixelSize: Theme.sizeCaption + 1
    }
}
