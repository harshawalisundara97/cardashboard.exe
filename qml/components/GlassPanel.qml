import QtQuick
import "../theme"

// Frosted-glass surface used for every panel in the cockpit.
Item {
    id: root

    default property alias content: body.data
    property real radius: Theme.radiusLg
    property int padding: Theme.spacingXl
    property bool highlighted: false
    property color highlightColor: Theme.accent

    Rectangle {
        anchors.fill: parent
        radius: root.radius
        gradient: Gradient {
            GradientStop { position: 0.0; color: Theme.glassTop }
            GradientStop { position: 1.0; color: Theme.glassBottom }
        }
        border.width: 1
        border.color: root.highlighted ? Theme.alpha(root.highlightColor, 0.45) : Theme.glassStroke
        Behavior on border.color { ColorAnimation { duration: Theme.durMed } }
    }

    Rectangle {
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.leftMargin: root.radius
        anchors.rightMargin: root.radius
        height: 1
        color: Theme.glassHighlight
    }

    Item {
        id: body
        anchors.fill: parent
        anchors.margins: root.padding
    }
}
