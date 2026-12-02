import QtQuick
import "../theme"

Item {
    id: root
    default property alias content: contentItem.data

    Rectangle {
        anchors.fill: parent
        anchors.margins: -6
        radius: Theme.dimensions.radiusMd + 6
        color: Theme.glow
        opacity: 0.12
    }

    Rectangle {
        id: surface
        anchors.fill: parent
        radius: Theme.dimensions.radiusMd
        color: Theme.surface
        border.color: Theme.border
        border.width: 1
    }

    Rectangle {
        anchors.top: surface.top
        anchors.left: surface.left
        anchors.right: surface.right
        anchors.topMargin: 1
        anchors.leftMargin: Theme.dimensions.radiusMd * 0.4
        anchors.rightMargin: Theme.dimensions.radiusMd * 0.4
        height: 1
        color: Theme.surfaceHighlight
        opacity: 0.6
    }

    Item {
        id: contentItem
        anchors.fill: parent
        anchors.margins: Theme.dimensions.cardPadding
    }
}
