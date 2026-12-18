import QtQuick
import QtQuick.Layouts
import "../theme"

// Title / description on the left, control on the right.
Item {
    id: root

    property string title
    property string description
    property string iconName
    property bool simulated: false
    default property alias control: controlSlot.data

    implicitHeight: Math.max(64, textColumn.implicitHeight + 24)

    RowLayout {
        anchors.fill: parent
        spacing: Theme.spacingLg

        Icon {
            visible: root.iconName.length > 0
            name: root.iconName
            size: 22
            color: Theme.textSecondary
        }

        ColumnLayout {
            id: textColumn
            Layout.fillWidth: true
            spacing: 3

            RowLayout {
                spacing: Theme.spacingSm
                Text {
                    text: root.title
                    color: Theme.text
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.sizeBody
                    font.weight: Font.Medium
                }
                SimBadge { visible: root.simulated }
                // Lets the text column absorb spare width when there is no description,
                // so the control stays right-aligned.
                Item { Layout.fillWidth: true }
            }
            Text {
                visible: root.description.length > 0
                Layout.fillWidth: true
                text: root.description
                color: Theme.textSecondary
                font.family: Theme.fontFamily
                font.pixelSize: Theme.sizeCaption
                wrapMode: Text.WordWrap
            }
        }

        Item {
            id: controlSlot
            Layout.preferredWidth: childrenRect.width
            Layout.preferredHeight: childrenRect.height
        }
    }

    Rectangle {
        anchors.bottom: parent.bottom
        width: parent.width
        height: 1
        color: Theme.divider
    }
}
