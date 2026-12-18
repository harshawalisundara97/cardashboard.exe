import QtQuick
import QtQuick.Particles
import QtQuick.Shapes
import "../theme"
import "../components"

// Side-view cabin illustration with particle airflow from the face, feet and
// defrost vents. Particle colour follows the set temperature, rate follows fan.
Item {
    id: root

    readonly property int fan: climateViewModel.effectiveFanSpeed
    readonly property bool airActive: climateViewModel.powerOn && fan > 0
    readonly property string mode: climateViewModel.airflow
    readonly property color airColor: Theme.temperatureColor(climateViewModel.driverTemp)
    readonly property real s: Math.min(width / 640, height / 320)

    implicitWidth: 640
    implicitHeight: 320

    Item {
        id: scene
        width: 640
        height: 320
        anchors.centerIn: parent
        scale: root.s

        Shape {
            anchors.fill: parent
            preferredRendererType: Shape.CurveRenderer

            // Body / roof / floor outline
            ShapePath {
                strokeColor: "#2A3344"
                strokeWidth: 3
                fillGradient: LinearGradient {
                    x1: 0; y1: 30; x2: 0; y2: 280
                    GradientStop { position: 0.0; color: "#0FFFFFFF" }
                    GradientStop { position: 1.0; color: "#03FFFFFF" }
                }
                PathSvg { path: "M40 220 L80 150 L190 40 Q205 30 225 30 L560 30 Q600 32 610 70 L620 200 Q622 270 590 278 L70 278 Q40 276 40 250 Z" }
            }
            // Windshield & rear glass
            ShapePath {
                strokeColor: climateViewModel.frontDefrost ? Theme.warm : "#3A4A66"
                strokeWidth: 5
                fillColor: "transparent"
                capStyle: ShapePath.RoundCap
                PathSvg { path: "M88 148 L192 42" }
            }
            ShapePath {
                strokeColor: climateViewModel.rearDefrost ? Theme.warm : "#3A4A66"
                strokeWidth: 5
                fillColor: "transparent"
                capStyle: ShapePath.RoundCap
                PathSvg { path: "M592 40 Q606 60 610 130" }
            }
            // Dashboard
            ShapePath {
                strokeColor: "transparent"
                fillColor: "#1A2130"
                PathSvg { path: "M86 152 L230 150 Q248 152 250 168 L252 196 Q250 206 238 206 L150 210 Q120 212 100 200 Z" }
            }
            // Steering column & wheel
            ShapePath {
                strokeColor: "#3A4558"
                strokeWidth: 6
                fillColor: "transparent"
                capStyle: ShapePath.RoundCap
                PathSvg { path: "M232 176 L300 150 M296 112 L312 190" }
            }
        }

        // Seats (driver front, rear bench)
        Repeater {
            model: [ { x: 370, heat: climateViewModel.driverSeatHeat, vent: climateViewModel.driverSeatVent },
                     { x: 500, heat: 0, vent: 0 } ]
            delegate: Item {
                id: seat
                required property var modelData
                required property int index
                x: modelData.x
                y: 0
                width: 120
                height: 320

                Glow {
                    x: -20; y: 70; width: 140; height: 190
                    color: seat.modelData.heat > 0 ? Theme.warm : Theme.cool
                    intensity: seat.modelData.heat > 0 ? 0.12 + seat.modelData.heat * 0.1
                               : (seat.modelData.vent > 0 ? 0.1 + seat.modelData.vent * 0.08 : 0)
                    Behavior on intensity { NumberAnimation { duration: Theme.durSlow } }
                }
                Rectangle { // cushion
                    x: 0; y: 208; width: 92; height: 24; radius: 11
                    color: "#2A3243"
                }
                Rectangle { // backrest
                    x: 72; y: 90; width: 26; height: 130; radius: 12
                    rotation: 12
                    color: "#2A3243"
                }
                Rectangle { // headrest
                    x: 92; y: 56; width: 26; height: 30; radius: 10
                    rotation: 12
                    color: "#323B4F"
                }
            }
        }

        ParticleSystem {
            id: particles
            anchors.fill: parent
            running: root.visible
        }

        ImageParticle {
            system: particles
            source: "qrc:///particleresources/glowdot.png"
            color: Theme.alpha(root.airColor, 0.55)
            colorVariation: 0.08
            alpha: 0.6
            entryEffect: ImageParticle.Fade
            Behavior on color { ColorAnimation { duration: Theme.durSlow } }
        }

        // Face vent → toward headrest height
        Emitter {
            system: particles
            x: 250; y: 160; width: 6; height: 10
            enabled: root.airActive && (root.mode === "face" || root.mode === "both")
            emitRate: 14 + root.fan * 10
            lifeSpan: 1700
            lifeSpanVariation: 300
            size: 22
            sizeVariation: 10
            endSize: 46
            velocity: AngleDirection { angle: -12; angleVariation: 10; magnitude: 90 + root.fan * 18; magnitudeVariation: 25 }
        }
        // Foot vent → along the floor
        Emitter {
            system: particles
            x: 236; y: 222; width: 6; height: 10
            enabled: root.airActive && (root.mode === "feet" || root.mode === "both")
            emitRate: 12 + root.fan * 9
            lifeSpan: 1500
            lifeSpanVariation: 300
            size: 22
            sizeVariation: 10
            endSize: 44
            velocity: AngleDirection { angle: 6; angleVariation: 10; magnitude: 80 + root.fan * 16; magnitudeVariation: 25 }
        }
        // Defrost vent → up the windshield
        Emitter {
            system: particles
            x: 110; y: 140; width: 10; height: 6
            enabled: root.airActive && climateViewModel.frontDefrost
            emitRate: 30
            lifeSpan: 1100
            size: 18
            endSize: 34
            velocity: AngleDirection { angle: -46; angleVariation: 6; magnitude: 120; magnitudeVariation: 20 }
        }
    }

    Column {
        anchors.left: parent.left
        anchors.bottom: parent.bottom
        anchors.margins: Theme.spacingSm
        spacing: 2
        SectionLabel { text: qsTr("Cabin") }
        Text {
            text: qsTr("%1°C").arg(climateViewModel.cabinTemp.toFixed(1))
            color: Theme.text
            font.family: Theme.numberFamily
            font.pixelSize: 28
            renderType: Theme.displayTextRenderType
            font.weight: Font.Light
        }
    }
    Column {
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: Theme.spacingSm
        spacing: 2
        SectionLabel { anchors.right: parent.right; text: qsTr("Climate load") }
        Text {
            anchors.right: parent.right
            text: qsTr("%1 kW").arg(climateViewModel.loadKw.toFixed(1))
            color: Theme.text
            font.family: Theme.numberFamily
            font.pixelSize: 28
            renderType: Theme.displayTextRenderType
            font.weight: Font.Light
        }
    }
}
