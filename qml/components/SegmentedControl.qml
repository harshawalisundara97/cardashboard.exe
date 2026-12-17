import QtQuick
import QtQuick.Controls.Basic
import "../theme"

// Options are strings or { label, value, icon } objects.
Item {
    id: root

    property var options: []
    property var currentValue
    property color highlightColor: Theme.accent
    property bool showIcons: false
    property int fontSize: Theme.sizeCaption
    signal selected(var value)

    implicitWidth: 320
    implicitHeight: 42

    function valueAt(i) { const o = options[i]; return (typeof o === "object") ? o.value : o }
    function labelAt(i) { const o = options[i]; return (typeof o === "object") ? o.label : o }
    function iconAt(i) { const o = options[i]; return (typeof o === "object" && o.icon) ? o.icon : "" }

    readonly property int currentIndex: {
        for (let i = 0; i < options.length; ++i)
            if (valueAt(i) === currentValue)
                return i
        return -1
    }
    readonly property real segmentWidth: options.length > 0 ? width / options.length : width

    Rectangle {
        anchors.fill: parent
        radius: height / 2
        color: Theme.glassFill
        border.width: 1
        border.color: Theme.glassStroke
    }

    Rectangle {
        visible: root.currentIndex >= 0
        x: root.currentIndex * root.segmentWidth + 3
        y: 3
        width: root.segmentWidth - 6
        height: root.height - 6
        radius: height / 2
        color: Theme.alpha(root.highlightColor, 0.18)
        border.width: 1
        border.color: Theme.alpha(root.highlightColor, 0.6)
        Behavior on x { NumberAnimation { duration: Theme.durMed; easing.type: Easing.OutCubic } }
        Behavior on color { ColorAnimation { duration: Theme.durMed } }
    }

    Row {
        anchors.fill: parent
        Repeater {
            model: root.options.length
            delegate: AbstractButton {
                id: segment
                required property int index
                readonly property bool current: index === root.currentIndex
                width: root.segmentWidth
                height: root.height
                text: root.labelAt(index)
                Accessible.name: text
                onClicked: root.selected(root.valueAt(index))
                background: Item {}
                contentItem: Item {
                    Row {
                        anchors.centerIn: parent
                        spacing: 6
                        Icon {
                            visible: root.showIcons && root.iconAt(segment.index).length > 0
                            anchors.verticalCenter: parent.verticalCenter
                            name: root.iconAt(segment.index)
                            size: 16
                            color: segment.current ? root.highlightColor : Theme.textSecondary
                        }
                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: segment.text
                            color: segment.current ? Theme.text : (segment.hovered ? Theme.text : Theme.textSecondary)
                            font.family: Theme.fontFamily
                            font.pixelSize: root.fontSize
                            font.weight: Font.DemiBold
                            Behavior on color { ColorAnimation { duration: Theme.durFast } }
                        }
                    }
                }
            }
        }
    }
}
