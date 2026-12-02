import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../theme"

Rectangle {
    id: root

    property string currentPageName: "dashboard"
    signal navigateRequested(string pageName)

    height: Theme.dimensions.navBarHeight
    color: Theme.surface

    Rectangle {
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        height: 1
        color: Theme.surfaceHighlight
        opacity: 0.4
    }

    readonly property var mainItems: [
        { label: "Dashboard", page: "dashboard" },
        { label: "Media", page: "media" },
        { label: "Radio", page: "radio" },
        { label: "AC", page: "climate" },
        { label: "Nav", page: "navigation" }
    ]

    readonly property var moreItems: [
        { label: "Vehicle", page: "vehicle" },
        { label: "Connectivity", page: "connectivity" },
        { label: "Settings", page: "settings" }
    ]

    readonly property bool moreActive: moreItems.some(function (item) { return item.page === root.currentPageName })

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: Theme.dimensions.spacingMd
        anchors.rightMargin: Theme.dimensions.spacingMd
        spacing: Theme.dimensions.spacingSm

        Repeater {
            model: root.mainItems
            delegate: Button {
                required property var modelData
                Layout.fillWidth: true
                Layout.fillHeight: true
                flat: true
                highlighted: root.currentPageName === modelData.page
                onClicked: root.navigateRequested(modelData.page)
                background: Rectangle {
                    color: parent.highlighted ? Theme.glow : "transparent"
                    border.color: parent.highlighted ? Theme.accent : "transparent"
                    border.width: 1
                    radius: Theme.dimensions.radiusSm
                }
                contentItem: Text {
                    text: modelData.label
                    color: parent.highlighted ? Theme.accent : Theme.text
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    font.pixelSize: Theme.typography.sizeCaption
                    font.family: Theme.typography.fontFamily
                }
            }
        }

        Button {
            id: moreButton
            Layout.fillWidth: true
            Layout.fillHeight: true
            flat: true
            highlighted: root.moreActive
            onClicked: moreMenu.open()
            background: Rectangle {
                color: parent.highlighted ? Theme.glow : "transparent"
                border.color: parent.highlighted ? Theme.accent : "transparent"
                border.width: 1
                radius: Theme.dimensions.radiusSm
            }
            contentItem: Text {
                text: "More"
                color: parent.highlighted ? Theme.accent : Theme.text
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                font.pixelSize: Theme.typography.sizeCaption
                font.family: Theme.typography.fontFamily
            }
        }
    }

    Popup {
        id: moreMenu
        x: moreButton.x
        y: -height - Theme.dimensions.spacingSm
        width: 200
        padding: Theme.dimensions.spacingSm
        modal: true
        focus: true
        background: Rectangle {
            color: Theme.surfaceElevated
            radius: Theme.dimensions.radiusMd
            border.color: Theme.border
        }

        contentItem: ColumnLayout {
            spacing: Theme.dimensions.spacingXs

            Repeater {
                model: root.moreItems
                delegate: Button {
                    required property var modelData
                    Layout.fillWidth: true
                    flat: true
                    onClicked: {
                        root.navigateRequested(modelData.page)
                        moreMenu.close()
                    }
                    contentItem: Text {
                        text: modelData.label
                        color: Theme.text
                        font.pixelSize: Theme.typography.sizeBody
                        font.family: Theme.typography.fontFamily
                    }
                }
            }
        }
    }
}
