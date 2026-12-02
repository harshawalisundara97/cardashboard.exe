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

    readonly property int minorStepCount: 32
    readonly property int majorEvery: 4
    readonly property real stepValue: (maxValue - minValue) / minorStepCount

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

        // Radial gauge face, giving the gauge a raised, instrument-like depth.
        ShapePath {
            strokeColor: "transparent"
            fillGradient: RadialGradient {
                centerX: face.width / 2
                centerY: face.height / 2
                centerRadius: face.width / 2 - 12
                focalX: centerX
                focalY: centerY
                GradientStop { position: 0.0; color: Theme.surfaceHighlight }
                GradientStop { position: 0.65; color: Theme.surface }
                GradientStop { position: 1.0; color: Theme.background }
            }
            PathAngleArc {
                centerX: face.width / 2
                centerY: face.height / 2
                radiusX: face.width / 2 - 12
                radiusY: face.height / 2 - 12
                startAngle: 0
                sweepAngle: 360
            }
        }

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

        // Beveled highlight just inside the track ring, for a glass-rim feel.
        ShapePath {
            strokeColor: Theme.surfaceHighlight
            strokeWidth: 1
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            PathAngleArc {
                centerX: face.width / 2
                centerY: face.height / 2
                radiusX: face.width / 2 - 18
                radiusY: face.height / 2 - 18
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

    Repeater {
        model: root.minorStepCount + 1
        delegate: Item {
            required property int index
            readonly property real tickValue: root.minValue + index * root.stepValue
            readonly property bool isMajor: index % root.majorEvery === 0
            readonly property bool inRedline: tickValue >= root.redlineValue

            anchors.centerIn: parent
            width: 1
            height: 1
            rotation: root.valueToAngle(tickValue) + 90

            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                y: -(root.height / 2 - 20)
                width: parent.isMajor ? 3 : 1.5
                height: parent.isMajor ? 14 : 7
                radius: 1
                color: parent.inRedline ? Theme.danger : (parent.isMajor ? Theme.text : Theme.secondaryText)
                opacity: parent.isMajor ? 0.9 : 0.5
            }
        }
    }

    Repeater {
        model: root.minorStepCount / root.majorEvery + 1
        delegate: Text {
            required property int index
            readonly property real tickValue: root.minValue + index * root.majorEvery * root.stepValue
            readonly property real angleRad: (root.valueToAngle(tickValue) + 90) * Math.PI / 180
            readonly property real labelRadius: root.height / 2 - 34

            text: Math.round(tickValue / 1000)
            color: tickValue >= root.redlineValue ? Theme.danger : Theme.secondaryText
            font.pixelSize: Theme.typography.sizeCaption
            font.family: Theme.typography.fontFamily
            x: root.width / 2 + labelRadius * Math.sin(angleRad) - implicitWidth / 2
            y: root.height / 2 - labelRadius * Math.cos(angleRad) - implicitHeight / 2
        }
    }

    Rectangle {
        width: root.width * 0.32
        height: width
        radius: width / 2
        color: root.value >= root.redlineValue ? Theme.danger : Theme.glow
        opacity: 0.18
        anchors.centerIn: parent
    }

    Rectangle {
        id: needleShadow
        width: 4
        height: root.height / 2 - 20
        radius: 2
        color: "black"
        opacity: 0.35
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.horizontalCenterOffset: 2
        anchors.bottom: parent.verticalCenter
        transformOrigin: Item.Bottom
        rotation: root.valueToAngle(root.value) + 90

        Behavior on rotation {
            RotationAnimation { duration: 150; easing.type: Easing.OutCubic }
        }
    }

    Rectangle {
        id: needle
        width: 4
        height: root.height / 2 - 20
        radius: 2
        color: root.value >= root.redlineValue ? Theme.danger : Theme.accent
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.verticalCenter
        transformOrigin: Item.Bottom
        rotation: root.valueToAngle(root.value) + 90

        Behavior on rotation {
            RotationAnimation { duration: 150; easing.type: Easing.OutCubic }
        }
    }

    Rectangle {
        width: 14
        height: 14
        radius: 7
        color: Theme.surfaceHighlight
        border.color: root.value >= root.redlineValue ? Theme.danger : Theme.accent
        border.width: 2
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
            font.letterSpacing: -1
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
