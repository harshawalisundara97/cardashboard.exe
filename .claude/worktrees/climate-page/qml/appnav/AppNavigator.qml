import QtQuick
import QtQuick.Controls

Item {
    id: root

    property string currentPageName: "dashboard"

    readonly property var pageMap: ({
        "dashboard": "../dashboard/DashboardPage.qml",
        "media": "../media/MediaPage.qml",
        "radio": "../radio/RadioPage.qml",
        "climate": "../climate/ClimatePage.qml",
        "navigation": "../navigation/NavigationPage.qml",
        "vehicle": "../vehicle/VehiclePage.qml",
        "connectivity": "../connectivity/ConnectivityPage.qml",
        "settings": "../settings/SettingsPage.qml"
    })

    function navigate(pageName) {
        if (!pageMap.hasOwnProperty(pageName) || pageName === currentPageName)
            return
        currentPageName = pageName
        stackView.replace(pageMap[pageName])
    }

    StackView {
        id: stackView
        anchors.fill: parent
        initialItem: root.pageMap["dashboard"]
    }
}
