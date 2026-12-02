import QtQuick
import QtQuick.Layouts
import "../theme"
import "../components"

Card {
    id: root
    property string gear: "P"
    property real odometer: 0
    property real batteryVoltage: 0

    RowLayout {
        anchors.fill: parent
        spacing: Theme.dimensions.spacingLg

        StatusIcon { label: "GEAR"; value: root.gear }
        StatusIcon { label: "ODOMETER"; value: Math.round(root.odometer) + " km" }
        StatusIcon { label: "BATTERY"; value: root.batteryVoltage.toFixed(1) + " V" }
        Item { Layout.fillWidth: true }
    }
}
