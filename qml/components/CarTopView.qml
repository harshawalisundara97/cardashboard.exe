import QtQuick
import QtQuick.Shapes
import "../theme"

// Top-down vehicle visualisation, drawn as vector shapes so it stays crisp at
// any size. Reflects lights, doors, frunk / trunk, charge port and charging.
Item {
    id: root

    property bool headlightsOn: false
    property bool highBeam: false
    property bool braking: false
    property bool hazards: false
    property bool showBeams: true
    property var doorsOpen: [false, false, false, false]
    property bool frunkOpen: false
    property bool trunkOpen: false
    property bool chargePortOpen: false
    property bool plugged: false
    property bool charging: false
    property bool ambientOn: false
    property color ambientColor: Theme.accent
    property color edgeColor: Theme.accent
    property bool interactive: false

    signal doorClicked(int index)
    signal frunkClicked()
    signal trunkClicked()
    signal chargePortClicked()

    implicitWidth: 260
    implicitHeight: 540

    readonly property real carScale: Math.min(width / 290, height / 560)

    Item {
        id: car
        width: 200
        height: 420
        anchors.centerIn: parent
        anchors.verticalCenterOffset: 30 * root.carScale
        scale: root.carScale

        // Ground shadow
        Glow {
            x: -40; y: -20
            width: 280; height: 460
            color: "#000000"
            intensity: 0.9
        }

        // Headlight beams
        Shape {
            id: beams
            x: 0; y: 0
            width: 200; height: 1
            opacity: root.showBeams && root.headlightsOn ? (root.highBeam ? 1.0 : 0.75) : 0.0
            Behavior on opacity { NumberAnimation { duration: Theme.durSlow; easing.type: Easing.OutCubic } }
            preferredRendererType: Shape.CurveRenderer
            readonly property real reach: root.highBeam ? 300 : 190

            ShapePath {
                strokeColor: "transparent"
                fillGradient: LinearGradient {
                    x1: 0; y1: 26; x2: 0; y2: -beams.reach
                    GradientStop { position: 0.0; color: Theme.alpha(Theme.lightBeam, 0.30) }
                    GradientStop { position: 1.0; color: Theme.alpha(Theme.lightBeam, 0.0) }
                }
                startX: 34; startY: 30
                PathLine { x: -50; y: -beams.reach }
                PathLine { x: 250; y: -beams.reach }
                PathLine { x: 166; y: 30 }
                PathLine { x: 34; y: 30 }
            }
        }

        // Wheels
        Repeater {
            model: [ { x: 6, y: 66 }, { x: 180, y: 66 }, { x: 6, y: 296 }, { x: 180, y: 296 } ]
            delegate: Rectangle {
                required property var modelData
                x: modelData.x; y: modelData.y
                width: 14; height: 60
                radius: 5
                color: "#0B0D12"
                border.width: 1
                border.color: "#22FFFFFF"
            }
        }

        // Opened doors (hinged at the front edge)
        Repeater {
            model: [ { x: 8, y: 166, h: 68, side: 1 }, { x: 186, y: 166, h: 68, side: -1 },
                     { x: 8, y: 238, h: 62, side: 1 }, { x: 186, y: 238, h: 62, side: -1 } ]
            delegate: Rectangle {
                id: door
                required property var modelData
                required property int index
                readonly property bool open: root.doorsOpen[index] === true
                x: modelData.x; y: modelData.y
                width: 6; height: modelData.h
                radius: 3
                color: Theme.accent
                transformOrigin: Item.Top
                rotation: open ? 42 * modelData.side : 0
                opacity: open ? 1.0 : 0.0
                Behavior on rotation { NumberAnimation { duration: Theme.durSlow; easing.type: Easing.OutBack; easing.overshoot: 1.1 } }
                Behavior on opacity { NumberAnimation { duration: Theme.durMed } }
            }
        }

        Shape {
            id: body
            width: 200; height: 420
            preferredRendererType: Shape.CurveRenderer
            readonly property string outline: "M100 8 C141 8 166 15 174 38 C181 60 183 95 183 128 L185 298 C185 350 181 384 168 400 C156 413 131 416 100 416 C69 416 44 413 32 400 C19 384 15 350 15 298 L17 128 C17 95 19 60 26 38 C34 15 59 8 100 8 Z"

            // Mirrors
            ShapePath {
                strokeColor: "transparent"
                fillColor: "#262C3A"
                PathSvg { path: "M18 134 L4 138 Q0 146 6 149 L18 147 Z M182 134 L196 138 Q200 146 194 149 L182 147 Z" }
            }

            // Paint: graphite metallic
            ShapePath {
                strokeColor: Theme.alpha(root.edgeColor, 0.35)
                strokeWidth: 1.4
                fillGradient: LinearGradient {
                    x1: 0; y1: 0; x2: 200; y2: 0
                    GradientStop { position: 0.00; color: "#0E1118" }
                    GradientStop { position: 0.10; color: "#262C3A" }
                    GradientStop { position: 0.32; color: "#444D62" }
                    GradientStop { position: 0.50; color: "#535D74" }
                    GradientStop { position: 0.68; color: "#444D62" }
                    GradientStop { position: 0.90; color: "#262C3A" }
                    GradientStop { position: 1.00; color: "#0E1118" }
                }
                PathSvg { path: body.outline }
            }

            // Vertical sheen
            ShapePath {
                strokeColor: "transparent"
                fillGradient: LinearGradient {
                    x1: 0; y1: 0; x2: 0; y2: 420
                    GradientStop { position: 0.00; color: "#30FFFFFF" }
                    GradientStop { position: 0.25; color: "#00FFFFFF" }
                    GradientStop { position: 0.80; color: "#00000000" }
                    GradientStop { position: 1.00; color: "#40000000" }
                }
                PathSvg { path: body.outline }
            }

            // Frunk lid highlight
            ShapePath {
                strokeColor: "transparent"
                fillColor: root.frunkOpen ? Theme.alpha(Theme.accent, 0.35) : "transparent"
                PathSvg { path: "M34 34 C50 18 150 18 166 34 C172 60 172 92 168 112 C130 100 70 100 32 112 C28 92 28 60 34 34 Z" }
            }

            // Glass: windshield, panoramic roof, rear window
            ShapePath {
                strokeColor: "#30FFFFFF"
                strokeWidth: 1
                fillGradient: LinearGradient {
                    x1: 0; y1: 104; x2: 0; y2: 352
                    GradientStop { position: 0.0; color: "#1A2A40" }
                    GradientStop { position: 0.35; color: "#0B1220" }
                    GradientStop { position: 0.75; color: "#101A2C" }
                    GradientStop { position: 1.0; color: "#070B14" }
                }
                PathSvg { path: "M42 122 C62 104 138 104 158 122 L151 164 C121 155 79 155 49 164 Z M48 170 C80 162 120 162 152 170 L154 300 C122 308 78 308 46 300 Z M47 306 C79 314 121 314 153 306 L147 344 C121 352 79 352 53 344 Z" }
            }

            // Glass reflection
            ShapePath {
                strokeColor: "transparent"
                fillColor: "#14FFFFFF"
                PathSvg { path: "M58 120 C70 112 84 110 96 110 L70 160 C62 161 56 162 50 164 Z M60 176 C70 173 78 172 86 172 L62 292 C58 292 54 291 50 290 Z" }
            }

            // Trunk lid highlight
            ShapePath {
                strokeColor: "transparent"
                fillColor: root.trunkOpen ? Theme.alpha(Theme.accent, 0.35) : "transparent"
                PathSvg { path: "M44 352 C80 360 120 360 156 352 L168 398 C140 410 60 410 32 398 Z" }
            }

            // Panel lines
            ShapePath {
                strokeColor: "#38000000"
                strokeWidth: 1.2
                fillColor: "transparent"
                PathSvg { path: "M64 26 C72 60 74 92 72 112 M136 26 C128 60 126 92 128 112 M16 166 H44 M16 236 H46 M18 302 H44 M184 166 H156 M184 236 H154 M182 302 H156" }
            }
            ShapePath {
                strokeColor: "#1CFFFFFF"
                strokeWidth: 1
                fillColor: "transparent"
                PathSvg { path: "M22 140 C20 200 20 260 22 330 M178 140 C180 200 180 260 178 330 M34 205 H40 M34 272 H40 M166 205 H160 M166 272 H160" }
            }

            // Headlights + front light bar
            ShapePath {
                strokeColor: root.headlightsOn ? "#F4FAFF" : "#8C98AC"
                strokeWidth: root.headlightsOn ? 3.2 : 2.2
                fillColor: "transparent"
                capStyle: ShapePath.RoundCap
                PathSvg { path: "M30 40 C44 26 62 20 80 19 C93 17 107 17 120 19 C138 20 156 26 170 40" }
            }

            // Taillights
            ShapePath {
                strokeColor: root.braking ? "#FF2D46" : "#A3192B"
                strokeWidth: root.braking ? 3.6 : 2.6
                fillColor: "transparent"
                capStyle: ShapePath.RoundCap
                PathSvg { path: "M28 398 C60 409 140 409 172 398" }
            }
        }

        // Light glows
        Glow {
            x: 20; y: -12; width: 160; height: 60
            color: Theme.lightBeam
            intensity: root.headlightsOn ? 0.45 : 0.0
            Behavior on intensity { NumberAnimation { duration: Theme.durSlow } }
        }
        Glow {
            x: 10; y: 380; width: 180; height: 56
            color: "#FF2D46"
            intensity: root.braking ? 0.6 : 0.18
            Behavior on intensity { NumberAnimation { duration: Theme.durFast } }
        }

        // Cabin ambient light
        Glow {
            x: 50; y: 180; width: 100; height: 110
            color: root.ambientColor
            intensity: root.ambientOn ? 0.35 : 0.0
            Behavior on intensity { NumberAnimation { duration: Theme.durSlow } }
        }

        // Hazard / indicator lamps
        Repeater {
            model: [ Qt.point(26, 34), Qt.point(174, 34), Qt.point(28, 392), Qt.point(172, 392) ]
            delegate: Glow {
                required property point modelData
                x: modelData.x - 16; y: modelData.y - 16
                width: 32; height: 32
                color: "#FFB020"
                intensity: 0
                SequentialAnimation on intensity {
                    running: root.hazards && root.visible
                    loops: Animation.Infinite
                    alwaysRunToEnd: true
                    NumberAnimation { to: 0.9; duration: 120 }
                    PauseAnimation { duration: 330 }
                    NumberAnimation { to: 0.0; duration: 120 }
                    PauseAnimation { duration: 330 }
                }
            }
        }

        // Charge port (rear left)
        Item {
            id: port
            x: 10; y: 322
            width: 20; height: 24

            Rectangle {
                anchors.centerIn: parent
                width: 9; height: 14
                radius: 3
                color: root.chargePortOpen ? (root.charging ? Theme.charge : Theme.alpha(Theme.charge, 0.6)) : "#20FFFFFF"
                border.width: 1
                border.color: root.chargePortOpen ? Theme.charge : "#30FFFFFF"
                Behavior on color { ColorAnimation { duration: Theme.durMed } }
            }

            Repeater {
                model: 2
                delegate: Rectangle {
                    id: ring
                    required property int index
                    anchors.centerIn: parent
                    width: 16; height: 16
                    radius: width / 2
                    color: "transparent"
                    border.width: 1.5
                    border.color: Theme.charge
                    opacity: 0
                    visible: root.charging
                    SequentialAnimation {
                        running: root.charging && root.visible
                        PauseAnimation { duration: ring.index * 900 }
                        ParallelAnimation {
                            loops: Animation.Infinite
                            NumberAnimation { target: ring; property: "scale"; from: 0.6; to: 3.2; duration: 1800 }
                            NumberAnimation { target: ring; property: "opacity"; from: 0.9; to: 0.0; duration: 1800 }
                        }
                    }
                }
            }
        }

        // Charging cable
        Shape {
            id: cable
            x: -110; y: 300
            width: 124; height: 90
            visible: root.plugged
            opacity: root.plugged ? 1 : 0
            preferredRendererType: Shape.CurveRenderer

            ShapePath {
                strokeColor: "#2A303C"
                strokeWidth: 7
                fillColor: "transparent"
                capStyle: ShapePath.RoundCap
                startX: 0; startY: 80
                PathCubic { x: 120; y: 34; control1X: 50; control1Y: 84; control2X: 80; control2Y: 30 }
            }
            ShapePath {
                id: flow
                strokeColor: root.charging ? Theme.charge : "transparent"
                strokeWidth: 2.4
                fillColor: "transparent"
                strokeStyle: ShapePath.DashLine
                dashPattern: [ 2, 4 ]
                capStyle: ShapePath.RoundCap
                startX: 0; startY: 80
                PathCubic { x: 120; y: 34; control1X: 50; control1Y: 84; control2X: 80; control2Y: 30 }
                NumberAnimation on dashOffset {
                    running: root.charging && root.visible
                    from: 0; to: -12
                    duration: 600
                    loops: Animation.Infinite
                }
            }
        }

        // Touch targets
        MouseArea {
            enabled: root.interactive
            x: 30; y: 10; width: 140; height: 100
            cursorShape: Qt.PointingHandCursor
            onClicked: root.frunkClicked()
        }
        MouseArea {
            enabled: root.interactive
            x: 30; y: 350; width: 140; height: 66
            cursorShape: Qt.PointingHandCursor
            onClicked: root.trunkClicked()
        }
        Repeater {
            model: [ { x: -20, y: 166, h: 68 }, { x: 170, y: 166, h: 68 }, { x: -20, y: 238, h: 62 }, { x: 170, y: 238, h: 62 } ]
            delegate: MouseArea {
                required property var modelData
                required property int index
                enabled: root.interactive
                x: modelData.x; y: modelData.y
                width: 50; height: modelData.h
                cursorShape: Qt.PointingHandCursor
                onClicked: root.doorClicked(index)
            }
        }
        MouseArea {
            enabled: root.interactive
            x: -10; y: 312; width: 40; height: 44
            cursorShape: Qt.PointingHandCursor
            onClicked: root.chargePortClicked()
        }
    }
}
