import QtQuick
import QtQuick.Layouts
import "../theme"

RowLayout {
    id: root

    property bool lowFuelWarning: false
    property bool highTempWarning: false
    property bool lowBatteryWarning: false

    readonly property var activeWarnings: {
        var items = []
        if (root.lowFuelWarning) items.push("Low Fuel")
        if (root.highTempWarning) items.push("Engine Overheating")
        if (root.lowBatteryWarning) items.push("Low Battery")
        return items
    }

    spacing: Theme.dimensions.spacingSm
    visible: activeWarnings.length > 0
    Layout.preferredHeight: visible ? 32 : 0

    Repeater {
        model: root.activeWarnings
        delegate: Rectangle {
            required property string modelData
            radius: Theme.dimensions.radiusSm
            color: Theme.danger
            implicitHeight: 28
            implicitWidth: label.implicitWidth + Theme.dimensions.spacingMd

            Text {
                id: label
                anchors.centerIn: parent
                text: parent.modelData
                color: Theme.background
                font.pixelSize: Theme.typography.sizeCaption
                font.bold: true
                font.family: Theme.typography.fontFamily
            }
        }
    }

    Item { Layout.fillWidth: true }
}
