import QtQuick
import QtQuick.Layouts
import "../theme"
import "../components"

// Current and upcoming turn instructions.
GlassPanel {
    id: root

    readonly property var maneuvers: navigationViewModel.maneuvers
    readonly property var next: maneuvers.length > 0 ? maneuvers[0] : null

    function iconFor(direction) {
        return direction === "left" ? "turnLeft" : direction === "right" ? "turnRight"
             : direction === "arrive" ? "arrive" : "straight"
    }
    function verb(m) {
        if (!m) return ""
        return m.direction === "left" ? qsTr("Turn left onto %1").arg(m.street)
             : m.direction === "right" ? qsTr("Turn right onto %1").arg(m.street)
             : m.direction === "arrive" ? qsTr("Arrive at %1").arg(m.street)
             : qsTr("Continue onto %1").arg(m.street)
    }
    function distance(m) {
        return m >= 1000 ? qsTr("%1 km").arg((m / 1000).toFixed(1)) : qsTr("%1 m").arg(Math.round(m / 10) * 10)
    }

    padding: Theme.spacingLg
    implicitHeight: column.implicitHeight + 2 * padding

    ColumnLayout {
        id: column
        anchors.left: parent.left
        anchors.right: parent.right
        spacing: Theme.spacingMd

        RowLayout {
            spacing: Theme.spacingLg
            Rectangle {
                Layout.preferredWidth: 72; Layout.preferredHeight: 72
                radius: Theme.radiusMd
                color: Theme.accent
                Icon {
                    anchors.centerIn: parent
                    name: root.next ? root.iconFor(root.next.direction) : "straight"
                    size: 44
                    strokeWidth: 2.2
                    color: Theme.background
                }
            }
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 2
                Text {
                    text: root.next ? root.distance(root.next.distance) : ""
                    color: Theme.text
                    font.family: Theme.numberFamily
                    font.pixelSize: 34
                    renderType: Theme.displayTextRenderType
                    font.weight: Font.Light
                }
                Text {
                    Layout.fillWidth: true
                    wrapMode: Text.WordWrap
                    text: root.verb(root.next)
                    color: Theme.textSecondary
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.sizeBody
                    font.weight: Font.Medium
                }
            }
        }

        Repeater {
            model: root.maneuvers.slice(1, 3)
            delegate: RowLayout {
                required property var modelData
                Layout.fillWidth: true
                spacing: Theme.spacingMd
                Rectangle { Layout.preferredWidth: 72; Layout.preferredHeight: 1; color: "transparent" }
                Icon { name: root.iconFor(modelData.direction); size: 18; color: Theme.textSecondary }
                Text {
                    Layout.fillWidth: true
                    elide: Text.ElideRight
                    text: root.verb(modelData)
                    color: Theme.textSecondary
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.sizeCaption + 1
                }
                Text {
                    text: root.distance(modelData.distance)
                    color: Theme.textTertiary
                    font.family: Theme.numberFamily
                    font.pixelSize: Theme.sizeCaption + 1
                }
            }
        }
    }
}
