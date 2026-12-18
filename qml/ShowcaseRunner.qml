import QtQuick

// --showcase <dir>: scripted tour that puts the running app into presentable
// states and saves portfolio screenshots of the live window (rendered by the
// app itself, so there is no cursor or desktop in the frame), then quits.
Item {
    id: runner

    property var window
    property var navigator
    property string directory
    property int step: 0
    property int holdNext: 0   // extra pause after a grab (--showcase-hold)

    function start(w, nav, dir) {
        window = w; navigator = nav; directory = dir
        timer.interval = 9000   // let the demo drive reach cruising speed
        timer.start()
    }

    function page(name) {
        for (let i = 0; i < navigator.children.length; ++i) {
            const child = navigator.children[i]
            if (child.modelData !== undefined && child.modelData.name === name)
                return child.item
        }
        return null
    }

    function grab(name) {
        const path = directory + "/" + name + ".png"
        const queued = window.grabToImage(function (result) {
            console.log("SHOWCASE", result.saveToFile(path) ? "saved" : "FAILED", path)
        })
        holdNext = showcaseHoldMs
        if (!queued)
            console.log("SHOWCASE FAILED (window not exposed)", path)
    }

    // Each entry: [action, delay before the next step (ms)]. Delays leave
    // time for page transitions and for any toast (2.8 s) to clear.
    readonly property var script: [
        [function () { console.log("STATE", vehicle.speed.toFixed(1), "km/h", vehicle.driveMode); grab("01-main-dashboard") }, 400],
        [function () { dashboardViewModel.setDriveMode("Sport") }, 3500],
        [function () { grab("02-digital-speedometer") }, 400],
        [function () { dashboardViewModel.setDriveMode("Performance") }, 3500],
        [function () { grab("10-driving-modes") }, 400],
        [function () { dashboardViewModel.setDriveMode("Comfort"); navigationViewModel.navigateTo("Harbor Market", 5600, 3200); navigator.navigate("navigation") }, 3500],
        [function () { grab("06-navigation") }, 400],
        [function () { navigator.navigate("climate"); climateViewModel.airflow = "both"; climateViewModel.cycleSeatHeat(true); climateViewModel.cycleSeatHeat(true) }, 3500],
        [function () { grab("07-climate-control") }, 400],
        [function () { navigator.navigate("media") }, 3000],
        [function () { grab("08-media-entertainment") }, 400],
        [function () { mediaViewModel.setSource("FM Radio") }, 3000],
        [function () { grab("14-media-radio") }, 400],
        [function () { mediaViewModel.setSource("Streaming"); navigator.navigate("energy") }, 1500],
        [function () { page("energy").tab = "usage" }, 3000],
        [function () { grab("12-energy-statistics") }, 400],
        [function () { navigator.navigate("settings") }, 1500],
        [function () { page("settings").section = "driving" }, 2500],
        [function () { grab("09-vehicle-settings") }, 400],
        [function () { page("settings").section = "assist" }, 2500],
        [function () { grab("15-safety-assistance") }, 400],
        // Bring the car to a stop and park it for the body-control and charging shots.
        [function () { navigator.navigate("vehicle"); dashboardViewModel.setDemoDrive(false); dashboardViewModel.setBrake(1.0) }, 9000],
        [function () { dashboardViewModel.setBrake(0); dashboardViewModel.selectGear("P") }, 3500],
        [function () { vehicleControls.toggleDoor(0); vehicleControls.toggleTrunk(); vehicleControls.headlightMode = "On"; vehicleControls.ventWindows() }, 3500],
        [function () { console.log("STATE parked", vehicle.speed.toFixed(2), vehicle.gear); grab("03-vehicle-visualization") }, 400],
        [function () { vehicleControls.toggleDoor(0); vehicleControls.toggleTrunk(); vehicleControls.closeWindows(); vehicleControls.headlightMode = "Auto" }, 3500],
        [function () { if (!vehicleControls.locked) vehicleControls.toggleLock(); vehicleControls.sentryMode = true }, 3500],
        [function () { grab("11-vehicle-status") }, 400],
        [function () { navigator.navigate("energy"); page("energy").tab = "charge"; chargingViewModel.setPlugged(true); chargingViewModel.setChargerType("Ultra-Fast DC"); chargingViewModel.setChargeLimit(90); chargingViewModel.startCharging() }, 5000],
        [function () { console.log("STATE charging", vehicle.charging, vehicle.chargePowerKw.toFixed(0), "kW"); grab("05-ev-charging") }, 400],
        [function () { navigator.navigate("home") }, 3500],
        [function () { grab("04-battery-energy") }, 400],
        [function () { chargingViewModel.scheduleEnabled = true; navigator.navigate("energy"); page("energy").tab = "history" }, 3500],
        [function () { grab("13-charge-schedule-history") }, 600],
        [function () { console.log("SHOWCASE_DONE"); Qt.quit() }, 0]
    ]

    Timer {
        id: timer
        onTriggered: {
            if (runner.step >= runner.script.length)
                return
            const entry = runner.script[runner.step++]
            entry[0]()
            if (entry[1] > 0) {
                interval = entry[1] + runner.holdNext
                runner.holdNext = 0
                start()
            }
        }
    }
}
