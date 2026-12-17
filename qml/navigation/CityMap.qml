import QtQuick
import QtQuick.Shapes
import "../theme"
import "../components"

// Vector map of the simulated city. World units are metres; `zoom` maps
// metres to pixels. Markers are counter-scaled so they keep a constant size.
Item {
    id: root

    property real zoom: 0.30
    property bool follow: true
    property real panX: navigationViewModel.carX
    property real panY: navigationViewModel.carY
    signal chargerClicked(var charger)

    readonly property real block: navigationViewModel.blockSize
    readonly property int cols: Math.round(navigationViewModel.mapWidth / block)
    readonly property int rows: Math.round(navigationViewModel.mapHeight / block)
    readonly property real targetX: follow ? navigationViewModel.carX : panX
    readonly property real targetY: follow ? navigationViewModel.carY : panY
    property real viewX: targetX
    property real viewY: targetY
    Behavior on viewX { enabled: root.follow; NumberAnimation { duration: 120 } }
    Behavior on viewY { enabled: root.follow; NumberAnimation { duration: 120 } }
    Behavior on zoom { NumberAnimation { duration: Theme.durMed; easing.type: Easing.OutCubic } }

    function zoomBy(factor) { zoom = Math.max(0.1, Math.min(0.9, zoom * factor)) }
    function recenter() { follow = true }
    function isPark(c, r) { return (c === 5 || c === 6) && (r === 7 || r === 8) || (c === 11 && r === 2) }

    clip: true

    Rectangle { anchors.fill: parent; color: "#080B11" }

    Item {
        id: world
        width: navigationViewModel.mapWidth
        height: navigationViewModel.mapHeight
        transformOrigin: Item.TopLeft
        scale: root.zoom
        x: root.width / 2 - root.viewX * root.zoom
        y: root.height / 2 - root.viewY * root.zoom

        Rectangle { anchors.fill: parent; color: "#0C1017"; radius: 40 }

        // City blocks
        Repeater {
            model: root.cols * root.rows
            delegate: Rectangle {
                required property int index
                readonly property int c: index % root.cols
                readonly property int r: Math.floor(index / root.cols)
                readonly property bool park: root.isPark(c, r)
                x: c * root.block + 20
                y: r * root.block + 20
                width: root.block - 40
                height: root.block - 40
                radius: 18
                color: park ? "#0F2A22" : ((c * 7 + r * 13) % 5 === 0 ? "#151B26" : "#121721")
                border.width: park ? 0 : 2
                border.color: "#0E131B"
            }
        }

        // River
        Shape {
            anchors.fill: parent
            preferredRendererType: Shape.CurveRenderer
            ShapePath {
                strokeColor: "#0F2638"
                strokeWidth: 150
                fillColor: "transparent"
                capStyle: ShapePath.FlatCap
                PathSvg { path: "M2600 4100 C3100 3700 3900 3800 4500 3500 C5000 3250 5500 3400 6100 2950" }
            }
        }

        // Streets (horizontal) and avenues (vertical); every third is an arterial road
        Repeater {
            model: root.rows + 1
            delegate: Rectangle {
                required property int index
                readonly property bool arterial: index % 3 === 0
                x: 0
                y: index * root.block - height / 2
                width: world.width
                height: arterial ? 30 : 16
                color: arterial ? "#273041" : "#1C2230"
            }
        }
        Repeater {
            model: root.cols + 1
            delegate: Rectangle {
                required property int index
                readonly property bool arterial: index % 3 === 0
                x: index * root.block - width / 2
                y: 0
                width: arterial ? 30 : 16
                height: world.height
                color: arterial ? "#273041" : "#1C2230"
            }
        }

        // Street labels on arterial roads
        Repeater {
            model: Math.floor(root.rows / 3) + 1
            delegate: Text {
                required property int index
                x: 1400 + (index % 2) * 1800
                y: index * 3 * root.block - height - 18
                text: navigationViewModel.streetNames[index * 3] || ""
                color: "#4E5A6E"
                font.family: Theme.fontFamily
                font.pixelSize: 11 / root.zoom
                font.weight: Font.DemiBold
                font.letterSpacing: 1
            }
        }
        Repeater {
            model: Math.floor(root.cols / 3) + 1
            delegate: Text {
                required property int index
                x: index * 3 * root.block + 24
                y: 600 + (index % 2) * 1600
                text: navigationViewModel.avenueNames[index * 3] || ""
                color: "#4E5A6E"
                font.family: Theme.fontFamily
                font.pixelSize: 11 / root.zoom
                font.weight: Font.DemiBold
                font.letterSpacing: 1
            }
        }

        // Route
        Shape {
            id: routeShape
            anchors.fill: parent
            visible: navigationViewModel.routeActive
            preferredRendererType: Shape.CurveRenderer
            readonly property var points: {
                const pts = [Qt.point(navigationViewModel.carX, navigationViewModel.carY)]
                const rp = navigationViewModel.routePoints
                for (let i = 0; i < rp.length; ++i)
                    pts.push(Qt.point(rp[i].x, rp[i].y))
                return pts
            }
            ShapePath {
                strokeColor: Theme.alpha(Theme.accent, 0.25)
                strokeWidth: 26 / root.zoom
                fillColor: "transparent"
                joinStyle: ShapePath.RoundJoin
                capStyle: ShapePath.RoundCap
                PathPolyline { path: routeShape.points }
            }
            ShapePath {
                strokeColor: Theme.accent
                strokeWidth: 9 / root.zoom
                fillColor: "transparent"
                joinStyle: ShapePath.RoundJoin
                capStyle: ShapePath.RoundCap
                PathPolyline { path: routeShape.points }
            }
        }

        // Charging stations
        Repeater {
            model: navigationViewModel.chargers
            delegate: Item {
                id: chargerMarker
                required property var modelData
                x: modelData.x
                y: modelData.y
                scale: 1 / root.zoom

                Rectangle {
                    anchors.centerIn: parent
                    width: 30; height: 30; radius: 15
                    color: "#0B1A14"
                    border.width: 2
                    border.color: chargerMarker.modelData.available > 0 ? Theme.charge : Theme.textTertiary
                    Icon {
                        anchors.centerIn: parent
                        name: "energy"
                        size: 16
                        filled: true
                        color: chargerMarker.modelData.available > 0 ? Theme.charge : Theme.textTertiary
                    }
                    MouseArea {
                        anchors.fill: parent
                        anchors.margins: -6
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.chargerClicked(chargerMarker.modelData)
                    }
                }
            }
        }

        // Destination flag
        Item {
            visible: navigationViewModel.routeActive && navigationViewModel.routePoints.length > 0
            readonly property var last: navigationViewModel.routePoints.length > 0
                                        ? navigationViewModel.routePoints[navigationViewModel.routePoints.length - 1] : ({ x: 0, y: 0 })
            x: last.x
            y: last.y
            scale: 1 / root.zoom
            Icon {
                x: -14; y: -34
                name: "pin"
                size: 30
                color: Theme.text
                filled: false
                strokeWidth: 2
            }
        }

        // Vehicle
        Item {
            x: navigationViewModel.carX
            y: navigationViewModel.carY
            scale: 1 / root.zoom

            Glow {
                anchors.centerIn: parent
                width: 120; height: 120
                color: Theme.accent
                intensity: 0.35
            }
            Rectangle {
                anchors.centerIn: parent
                width: 34; height: 34; radius: 17
                color: Theme.alpha(Theme.accent, 0.2)
                border.width: 2
                border.color: Theme.accent
            }
            Icon {
                anchors.centerIn: parent
                name: "navigation"
                size: 20
                filled: true
                color: "#FFFFFF"
                rotation: navigationViewModel.heading
                Behavior on rotation { RotationAnimation { duration: Theme.durMed; direction: RotationAnimation.Shortest } }
            }
        }
    }

    // Edge vignette
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#99080B11" }
            GradientStop { position: 0.18; color: "#00080B11" }
            GradientStop { position: 0.82; color: "#00080B11" }
            GradientStop { position: 1.0; color: "#CC080B11" }
        }
    }

    DragHandler {
        id: drag
        target: null
        property real startX: 0
        property real startY: 0
        onActiveChanged: {
            if (active) {
                startX = root.viewX
                startY = root.viewY
                root.panX = startX
                root.panY = startY
                root.follow = false
            }
        }
        onTranslationChanged: {
            if (!active)
                return
            root.panX = startX - translation.x / root.zoom
            root.panY = startY - translation.y / root.zoom
        }
    }
    WheelHandler {
        onWheel: function (event) { root.zoomBy(event.angleDelta.y > 0 ? 1.1 : 1 / 1.1) }
    }
    PinchHandler {
        target: null
        onScaleChanged: function (delta) { root.zoomBy(delta) }
    }
}
