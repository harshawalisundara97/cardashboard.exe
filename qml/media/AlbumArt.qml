import QtQuick
import QtQuick.Shapes
import "../theme"
import "../components"

// Generated artwork (no image assets): gradient field plus geometric motif
// derived from the track's colours. Radio stations show their frequency.
Item {
    id: root

    property var track: ({})
    property real radius: Theme.radiusLg
    property bool compact: false
    readonly property color colorA: track && track.colorA ? track.colorA : "#445"
    readonly property color colorB: track && track.colorB ? track.colorB : "#223"
    readonly property bool isStation: track && track.frequency !== undefined
    readonly property string key: track ? (track.title || track.name || "") : ""

    onKeyChanged: swap.restart()

    implicitWidth: 300
    implicitHeight: 300

    Item {
        id: art
        anchors.fill: parent

        SequentialAnimation {
            id: swap
            ParallelAnimation {
                NumberAnimation { target: art; property: "scale"; to: 0.94; duration: Theme.durFast; easing.type: Easing.InQuad }
                NumberAnimation { target: art; property: "opacity"; to: 0.4; duration: Theme.durFast }
            }
            ParallelAnimation {
                NumberAnimation { target: art; property: "scale"; to: 1.0; duration: Theme.durMed; easing.type: Easing.OutBack }
                NumberAnimation { target: art; property: "opacity"; to: 1.0; duration: Theme.durMed }
            }
        }

        Shape {
            anchors.fill: parent
            preferredRendererType: Shape.CurveRenderer

            ShapePath {
                strokeColor: "transparent"
                fillGradient: LinearGradient {
                    x1: 0; y1: 0; x2: art.width; y2: art.height
                    GradientStop { position: 0.0; color: root.colorA }
                    GradientStop { position: 1.0; color: root.colorB }
                }
                PathRectangle { x: 0; y: 0; width: art.width; height: art.height; radius: root.radius }
            }

            // Concentric rings motif
            ShapePath {
                strokeColor: "#2EFFFFFF"
                strokeWidth: Math.max(1, art.width * 0.006)
                fillColor: "transparent"
                PathAngleArc { centerX: art.width * 0.72; centerY: art.height * 0.32; radiusX: art.width * 0.18; radiusY: radiusX; startAngle: 0; sweepAngle: 360 }
            }
            ShapePath {
                strokeColor: "#1FFFFFFF"
                strokeWidth: Math.max(1, art.width * 0.006)
                fillColor: "transparent"
                PathAngleArc { centerX: art.width * 0.72; centerY: art.height * 0.32; radiusX: art.width * 0.3; radiusY: radiusX; startAngle: 0; sweepAngle: 360 }
            }
            ShapePath {
                strokeColor: "transparent"
                fillColor: "#26000000"
                PathSvg { path: "M0 %1 C%2 %3 %4 %5 %6 %7 L%6 %8 L0 %8 Z"
                    .arg(art.height * 0.7).arg(art.width * 0.3).arg(art.height * 0.55)
                    .arg(art.width * 0.6).arg(art.height * 0.95).arg(art.width).arg(art.height * 0.72).arg(art.height) }
            }
        }

        Glow {
            x: art.width * 0.05; y: art.height * 0.05
            width: art.width * 0.6; height: width
            color: "#FFFFFF"
            intensity: 0.18
        }

        Text {
            visible: !root.compact
            anchors.left: parent.left
            anchors.bottom: parent.bottom
            anchors.margins: art.width * 0.07
            width: parent.width * 0.86
            text: root.isStation ? root.track.frequency.toFixed(1) : (root.track && root.track.album ? root.track.album : "")
            color: "#F2FFFFFF"
            elide: Text.ElideRight
            font.family: root.isStation ? Theme.numberFamily : Theme.fontFamily
            font.pixelSize: root.isStation ? art.width * 0.2 : art.width * 0.07
            renderType: Theme.displayTextRenderType
            font.weight: root.isStation ? Font.Thin : Font.Bold
            font.letterSpacing: root.isStation ? -2 : 0.5
        }
    }
}
