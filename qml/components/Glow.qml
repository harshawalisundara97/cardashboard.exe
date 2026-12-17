import QtQuick
import QtQuick.Shapes

// Soft radial light blob.
Shape {
    id: root

    property color color: "#FFFFFF"
    property real intensity: 0.2

    implicitWidth: 200
    implicitHeight: 200
    preferredRendererType: Shape.CurveRenderer

    ShapePath {
        strokeColor: "transparent"
        fillGradient: RadialGradient {
            centerX: root.width / 2; centerY: root.height / 2
            centerRadius: Math.max(root.width, root.height) / 2
            focalX: centerX; focalY: centerY
            GradientStop { position: 0.0; color: Qt.rgba(root.color.r, root.color.g, root.color.b, root.intensity) }
            GradientStop { position: 0.45; color: Qt.rgba(root.color.r, root.color.g, root.color.b, root.intensity * 0.35) }
            GradientStop { position: 1.0; color: Qt.rgba(root.color.r, root.color.g, root.color.b, 0) }
        }
        PathAngleArc {
            centerX: root.width / 2; centerY: root.height / 2
            radiusX: root.width / 2; radiusY: root.height / 2
            startAngle: 0; sweepAngle: 360
        }
    }
}
