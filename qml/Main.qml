import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "theme"
import "appnav"

ApplicationWindow {
    id: window

    width: 1024
    height: 600
    visible: true
    title: qsTr("Smart Car Dashboard")
    color: Theme.backgroundBottom

    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        AppNavigator {
            id: appNavigator
            Layout.fillWidth: true
            Layout.fillHeight: true
        }

        NavigationBar {
            id: navBar
            Layout.fillWidth: true
            currentPageName: appNavigator.currentPageName
            onNavigateRequested: function (pageName) { appNavigator.navigate(pageName) }
        }
    }
}
