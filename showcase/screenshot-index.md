# Screenshot index

The application rendered these 15 screenshots of its own live window (`--showcase` mode, `grabToImage`) on macOS at **2880 × 1556 px** (1440 × 778 pt window at Retina 2×). None are mockups. All data is produced by the built-in C++ vehicle simulator.

Archive: [`SmartCarDashboard-Screenshots.zip`](SmartCarDashboard-Screenshots.zip)

| # | File | What it shows |
|---|---|---|
| 01 | [`01-main-dashboard.png`](screenshots/01-main-dashboard.png) | **Main EV dashboard** in Comfort mode during the demo drive: digital speed, gear selector, regen/power meter, drive-mode tiles, top-down car with headlight beam and moving lane markings, battery and range, live 60 s energy graph, trip consumption, mini player. |
| 02 | [`02-digital-speedometer.png`](screenshots/02-digital-speedometer.png) | **Digital speedometer and driving info** in Sport mode: large speed readout with mode-dependent max speed, D gear, power draw in kW, and the amber Sport accent across the UI. |
| 03 | [`03-vehicle-visualization.png`](screenshots/03-vehicle-visualization.png) | **Vehicle visualization**, parked: the interactive car with the front-left door and trunk animated open, headlights on, all windows vented to 12 %, tyre pressures at each corner. |
| 04 | [`04-battery-energy.png`](screenshots/04-battery-energy.png) | **Battery and energy** on the Home screen while DC charging: CHARGING state, battery level and range, energy graph and trip statistics. |
| 05 | [`05-ev-charging.png`](screenshots/05-ev-charging.png) | **EV charging interface**: animated charging ring, live charging power (about 110 kW, Ultra-Fast DC), time to target, energy added, charger type selector, charge limit slider and session controls. |
| 06 | [`06-navigation.png`](screenshots/06-navigation.png) | **Navigation**: simulated city map with an active route to Harbor Market, next maneuver and upcoming turns, search with quick categories, nearby chargers, current street, and arrival time, duration, distance and battery on arrival. |
| 07 | [`07-climate-control.png`](screenshots/07-climate-control.png) | **Climate control**: synced dual-zone temperature dials, cabin airflow animation (face and feet), heated driver seat, fan level, A/C, AUTO, defrost and sync controls, cabin temperature and climate power load. |
| 08 | [`08-media-entertainment.png`](screenshots/08-media-entertainment.png) | **Media and entertainment**: streaming source, generated album art, now playing with seek bar, transport, shuffle and repeat, volume and the up-next queue. The catalogue is fictional and no audio plays. |
| 09 | [`09-vehicle-settings.png`](screenshots/09-vehicle-settings.png) | **Vehicle settings, Driving**: drive mode, regenerative braking level, steering feel, creep mode and auto hold, with simulated-control badges. |
| 10 | [`10-driving-modes.png`](screenshots/10-driving-modes.png) | **Driving modes**: Performance mode selected. The accent cross-fades to red across gauges, graph, battery bar and controls, and power and top speed rise to 480 kW / 250 km/h. |
| 11 | [`11-vehicle-status.png`](screenshots/11-vehicle-status.png) | **Vehicle status**: car locked with mirrors folded, sentry mode armed, child lock on, all doors and windows closed, headlight switch on Auto, tyre pressures. |
| 12 | [`12-energy-statistics.png`](screenshots/12-energy-statistics.png) | **Energy consumption statistics**: power over the last 60 s (drive and regen), live energy flow (motors, climate and electronics, regeneration), trip distance, energy used, average kWh/100 km, recovered energy, and predicted range for each drive mode. |
| 13 | [`13-charge-schedule-history.png`](screenshots/13-charge-schedule-history.png) | **Charge schedule and history**: scheduled charging window, ready-by time, weekdays, off-peak and preconditioning options, and charging sessions with energy added, state of charge, duration and cost. |
| 14 | [`14-media-radio.png`](screenshots/14-media-radio.png) | **FM radio**: live station view with frequency art and station list. Stations are simulated. |
| 15 | [`15-safety-assistance.png`](screenshots/15-safety-assistance.png) | **Safety and assistance preferences**: lane keeping, collision warning, blind spot, adaptive cruise, speed-limit warning and driver attention. These are preferences only, with no hardware attached, as the screen itself states. |

## Coverage notes

- The **digital speedometer** (02) and **vehicle visualization** (03) are parts of the Home and Vehicle screens. There is no separate full-screen gauge or 3D view, so these shots show those screens in the relevant state.
- **Vehicle status** (11) covers the status and safety-interlock features. The app has no separate fault-code diagnostics screen.
- The **energy statistics** (12) are live values from the current simulated trip.

## How these were captured

```bash
build/release/SmartCarDashboard.app/Contents/MacOS/SmartCarDashboard --showcase "$PWD/showcase/screenshots"
```
Each staged screen was also reviewed live with `--showcase-hold` before the final capture. That review found five rendering issues (collapsed energy statistics panel, empty energy-flow bars, misaligned settings row, clipped navigation search chip, uneven weekday pills), which were fixed in the QML before the final capture.
