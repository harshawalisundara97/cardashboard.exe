# Smart Car Dashboard

A modern Smart Car Dashboard / infotainment system built with Qt 6, QML, and C++, using QMake.

## Architecture

```
QML  ->  ViewModels  ->  C++ Services  ->  Hardware / Simulation
```

- **QML** handles presentation only — layout, animation, navigation.
- **ViewModels** expose QML-facing state via `Q_PROPERTY`/signals.
- **Services** own business logic and talk to hardware abstractions.
- **Simulation** (`IVehicleDataSource` / `VehicleSimulator`) stands in for real hardware (CAN, GPS, etc.) during development and can be swapped out without touching QML.

See the project directory structure under `src/` and `qml/` for the layered breakdown.

## Phase 1 (current)

Simulated Dashboard: speedometer, RPM meter, fuel/temperature/battery gauges, gear, odometer, minimal warnings, theme system, and tab navigation with stub pages for Media/Radio/Climate/Navigation/Vehicle/Connectivity/Settings.

## Build & Run

```bash
mkdir -p build && cd build
/Users/ranjana/Qt/6.10.2/macos/bin/qmake ../SmartCarDashboard.pro
make -j$(sysctl -n hw.ncpu)
./SmartCarDashboard.app/Contents/MacOS/SmartCarDashboard
```
