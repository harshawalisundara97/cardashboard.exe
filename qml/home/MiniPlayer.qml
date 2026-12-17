import QtQuick
import QtQuick.Layouts
import "../theme"
import "../components"
import "../media"

GlassPanel {
    id: root

    implicitHeight: 64
    padding: Theme.spacingSm
    radius: 32

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 2
        spacing: Theme.spacingMd

        AlbumArt {
            Layout.preferredWidth: 48
            Layout.preferredHeight: 48
            track: mediaViewModel.currentTrack
            radius: 24
            compact: true
        }
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 1
            Text {
                Layout.fillWidth: true
                elide: Text.ElideRight
                text: mediaViewModel.currentTrack.title || mediaViewModel.currentTrack.name || ""
                color: Theme.text
                font.family: Theme.fontFamily
                font.pixelSize: Theme.sizeBody - 1
                font.weight: Font.DemiBold
            }
            Text {
                Layout.fillWidth: true
                elide: Text.ElideRight
                text: mediaViewModel.currentTrack.frequency !== undefined ? qsTr("%1 FM").arg(mediaViewModel.currentTrack.frequency.toFixed(1)) : mediaViewModel.currentTrack.artist
                color: Theme.textSecondary
                font.family: Theme.fontFamily
                font.pixelSize: Theme.sizeCaption
            }
        }
        IconButton {
            Layout.preferredWidth: 44
            Layout.preferredHeight: 44
            iconName: "previous"
            filledIcon: true
            iconSize: 16
            showBackground: false
            text: qsTr("Previous")
            onClicked: mediaViewModel.previous()
        }
        IconButton {
            Layout.preferredWidth: 44
            Layout.preferredHeight: 44
            iconName: mediaViewModel.playing ? "pause" : "play"
            filledIcon: true
            iconSize: 18
            text: mediaViewModel.playing ? qsTr("Pause") : qsTr("Play")
            onClicked: mediaViewModel.togglePlay()
        }
        IconButton {
            Layout.preferredWidth: 44
            Layout.preferredHeight: 44
            iconName: "next"
            filledIcon: true
            iconSize: 16
            showBackground: false
            text: qsTr("Next")
            onClicked: mediaViewModel.next()
        }
    }
}
