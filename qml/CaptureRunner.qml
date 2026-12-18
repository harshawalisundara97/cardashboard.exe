import QtQuick

// --capture <dir>: scripted tour that drives the app through every screen and
// key interaction, saving a PNG of each, then quits. Used for visual QA.
Item {
    id: runner

    property var window
    readonly property var shell: window
    property var navigator
    property string directory
    property int step: 0
    property int shot: 0

    function start(w, nav, dir) {
        window = w; navigator = nav; directory = dir
        timer.interval = 7000   // let the demo drive pick up speed first
        timer.start()
    }

    function check(label, ok, detail) {
        console.log(ok ? "CHECK PASS" : "CHECK FAIL", label, detail === undefined ? "" : detail)
    }

    function grab(name) {
        const path = directory + "/" + String(++shot).padStart(2, "0") + "-" + name + ".png"
        const queued = window.grabToImage(function (result) {
            console.log("CAPTURE", result.saveToFile(path) ? "saved" : "FAILED", path)
        })
        if (!queued)
            console.log("CAPTURE FAILED (window not exposed)", path)
    }

    // Each entry: [action, delay before the next step (ms)]
    readonly property var script: [
        [function () { check("demo drive moves the car", vehicle.speed > 5, vehicle.speed.toFixed(1) + " km/h gear=" + vehicle.gear + " demo=" + vehicle.demoDrive + " odo=" + vehicle.odometer.toFixed(3)); grab("home-driving") }, 500],
        [function () { dashboardViewModel.setDriveMode("Sport") }, 1500],
        [function () { check("sport mode applied", vehicle.driveMode === "Sport" && vehicle.maxPowerKw === 340, vehicle.driveMode + " " + vehicle.maxPowerKw); grab("home-sport-mode") }, 500],
        [function () { navigationViewModel.navigateTo("Harbor Market", 5600, 3200); navigator.navigate("navigation") }, 2500],
        [function () { check("route planned", navigationViewModel.routeActive && navigationViewModel.maneuvers.length > 0, navigationViewModel.remainingKm.toFixed(2) + " km"); grab("navigation-route") }, 500],
        [function () { navigator.navigate("climate"); climateViewModel.airflow = "both"; climateViewModel.cycleSeatHeat(true) }, 2500],
        [function () { grab("climate") }, 500],
        [function () { navigator.navigate("media") }, 1500],
        [function () { grab("media") }, 500],
        [function () { mediaViewModel.setSource("FM Radio") }, 1200],
        [function () { grab("media-radio") }, 500],
        [function () { mediaViewModel.setSource("Streaming"); navigator.navigate("vehicle"); vehicleControls.toggleDoor(1) }, 300],
        [function () { dashboardViewModel.setDemoDrive(false); dashboardViewModel.setBrake(1.0) }, 9000],
        [function () { dashboardViewModel.setBrake(0); dashboardViewModel.selectGear("P"); vehicleControls.toggleDoor(1); vehicleControls.toggleTrunk(); vehicleControls.headlightMode = "On" }, 1500],
        [function () { check("braked to stop and parked", vehicle.speed < 0.5 && vehicle.gear === "P", vehicle.speed.toFixed(2)); check("trunk open", vehicleControls.trunkOpen); grab("vehicle") }, 500],
        [function () { vehicleControls.toggleTrunk(); navigator.navigate("energy"); chargingViewModel.setPlugged(true); chargingViewModel.setChargerType("Ultra-Fast DC"); chargingViewModel.startCharging() }, 4000],
        [function () { check("charging session running", vehicle.charging && vehicle.chargePowerKw > 50, vehicle.chargePowerKw.toFixed(0) + " kW, +" + vehicle.chargeAddedKwh.toFixed(2) + " kWh"); grab("energy-charging") }, 500],
        [function () { navigator.navigate("home") }, 1500],
        [function () { grab("home-charging") }, 500],
        [function () { navigator.navigate("settings") }, 1500],
        [function () { grab("settings") }, 500],
        [function () { shell.Window.window.width = 1180; shell.Window.window.height = 680; navigator.navigate("home") }, 1500],
        [function () { grab("home-min-size") }, 500],
        [function () { navigator.navigate("energy") }, 1200],
        [function () { grab("energy-min-size") }, 500],
        [function () { chargingViewModel.stopCharging(); check("history gained a session", chargingViewModel.history.length === 6, chargingViewModel.history.length) }, 500],
        [function () { console.log("CAPTURE_DONE"); Qt.quit() }, 0]
    ]

    Timer {
        id: timer
        onTriggered: {
            if (runner.step >= runner.script.length)
                return
            const entry = runner.script[runner.step++]
            entry[0]()
            if (entry[1] > 0) {
                interval = entry[1]
                start()
            }
        }
    }
}
