import QtQuick
import QtQuick.Controls.Basic
import "../theme"

Item {
    id: root

    readonly property var gears: ["P", "R", "N", "D"]
    readonly property int currentIndex: gears.indexOf(vehicle.gear)

    implicitWidth: 4 * 50
    implicitHeight: 44

    Rectangle {
        anchors.fill: parent
        radius: height / 2
        color: Theme.glassFill
        border.width: 1
        border.color: Theme.glassStroke
    }

    Rectangle {
        x: root.currentIndex * 50 + 3
        y: 3
        width: 44
        height: root.height - 6
        radius: height / 2
        color: Theme.accent
        Behavior on x { NumberAnimation { duration: Theme.durMed; easing.type: Easing.OutBack; easing.overshoot: 1.3 } }
    }

    Row {
        Repeater {
            model: root.gears
            delegate: AbstractButton {
                id: gearButton
                required property string modelData
                required property int index
                width: 50
                height: root.height
                text: modelData
                Accessible.name: qsTr("Gear %1").arg(modelData)
                onClicked: dashboardViewModel.selectGear(modelData)
                background: Item {}
                contentItem: Text {
                    text: gearButton.text
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    color: gearButton.index === root.currentIndex ? Theme.background : Theme.textSecondary
                    font.family: Theme.fontFamily
                    font.pixelSize: 17
                    font.weight: Font.Bold
                    Behavior on color { ColorAnimation { duration: Theme.durFast } }
                }
            }
        }
    }
}
