import QtQuick
import "../theme"

// Small "label / big value / unit" readout.
Column {
    id: root

    property string label
    property string value
    property string unit
    property color valueColor: Theme.text
    property int valueSize: 30

    spacing: 2

    SectionLabel { text: root.label }
    Row {
        spacing: 5
        Text {
            id: valueText
            text: root.value
            color: root.valueColor
            font.family: Theme.numberFamily
            font.pixelSize: root.valueSize
            renderType: Theme.displayTextRenderType
            font.weight: Font.Light
            Behavior on color { ColorAnimation { duration: Theme.durMed } }
        }
        Text {
            anchors.baseline: valueText.baseline
            text: root.unit
            color: Theme.textSecondary
            font.family: Theme.fontFamily
            font.pixelSize: Theme.sizeCaption
            font.weight: Font.DemiBold
        }
    }
}
