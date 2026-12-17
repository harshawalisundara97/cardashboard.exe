import QtQuick
import "../theme"

// Horizontal battery cell with animated fill and a charging shimmer.
Item {
    id: root

    property real percent: 50
    property bool charging: false
    property int limit: 100
    readonly property color fillColor: charging ? Theme.charge
                                       : (percent < 10 ? Theme.danger : (percent < 20 ? Theme.warning : Theme.accent))

    implicitWidth: 260
    implicitHeight: 34

    Rectangle {
        id: shell
        anchors.fill: parent
        anchors.rightMargin: 6
        radius: 9
        color: Theme.glassFill
        border.width: 1
        border.color: Theme.glassStroke
        clip: true

        Rectangle {
            id: fill
            x: 3
            y: 3
            height: parent.height - 6
            width: Math.max(0, (parent.width - 6) * Math.min(1, root.percent / 100))
            radius: 6
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0.0; color: Theme.alpha(root.fillColor, 0.55) }
                GradientStop { position: 1.0; color: root.fillColor }
            }
            Behavior on width { NumberAnimation { duration: Theme.durSlow; easing.type: Easing.OutCubic } }

            Rectangle {
                id: shimmer
                visible: root.charging
                width: 60
                height: parent.height
                radius: 6
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0.0; color: "#00FFFFFF" }
                    GradientStop { position: 0.5; color: "#66FFFFFF" }
                    GradientStop { position: 1.0; color: "#00FFFFFF" }
                }
                XAnimator on x {
                    running: root.charging && root.visible
                    from: -60
                    to: fill.width
                    duration: 1600
                    loops: Animation.Infinite
                    easing.type: Easing.InOutQuad
                }
            }
        }

        Rectangle {
            visible: root.limit < 100
            x: 3 + (parent.width - 6) * root.limit / 100 - 1
            y: 4
            width: 2
            height: parent.height - 8
            radius: 1
            color: Theme.text
            opacity: 0.6
        }
    }

    Rectangle {
        anchors.left: shell.right
        anchors.leftMargin: 1
        anchors.verticalCenter: parent.verticalCenter
        width: 4
        height: parent.height * 0.4
        radius: 2
        color: Theme.glassStroke
    }
}
