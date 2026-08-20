import QtQuick
import QtQuick.Shapes
import "../theme"

Item {
    id: root

    property real value: 0
    property real minValue: 0
    property real maxValue: 8000
    property real redlineValue: 6500
    property string unit: "RPM"

    readonly property real startAngle: -225
    readonly property real endAngle: 45
    readonly property real sweepAngle: endAngle - startAngle

    implicitWidth: Theme.dimensions.gaugeSizeLarge
    implicitHeight: Theme.dimensions.gaugeSizeLarge

    function valueToAngle(v) {
        var ratio = Math.max(0, Math.min(1, (v - minValue) / (maxValue - minValue)))
        return startAngle + ratio * sweepAngle
    }

    Shape {
        id: face
        anchors.fill: parent
        antialiasing: true

        ShapePath {
            strokeColor: Theme.border
            strokeWidth: 10
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            PathAngleArc {
                centerX: face.width / 2
                centerY: face.height / 2
                radiusX: face.width / 2 - 12
                radiusY: face.height / 2 - 12
                startAngle: root.startAngle
                sweepAngle: root.sweepAngle
            }
        }

        ShapePath {
            strokeColor: Theme.danger
            strokeWidth: 10
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            PathAngleArc {
                centerX: face.width / 2
                centerY: face.height / 2
                radiusX: face.width / 2 - 12
                radiusY: face.height / 2 - 12
                startAngle: root.valueToAngle(root.redlineValue)
                sweepAngle: root.endAngle - root.valueToAngle(root.redlineValue)
            }
        }

        ShapePath {
            strokeColor: Theme.primary
            strokeWidth: 10
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            PathAngleArc {
                centerX: face.width / 2
                centerY: face.height / 2
                radiusX: face.width / 2 - 12
                radiusY: face.height / 2 - 12
                startAngle: root.startAngle
                sweepAngle: root.valueToAngle(root.value) - root.startAngle

                Behavior on sweepAngle {
                    NumberAnimation { duration: 150; easing.type: Easing.OutCubic }
                }
            }
        }
    }

    Rectangle {
        id: needle
        width: 4
        height: root.height / 2 - 20
        radius: 2
        color: Theme.accent
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.verticalCenter
        transformOrigin: Item.Bottom
        rotation: root.valueToAngle(root.value) + 90

        Behavior on rotation {
            RotationAnimation { duration: 150; easing.type: Easing.OutCubic }
        }
    }

    Rectangle {
        width: 12
        height: 12
        radius: 6
        color: Theme.accent
        anchors.centerIn: parent
    }

    Column {
        anchors.centerIn: parent
        anchors.verticalCenterOffset: root.height / 4
        spacing: 0

        Text {
            text: Math.round(root.value)
            color: root.value >= root.redlineValue ? Theme.danger : Theme.text
            font.pixelSize: Theme.typography.sizeTitle
            font.bold: true
            font.family: Theme.typography.fontFamily
            anchors.horizontalCenter: parent.horizontalCenter
        }
        Text {
            text: root.unit
            color: Theme.secondaryText
            font.pixelSize: Theme.typography.sizeCaption
            font.family: Theme.typography.fontFamily
            anchors.horizontalCenter: parent.horizontalCenter
        }
    }
}
