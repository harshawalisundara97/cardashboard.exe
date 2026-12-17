import QtQuick
import "../theme"

// Keeps each screen alive after its first visit so switching is instant, and
// cross-fades / slides between them. Hidden pages are invisible, which also
// pauses their animations.
Item {
    id: root

    property string currentPageName: "home"
    property string previousPageName: ""

    readonly property var pages: [
        { name: "home", source: "../home/HomePage.qml" },
        { name: "navigation", source: "../navigation/NavigationPage.qml" },
        { name: "energy", source: "../energy/EnergyPage.qml" },
        { name: "climate", source: "../climate/ClimatePage.qml" },
        { name: "media", source: "../media/MediaPage.qml" },
        { name: "vehicle", source: "../vehicle/VehiclePage.qml" },
        { name: "settings", source: "../settings/SettingsPage.qml" }
    ]

    function indexOf(name) {
        for (let i = 0; i < pages.length; ++i)
            if (pages[i].name === name)
                return i
        return -1
    }

    function navigate(pageName) {
        if (indexOf(pageName) < 0 || pageName === currentPageName)
            return
        previousPageName = currentPageName
        currentPageName = pageName
    }

    Repeater {
        model: root.pages
        delegate: Loader {
            id: pageLoader
            required property var modelData
            required property int index
            readonly property bool current: root.currentPageName === modelData.name
            readonly property int direction: root.indexOf(root.currentPageName) > root.indexOf(root.previousPageName) ? 1 : -1

            width: root.width
            height: root.height
            active: current || item !== null
            source: modelData.source
            asynchronous: false
            visible: opacity > 0.01
            opacity: current ? 1.0 : 0.0
            y: current ? 0 : 24 * direction
            scale: current ? 1.0 : 0.985

            Behavior on opacity { NumberAnimation { duration: Theme.durMed; easing.type: Easing.OutCubic } }
            Behavior on y { NumberAnimation { duration: Theme.durMed + 60; easing.type: Easing.OutCubic } }
            Behavior on scale { NumberAnimation { duration: Theme.durMed; easing.type: Easing.OutCubic } }
        }
    }
}
