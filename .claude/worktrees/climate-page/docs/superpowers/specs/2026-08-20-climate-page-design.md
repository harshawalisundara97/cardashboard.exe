# Climate / AC Page — Design

## Context

The Smart Car Dashboard's Phase 1 MVP shipped a working simulated Dashboard
(speedometer, RPM, fuel/temp/battery, warnings) plus a tab-navigable shell
with stub "Coming Soon" pages for Media, Radio, Climate, Navigation,
Vehicle, Connectivity, and Settings. The user asked to implement the
Media/Radio/Climate/Navigation/More tabs. That request spans five
independent subsystems — too large for one spec or one implementation
pass, and the project's own architecture rules require building one
feature end-to-end (simulation → service → viewmodel → UI → verified
build/run) before moving to the next.

This spec covers the first of those five: **Climate / AC**, chosen because
it has the simplest state model (no external sensor/telemetry feed to
simulate — climate state is entirely user-driven) and lets the
Service/ViewModel/QML pattern established by the Dashboard get reused and
validated on a second, independent feature before tackling anything with
more moving parts (Media's playback timer, Radio's simulated signal,
Navigation's map).

## Scope

**In scope** (core climate controls, per the project spec's Climate
feature list, section 15):
- Dual-zone temperature: independent driver/passenger setpoints, 16–30°C,
  adjustable in 0.5°C steps
- Fan speed: 0 (off) through 7
- AC on/off toggle
- AUTO mode toggle (when on, the system nudges fan speed toward a target
  based on how far current temp setpoints are from a neutral baseline —
  simple, not a real thermodynamic model)
- Recirculation on/off toggle
- Air direction: Face / Feet / Face+Feet (three-way selector)

**Out of scope for this pass** (deferred to a later Climate iteration):
front/rear defrost, heated seats, heated steering wheel. These are
separate toggles with no dependency on the core set above, so adding them
later is additive, not a rework.

**Explicitly not touched:** Media, Radio, Navigation, and the More pages
(Vehicle/Connectivity/Settings) remain stub pages — separate specs.

## Architecture

Follows the existing layering exactly (`QML → ViewModel → Service →
Simulation/Controller`), mirroring `DashboardViewModel` /
`VehicleService` / `VehicleSimulator`:

```
ClimatePage.qml (+ TemperatureStepper / FanControl / AirDirectionControl)
        |
ClimateViewModel   (Q_PROPERTY + Q_INVOKABLE setters, QML-facing)
        |
ClimateService     (validation/clamping, errorMessage property)
        |
ClimateController  (owns state, QTimer-driven AUTO-mode nudging)
```

`ClimateController` plays the role `VehicleSimulator` plays for the
Dashboard: it's the thing that would be swapped for a real HVAC hardware
interface later. Unlike `VehicleSimulator`, it doesn't free-run on a timer
by default — its `QTimer` only does work when `autoMode` is on, gently
moving `fanSpeed` toward a computed target. All other state changes are
direct, synchronous responses to user input (temperature +/-, toggles).

### New files

```
src/simulation/ClimateController.h/.cpp
    Owns: driverTemp, passengerTemp, fanSpeed, acOn, autoMode,
    recirculationOn, airDirection (enum-like QString: "face"/"feet"/"both").
    Q_PROPERTY + setters with signals, same pattern as VehicleState.
    Small QTimer (~500ms tick) active only while autoMode is true.

src/services/climate/ClimateService.h/.cpp
    Owns a ClimateController*. Exposes the same properties via
    pass-through, adds validated setters that clamp to valid ranges
    (16-30 degC, fan speed 0-7) before writing through. Exposes
    errorMessage (QString) for future-proofing, matching VehicleService.

src/viewmodels/ClimateViewModel.h/.cpp
    QML-facing. Q_PROPERTY mirrors of driverTemp/passengerTemp/fanSpeed/
    acOn/autoMode/recirculationOn/airDirection. Q_INVOKABLE methods QML
    calls directly: incrementDriverTemp(), decrementDriverTemp(),
    incrementPassengerTemp(), decrementPassengerTemp(), setFanSpeed(int),
    toggleAc(), toggleAutoMode(), toggleRecirculation(),
    setAirDirection(string).

qml/components/ToggleButton.qml
    Reusable pill-style on/off toggle (label + active state), themed via
    Theme.accent when active / Theme.surface when inactive. Named in the
    original project spec's component list (section 4) but not yet built.

qml/climate/TemperatureStepper.qml
    Driver/passenger temperature display with +/- buttons, reused twice
    on the page (one per zone).

qml/climate/FanControl.qml
    Fan speed control — a horizontal step slider (0-7) with a fan-blade
    icon-ish visual (reuse Theme colors, no custom iconography needed).

qml/climate/AirDirectionControl.qml
    Three-way segmented control (Face / Feet / Face+Feet).

qml/climate/ClimatePage.qml (replaces the stub)
    Composes the above into the layout shown in the project spec section
    15's ASCII mockup: driver/passenger steppers side by side, fan
    control centered below, air direction + AC/AUTO/recirc toggles along
    the bottom. Uses PageBackground + Card, consistent with Dashboard.
```

### Wiring (`main.cpp`)

```cpp
auto *climateController = new ClimateController(&app);
auto *climateService = new ClimateService(climateController, &app);
auto *climateViewModel = new ClimateViewModel(climateService, &app);
engine.rootContext()->setContextProperty("climateViewModel", climateViewModel);
```

Same pattern as the existing `dashboardViewModel` context property —
`climateViewModel` becomes globally available to any QML page, though
only `ClimatePage.qml` uses it in this pass.

## Data Flow

**User adjusts driver temperature (+ button tap):**
```
TemperatureStepper.qml (onClicked)
  -> climateViewModel.incrementDriverTemp()
  -> ClimateViewModel calls ClimateService::setDriverTemp(current + 0.5)
  -> ClimateService clamps to [16, 30], forwards to ClimateController::setDriverTemp()
  -> ClimateController updates state, emits driverTempChanged()
  -> signal propagates back up through Service -> ViewModel -> QML re-binds
```

**AUTO mode fan nudging (background):**
```
ClimateController's QTimer (only active while autoMode is true)
  -> every ~500ms, compute targetFanSpeed from how far driverTemp/
     passengerTemp are from a neutral baseline (22degC)
  -> step fanSpeed by +/-1 toward target (never jump directly), emit
     fanSpeedChanged()
  -> same signal path up to ClimateViewModel -> QML fan control animates
```

## Error Handling

`ClimateService::errorMessage` stays empty in this pass (there's no
hardware to fail against yet — it exists purely so the property surface
matches `VehicleService`'s pattern and needs no changes when a real HVAC
controller replaces `ClimateController` later, consistent with the
project's rule that services must expose errors even before there's a
concrete failure mode to report, section 31).

## Testing / Verification

1. `qmake && make`, confirm clean build (same toolchain workaround
   already in `SmartCarDashboard.pro` applies).
2. Launch app, navigate to Climate via the nav bar's "AC" tab.
3. Exercise each control: driver/passenger temp +/- (verify clamping at
   16 and 30), fan speed slider, AC toggle, AUTO toggle (confirm fan
   speed visibly drifts over a few seconds when temps are away from
   22°C), recirculation toggle, air direction three-way selector.
4. Navigate away to Dashboard and back to Climate — confirm all climate
   state persisted (since `ClimateViewModel` lives in `main.cpp`, same
   lifetime guarantee as `DashboardViewModel`).
5. Confirm no QML console errors on load or interaction.

## Out of Scope / Deferred

- Front/rear defrost, heated seats, heated steering wheel (additive
  later pass, per Scope section above).
- Persisting climate preferences to SQLite (project spec section 23
  lists "climate preferences" as a candidate for persistence, but no
  `SettingsService`/`DatabaseService` exists yet — out of scope until
  those land).
- Media, Radio, Navigation, and the More pages — each gets its own spec
  once Climate is verified working end-to-end.
