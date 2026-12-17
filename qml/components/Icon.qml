import QtQuick
import QtQuick.Shapes
import "../theme"
import "IconPaths.js" as IconPaths

Item {
    id: root

    property string name
    property real size: 24
    property color color: Theme.text
    property bool filled: false
    property real strokeWidth: 1.7

    implicitWidth: size
    implicitHeight: size
    Accessible.ignored: true

    Shape {
        width: 24
        height: 24
        scale: root.size / 24
        transformOrigin: Item.TopLeft
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeColor: root.color
            strokeWidth: root.strokeWidth
            fillColor: root.filled ? root.color : "transparent"
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin
            PathSvg { path: IconPaths.get(root.name) }
        }
    }
}
