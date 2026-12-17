import QtQuick
import "../theme"

// Deep gradient with two slow-drifting ambient glows tinted by the accent.
Rectangle {
    id: root

    property color glowColor: Theme.accent
    property bool animate: visible

    anchors.fill: parent
    gradient: Gradient {
        GradientStop { position: 0.0; color: Theme.backgroundTop }
        GradientStop { position: 1.0; color: Theme.backgroundBottom }
    }
    clip: true

    Glow {
        id: glowA
        width: root.width * 0.95
        height: root.height * 1.1
        x: -width * 0.45
        y: -height * 0.5
        color: root.glowColor
        intensity: 0.11
        Behavior on color { ColorAnimation { duration: Theme.durSlow } }
        SequentialAnimation on x {
            running: root.animate
            loops: Animation.Infinite
            NumberAnimation { to: -glowA.width * 0.3; duration: 15000; easing.type: Easing.InOutSine }
            NumberAnimation { to: -glowA.width * 0.45; duration: 15000; easing.type: Easing.InOutSine }
        }
    }

    Glow {
        id: glowB
        width: root.width * 0.8
        height: root.height * 1.0
        x: root.width - width * 0.5
        y: root.height - height * 0.45
        color: Qt.lighter(root.glowColor, 1.1)
        intensity: 0.07
        Behavior on color { ColorAnimation { duration: Theme.durSlow } }
        SequentialAnimation on y {
            running: root.animate
            loops: Animation.Infinite
            NumberAnimation { to: root.height - glowB.height * 0.6; duration: 18000; easing.type: Easing.InOutSine }
            NumberAnimation { to: root.height - glowB.height * 0.45; duration: 18000; easing.type: Easing.InOutSine }
        }
    }
}
