import QtQuick
import QtQuick.Layouts
import "../theme"
import "../components"

Item {
    id: root

    property bool showChargers: true

    CityMap {
        id: map
        anchors.fill: parent
        onChargerClicked: function (charger) { navigationViewModel.navigateTo(charger.name, charger.x, charger.y) }
    }

    // Left column: search + turn-by-turn
    ColumnLayout {
        x: Theme.spacingXl
        y: Theme.spacingMd
        width: Math.min(400, root.width * 0.32)
        spacing: Theme.spacingMd

        SearchPanel {
            Layout.fillWidth: true
            onDestinationChosen: map.recenter()
        }
        ManeuverPanel {
            Layout.fillWidth: true
            visible: opacity > 0
            opacity: navigationViewModel.routeActive ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: Theme.durMed } }
        }
    }

    // Right: chargers (collapsible)
    ChargerPanel {
        id: chargers
        y: Theme.spacingMd
        width: 330
        height: Math.min(420, root.height * 0.55)
        x: root.showChargers ? root.width - width - Theme.spacingXl : root.width + 10
        Behavior on x { NumberAnimation { duration: Theme.durMed; easing.type: Easing.OutCubic } }
    }

    // Map controls
    Column {
        anchors.right: parent.right
        anchors.rightMargin: Theme.spacingXl
        anchors.bottom: tripBar.visible ? tripBar.top : parent.bottom
        anchors.bottomMargin: Theme.spacingLg
        spacing: Theme.spacingSm

        IconButton { iconName: "charger"; text: qsTr("Toggle chargers"); active: root.showChargers; activeColor: Theme.charge; onClicked: root.showChargers = !root.showChargers }
        IconButton { iconName: "plus"; text: qsTr("Zoom in"); onClicked: map.zoomBy(1.35) }
        IconButton { iconName: "minus"; text: qsTr("Zoom out"); onClicked: map.zoomBy(1 / 1.35) }
        IconButton { iconName: "locate"; text: qsTr("Recenter"); active: map.follow; onClicked: map.recenter() }
    }

    // Current road / speed pill
    GlassPanel {
        anchors.left: parent.left
        anchors.leftMargin: Theme.spacingXl
        anchors.bottom: tripBar.visible ? tripBar.top : parent.bottom
        anchors.bottomMargin: Theme.spacingLg
        width: roadRow.implicitWidth + 40
        height: 48
        padding: 0
        radius: 24
        Row {
            id: roadRow
            anchors.centerIn: parent
            spacing: Theme.spacingMd
            Text { text: Math.round(vehicle.speed); color: Theme.text; font.family: Theme.numberFamily; font.pixelSize: 22; anchors.verticalCenter: parent.verticalCenter }
            Text { text: qsTr("km/h"); color: Theme.textSecondary; font.family: Theme.fontFamily; font.pixelSize: Theme.sizeCaption; anchors.verticalCenter: parent.verticalCenter }
            Rectangle { width: 1; height: 20; color: Theme.glassStroke; anchors.verticalCenter: parent.verticalCenter }
            Text { text: navigationViewModel.currentStreet; color: Theme.text; font.family: Theme.fontFamily; font.pixelSize: Theme.sizeBody; font.weight: Font.Medium; anchors.verticalCenter: parent.verticalCenter }
        }
    }

    TripBar {
        id: tripBar
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: Theme.spacingXl
        visible: opacity > 0
        opacity: navigationViewModel.routeActive ? 1 : 0
        anchors.bottomMargin: navigationViewModel.routeActive ? Theme.spacingXl : -height
        Behavior on opacity { NumberAnimation { duration: Theme.durMed } }
        Behavior on anchors.bottomMargin { NumberAnimation { duration: Theme.durMed; easing.type: Easing.OutCubic } }
    }

    Text {
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: 6
        visible: !navigationViewModel.routeActive
        text: qsTr("Simulated map · no GPS or network")
        color: Theme.textTertiary
        font.family: Theme.fontFamily
        font.pixelSize: Theme.sizeMicro
    }
}
