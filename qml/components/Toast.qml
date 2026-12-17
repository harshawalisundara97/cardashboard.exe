import QtQuick
import "../theme"

// Transient driver notification that slides in from the top.
Rectangle {
    id: root

    property string message
    function show(text) {
        message = text
        shown = true
        hideTimer.restart()
    }
    property bool shown: false

    width: Math.min(560, label.implicitWidth + 64)
    height: 46
    radius: 23
    color: "#E6161B26"
    border.width: 1
    border.color: Theme.alpha(Theme.accent, 0.35)
    y: shown ? Theme.statusBarHeight + 10 : -height - 10
    opacity: shown ? 1 : 0
    Behavior on y { NumberAnimation { duration: Theme.durMed; easing.type: Easing.OutBack; easing.overshoot: 1.2 } }
    Behavior on opacity { NumberAnimation { duration: Theme.durMed } }

    Row {
        anchors.centerIn: parent
        spacing: 10
        Icon { name: "info"; size: 18; color: Theme.accent; anchors.verticalCenter: parent.verticalCenter }
        Text {
            id: label
            anchors.verticalCenter: parent.verticalCenter
            text: root.message
            color: Theme.text
            font.family: Theme.fontFamily
            font.pixelSize: Theme.sizeBody - 1
            font.weight: Font.Medium
        }
    }

    Timer {
        id: hideTimer
        interval: 2800
        onTriggered: root.shown = false
    }
}
