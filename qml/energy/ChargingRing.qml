import QtQuick
import QtQuick.Shapes
import "../theme"
import "../components"

// Large state-of-charge ring with charge-limit marker and an animated
// energy-flow comet while charging.
Item {
    id: root

    readonly property real percent: vehicle.batteryPercent
    readonly property bool charging: vehicle.charging
    readonly property color ringColor: charging ? Theme.charge : Theme.accent
    readonly property real startAngle: 120
    readonly property real sweep: 300

    implicitWidth: 420
    implicitHeight: 420

    Glow {
        anchors.centerIn: parent
        width: parent.width * 1.05
        height: width
        color: root.ringColor
        intensity: root.charging ? 0.22 : 0.08
        Behavior on intensity { NumberAnimation { duration: Theme.durSlow } }
        SequentialAnimation on scale {
            running: root.charging && root.visible
            loops: Animation.Infinite
            NumberAnimation { to: 1.06; duration: 1400; easing.type: Easing.InOutSine }
            NumberAnimation { to: 1.0; duration: 1400; easing.type: Easing.InOutSine }
        }
    }

    ArcGauge {
        id: gauge
        anchors.fill: parent
        value: root.percent / 100
        thickness: 22
        startAngle: root.startAngle
        sweep: root.sweep
        color: root.ringColor
        colorEnd: Qt.lighter(root.ringColor, 1.3)
        Behavior on color { ColorAnimation { duration: Theme.durSlow } }
    }

    // Tick ring
    Repeater {
        model: 31
        delegate: Rectangle {
            required property int index
            readonly property real angle: (root.startAngle + index * root.sweep / 30) * Math.PI / 180
            readonly property real r: gauge.radius - 34
            x: root.width / 2 + r * Math.cos(angle) - width / 2
            y: root.height / 2 + r * Math.sin(angle) - height / 2
            width: index % 5 === 0 ? 3 : 2
            height: index % 5 === 0 ? 10 : 5
            radius: 1
            rotation: root.startAngle + index * root.sweep / 30 + 90
            color: index / 30 * 100 <= root.percent ? Theme.alpha(root.ringColor, 0.7) : Theme.glassStroke
        }
    }

    // Charge-limit marker
    Item {
        readonly property real angle: (root.startAngle + root.sweep * vehicle.chargeLimit / 100) * Math.PI / 180
        x: root.width / 2 + (gauge.radius + 22) * Math.cos(angle)
        y: root.height / 2 + (gauge.radius + 22) * Math.sin(angle)
        Rectangle {
            anchors.centerIn: parent
            width: 10; height: 10; radius: 5
            color: Theme.text
        }
        Behavior on x { NumberAnimation { duration: Theme.durMed } }
        Behavior on y { NumberAnimation { duration: Theme.durMed } }
    }

    // Energy-flow comet orbiting inside the ring
    Item {
        anchors.fill: parent
        visible: root.charging
        RotationAnimator on rotation {
            running: root.charging && root.visible
            from: 0; to: 360
            duration: 2600
            loops: Animation.Infinite
        }
        Shape {
            anchors.fill: parent
            preferredRendererType: Shape.CurveRenderer
            ShapePath {
                strokeColor: Theme.alpha(Theme.charge, 0.9)
                strokeWidth: 4
                fillColor: "transparent"
                capStyle: ShapePath.RoundCap
                PathAngleArc {
                    centerX: root.width / 2; centerY: root.height / 2
                    radiusX: gauge.radius - 54; radiusY: radiusX
                    startAngle: 0; sweepAngle: 46
                }
            }
            ShapePath {
                strokeColor: Theme.alpha(Theme.charge, 0.25)
                strokeWidth: 4
                fillColor: "transparent"
                capStyle: ShapePath.RoundCap
                PathAngleArc {
                    centerX: root.width / 2; centerY: root.height / 2
                    radiusX: gauge.radius - 54; radiusY: radiusX
                    startAngle: -60; sweepAngle: 56
                }
            }
        }
    }

    Column {
        anchors.centerIn: parent
        spacing: 2

        Icon {
            anchors.horizontalCenter: parent.horizontalCenter
            name: "energy"
            size: 28
            filled: root.charging
            color: root.charging ? Theme.charge : Theme.textSecondary
            SequentialAnimation on opacity {
                running: root.charging && root.visible
                loops: Animation.Infinite
                NumberAnimation { to: 0.35; duration: 800 }
                NumberAnimation { to: 1.0; duration: 800 }
            }
        }
        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            Text {
                id: pct
                text: root.percent.toFixed(0)
                color: Theme.text
                font.family: Theme.numberFamily
                font.pixelSize: Math.min(110, root.width * 0.26)
                renderType: Theme.displayTextRenderType
                font.weight: Font.Thin
            }
            Text {
                anchors.baseline: pct.baseline
                text: "%"
                color: Theme.textSecondary
                font.family: Theme.numberFamily
                font.pixelSize: 30
                renderType: Theme.displayTextRenderType
                font.weight: Font.Light
            }
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: qsTr("%1 km").arg(vehicle.range.toFixed(0))
            color: Theme.text
            font.family: Theme.numberFamily
            font.pixelSize: 22
            font.weight: Font.Light
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: qsTr("Limit %1%").arg(vehicle.chargeLimit)
            color: Theme.textSecondary
            font.family: Theme.fontFamily
            font.pixelSize: Theme.sizeCaption
        }
    }
}
