import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import "../theme"
import "../components"

Item {
    id: root

    readonly property var track: mediaViewModel.currentTrack
    readonly property bool radio: mediaViewModel.isRadio
    readonly property var sourceOptions: [
        { label: qsTr("Streaming"), value: "Streaming", icon: "stream" },
        { label: qsTr("Bluetooth"), value: "Bluetooth", icon: "bluetooth" },
        { label: qsTr("FM Radio"), value: "FM Radio", icon: "radio" },
        { label: qsTr("USB"), value: "USB", icon: "usb" }
    ]

    PageBackground {
        glowColor: root.track && root.track.colorA ? root.track.colorA : Theme.accent
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: Theme.spacingXl
        anchors.topMargin: Theme.spacingMd
        spacing: Theme.spacingXl

        RowLayout {
            Layout.fillWidth: true
            spacing: Theme.spacingLg

            SegmentedControl {
                Layout.preferredWidth: 520
                Layout.preferredHeight: 44
                options: root.sourceOptions
                showIcons: true
                currentValue: mediaViewModel.source
                onSelected: function (value) { mediaViewModel.setSource(value) }
            }
            Item { Layout.fillWidth: true }
            Text {
                text: mediaViewModel.source === "Bluetooth" ? qsTr("Connected to Phone (simulated)")
                      : mediaViewModel.source === "USB" ? qsTr("USB drive · demo library")
                      : mediaViewModel.source === "FM Radio" ? qsTr("Tuner · simulated stations")
                      : qsTr("Demo catalogue · placeholder music")
                color: Theme.textSecondary
                font.family: Theme.fontFamily
                font.pixelSize: Theme.sizeCaption + 1
            }
            SimBadge {}
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: Theme.spacingXxl

            // Artwork with colour bloom
            Item {
                id: artArea
                Layout.preferredWidth: Math.min(root.height * 0.66, root.width * 0.34)
                Layout.preferredHeight: Layout.preferredWidth
                Layout.alignment: Qt.AlignVCenter

                Glow {
                    anchors.centerIn: parent
                    width: parent.width * 1.6
                    height: width
                    color: root.track && root.track.colorA ? root.track.colorA : Theme.accent
                    intensity: mediaViewModel.playing ? 0.32 : 0.14
                    Behavior on intensity { NumberAnimation { duration: Theme.durSlow } }
                    Behavior on color { ColorAnimation { duration: Theme.durSlow } }
                }
                AlbumArt {
                    anchors.fill: parent
                    track: root.track
                    radius: Theme.radiusXl
                }
            }

            // Now playing & transport
            ColumnLayout {
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignVCenter
                spacing: Theme.spacingLg

                SectionLabel { text: root.radio ? qsTr("Live radio") : qsTr("Now playing") }
                Text {
                    Layout.fillWidth: true
                    elide: Text.ElideRight
                    text: root.track.title || root.track.name || ""
                    color: Theme.text
                    font.family: Theme.fontFamily
                    font.pixelSize: 38
                    font.weight: Font.DemiBold
                }
                Text {
                    Layout.fillWidth: true
                    elide: Text.ElideRight
                    text: root.track.frequency !== undefined ? qsTr("%1 FM · %2").arg(root.track.frequency.toFixed(1)).arg(root.track.genre)
                                     : qsTr("%1 — %2").arg(root.track.artist || "").arg(root.track.album)
                    color: Theme.textSecondary
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.sizeHeading
                }

                Item { Layout.preferredHeight: Theme.spacingMd }

                // Progress
                ColumnLayout {
                    Layout.fillWidth: true
                    visible: !root.radio
                    spacing: 2
                    ThemedSlider {
                        id: progress
                        Layout.fillWidth: true
                        from: 0
                        to: Math.max(1, mediaViewModel.duration)
                        fillColor: root.track && root.track.colorA ? root.track.colorA : Theme.accent
                        property real animatedPosition: mediaViewModel.position
                        Behavior on animatedPosition { enabled: mediaViewModel.position > 0; NumberAnimation { duration: 1000 } }
                        Binding on value { value: progress.animatedPosition; when: !progress.pressed; restoreMode: Binding.RestoreNone }
                        onMoved: mediaViewModel.seek(Math.round(value))
                    }
                    RowLayout {
                        Layout.fillWidth: true
                        Text { text: mediaViewModel.formatTime(mediaViewModel.position); color: Theme.textSecondary; font.family: Theme.numberFamily; font.pixelSize: Theme.sizeCaption }
                        Item { Layout.fillWidth: true }
                        Text { text: "−" + mediaViewModel.formatTime(mediaViewModel.duration - mediaViewModel.position); color: Theme.textSecondary; font.family: Theme.numberFamily; font.pixelSize: Theme.sizeCaption }
                    }
                }
                RowLayout {
                    visible: root.radio
                    spacing: Theme.spacingSm
                    EqualizerBars { playing: mediaViewModel.playing; color: Theme.accent }
                    Text { text: mediaViewModel.playing ? qsTr("On air") : qsTr("Paused"); color: Theme.textSecondary; font.family: Theme.fontFamily; font.pixelSize: Theme.sizeCaption + 1 }
                }

                // Transport
                RowLayout {
                    Layout.alignment: Qt.AlignHCenter
                    spacing: Theme.spacingXl

                    IconButton {
                        visible: !root.radio
                        iconName: "shuffle"
                        text: qsTr("Shuffle")
                        active: mediaViewModel.shuffle
                        showBackground: false
                        onClicked: mediaViewModel.shuffle = !mediaViewModel.shuffle
                    }
                    IconButton {
                        iconName: "previous"
                        filledIcon: true
                        text: root.radio ? qsTr("Previous station") : qsTr("Previous")
                        implicitWidth: 60; implicitHeight: 60
                        onClicked: mediaViewModel.previous()
                    }
                    AbstractButton {
                        id: playButton
                        implicitWidth: 84
                        implicitHeight: 84
                        Accessible.name: mediaViewModel.playing ? qsTr("Pause") : qsTr("Play")
                        onClicked: mediaViewModel.togglePlay()
                        scale: pressed ? 0.92 : 1.0
                        Behavior on scale { NumberAnimation { duration: Theme.durFast; easing.type: Easing.OutBack } }
                        background: Rectangle {
                            radius: width / 2
                            color: Theme.text
                            Rectangle {
                                anchors.centerIn: parent
                                width: parent.width + 18; height: width; radius: width / 2
                                color: "transparent"
                                border.width: 2
                                border.color: Theme.alpha(Theme.text, mediaViewModel.playing ? 0.18 : 0.0)
                                Behavior on border.color { ColorAnimation { duration: Theme.durMed } }
                            }
                        }
                        contentItem: Item {
                            Icon {
                                anchors.centerIn: parent
                                anchors.horizontalCenterOffset: mediaViewModel.playing ? 0 : 2
                                name: mediaViewModel.playing ? "pause" : "play"
                                filled: true
                                size: 30
                                color: Theme.background
                            }
                        }
                    }
                    IconButton {
                        iconName: "next"
                        filledIcon: true
                        text: root.radio ? qsTr("Next station") : qsTr("Next")
                        implicitWidth: 60; implicitHeight: 60
                        onClicked: mediaViewModel.next()
                    }
                    Item {
                        visible: !root.radio
                        implicitWidth: 52; implicitHeight: 52
                        IconButton {
                            anchors.fill: parent
                            iconName: "repeat"
                            text: qsTr("Repeat")
                            active: mediaViewModel.repeatMode > 0
                            showBackground: false
                            onClicked: mediaViewModel.cycleRepeat()
                        }
                        Text {
                            visible: mediaViewModel.repeatMode === 2
                            anchors.right: parent.right
                            anchors.top: parent.top
                            anchors.margins: 8
                            text: "1"
                            color: Theme.accent
                            font.family: Theme.fontFamily
                            font.pixelSize: 10
                            font.weight: Font.Bold
                        }
                    }
                }

                // Volume
                RowLayout {
                    Layout.fillWidth: true
                    Layout.maximumWidth: 460
                    Layout.alignment: Qt.AlignHCenter
                    spacing: Theme.spacingMd
                    IconButton {
                        iconName: mediaViewModel.muted || mediaViewModel.volume === 0 ? "mute" : "volume"
                        text: qsTr("Mute")
                        showBackground: false
                        active: mediaViewModel.muted
                        activeColor: Theme.warning
                        onClicked: mediaViewModel.muted = !mediaViewModel.muted
                    }
                    ThemedSlider {
                        Layout.fillWidth: true
                        from: 0; to: 100
                        value: mediaViewModel.muted ? 0 : mediaViewModel.volume
                        onMoved: mediaViewModel.volume = Math.round(value)
                    }
                    Text {
                        Layout.preferredWidth: 32
                        text: mediaViewModel.muted ? "—" : mediaViewModel.volume
                        color: Theme.textSecondary
                        horizontalAlignment: Text.AlignRight
                        font.family: Theme.numberFamily
                        font.pixelSize: Theme.sizeBody
                    }
                }
            }

            // Queue / stations
            GlassPanel {
                Layout.preferredWidth: Math.max(280, root.width * 0.25)
                Layout.fillHeight: true
                padding: Theme.spacingLg

                ColumnLayout {
                    anchors.fill: parent
                    spacing: Theme.spacingMd

                    SectionLabel { text: root.radio ? qsTr("Stations") : qsTr("Up next") }

                    ListView {
                        id: queue
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        clip: true
                        spacing: 4
                        model: root.radio ? mediaViewModel.stations : mediaViewModel.tracks
                        boundsBehavior: Flickable.StopAtBounds

                        delegate: AbstractButton {
                            id: row
                            required property var modelData
                            required property int index
                            readonly property bool current: root.radio ? index === mediaViewModel.stationIndex : index === mediaViewModel.currentIndex
                            width: queue.width
                            height: 60
                            Accessible.name: root.radio ? modelData.name : modelData.title
                            onClicked: root.radio ? mediaViewModel.tuneStation(index) : mediaViewModel.playTrack(index)

                            background: Rectangle {
                                radius: Theme.radiusSm
                                color: row.current ? Theme.alpha(Theme.accent, 0.12) : (row.hovered ? Theme.glassFill : "transparent")
                                Behavior on color { ColorAnimation { duration: Theme.durFast } }
                            }
                            contentItem: RowLayout {
                                spacing: Theme.spacingMd
                                AlbumArt {
                                    Layout.preferredWidth: 44
                                    Layout.preferredHeight: 44
                                    Layout.leftMargin: 6
                                    track: row.modelData
                                    radius: 8
                                    compact: true
                                }
                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 1
                                    Text {
                                        Layout.fillWidth: true
                                        elide: Text.ElideRight
                                        text: root.radio ? row.modelData.name : row.modelData.title
                                        color: row.current ? Theme.accent : Theme.text
                                        font.family: Theme.fontFamily
                                        font.pixelSize: Theme.sizeBody - 1
                                        font.weight: Font.DemiBold
                                    }
                                    Text {
                                        Layout.fillWidth: true
                                        elide: Text.ElideRight
                                        text: root.radio ? qsTr("%1 FM · %2").arg(row.modelData.frequency.toFixed(1)).arg(row.modelData.genre)
                                                         : row.modelData.artist
                                        color: Theme.textSecondary
                                        font.family: Theme.fontFamily
                                        font.pixelSize: Theme.sizeCaption
                                    }
                                }
                                EqualizerBars {
                                    visible: row.current
                                    playing: mediaViewModel.playing
                                    Layout.rightMargin: 8
                                }
                                Text {
                                    visible: !row.current && !root.radio
                                    Layout.rightMargin: 8
                                    text: root.radio ? "" : mediaViewModel.formatTime(row.modelData.duration)
                                    color: Theme.textTertiary
                                    font.family: Theme.numberFamily
                                    font.pixelSize: Theme.sizeCaption
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
