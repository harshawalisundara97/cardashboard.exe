# Architecture

Smart EV Cockpit follows a layered **MVVM** design. QML only presents and animates. C++ owns state, rules and the vehicle simulation.

```
┌──────────────────────────── QML (qml/) ─────────────────────────────┐
│ Main.qml ─ AppNavigator ─ pages (home, navigation, energy, climate,  │
│            media, vehicle, settings) ─ components ─ Theme singleton  │
└───────────────▲──────────────────────────────────┬───────────────────┘
                │ Q_PROPERTY + NOTIFY (bindings)   │ Q_INVOKABLE (commands)
┌───────────────┴──────── ViewModels (src/viewmodels/) ───────────────┐
│ Dashboard · Charging · Climate · Media · Navigation ·                 │
│ VehicleControls · Settings              + VehicleState (read-only)    │
└───────────────▲──────────────────────────────────┬───────────────────┘
                │ telemetry, notices, sessions     │ driver inputs
┌───────────────┴──────── VehicleService (src/services/vehicle/) ─────┐
│ owns the data source and VehicleState; forwards notices/sessions      │
└───────────────▲──────────────────────────────────┬───────────────────┘
                │ telemetryUpdated(VehicleTelemetry)│
┌───────────────┴──── IVehicleDataSource (src/simulation/) ───────────┐
│ VehicleSimulator: 50 ms physics tick (today)                          │
│ A CAN / OBD-II backend would implement the same interface             │
└───────────────────────────────────────────────────────────────────────┘
```

## Layers

### Data source (`src/simulation/`)
`IVehicleDataSource` is an abstract `QObject`:
- **Driver inputs**: throttle, brake, gear, drive mode, regen level, demo drive, auxiliary (climate) load.
- **Charging**: port, plug, charger type, start/stop, charge limit.
- **Signals**: `telemetryUpdated(VehicleTelemetry)`, `chargeSessionFinished(...)`, `notice(...)`, `errorOccurred(...)`.

`VehicleSimulator` implements it with a `QTimer` at 50 ms:
- Longitudinal dynamics: 2150 kg mass, aerodynamic drag and rolling resistance.
- Per-mode limits:

  | Mode | Power | Top speed |
  |---|---|---|
  | Eco | 130 kW | 150 km/h |
  | Comfort | 220 kW | 190 km/h |
  | Sport | 340 kW | 220 km/h |
  | Performance | 480 kW | 250 km/h |

- One-pedal regenerative braking at levels 0–3 (up to 150 kW).
- An 85 kWh battery with traction and auxiliary drain, and mode-dependent consumption and range.
- AC and DC charging curves with taper, and a charge limit.
- A demo-drive state machine (`Waiting → Accelerating → Cruising → Braking → Stopped`).
- Safety rules: it refuses P while moving and refuses drive gears while plugged in.

`setTimeScales()` speeds up energy use and charging so you can see changes in a demo. Settings exposes it.

### Model (`src/models/`)
- `VehicleTelemetry` is a plain struct snapshot of every value (speed, power, battery, temperatures, trip, charging and so on).
- `VehicleState` mirrors the snapshot as read-only `Q_PROPERTY`s for QML. It is exposed as the `vehicle` context property.

### Service (`src/services/vehicle/`)
`VehicleService` owns the data source and `VehicleState`. It starts and stops the source, applies each telemetry update to the state, and forwards notices and finished charge sessions to the ViewModels.

### ViewModels (`src/viewmodels/`)
There is one per domain. Each is registered as a QML context property in `main.cpp`.

| ViewModel | Responsibility |
|---|---|
| `DashboardViewModel` | Pedals, gear, drive mode, regen, demo drive, warnings, 60 s power history, range per mode |
| `ChargingViewModel` | Port, plug, charger type, start/stop, limit, schedule, session history and cost |
| `ClimateViewModel` | Temperatures, fan, A/C, AUTO, defrost, seat heat and vent, airflow, cabin temperature, climate load (sent to the simulator as auxiliary load) |
| `MediaViewModel` | Sources, fictional track and station catalogue, playback position, volume, shuffle, repeat |
| `NavigationViewModel` | City grid, places, search, grid routing, maneuvers, ETA, arrival battery, chargers |
| `VehicleControlsViewModel` | Locks, doors, windows, frunk, trunk, lights, ambient, child lock, sentry, mirrors, tyre pressures, safety rules |
| `SettingsViewModel` | Driving, assistance, display, connectivity, simulation speed, software info |

## QML structure (`qml/`)

- `Main.qml`: an `ApplicationWindow` shell. It sets the drive-mode accent (cross-faded with `ColorAnimation` and pushed into `Theme`), keyboard driving, brightness dimming and the toast.
- `appnav/`: `AppNavigator` keeps pages alive after their first visit and animates opacity, slide and scale. `NavigationBar` is the left rail with a spring-animated indicator. `StatusBar` shows the clock, state, mode and status icons.
- `theme/Theme.qml`: a singleton with colours, spacing, radii, type scale, motion durations, `accentFor(mode)` and `motionScale` (for reduce motion).
- `components/`: reusable building blocks such as `GlassPanel`, `ArcGauge`, `BatteryBar`, `CarTopView`, `SegmentedControl`, `ToggleTile`, `ToggleSwitch`, `ThemedSlider`, `Sparkline`, `Icon` (SVG paths drawn with `Shape`) and `SimBadge`.
- Page folders (`home/`, `navigation/`, `energy/`, `climate/`, `media/`, `vehicle/`, `settings/`) contain each screen and its private parts.
- `CaptureRunner.qml` and `ShowcaseRunner.qml` are scripted tours loaded only when you pass `--capture` or `--showcase`.

All QML and JS files are compiled into the executable through `resources/resources.qrc`. When you add a QML file, add it there too.

## Runtime flow

1. `main.cpp` creates `VehicleSimulator`, then `VehicleService`, then the ViewModels, and registers them as context properties.
2. The engine loads `qrc:/qml/Main.qml`, then `vehicleService->start()` starts the 50 ms tick.
3. Each tick emits `telemetryUpdated`, which updates `VehicleState` and the ViewModels. Their `NOTIFY` signals re-evaluate QML bindings, and `Behavior` animations smooth the visual changes.
4. User actions call `Q_INVOKABLE` methods. The ViewModels validate them, then forward them to the data source.

## Design decisions

- **An interface instead of a concrete simulator** keeps hardware integration a backend-only change.
- **Context properties** keep wiring simple for a single-window app. `QML_ELEMENT` registration would be the next step for tooling and type checking.
- **Pages kept alive** give instant switching and preserve state. Hidden pages are invisible, which also pauses their animations.
- **Vector icons** avoid image assets and stay sharp on Retina and high-DPI Windows displays.
