import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import "../theme"
import "../components"

// Destination search with quick categories and live results.
GlassPanel {
    id: root

    property bool expanded: searchField.activeFocus || searchField.text.length > 0
    readonly property var results: navigationViewModel.search(searchField.text)
    signal destinationChosen()

    function choose(place) {
        navigationViewModel.navigateTo(place.name, place.x, place.y)
        searchField.text = ""
        searchField.focus = false
        root.destinationChosen()
    }

    padding: Theme.spacingMd
    radius: Theme.radiusLg
    // Collapsed: search field plus however many rows the quick chips wrap to.
    implicitHeight: expanded ? Math.min(460, 64 + 48 + results.length * 58)
                             : padding * 2 + 44 + Theme.spacingMd + chips.implicitHeight
    Behavior on implicitHeight { NumberAnimation { duration: Theme.durMed; easing.type: Easing.OutCubic } }
    clip: true

    ColumnLayout {
        anchors.fill: parent
        spacing: Theme.spacingMd

        TextField {
            id: searchField
            Layout.fillWidth: true
            Layout.preferredHeight: 44
            leftPadding: 44
            placeholderText: qsTr("Where to?")
            placeholderTextColor: Theme.textTertiary
            color: Theme.text
            font.family: Theme.fontFamily
            font.pixelSize: Theme.sizeBody + 1
            selectByMouse: true
            Accessible.name: qsTr("Search destination")
            background: Rectangle {
                radius: 22
                color: Theme.glassFill
                border.width: 1
                border.color: searchField.activeFocus ? Theme.alpha(Theme.accent, 0.6) : Theme.glassStroke
                Icon { x: 14; anchors.verticalCenter: parent.verticalCenter; name: "search"; size: 18; color: Theme.textSecondary }
            }
            Keys.onReturnPressed: if (root.results.length > 0) root.choose(root.results[0])
            Keys.onEscapePressed: { text = ""; focus = false }
        }

        Flow {
            id: chips
            Layout.fillWidth: true
            spacing: Theme.spacingSm
            visible: !root.expanded
            Repeater {
                model: [ { label: qsTr("Home"), q: "Home", icon: "home" },
                         { label: qsTr("Work"), q: "Work", icon: "pin" },
                         { label: qsTr("Charging"), q: "Charging", icon: "energy" },
                         { label: qsTr("Food"), q: "Food", icon: "pin" } ]
                delegate: PillButton {
                    required property var modelData
                    implicitHeight: 36
                    text: modelData.label
                    iconName: modelData.icon
                    onClicked: {
                        const hits = navigationViewModel.search(modelData.q)
                        if (modelData.q === "Home" || modelData.q === "Work") {
                            if (hits.length > 0) root.choose(hits[0])
                        } else {
                            searchField.text = modelData.q
                            searchField.forceActiveFocus()
                        }
                    }
                }
            }
        }

        ListView {
            Layout.fillWidth: true
            Layout.fillHeight: true
            visible: root.expanded
            clip: true
            model: root.results
            spacing: 2
            delegate: AbstractButton {
                id: result
                required property var modelData
                width: ListView.view.width
                height: 56
                Accessible.name: modelData.name
                onClicked: root.choose(modelData)
                background: Rectangle {
                    radius: Theme.radiusSm
                    color: result.hovered ? Theme.glassHover : "transparent"
                }
                contentItem: RowLayout {
                    spacing: Theme.spacingMd
                    Rectangle {
                        Layout.preferredWidth: 36; Layout.preferredHeight: 36
                        Layout.leftMargin: 6
                        radius: 18
                        color: result.modelData.category === "EV Charging" ? Theme.alpha(Theme.charge, 0.15) : Theme.glassFill
                        Icon {
                            anchors.centerIn: parent
                            name: result.modelData.category === "EV Charging" ? "energy" : (result.modelData.name === "Home" ? "home" : "pin")
                            size: 18
                            color: result.modelData.category === "EV Charging" ? Theme.charge : Theme.text
                        }
                    }
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 1
                        Text { text: result.modelData.name; color: Theme.text; font.family: Theme.fontFamily; font.pixelSize: Theme.sizeBody; font.weight: Font.DemiBold }
                        Text { text: result.modelData.category + " · " + result.modelData.address; color: Theme.textSecondary; font.family: Theme.fontFamily; font.pixelSize: Theme.sizeCaption; elide: Text.ElideRight; Layout.fillWidth: true }
                    }
                    Text {
                        Layout.rightMargin: 8
                        text: qsTr("%1 km").arg(result.modelData.distanceKm.toFixed(1))
                        color: Theme.textSecondary
                        font.family: Theme.numberFamily
                        font.pixelSize: Theme.sizeCaption + 1
                    }
                }
            }
        }
    }
}
