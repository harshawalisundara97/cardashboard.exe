import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import "../theme"
import "../components"

// Fan level 1–7 with a spinning fan glyph; disabled while AUTO drives it.
RowLayout {
    id: root

    readonly property int level: climateViewModel.effectiveFanSpeed
    spacing: Theme.spacingLg

    Item {
        Layout.preferredWidth: 40
        Layout.preferredHeight: 40
        Icon {
            id: fanIcon
            anchors.centerIn: parent
            name: "climate"
            size: 32
            color: root.level > 0 ? Theme.accent : Theme.textTertiary
            NumberAnimation on rotation {
                id: spin
                running: root.level > 0 && root.visible
                from: 0; to: 360
                loops: Animation.Infinite
                duration: 2600 / Math.max(1, root.level)
            }
        }
    }
    Connections {
        target: climateViewModel
        function onChanged() { if (spin.running) spin.restart() }
    }

    ColumnLayout {
        spacing: 2
        SectionLabel { text: qsTr("Fan") }
        Text {
            text: !climateViewModel.powerOn ? qsTr("Off") : climateViewModel.autoMode ? qsTr("Auto · %1").arg(root.level) : root.level
            color: Theme.text
            font.family: Theme.numberFamily
            font.pixelSize: 22
        }
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: 5
        Repeater {
            model: 7
            delegate: AbstractButton {
                id: step
                required property int index
                readonly property bool lit: index < root.level
                Layout.fillWidth: true
                Layout.preferredHeight: 44
                Accessible.name: qsTr("Fan level %1").arg(index + 1)
                onClicked: {
                    climateViewModel.autoMode = false
                    climateViewModel.powerOn = true
                    climateViewModel.fanSpeed = index + 1
                }
                background: Item {
                    Rectangle {
                        anchors.bottom: parent.bottom
                        width: parent.width
                        height: 14 + step.index * 4.5
                        radius: 5
                        color: step.lit ? Theme.alpha(Theme.accent, 0.35 + step.index * 0.09) : (step.hovered ? Theme.glassHover : Theme.glassFill)
                        border.width: 1
                        border.color: step.lit ? Theme.alpha(Theme.accent, 0.6) : Theme.glassStroke
                        Behavior on color { ColorAnimation { duration: Theme.durFast } }
                    }
                }
            }
        }
    }
}
