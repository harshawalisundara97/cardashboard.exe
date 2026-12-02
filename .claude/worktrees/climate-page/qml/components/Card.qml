import QtQuick
import "../theme"

Rectangle {
    id: root
    default property alias content: contentItem.data

    radius: Theme.dimensions.radiusMd
    color: Theme.surface
    border.color: Theme.border
    border.width: 1

    Item {
        id: contentItem
        anchors.fill: parent
        anchors.margins: Theme.dimensions.cardPadding
    }
}
