import QtQuick
import QtQuick.Shapes
import "../theme"

// Circular arc progress (0..1) with a gradient stroke and soft glow.
Item {
    id: root

    property real value: 0.5
    property real thickness: 14
    property real startAngle: 135
    property real sweep: 270
    property color color: Theme.accent
    property color colorEnd: Qt.lighter(color, 1.3)
    property color trackColor: Theme.glassFill
    property bool glow: true
    property real animatedValue: value
    Behavior on animatedValue { NumberAnimation { duration: Theme.durSlow; easing.type: Easing.OutCubic } }

    readonly property real radius: Math.min(width, height) / 2 - thickness / 2 - (glow ? 8 : 0)

    implicitWidth: 240
    implicitHeight: 240

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeColor: root.trackColor
            strokeWidth: root.thickness
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            PathAngleArc {
                centerX: root.width / 2; centerY: root.height / 2
                radiusX: root.radius; radiusY: root.radius
                startAngle: root.startAngle; sweepAngle: root.sweep
            }
        }

        ShapePath {
            strokeColor: root.glow ? Theme.alpha(root.color, 0.16) : "transparent"
            strokeWidth: root.thickness + 14
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            PathAngleArc {
                centerX: root.width / 2; centerY: root.height / 2
                radiusX: root.radius; radiusY: root.radius
                startAngle: root.startAngle
                sweepAngle: Math.max(0.01, root.sweep * Math.max(0, Math.min(1, root.animatedValue)))
            }
        }

        ShapePath {
            strokeWidth: root.thickness
            strokeColor: root.color
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            PathAngleArc {
                centerX: root.width / 2; centerY: root.height / 2
                radiusX: root.radius; radiusY: root.radius
                startAngle: root.startAngle
                sweepAngle: Math.max(0.01, root.sweep * Math.max(0, Math.min(1, root.animatedValue)))
            }
        }
    }
}
