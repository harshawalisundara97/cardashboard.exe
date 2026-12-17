import QtQuick
import "../theme"
import "../components"

// Lane markings that stream past the car at a rate proportional to speed.
Item {
    id: root

    property real speedKmh: 0
    property real offset: 0
    readonly property real dashPitch: 96

    clip: true

    FrameAnimation {
        running: root.visible && root.speedKmh > 0.1
        onTriggered: root.offset = (root.offset + root.speedKmh * 3.2 * frameTime) % root.dashPitch
    }

    // Road surface
    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter
        width: Math.min(parent.width * 0.86, 460)
        height: parent.height
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0.0; color: "#00FFFFFF" }
            GradientStop { position: 0.2; color: "#06FFFFFF" }
            GradientStop { position: 0.8; color: "#06FFFFFF" }
            GradientStop { position: 1.0; color: "#00FFFFFF" }
        }
    }

    Repeater {
        model: [-0.5, 0.5]
        delegate: Item {
            required property real modelData
            x: root.width / 2 + modelData * Math.min(root.width * 0.62, 330) - 2
            width: 4
            height: root.height

            Repeater {
                model: Math.ceil(root.height / root.dashPitch) + 2
                delegate: Rectangle {
                    required property int index
                    y: (index - 1) * root.dashPitch + root.offset
                    width: 4
                    height: 44
                    radius: 2
                    color: "#2EFFFFFF"
                }
            }
        }
    }

    Repeater {
        model: [-1, 1]
        delegate: Rectangle {
            required property real modelData
            x: root.width / 2 + modelData * Math.min(root.width * 0.43, 230) - 1
            width: 2
            height: root.height
            gradient: Gradient {
                GradientStop { position: 0.0; color: "#00FFFFFF" }
                GradientStop { position: 0.5; color: Theme.alpha(Theme.accent, 0.35) }
                GradientStop { position: 1.0; color: "#00FFFFFF" }
            }
        }
    }

    // Fade road into the background at both ends
    Rectangle {
        width: parent.width; height: parent.height * 0.25
        gradient: Gradient {
            GradientStop { position: 0.0; color: Theme.backgroundTop }
            GradientStop { position: 1.0; color: "#000A0E16" }
        }
    }
    Rectangle {
        anchors.bottom: parent.bottom
        width: parent.width; height: parent.height * 0.25
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#00030406" }
            GradientStop { position: 1.0; color: Theme.backgroundBottom }
        }
    }
}
