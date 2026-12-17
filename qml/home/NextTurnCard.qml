import QtQuick
import QtQuick.Layouts
import "../theme"
import "../components"

// Compact turn-by-turn card shown on Home while a route is active.
GlassPanel {
    id: root

    readonly property var next: navigationViewModel.maneuvers.length > 0 ? navigationViewModel.maneuvers[0] : null
    function iconFor(direction) {
        return direction === "left" ? "turnLeft" : direction === "right" ? "turnRight"
             : direction === "arrive" ? "arrive" : "straight"
    }
    function formatDistance(m) {
        return m >= 1000 ? qsTr("%1 km").arg((m / 1000).toFixed(1)) : qsTr("%1 m").arg(Math.round(m / 10) * 10)
    }

    implicitHeight: 72
    padding: Theme.spacingMd
    radius: Theme.radiusMd
    visible: opacity > 0
    opacity: navigationViewModel.routeActive && next ? 1 : 0
    Behavior on opacity { NumberAnimation { duration: Theme.durMed } }

    RowLayout {
        anchors.fill: parent
        spacing: Theme.spacingMd

        Rectangle {
            Layout.preferredWidth: 46
            Layout.preferredHeight: 46
            radius: Theme.radiusSm
            color: Theme.alpha(Theme.accent, 0.16)
            Icon { anchors.centerIn: parent; name: root.next ? root.iconFor(root.next.direction) : "straight"; size: 28; color: Theme.accent }
        }
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 2
            Text {
                text: root.next ? root.formatDistance(root.next.distance) : ""
                color: Theme.text
                font.family: Theme.numberFamily
                font.pixelSize: 22
            }
            Text {
                Layout.fillWidth: true
                elide: Text.ElideRight
                text: root.next ? root.next.street : ""
                color: Theme.textSecondary
                font.family: Theme.fontFamily
                font.pixelSize: Theme.sizeCaption + 1
            }
        }
        Column {
            Text {
                anchors.right: parent.right
                text: navigationViewModel.arrivalTime
                color: Theme.text
                font.family: Theme.numberFamily
                font.pixelSize: 18
            }
            Text {
                anchors.right: parent.right
                text: qsTr("%1 km").arg(navigationViewModel.remainingKm.toFixed(1))
                color: Theme.textSecondary
                font.family: Theme.fontFamily
                font.pixelSize: Theme.sizeCaption
            }
        }
    }
}
