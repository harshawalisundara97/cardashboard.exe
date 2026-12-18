import QtQuick
import QtQuick.Controls
import "theme"
import "appnav"
import "components"

ApplicationWindow {
    id: window

    width: 1440
    height: 820
    minimumWidth: 1180
    minimumHeight: 680
    visible: true
    title: qsTr("Smart EV Cockpit")
    color: Theme.background

    // Drive-mode accent with a smooth cross-fade, pushed into the theme.
    property color modeAccent: Theme.accentFor(vehicle.driveMode)
    Behavior on modeAccent { ColorAnimation { duration: 700; easing.type: Easing.InOutQuad } }
    Binding { target: Theme; property: "accent"; value: window.modeAccent }
    Binding { target: Theme; property: "motionScale"; value: settingsViewModel.reduceMotion ? 0.35 : 1.0 }

    Item {
        id: shell
        anchors.fill: parent

        AppNavigator {
            id: appNavigator
            x: Theme.navRailWidth
            y: Theme.statusBarHeight
            width: parent.width - Theme.navRailWidth
            height: parent.height - Theme.statusBarHeight
        }

        StatusBar {
            x: Theme.navRailWidth
            width: parent.width - Theme.navRailWidth
            height: Theme.statusBarHeight
        }

        NavigationBar {
            width: Theme.navRailWidth
            height: parent.height
            currentPageName: appNavigator.currentPageName
            onNavigateRequested: function (pageName) { appNavigator.navigate(pageName) }
        }

        Toast {
            id: toast
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.horizontalCenterOffset: Theme.navRailWidth / 2
        }

        // Display brightness (simulated): dims the whole cockpit.
        Rectangle {
            anchors.fill: parent
            color: "#000000"
            opacity: (100 - settingsViewModel.brightness) / 100 * 0.7
        }
    }

    Connections {
        target: dashboardViewModel
        function onNoticePosted(message) { toast.show(message) }
    }

    // Keyboard driving: Up / W accelerate, Down / S brake, 1-4 drive modes.
    Item {
        focus: true
        Keys.onPressed: function (event) {
            if (event.isAutoRepeat)
                return
            if (event.key === Qt.Key_Up || event.key === Qt.Key_W) dashboardViewModel.setThrottle(0.8)
            else if (event.key === Qt.Key_Down || event.key === Qt.Key_S) dashboardViewModel.setBrake(0.7)
            else if (event.key >= Qt.Key_1 && event.key <= Qt.Key_4)
                dashboardViewModel.setDriveMode(["Eco", "Comfort", "Sport", "Performance"][event.key - Qt.Key_1])
        }
        Keys.onReleased: function (event) {
            if (event.isAutoRepeat)
                return
            if (event.key === Qt.Key_Up || event.key === Qt.Key_W) dashboardViewModel.setThrottle(0)
            else if (event.key === Qt.Key_Down || event.key === Qt.Key_S) dashboardViewModel.setBrake(0)
        }
    }

    Loader {
        active: captureDirectory.length > 0
        source: "CaptureRunner.qml"
        onLoaded: item.start(shell, appNavigator, captureDirectory)
    }

    Loader {
        active: showcaseDirectory.length > 0
        source: "ShowcaseRunner.qml"
        onLoaded: item.start(shell, appNavigator, showcaseDirectory)
    }
}
