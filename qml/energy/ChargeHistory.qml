import QtQuick
import QtQuick.Layouts
import "../theme"
import "../components"

GlassPanel {
    id: root

    ColumnLayout {
        anchors.fill: parent
        spacing: Theme.spacingMd

        RowLayout {
            Layout.fillWidth: true
            Icon { name: "clock"; size: 18; color: Theme.accent }
            SectionLabel { text: qsTr("Charging history") }
            Item { Layout.fillWidth: true }
            Text {
                text: qsTr("%1 kWh total").arg(chargingViewModel.totalEnergyKwh.toFixed(0))
                color: Theme.textSecondary
                font.family: Theme.numberFamily
                font.pixelSize: Theme.sizeCaption + 1
            }
        }

        ListView {
            id: list
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            spacing: 6
            model: chargingViewModel.history
            add: Transition { NumberAnimation { properties: "opacity"; from: 0; to: 1; duration: Theme.durMed } }

            delegate: Rectangle {
                id: entry
                required property var modelData
                width: list.width
                height: 70
                radius: Theme.radiusSm
                color: Theme.glassFill

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: Theme.spacingLg
                    anchors.rightMargin: Theme.spacingLg
                    spacing: Theme.spacingLg

                    Rectangle {
                        Layout.preferredWidth: 38; Layout.preferredHeight: 38
                        radius: 19
                        color: Theme.alpha(entry.modelData.charger === "Home AC" ? Theme.accent : Theme.charge, 0.15)
                        Icon {
                            anchors.centerIn: parent
                            name: entry.modelData.charger === "Home AC" ? "home" : "charger"
                            size: 18
                            color: entry.modelData.charger === "Home AC" ? Theme.accent : Theme.charge
                        }
                    }
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 4
                        Text { text: entry.modelData.location + " · " + entry.modelData.charger; color: Theme.text; font.family: Theme.fontFamily; font.pixelSize: Theme.sizeBody - 1; font.weight: Font.DemiBold; elide: Text.ElideRight; Layout.fillWidth: true }
                        // start→end charge band
                        Item {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 5
                            Rectangle { anchors.fill: parent; radius: 2.5; color: Theme.glassHover }
                            Rectangle {
                                x: parent.width * entry.modelData.startPercent / 100
                                width: parent.width * (entry.modelData.endPercent - entry.modelData.startPercent) / 100
                                height: parent.height
                                radius: 2.5
                                color: Theme.charge
                            }
                        }
                        Text {
                            text: qsTr("%1 · %2% → %3% · %4 min").arg(entry.modelData.date)
                                    .arg(entry.modelData.startPercent.toFixed(0)).arg(entry.modelData.endPercent.toFixed(0))
                                    .arg(entry.modelData.minutes.toFixed(0))
                            color: Theme.textSecondary
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.sizeCaption
                        }
                    }
                    Column {
                        Text { anchors.right: parent.right; text: qsTr("+%1 kWh").arg(entry.modelData.energyKwh.toFixed(1)); color: Theme.text; font.family: Theme.numberFamily; font.pixelSize: Theme.sizeBody }
                        Text { anchors.right: parent.right; text: qsTr("€%1").arg(entry.modelData.cost.toFixed(2)); color: Theme.textSecondary; font.family: Theme.numberFamily; font.pixelSize: Theme.sizeCaption }
                    }
                }
            }
        }
    }
}
