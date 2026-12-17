import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import "../theme"
import "../components"

GlassPanel {
    id: root

    padding: Theme.spacingLg

    ColumnLayout {
        anchors.fill: parent
        spacing: Theme.spacingMd

        RowLayout {
            Layout.fillWidth: true
            Icon { name: "charger"; size: 18; color: Theme.charge }
            SectionLabel { text: qsTr("Nearby charging") }
            Item { Layout.fillWidth: true }
            SimBadge {}
        }

        ListView {
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            spacing: 4
            model: navigationViewModel.chargers
            delegate: AbstractButton {
                id: item
                required property var modelData
                readonly property bool free: modelData.available > 0
                width: ListView.view.width
                height: 64
                Accessible.name: modelData.name
                onClicked: navigationViewModel.navigateTo(modelData.name, modelData.x, modelData.y)
                background: Rectangle { radius: Theme.radiusSm; color: item.hovered ? Theme.glassHover : Theme.glassFill }
                contentItem: RowLayout {
                    spacing: Theme.spacingMd
                    Rectangle {
                        Layout.leftMargin: 10
                        Layout.preferredWidth: 6; Layout.preferredHeight: 34
                        radius: 3
                        color: item.free ? Theme.charge : Theme.textTertiary
                    }
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 2
                        Text { Layout.fillWidth: true; elide: Text.ElideRight; text: item.modelData.name; color: Theme.text; font.family: Theme.fontFamily; font.pixelSize: Theme.sizeBody - 1; font.weight: Font.DemiBold }
                        Text {
                            text: qsTr("%1 kW · %2/%3 free").arg(item.modelData.powerKw).arg(item.modelData.available).arg(item.modelData.total)
                            color: item.free ? Theme.textSecondary : Theme.textTertiary
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.sizeCaption
                        }
                    }
                    Text {
                        Layout.rightMargin: 10
                        text: qsTr("%1 km").arg(item.modelData.distanceKm.toFixed(1))
                        color: Theme.text
                        font.family: Theme.numberFamily
                        font.pixelSize: Theme.sizeBody - 1
                    }
                }
            }
        }
    }
}
