import QtQuick
import QtQuick.Controls.Basic
import "../theme"
import "../components"

// Vertical navigation rail with an animated selection indicator.
Item {
    id: root

    property string currentPageName: "home"
    signal navigateRequested(string pageName)

    implicitWidth: Theme.navRailWidth

    readonly property var items: [
        { page: "home", label: qsTr("Home"), icon: "home" },
        { page: "navigation", label: qsTr("Navigate"), icon: "navigation" },
        { page: "energy", label: qsTr("Energy"), icon: "energy" },
        { page: "climate", label: qsTr("Climate"), icon: "climate" },
        { page: "media", label: qsTr("Media"), icon: "media" },
        { page: "vehicle", label: qsTr("Vehicle"), icon: "vehicle" },
        { page: "settings", label: qsTr("Settings"), icon: "settings" }
    ]

    readonly property int currentIndex: {
        for (let i = 0; i < items.length; ++i)
            if (items[i].page === currentPageName)
                return i
        return 0
    }
    readonly property real itemHeight: Math.min(76, (height - 40) / items.length)

    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0.0; color: "#0B0E15" }
            GradientStop { position: 1.0; color: "#080A10" }
        }
    }
    Rectangle {
        anchors.right: parent.right
        width: 1
        height: parent.height
        color: Theme.divider
    }

    Column {
        id: column
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width

        Repeater {
            model: root.items
            delegate: AbstractButton {
                id: navButton
                required property var modelData
                required property int index
                readonly property bool current: index === root.currentIndex

                width: column.width
                height: root.itemHeight
                text: modelData.label
                Accessible.name: text
                Accessible.role: Accessible.PageTab
                onClicked: root.navigateRequested(modelData.page)
                background: Item {}

                contentItem: Item {
                    Column {
                        anchors.centerIn: parent
                        spacing: 5
                        scale: navButton.pressed ? 0.9 : 1.0
                        Behavior on scale { NumberAnimation { duration: Theme.durFast } }

                        Icon {
                            anchors.horizontalCenter: parent.horizontalCenter
                            name: navButton.modelData.icon
                            size: 24
                            color: navButton.current ? Theme.accent : (navButton.hovered ? Theme.text : Theme.textSecondary)
                            Behavior on color { ColorAnimation { duration: Theme.durMed } }
                        }
                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: navButton.text
                            color: navButton.current ? Theme.text : Theme.textTertiary
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.sizeMicro + 1
                            font.weight: Font.DemiBold
                            Behavior on color { ColorAnimation { duration: Theme.durMed } }
                        }
                    }
                }
            }
        }
    }

    // Selection indicator: glow pill + edge bar sliding between items
    Item {
        id: indicator
        x: 0
        y: column.y + root.currentIndex * root.itemHeight
        width: parent.width
        height: root.itemHeight
        Behavior on y { SpringAnimation { spring: 3.2; damping: 0.32; mass: 0.8 } }

        Rectangle {
            anchors.centerIn: parent
            width: 64
            height: root.itemHeight - 10
            radius: Theme.radiusMd
            color: Theme.alpha(Theme.accent, 0.10)
            border.width: 1
            border.color: Theme.alpha(Theme.accent, 0.22)
        }
        Rectangle {
            x: 0
            anchors.verticalCenter: parent.verticalCenter
            width: 3
            height: 28
            radius: 1.5
            color: Theme.accent
        }
    }
}
