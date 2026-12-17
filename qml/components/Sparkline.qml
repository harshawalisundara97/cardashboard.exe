import QtQuick
import QtQuick.Shapes
import "../theme"

// Lightweight line chart (Shape-based, no Canvas repaint).
Item {
    id: root

    property var values: []
    property real minValue: 0
    property real maxValue: 100
    property color color: Theme.accent
    property bool showZeroLine: false

    readonly property var points: {
        const n = values.length
        const pts = []
        if (n < 2)
            return [Qt.point(0, height), Qt.point(width, height)]
        const span = Math.max(0.0001, maxValue - minValue)
        for (let i = 0; i < n; ++i) {
            const v = Math.max(minValue, Math.min(maxValue, values[i]))
            pts.push(Qt.point(i / (n - 1) * width, height - (v - minValue) / span * height))
        }
        return pts
    }
    readonly property real zeroY: height - (0 - minValue) / Math.max(0.0001, maxValue - minValue) * height

    Rectangle {
        visible: root.showZeroLine && root.zeroY > 0 && root.zeroY < root.height
        y: root.zeroY
        width: parent.width
        height: 1
        color: Theme.glassStroke
    }

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeColor: "transparent"
            fillGradient: LinearGradient {
                x1: 0; y1: 0; x2: 0; y2: root.height
                GradientStop { position: 0.0; color: Theme.alpha(root.color, 0.28) }
                GradientStop { position: 1.0; color: Theme.alpha(root.color, 0.0) }
            }
            startX: 0
            startY: root.height
            PathPolyline { path: root.points }
            PathLine { x: root.width; y: root.height }
            PathLine { x: 0; y: root.height }
        }

        ShapePath {
            strokeColor: root.color
            strokeWidth: 2
            fillColor: "transparent"
            joinStyle: ShapePath.RoundJoin
            capStyle: ShapePath.RoundCap
            PathPolyline { path: root.points }
        }
    }
}
