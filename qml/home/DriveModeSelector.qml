import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import "../theme"
import "../components"

Item {
    id: root

    readonly property var modes: [
        { name: "Eco", icon: "leaf", hint: qsTr("Max range") },
        { name: "Comfort", icon: "comfort", hint: qsTr("Balanced") },
        { name: "Sport", icon: "gauge", hint: qsTr("Sharper") },
        { name: "Performance", icon: "rocket", hint: qsTr("Full power") }
    ]

    implicitHeight: 92

    RowLayout {
        anchors.fill: parent
        spacing: Theme.spacingSm

        Repeater {
            model: root.modes
            delegate: AbstractButton {
                id: modeButton
                required property var modelData
                readonly property bool current: vehicle.driveMode === modelData.name
                readonly property color modeColor: Theme.accentFor(modelData.name)

                Layout.fillWidth: true
                Layout.fillHeight: true
                text: modelData.name
                Accessible.name: qsTr("%1 drive mode").arg(modelData.name)
                onClicked: dashboardViewModel.setDriveMode(modelData.name)
                scale: pressed ? 0.94 : 1.0
                Behavior on scale { NumberAnimation { duration: Theme.durFast } }

                background: Rectangle {
                    radius: Theme.radiusMd
                    color: modeButton.current ? Theme.alpha(modeButton.modeColor, 0.15) : (modeButton.hovered ? Theme.glassHover : Theme.glassFill)
                    border.width: 1
                    border.color: modeButton.current ? Theme.alpha(modeButton.modeColor, 0.7) : Theme.glassStroke
                    Behavior on color { ColorAnimation { duration: Theme.durMed } }
                    Behavior on border.color { ColorAnimation { duration: Theme.durMed } }
                }
                contentItem: Item {
                    Column {
                        anchors.centerIn: parent
                        spacing: 5
                        Icon {
                            anchors.horizontalCenter: parent.horizontalCenter
                            name: modeButton.modelData.icon
                            size: 24
                            color: modeButton.current ? modeButton.modeColor : Theme.textSecondary
                            Behavior on color { ColorAnimation { duration: Theme.durMed } }
                        }
                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: modeButton.modelData.name === "Performance" ? qsTr("Perform.") : modeButton.text
                            color: modeButton.current ? Theme.text : Theme.textSecondary
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.sizeCaption
                            font.weight: Font.DemiBold
                        }
                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: modeButton.modelData.hint
                            color: Theme.textTertiary
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.sizeMicro
                        }
                    }
                }
            }
        }
    }
}
