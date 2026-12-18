# Smart EV Cockpit: Qt 6 Electric Vehicle Dashboard

A custom-built digital cockpit for an electric vehicle, written in **C++17, Qt 6 and QML**. The UI is a dark glass design with motion throughout, and every screen is driven by a physics-based EV simulator written in C++.

> **All vehicle data is simulated.** The app does not connect to a real car, CAN bus, GPS, charger or audio hardware. A **Simulation** badge in the status bar and **Simulated** labels on controls make this clear in the UI.

![Main EV dashboard](showcase/screenshots/01-main-dashboard.png)

<p align="center">
  <a href="#build-and-run-macos">macOS build</a> ·
  <a href="#build-windows">Windows build</a> ·
  <a href="#screenshot-gallery">Screenshots</a> ·
  <a href="docs/ARCHITECTURE.md">Architecture</a> ·
  <a href="docs/BUILD.md">Build guide</a>
</p>

## Overview

Smart EV Cockpit is a portfolio project that shows how a modern automotive HMI can be built with Qt Quick. It has seven screens: Home, Navigation, Energy, Climate, Media, Vehicle and Settings. Each one talks to a C++ ViewModel. A simulator updates speed, power, battery, range, charging and temperatures every 50 ms, and the UI reacts in real time with animated gauges, an accent colour that follows the drive mode, and smooth page transitions.

The code keeps UI and logic apart. QML handles presentation and motion. C++ owns state, rules and simulation. A data-source interface would let a real vehicle backend replace the simulator without changing any QML.

## Key features

| Screen | Highlights |
|---|---|
| **Home** | Large digital speed readout, P/R/N/D gear selector, regen/power meter, four drive modes (Eco, Comfort, Sport, Performance) that re-tint the whole UI, battery and range, live 60-second energy graph, interactive top-down car, animated road scene, mini player, on-screen pedals and demo drive |
| **Navigation** | Simulated city map with pan, zoom and follow, destination search with quick categories, grid-routed path, turn-by-turn maneuvers, ETA, distance, battery on arrival, nearby chargers |
| **Energy** | Animated charging ring, three charger types (Home AC 11 kW, DC 150 kW, Ultra-Fast DC 270 kW), live power and time to target, charge limit, charging schedule, session history with cost, live consumption statistics and predicted range per drive mode |
| **Climate** | Driver and passenger temperature dials with sync, fan speed, A/C, AUTO, recirculation, defrost, seat heating and ventilation, steering-wheel heat, airflow modes with particle-based airflow |
| **Media** | Streaming, Bluetooth, FM radio and USB sources, generated album art, transport controls, shuffle, repeat, seek, volume, queue and station list (fictional catalogue, no audio playback) |
| **Vehicle** | Lock, doors, frunk, trunk, charge port, windows, headlights (Off/Auto/On), high beam, fog, hazards, ambient lighting, child lock, sentry, mirrors and tyre pressures, with safety rules (for example, no locking with a door open) |
| **Settings** | Driving (drive mode, regen level, steering feel, creep, auto hold), safety and assistance preferences, display (brightness, reduce motion, 24 h clock), connectivity, simulation speed and software info |

## UI/UX highlights

- Dark frosted-glass panels, an automotive colour system and large, legible numbers for at-a-glance reading.
- Drive-mode accent colours: Eco is green, Comfort blue, Sport amber and Performance red. Colours cross-fade across every screen.
- Clear status: a READY / PARKED / CHARGING state indicator, a clock, outside temperature, lock state and battery in a persistent status bar.
- Vector icons drawn with `Shape` and SVG path data, so they stay sharp at any scale or pixel density.
- Keyboard driving: **↑ / W** accelerate, **↓ / S** brake, **1–4** drive modes.
- A **Reduce motion** setting that shortens every animation.
- Minimum window size of 1180 × 680, with layouts that adapt between that and full screen.

## Technology stack

| Area | Technology |
|---|---|
| Language | C++17 |
| Framework | Qt 6.10 (Qt Core, Qt GUI, Qt QML, Qt Quick) |
| UI | QML, Qt Quick Controls (Basic style), Qt Quick Layouts, Qt Quick Shapes, Qt Quick Particles |
| Scripting | JavaScript inside QML (bindings, view logic, icon path table in `IconPaths.js`) |
| Animation | Qt Quick animation framework (`Behavior`, `NumberAnimation`, `ColorAnimation`, `SmoothedAnimation`, states and transitions) |
| Build | qmake (`SmartCarDashboard.pro`), QML compiled into Qt resources (`resources.qrc`) |
| Packaging | `macdeployqt` (macOS), `windeployqt` + Inno Setup via GitHub Actions (Windows) |

## Architecture

```
QML views ──► ViewModels (QObject, Q_PROPERTY, Q_INVOKABLE) ──► VehicleService ──► IVehicleDataSource
                                                                                     └─ VehicleSimulator (50 ms physics tick)
```

- **`src/models/`**: `VehicleTelemetry` is a plain snapshot struct. `VehicleState` exposes it to QML as read-only `Q_PROPERTY`s.
- **`src/simulation/`**: `IVehicleDataSource` is the abstract interface for driver inputs, charging and telemetry signals. `VehicleSimulator` implements it.
- **`src/services/vehicle/`**: `VehicleService` owns the data source and state, and forwards notices and finished charge sessions.
- **`src/viewmodels/`**: one ViewModel per domain: Dashboard, Charging, Climate, Media, Navigation, VehicleControls and Settings.
- **`qml/`**: the application shell, navigation rail and status bar, a design-token theme singleton, about 20 reusable components, and one folder per screen.

The full design is in [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Qt/QML and C++ implementation

- `main.cpp` creates the simulator, service and ViewModels, and registers them as QML context properties.
- ViewModels expose state through `Q_PROPERTY` with `NOTIFY` signals, and expose commands through `Q_INVOKABLE` methods, so QML bindings update automatically.
- Business rules live in C++. For example, the app refuses P while moving, refuses driving while plugged in, refuses locking with a door open, and caps charging at the charge limit.
- `Theme.qml` is a QML singleton with colours, spacing, type scale and motion durations. It also holds the animated drive-mode accent.
- Reusable components (`GlassPanel`, `ArcGauge`, `SegmentedControl`, `ToggleTile`, `Sparkline`, `CarTopView` and others) keep the screens consistent.

## Navigation and animation system

- `AppNavigator` keeps each screen alive after its first visit, so switching is instant and state is kept. It cross-fades, slides and scales between pages.
- The navigation rail's active indicator moves with a spring animation.
- Segmented controls slide their highlight. Gauges, the charging ring and the battery bar animate value changes.
- The car view animates doors, trunk, frunk, headlights and the charge port.
- Particle airflow, a spinning fan, an equalizer and lane markings that stream past at a rate proportional to speed.

## Simulated EV functionality

`VehicleSimulator` (C++) runs a 50 ms physics step:

- Vehicle mass, aerodynamic drag and rolling resistance.
- Per-mode power, force and top-speed limits: Eco 130 kW / 150 km/h, Comfort 220 kW / 190 km/h, Sport 340 kW / 220 km/h, Performance 480 kW / 250 km/h.
- Throttle and brake response, with one-pedal regenerative braking at levels 0–3.
- An 85 kWh battery that drains from traction plus auxiliary (climate) load, with mode-dependent consumption and range.
- AC and DC charging curves with taper above high state of charge, plus charge limit, schedule and session history with cost.
- Outside-temperature drift and a demo-drive state machine (accelerate, cruise, brake, stop).

| Simulated | Not implemented |
|---|---|
| Speed, power, regen, battery, range, consumption, temperatures | Vehicle bus (CAN/LIN) or real sensors |
| Charging sessions, curves, schedule, history and prices | Real charger communication or payment |
| City map, routing, chargers, ETA | Real maps, GPS or traffic |
| Media library and radio stations | Audio playback, Bluetooth, radio tuner |
| Locks, doors, windows, lights, tyre pressures | Body-control hardware |

## Project structure

```
├── SmartCarDashboard.pro        qmake project
├── src/
│   ├── main.cpp                 app setup, context properties, --capture / --showcase
│   ├── models/                  VehicleTelemetry, VehicleState
│   ├── simulation/              IVehicleDataSource, VehicleSimulator
│   ├── services/vehicle/        VehicleService
│   └── viewmodels/              Dashboard, Charging, Climate, Media, Navigation, VehicleControls, Settings
├── qml/
│   ├── Main.qml                 window shell
│   ├── appnav/                  AppNavigator, NavigationBar, StatusBar
│   ├── theme/                   Theme singleton (design tokens)
│   ├── components/              reusable controls and visuals
│   ├── home/ navigation/ energy/ climate/ media/ vehicle/ settings/
│   ├── CaptureRunner.qml        scripted QA tour (--capture)
│   └── ShowcaseRunner.qml       portfolio screenshot tour (--showcase)
├── resources/resources.qrc      every QML/JS file compiled into the binary
├── showcase/                    portfolio screenshots, index and ZIP
├── release/                     macOS and Windows packaging files
├── scripts/package-macos.sh     self-contained macOS .app + ZIP
├── docs/                        ARCHITECTURE.md, BUILD.md, QA screenshots
└── .github/workflows/windows-build.yml
```

## Build and run (macOS)

You need Xcode command line tools and Qt 6.10 for macOS. Adjust the Qt path to your install.

```bash
mkdir -p build && cd build
~/Qt/6.10.2/macos/bin/qmake ../SmartCarDashboard.pro
make -j$(sysctl -n hw.ncpu)
./SmartCarDashboard.app/Contents/MacOS/SmartCarDashboard
```

To make a self-contained, shareable `.app` (Qt bundled, ad-hoc signed) and `release/macOS/SmartCarDashboard-macOS.zip`:

```bash
scripts/package-macos.sh ~/Qt/6.10.2/macos
```

## Build (Windows)

The Windows release is built on GitHub Actions ([`.github/workflows/windows-build.yml`](.github/workflows/windows-build.yml)): Qt 6.10.2, MSVC 2022, x64 Release. It deploys the Qt and Visual C++ runtimes with the app, runs the packaged app's behaviour checks with no Qt on `PATH`, and produces:

- `SmartCarDashboard-Windows-x64.zip`, a portable folder: unzip it and run `SmartCarDashboard.exe`.
- `SmartCarDashboard-Windows-x64-Setup.exe`, an installer with Start menu and optional desktop shortcuts.

Download them from the workflow run's **Artifacts**, or from **Releases** after pushing a `v*` tag. Local Windows build steps are in [docs/BUILD.md](docs/BUILD.md#windows).

## Running the application

- Click or tap anything on screen. The left rail switches screens.
- **↑ / W** accelerates, **↓ / S** brakes, **1–4** selects a drive mode. Using a pedal turns off demo drive. Turn it back on from Home or Settings.
- `--capture <dir>` runs a scripted QA tour. It logs `CHECK PASS/FAIL` for demo drive, drive mode, routing, braking to park, charging and history, saves PNGs and quits.
- `--showcase <dir>` stages presentable states and saves the portfolio screenshots in `showcase/screenshots/`.

## Screenshot gallery

All images are captured from the running application at 2880 × 1556 (Retina 2×). See [showcase/screenshot-index.md](showcase/screenshot-index.md) for what each one shows. All 15 are also in [SmartCarDashboard-Screenshots.zip](showcase/SmartCarDashboard-Screenshots.zip).

| | |
|---|---|
| ![Sport mode with speed, gear and power](showcase/screenshots/02-digital-speedometer.png) <br> **Sport mode**: speed, gear, power/regen | ![Performance drive mode](showcase/screenshots/10-driving-modes.png) <br> **Performance mode**: red accent across the UI |
| ![Navigation with active route](showcase/screenshots/06-navigation.png) <br> **Navigation**: route, maneuvers, chargers | ![Ultra-fast DC charging](showcase/screenshots/05-ev-charging.png) <br> **EV charging**: Ultra-Fast DC session |
| ![Vehicle with door and trunk open](showcase/screenshots/03-vehicle-visualization.png) <br> **Vehicle**: interactive car, doors, lights, windows | ![Climate control](showcase/screenshots/07-climate-control.png) <br> **Climate**: dual-zone with airflow |
| ![Energy statistics](showcase/screenshots/12-energy-statistics.png) <br> **Energy statistics**: power graph, flow, range by mode | ![Charge schedule and history](showcase/screenshots/13-charge-schedule-history.png) <br> **Schedule and history**: sessions with cost |
| ![Media streaming](showcase/screenshots/08-media-entertainment.png) <br> **Media**: now playing and queue | ![Vehicle settings](showcase/screenshots/09-vehicle-settings.png) <br> **Settings**: driving preferences |

## Known limitations

- All vehicle, map, charging and media data is simulated. There is no hardware or network integration, and no audio playback.
- The UI is designed for desktop or landscape cockpit displays of 1180 × 680 or larger. There is no portrait or phone layout.
- The macOS fonts (Avenir Next, Helvetica Neue) are not on Windows, so the Windows build uses Segoe UI and looks slightly different.
- The release builds are not code-signed or notarized. macOS Gatekeeper and Windows SmartScreen ask for confirmation on first launch.
- The macOS build is Apple silicon (arm64) only.
- There are no automated unit tests yet. Behaviour is checked by the scripted `--capture` tour.
- Settings are not persisted between launches.

## Future improvements

- Unit tests for the simulator and ViewModels (Qt Test), and QML tests for components.
- A CAN or OBD-II data source implementing `IVehicleDataSource`.
- Persisting settings and charge history (`QSettings` or SQLite).
- Translations with `qsTr` / Qt Linguist (strings are already wrapped).
- CMake build, a universal (arm64 + x86_64) macOS build, and signed and notarized releases.
- Real map tiles (Qt Location) and audio playback (Qt Multimedia).

## Author and credits

Designed and developed by **Harsha** as a custom Qt/QML/C++ portfolio project: application architecture, C++ simulation and ViewModels, QML UI, animation, and release engineering.

Built with the [Qt framework](https://www.qt.io/) (Qt 6, used under its open-source license). Icons are hand-built vector paths, and track and station names are fictional.
