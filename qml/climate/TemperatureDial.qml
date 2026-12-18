import QtQuick
import QtQuick.Layouts
import "../theme"
import "../components"

// Zone temperature with step buttons and a cool→warm scale.
ColumnLayout {
    id: root

    property string zoneLabel
    property real temperature: 21.5
    property bool enabledZone: true
    signal adjust(real delta)

    readonly property color tempColor: Theme.temperatureColor(temperature)
    readonly property real ratio: (temperature - 16) / 12

    spacing: Theme.spacingMd
    opacity: enabledZone ? 1 : 0.4
    Behavior on opacity { NumberAnimation { duration: Theme.durMed } }

    SectionLabel { Layout.alignment: Qt.AlignHCenter; text: root.zoneLabel }

    IconButton {
        Layout.alignment: Qt.AlignHCenter
        iconName: "chevronUp"
        text: qsTr("Warmer")
        enabled: root.enabledZone
        implicitWidth: 64; implicitHeight: 48
        round: false
        onClicked: root.adjust(0.5)
        autoRepeat: true
    }

    RowLayout {
        Layout.alignment: Qt.AlignHCenter
        spacing: Theme.spacingLg

        // Scale
        Item {
            Layout.preferredWidth: 8
            Layout.preferredHeight: 150
            Rectangle {
                anchors.fill: parent
                radius: 4
                gradient: Gradient {
                    GradientStop { position: 0.0; color: Theme.warm }
                    GradientStop { position: 0.5; color: "#C9D6E8" }
                    GradientStop { position: 1.0; color: Theme.cool }
                }
                opacity: 0.8
            }
            Rectangle {
                x: -5
                y: (1 - root.ratio) * (parent.height - height)
                width: 18; height: 18; radius: 9
                color: Theme.text
                border.width: 3
                border.color: root.tempColor
                Behavior on y { NumberAnimation { duration: Theme.durMed; easing.type: Easing.OutCubic } }
            }
        }

        Row {
            Text {
                id: value
                text: root.temperature.toFixed(1)
                color: root.tempColor
                font.family: Theme.numberFamily
                font.pixelSize: 76
                renderType: Theme.displayTextRenderType
                font.weight: Font.Thin
                Behavior on color { ColorAnimation { duration: Theme.durMed } }
            }
            Text {
                anchors.top: value.top
                anchors.topMargin: 10
                text: "°"
                color: root.tempColor
                font.family: Theme.numberFamily
                font.pixelSize: 36
                renderType: Theme.displayTextRenderType
                font.weight: Font.Light
            }
        }
    }

    IconButton {
        Layout.alignment: Qt.AlignHCenter
        iconName: "chevronDown"
        text: qsTr("Cooler")
        enabled: root.enabledZone
        implicitWidth: 64; implicitHeight: 48
        round: false
        onClicked: root.adjust(-0.5)
        autoRepeat: true
    }
}
