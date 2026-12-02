# Climate / AC Page Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Replace the Climate stub page with a working Climate/AC control panel — dual-zone temperature, fan speed, AC/AUTO/recirculation toggles, and air direction — wired through the project's existing Simulator → Service → ViewModel → QML layering.

**Architecture:** A new `ClimateController` (owns state, drives a small AUTO-mode fan-nudging timer) sits behind `ClimateService` (validates/clamps input) behind `ClimateViewModel` (QML-facing `Q_PROPERTY`/`Q_INVOKABLE` surface), mirroring the existing `VehicleSimulator`/`VehicleService`/`DashboardViewModel` chain exactly. New reusable QML components (`ToggleButton`, `TemperatureStepper`, `FanControl`, `AirDirectionControl`) compose into `ClimatePage.qml`.

**Tech Stack:** Qt 6.10.2, QML/Qt Quick, C++17, QMake. No new Qt modules required (`core gui qml quick quickcontrols2` already cover this).

**Spec:** `docs/superpowers/specs/2026-08-20-climate-page-design.md`

## Global Constraints

- No automated test framework is wired into this project yet (the project's own phased plan defers a Testing Strategy to a later phase). Every task's verification step is: build cleanly with `qmake && make`, then run the app and manually confirm the specific behavior — the same practice used to verify Phase 1's Dashboard.
- QML must never call `ClimateService` or `ClimateController` directly — only `ClimateViewModel`, matching the project's strict `QML → ViewModel → Service → Hardware/Simulation` layering rule.
- No hardcoded colors/sizes in QML — reuse `Theme`, `Card`, and `PageBackground` exactly as the Dashboard does.
- Temperature range: 16–30°C, step 0.5°C. Fan speed range: 0–7 (integer). Air direction values are exactly the strings `"face"`, `"feet"`, `"both"` — used consistently in C++ and QML.
- Working directory for all commands: `/Users/ranjana/Harsha/Projects/Car-dashboard`. Build directory: `build/` (already exists from Phase 1; `cd build && make -j$(sysctl -n hw.ncpu)` rebuilds incrementally once `qmake` has been re-run after `.pro` changes).

---

### Task 1: ClimateController (state + AUTO-mode timer)

**Files:**
- Create: `src/simulation/ClimateController.h`
- Create: `src/simulation/ClimateController.cpp`

**Interfaces:**
- Produces: `ClimateController` — a `QObject` with properties `driverTemp` (double), `passengerTemp` (double), `fanSpeed` (int), `acOn` (bool), `autoMode` (bool), `recirculationOn` (bool), `airDirection` (QString), each with a getter, a setter (`setDriverTemp(double)`, `setPassengerTemp(double)`, `setFanSpeed(int)`, `setAcOn(bool)`, `setAutoMode(bool)`, `setRecirculationOn(bool)`, `setAirDirection(const QString&)`), and a `NOTIFY` signal (`driverTempChanged()`, etc). No validation/clamping here — that's `ClimateService`'s job in Task 2.

- [ ] **Step 1: Create `src/simulation/ClimateController.h`**

```cpp
#pragma once

#include <QObject>
#include <QString>
#include <QTimer>

class ClimateController : public QObject
{
    Q_OBJECT

    Q_PROPERTY(double driverTemp READ driverTemp WRITE setDriverTemp NOTIFY driverTempChanged)
    Q_PROPERTY(double passengerTemp READ passengerTemp WRITE setPassengerTemp NOTIFY passengerTempChanged)
    Q_PROPERTY(int fanSpeed READ fanSpeed WRITE setFanSpeed NOTIFY fanSpeedChanged)
    Q_PROPERTY(bool acOn READ acOn WRITE setAcOn NOTIFY acOnChanged)
    Q_PROPERTY(bool autoMode READ autoMode WRITE setAutoMode NOTIFY autoModeChanged)
    Q_PROPERTY(bool recirculationOn READ recirculationOn WRITE setRecirculationOn NOTIFY recirculationOnChanged)
    Q_PROPERTY(QString airDirection READ airDirection WRITE setAirDirection NOTIFY airDirectionChanged)

public:
    explicit ClimateController(QObject *parent = nullptr);

    double driverTemp() const;
    void setDriverTemp(double celsius);

    double passengerTemp() const;
    void setPassengerTemp(double celsius);

    int fanSpeed() const;
    void setFanSpeed(int speed);

    bool acOn() const;
    void setAcOn(bool on);

    bool autoMode() const;
    void setAutoMode(bool on);

    bool recirculationOn() const;
    void setRecirculationOn(bool on);

    QString airDirection() const;
    void setAirDirection(const QString &direction);

signals:
    void driverTempChanged();
    void passengerTempChanged();
    void fanSpeedChanged();
    void acOnChanged();
    void autoModeChanged();
    void recirculationOnChanged();
    void airDirectionChanged();

private slots:
    void autoModeTick();

private:
    QTimer m_autoTimer;

    double m_driverTemp = 22.0;
    double m_passengerTemp = 22.0;
    int m_fanSpeed = 3;
    bool m_acOn = true;
    bool m_autoMode = false;
    bool m_recirculationOn = false;
    QString m_airDirection = QStringLiteral("face");
};
```

- [ ] **Step 2: Create `src/simulation/ClimateController.cpp`**

```cpp
#include "ClimateController.h"

#include <QtGlobal>

namespace {
constexpr double kNeutralTemp = 22.0;
constexpr int kAutoTickIntervalMs = 500;
}

ClimateController::ClimateController(QObject *parent)
    : QObject(parent)
{
    m_autoTimer.setInterval(kAutoTickIntervalMs);
    connect(&m_autoTimer, &QTimer::timeout, this, &ClimateController::autoModeTick);
}

double ClimateController::driverTemp() const
{
    return m_driverTemp;
}

void ClimateController::setDriverTemp(double celsius)
{
    if (qFuzzyCompare(m_driverTemp + 1.0, celsius + 1.0))
        return;
    m_driverTemp = celsius;
    emit driverTempChanged();
}

double ClimateController::passengerTemp() const
{
    return m_passengerTemp;
}

void ClimateController::setPassengerTemp(double celsius)
{
    if (qFuzzyCompare(m_passengerTemp + 1.0, celsius + 1.0))
        return;
    m_passengerTemp = celsius;
    emit passengerTempChanged();
}

int ClimateController::fanSpeed() const
{
    return m_fanSpeed;
}

void ClimateController::setFanSpeed(int speed)
{
    if (m_fanSpeed == speed)
        return;
    m_fanSpeed = speed;
    emit fanSpeedChanged();
}

bool ClimateController::acOn() const
{
    return m_acOn;
}

void ClimateController::setAcOn(bool on)
{
    if (m_acOn == on)
        return;
    m_acOn = on;
    emit acOnChanged();
}

bool ClimateController::autoMode() const
{
    return m_autoMode;
}

void ClimateController::setAutoMode(bool on)
{
    if (m_autoMode == on)
        return;
    m_autoMode = on;
    emit autoModeChanged();

    if (on)
        m_autoTimer.start();
    else
        m_autoTimer.stop();
}

bool ClimateController::recirculationOn() const
{
    return m_recirculationOn;
}

void ClimateController::setRecirculationOn(bool on)
{
    if (m_recirculationOn == on)
        return;
    m_recirculationOn = on;
    emit recirculationOnChanged();
}

QString ClimateController::airDirection() const
{
    return m_airDirection;
}

void ClimateController::setAirDirection(const QString &direction)
{
    if (m_airDirection == direction)
        return;
    m_airDirection = direction;
    emit airDirectionChanged();
}

void ClimateController::autoModeTick()
{
    const double avgTemp = (m_driverTemp + m_passengerTemp) / 2.0;
    const double distance = qAbs(avgTemp - kNeutralTemp);

    int targetFanSpeed = 1;
    if (distance > 6.0)
        targetFanSpeed = 7;
    else if (distance > 4.0)
        targetFanSpeed = 5;
    else if (distance > 2.0)
        targetFanSpeed = 3;

    if (m_fanSpeed < targetFanSpeed)
        setFanSpeed(m_fanSpeed + 1);
    else if (m_fanSpeed > targetFanSpeed)
        setFanSpeed(m_fanSpeed - 1);
}
```

- [ ] **Step 3: Commit**

```bash
git add src/simulation/ClimateController.h src/simulation/ClimateController.cpp
git commit -m "Add ClimateController: owns climate state and AUTO-mode fan nudging"
```

(This compiles as part of the whole-project build in Task 4 — qmake requires the full source list before any single new `.cpp` can be built, so there's no standalone build step here.)

---

### Task 2: ClimateService (validation wrapper)

**Files:**
- Create: `src/services/climate/ClimateService.h`
- Create: `src/services/climate/ClimateService.cpp`

**Interfaces:**
- Consumes: `ClimateController` from Task 1 — constructor takes `ClimateController *controller`, and calls its setters/getters.
- Produces: `ClimateService` — a `QObject` with `errorMessage` (QString, `Q_PROPERTY`, always empty in this pass — matches `VehicleService`'s pattern per the spec), a `controller()` accessor returning the wrapped `ClimateController*`, and validated setters `setDriverTemp(double)`, `setPassengerTemp(double)` (clamp to [16, 30]), `setFanSpeed(int)` (clamp to [0, 7]), `setAcOn(bool)`, `setAutoMode(bool)`, `setRecirculationOn(bool)`, `setAirDirection(const QString&)` (only forwards if the value is one of `"face"`/`"feet"`/`"both"`).

- [ ] **Step 1: Create `src/services/climate/ClimateService.h`**

```cpp
#pragma once

#include "../../simulation/ClimateController.h"

#include <QObject>
#include <QString>

class ClimateService : public QObject
{
    Q_OBJECT

    Q_PROPERTY(QString errorMessage READ errorMessage NOTIFY errorMessageChanged)

public:
    explicit ClimateService(ClimateController *controller, QObject *parent = nullptr);

    ClimateController *controller() const;

    QString errorMessage() const;

    void setDriverTemp(double celsius);
    void setPassengerTemp(double celsius);
    void setFanSpeed(int speed);
    void setAcOn(bool on);
    void setAutoMode(bool on);
    void setRecirculationOn(bool on);
    void setAirDirection(const QString &direction);

signals:
    void errorMessageChanged();

private:
    ClimateController *m_controller;
    QString m_errorMessage;
};
```

- [ ] **Step 2: Create `src/services/climate/ClimateService.cpp`**

```cpp
#include "ClimateService.h"

#include <QStringList>
#include <QtGlobal>

namespace {
constexpr double kMinTemp = 16.0;
constexpr double kMaxTemp = 30.0;
constexpr int kMinFanSpeed = 0;
constexpr int kMaxFanSpeed = 7;
}

ClimateService::ClimateService(ClimateController *controller, QObject *parent)
    : QObject(parent)
    , m_controller(controller)
{
}

ClimateController *ClimateService::controller() const
{
    return m_controller;
}

QString ClimateService::errorMessage() const
{
    return m_errorMessage;
}

void ClimateService::setDriverTemp(double celsius)
{
    m_controller->setDriverTemp(qBound(kMinTemp, celsius, kMaxTemp));
}

void ClimateService::setPassengerTemp(double celsius)
{
    m_controller->setPassengerTemp(qBound(kMinTemp, celsius, kMaxTemp));
}

void ClimateService::setFanSpeed(int speed)
{
    m_controller->setFanSpeed(qBound(kMinFanSpeed, speed, kMaxFanSpeed));
}

void ClimateService::setAcOn(bool on)
{
    m_controller->setAcOn(on);
}

void ClimateService::setAutoMode(bool on)
{
    m_controller->setAutoMode(on);
}

void ClimateService::setRecirculationOn(bool on)
{
    m_controller->setRecirculationOn(on);
}

void ClimateService::setAirDirection(const QString &direction)
{
    static const QStringList validDirections = { QStringLiteral("face"), QStringLiteral("feet"), QStringLiteral("both") };
    if (validDirections.contains(direction))
        m_controller->setAirDirection(direction);
}
```

- [ ] **Step 3: Commit**

```bash
git add src/services/climate/ClimateService.h src/services/climate/ClimateService.cpp
git commit -m "Add ClimateService: validates and clamps climate control input"
```

---

### Task 3: ClimateViewModel (QML-facing surface)

**Files:**
- Create: `src/viewmodels/ClimateViewModel.h`
- Create: `src/viewmodels/ClimateViewModel.cpp`

**Interfaces:**
- Consumes: `ClimateService` from Task 2 — constructor takes `ClimateService *climateService`.
- Produces: `ClimateViewModel` — a `QObject` with read-only `Q_PROPERTY`s mirroring `ClimateController`'s state (`driverTemp`, `passengerTemp`, `fanSpeed`, `acOn`, `autoMode`, `recirculationOn`, `airDirection`) and `Q_INVOKABLE` methods QML calls directly: `incrementDriverTemp()`, `decrementDriverTemp()`, `incrementPassengerTemp()`, `decrementPassengerTemp()`, `setFanSpeed(int)`, `toggleAc()`, `toggleAutoMode()`, `toggleRecirculation()`, `setAirDirection(QString)`. Temperature step is 0.5°C.

- [ ] **Step 1: Create `src/viewmodels/ClimateViewModel.h`**

```cpp
#pragma once

#include "../services/climate/ClimateService.h"

#include <QObject>
#include <QString>

class ClimateViewModel : public QObject
{
    Q_OBJECT

    Q_PROPERTY(double driverTemp READ driverTemp NOTIFY driverTempChanged)
    Q_PROPERTY(double passengerTemp READ passengerTemp NOTIFY passengerTempChanged)
    Q_PROPERTY(int fanSpeed READ fanSpeed NOTIFY fanSpeedChanged)
    Q_PROPERTY(bool acOn READ acOn NOTIFY acOnChanged)
    Q_PROPERTY(bool autoMode READ autoMode NOTIFY autoModeChanged)
    Q_PROPERTY(bool recirculationOn READ recirculationOn NOTIFY recirculationOnChanged)
    Q_PROPERTY(QString airDirection READ airDirection NOTIFY airDirectionChanged)

public:
    explicit ClimateViewModel(ClimateService *climateService, QObject *parent = nullptr);

    double driverTemp() const;
    double passengerTemp() const;
    int fanSpeed() const;
    bool acOn() const;
    bool autoMode() const;
    bool recirculationOn() const;
    QString airDirection() const;

    Q_INVOKABLE void incrementDriverTemp();
    Q_INVOKABLE void decrementDriverTemp();
    Q_INVOKABLE void incrementPassengerTemp();
    Q_INVOKABLE void decrementPassengerTemp();
    Q_INVOKABLE void setFanSpeed(int speed);
    Q_INVOKABLE void toggleAc();
    Q_INVOKABLE void toggleAutoMode();
    Q_INVOKABLE void toggleRecirculation();
    Q_INVOKABLE void setAirDirection(const QString &direction);

signals:
    void driverTempChanged();
    void passengerTempChanged();
    void fanSpeedChanged();
    void acOnChanged();
    void autoModeChanged();
    void recirculationOnChanged();
    void airDirectionChanged();

private:
    ClimateService *m_climateService;
};
```

- [ ] **Step 2: Create `src/viewmodels/ClimateViewModel.cpp`**

```cpp
#include "ClimateViewModel.h"

namespace {
constexpr double kTempStep = 0.5;
}

ClimateViewModel::ClimateViewModel(ClimateService *climateService, QObject *parent)
    : QObject(parent)
    , m_climateService(climateService)
{
    ClimateController *controller = m_climateService->controller();

    connect(controller, &ClimateController::driverTempChanged, this, &ClimateViewModel::driverTempChanged);
    connect(controller, &ClimateController::passengerTempChanged, this, &ClimateViewModel::passengerTempChanged);
    connect(controller, &ClimateController::fanSpeedChanged, this, &ClimateViewModel::fanSpeedChanged);
    connect(controller, &ClimateController::acOnChanged, this, &ClimateViewModel::acOnChanged);
    connect(controller, &ClimateController::autoModeChanged, this, &ClimateViewModel::autoModeChanged);
    connect(controller, &ClimateController::recirculationOnChanged, this, &ClimateViewModel::recirculationOnChanged);
    connect(controller, &ClimateController::airDirectionChanged, this, &ClimateViewModel::airDirectionChanged);
}

double ClimateViewModel::driverTemp() const
{
    return m_climateService->controller()->driverTemp();
}

double ClimateViewModel::passengerTemp() const
{
    return m_climateService->controller()->passengerTemp();
}

int ClimateViewModel::fanSpeed() const
{
    return m_climateService->controller()->fanSpeed();
}

bool ClimateViewModel::acOn() const
{
    return m_climateService->controller()->acOn();
}

bool ClimateViewModel::autoMode() const
{
    return m_climateService->controller()->autoMode();
}

bool ClimateViewModel::recirculationOn() const
{
    return m_climateService->controller()->recirculationOn();
}

QString ClimateViewModel::airDirection() const
{
    return m_climateService->controller()->airDirection();
}

void ClimateViewModel::incrementDriverTemp()
{
    m_climateService->setDriverTemp(driverTemp() + kTempStep);
}

void ClimateViewModel::decrementDriverTemp()
{
    m_climateService->setDriverTemp(driverTemp() - kTempStep);
}

void ClimateViewModel::incrementPassengerTemp()
{
    m_climateService->setPassengerTemp(passengerTemp() + kTempStep);
}

void ClimateViewModel::decrementPassengerTemp()
{
    m_climateService->setPassengerTemp(passengerTemp() - kTempStep);
}

void ClimateViewModel::setFanSpeed(int speed)
{
    m_climateService->setFanSpeed(speed);
}

void ClimateViewModel::toggleAc()
{
    m_climateService->setAcOn(!acOn());
}

void ClimateViewModel::toggleAutoMode()
{
    m_climateService->setAutoMode(!autoMode());
}

void ClimateViewModel::toggleRecirculation()
{
    m_climateService->setRecirculationOn(!recirculationOn());
}

void ClimateViewModel::setAirDirection(const QString &direction)
{
    m_climateService->setAirDirection(direction);
}
```

- [ ] **Step 3: Commit**

```bash
git add src/viewmodels/ClimateViewModel.h src/viewmodels/ClimateViewModel.cpp
git commit -m "Add ClimateViewModel: QML-facing climate control surface"
```

---

### Task 4: Wire Climate into the build and app startup

**Files:**
- Modify: `SmartCarDashboard.pro`
- Modify: `src/main.cpp`

**Interfaces:**
- Consumes: `ClimateController` (Task 1), `ClimateService` (Task 2), `ClimateViewModel` (Task 3) — exact class names and constructors as defined above.
- Produces: a `climateViewModel` QML context property, available globally once the engine loads, matching the existing `dashboardViewModel` pattern.

- [ ] **Step 1: Add the new sources/headers to `SmartCarDashboard.pro`**

Open `SmartCarDashboard.pro`. In the `SOURCES +=` block, add three lines after `src/viewmodels/DashboardViewModel.cpp`:

```
    src/simulation/ClimateController.cpp \
    src/services/climate/ClimateService.cpp \
    src/viewmodels/ClimateViewModel.cpp
```

In the `HEADERS +=` block, add three lines after `src/viewmodels/DashboardViewModel.h`:

```
    src/simulation/ClimateController.h \
    src/services/climate/ClimateService.h \
    src/viewmodels/ClimateViewModel.h
```

Remember to keep every line except the last in each block ending with ` \` (the qmake line-continuation character) — including the line that was previously last, since it now has a follower.

- [ ] **Step 2: Wire the Climate objects into `src/main.cpp`**

Add three includes near the top, after the existing `viewmodels/DashboardViewModel.h` include:

```cpp
#include "simulation/ClimateController.h"
#include "services/climate/ClimateService.h"
#include "viewmodels/ClimateViewModel.h"
```

After the line `auto *dashboardViewModel = new DashboardViewModel(vehicleService, &app);`, add:

```cpp
    auto *climateController = new ClimateController(&app);
    auto *climateService = new ClimateService(climateController, &app);
    auto *climateViewModel = new ClimateViewModel(climateService, &app);
```

After the line `engine.rootContext()->setContextProperty(QStringLiteral("dashboardViewModel"), dashboardViewModel);`, add:

```cpp
    engine.rootContext()->setContextProperty(QStringLiteral("climateViewModel"), climateViewModel);
```

- [ ] **Step 3: Regenerate the Makefile and build**

```bash
cd build && /Users/ranjana/Qt/6.10.2/macos/bin/qmake ../SmartCarDashboard.pro && make -j$(sysctl -n hw.ncpu)
```

Expected: clean build, ending with the link step producing `SmartCarDashboard.app` — same as Phase 1's build (the pre-existing `-Wno-error=implicit-function-declaration` workaround in the `.pro` still applies; no new compiler issues are expected since no new Qt modules were added).

- [ ] **Step 4: Run and confirm no regressions**

```bash
./SmartCarDashboard.app/Contents/MacOS/SmartCarDashboard
```

Expected: the app launches exactly as before (Dashboard visible, gauges animating, nav bar working) with zero console output. The Climate tab still shows the old "Coming Soon" stub at this point — `climateViewModel` exists and is wired, but nothing in QML uses it yet. This step only confirms the new C++ layer compiles, links, and doesn't break startup.

- [ ] **Step 5: Commit**

```bash
git add SmartCarDashboard.pro src/main.cpp
git commit -m "Wire ClimateController/Service/ViewModel into app startup"
```

---

### Task 5: Climate QML components (ToggleButton, TemperatureStepper, FanControl, AirDirectionControl)

**Files:**
- Create: `qml/components/ToggleButton.qml`
- Create: `qml/climate/TemperatureStepper.qml`
- Create: `qml/climate/FanControl.qml`
- Create: `qml/climate/AirDirectionControl.qml`
- Modify: `resources/resources.qrc`

**Interfaces:**
- Consumes: `Theme` singleton (`qml/theme/`), `Card` component (`qml/components/Card.qml`) — both already exist.
- Produces:
  - `ToggleButton { property string label; property bool active; signal toggled() }`
  - `TemperatureStepper { property string zoneLabel; property real temperature; signal incrementRequested(); signal decrementRequested() }`
  - `FanControl { property int fanSpeed; signal fanSpeedChangeRequested(int speed) }`
  - `AirDirectionControl { property string airDirection; signal directionSelected(string direction) }`

  These are presentation-only components — they take a value and emit a signal on interaction; they never read `climateViewModel` directly. `ClimatePage.qml` (Task 6) is what binds them to the view model.

- [ ] **Step 1: Create `qml/components/ToggleButton.qml`**

```qml
import QtQuick
import "../theme"

Rectangle {
    id: root

    property string label: ""
    property bool active: false
    signal toggled()

    implicitWidth: labelText.implicitWidth + Theme.dimensions.spacingLg
    implicitHeight: 40
    radius: height / 2
    color: active ? Theme.glow : Theme.surfaceElevated
    border.color: active ? Theme.accent : Theme.border
    border.width: 1

    Text {
        id: labelText
        anchors.centerIn: parent
        text: root.label
        color: root.active ? Theme.accent : Theme.text
        font.pixelSize: Theme.typography.sizeBody
        font.family: Theme.typography.fontFamily
    }

    MouseArea {
        anchors.fill: parent
        onClicked: root.toggled()
    }
}
```

- [ ] **Step 2: Create `qml/climate/TemperatureStepper.qml`**

```qml
import QtQuick
import QtQuick.Layouts
import "../theme"
import "../components"

Card {
    id: root

    property string zoneLabel: ""
    property real temperature: 22.0
    signal incrementRequested()
    signal decrementRequested()

    implicitWidth: 220
    implicitHeight: 160

    ColumnLayout {
        anchors.fill: parent
        spacing: Theme.dimensions.spacingSm

        Text {
            text: root.zoneLabel
            color: Theme.secondaryText
            font.pixelSize: Theme.typography.sizeCaption
            font.family: Theme.typography.fontFamily
            Layout.alignment: Qt.AlignHCenter
        }

        RowLayout {
            Layout.alignment: Qt.AlignHCenter
            spacing: Theme.dimensions.spacingMd

            Rectangle {
                width: 44
                height: 44
                radius: 22
                color: Theme.surfaceElevated
                border.color: Theme.border
                border.width: 1

                Text {
                    anchors.centerIn: parent
                    text: "-"
                    color: Theme.text
                    font.pixelSize: Theme.typography.sizeHeading
                    font.family: Theme.typography.fontFamily
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: root.decrementRequested()
                }
            }

            Text {
                text: root.temperature.toFixed(1) + "°C"
                color: Theme.text
                font.pixelSize: Theme.typography.sizeTitle
                font.bold: true
                font.family: Theme.typography.fontFamily
                Layout.preferredWidth: 100
                horizontalAlignment: Text.AlignHCenter
            }

            Rectangle {
                width: 44
                height: 44
                radius: 22
                color: Theme.surfaceElevated
                border.color: Theme.border
                border.width: 1

                Text {
                    anchors.centerIn: parent
                    text: "+"
                    color: Theme.text
                    font.pixelSize: Theme.typography.sizeHeading
                    font.family: Theme.typography.fontFamily
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: root.incrementRequested()
                }
            }
        }
    }
}
```

- [ ] **Step 3: Create `qml/climate/FanControl.qml`**

```qml
import QtQuick
import QtQuick.Layouts
import "../theme"
import "../components"

Card {
    id: root

    property int fanSpeed: 0
    signal fanSpeedChangeRequested(int speed)

    implicitWidth: 320
    implicitHeight: 120

    ColumnLayout {
        anchors.fill: parent
        spacing: Theme.dimensions.spacingSm

        Text {
            text: "FAN SPEED"
            color: Theme.secondaryText
            font.pixelSize: Theme.typography.sizeCaption
            font.family: Theme.typography.fontFamily
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: Theme.dimensions.spacingXs

            Repeater {
                model: 8

                delegate: Rectangle {
                    required property int index
                    Layout.fillWidth: true
                    Layout.preferredHeight: 28
                    radius: Theme.dimensions.radiusSm
                    color: index <= root.fanSpeed ? Theme.accent : Theme.surfaceElevated
                    border.color: Theme.border
                    border.width: 1

                    MouseArea {
                        anchors.fill: parent
                        onClicked: root.fanSpeedChangeRequested(index)
                    }
                }
            }
        }

        Text {
            text: root.fanSpeed === 0 ? "OFF" : "Level " + root.fanSpeed
            color: Theme.text
            font.pixelSize: Theme.typography.sizeBody
            font.family: Theme.typography.fontFamily
        }
    }
}
```

- [ ] **Step 4: Create `qml/climate/AirDirectionControl.qml`**

```qml
import QtQuick
import QtQuick.Layouts
import "../theme"
import "../components"

Card {
    id: root

    property string airDirection: "face"
    signal directionSelected(string direction)

    implicitWidth: 320
    implicitHeight: 100

    readonly property var options: [
        { label: "Face", value: "face" },
        { label: "Feet", value: "feet" },
        { label: "Face+Feet", value: "both" }
    ]

    ColumnLayout {
        anchors.fill: parent
        spacing: Theme.dimensions.spacingSm

        Text {
            text: "AIR DIRECTION"
            color: Theme.secondaryText
            font.pixelSize: Theme.typography.sizeCaption
            font.family: Theme.typography.fontFamily
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: Theme.dimensions.spacingSm

            Repeater {
                model: root.options

                delegate: Rectangle {
                    required property var modelData
                    Layout.fillWidth: true
                    Layout.preferredHeight: 36
                    radius: Theme.dimensions.radiusSm
                    color: root.airDirection === modelData.value ? Theme.glow : Theme.surfaceElevated
                    border.color: root.airDirection === modelData.value ? Theme.accent : Theme.border
                    border.width: 1

                    Text {
                        anchors.centerIn: parent
                        text: modelData.label
                        color: root.airDirection === modelData.value ? Theme.accent : Theme.text
                        font.pixelSize: Theme.typography.sizeCaption
                        font.family: Theme.typography.fontFamily
                    }

                    MouseArea {
                        anchors.fill: parent
                        onClicked: root.directionSelected(modelData.value)
                    }
                }
            }
        }
    }
}
```

- [ ] **Step 5: Register the four new files in `resources/resources.qrc`**

Add these lines inside the `<qresource prefix="/qml">` block, in the `components/` group (for `ToggleButton.qml`) and a new `climate/` group (for the other three) — place the `climate/` group right after the `dashboard/` group:

```xml
        <file alias="components/ToggleButton.qml">../qml/components/ToggleButton.qml</file>
```

```xml
        <file alias="climate/TemperatureStepper.qml">../qml/climate/TemperatureStepper.qml</file>
        <file alias="climate/FanControl.qml">../qml/climate/FanControl.qml</file>
        <file alias="climate/AirDirectionControl.qml">../qml/climate/AirDirectionControl.qml</file>
```

- [ ] **Step 6: Commit**

```bash
git add qml/components/ToggleButton.qml qml/climate/TemperatureStepper.qml qml/climate/FanControl.qml qml/climate/AirDirectionControl.qml resources/resources.qrc
git commit -m "Add Climate QML components: ToggleButton, TemperatureStepper, FanControl, AirDirectionControl"
```

(These components have no consumer yet, so there's nothing to run/verify in isolation — Task 6 assembles them into `ClimatePage.qml` and is where they get their first real test.)

---

### Task 6: Assemble ClimatePage.qml and verify end-to-end

**Files:**
- Modify: `qml/climate/ClimatePage.qml` (replaces the "Coming Soon" stub)

**Interfaces:**
- Consumes: `climateViewModel` context property (Task 4), `TemperatureStepper`/`FanControl`/`AirDirectionControl`/`ToggleButton` (Task 5), `PageBackground` (existing).

- [ ] **Step 1: Replace the contents of `qml/climate/ClimatePage.qml`**

```qml
import QtQuick
import QtQuick.Layouts
import "../theme"
import "../components"

Item {
    id: root

    PageBackground {}

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: Theme.dimensions.spacingLg
        spacing: Theme.dimensions.spacingLg

        RowLayout {
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignHCenter
            spacing: Theme.dimensions.spacingLg

            TemperatureStepper {
                zoneLabel: "DRIVER"
                temperature: climateViewModel.driverTemp
                onIncrementRequested: climateViewModel.incrementDriverTemp()
                onDecrementRequested: climateViewModel.decrementDriverTemp()
            }

            TemperatureStepper {
                zoneLabel: "PASSENGER"
                temperature: climateViewModel.passengerTemp
                onIncrementRequested: climateViewModel.incrementPassengerTemp()
                onDecrementRequested: climateViewModel.decrementPassengerTemp()
            }
        }

        FanControl {
            Layout.alignment: Qt.AlignHCenter
            fanSpeed: climateViewModel.fanSpeed
            onFanSpeedChangeRequested: function (speed) { climateViewModel.setFanSpeed(speed) }
        }

        AirDirectionControl {
            Layout.alignment: Qt.AlignHCenter
            airDirection: climateViewModel.airDirection
            onDirectionSelected: function (direction) { climateViewModel.setAirDirection(direction) }
        }

        RowLayout {
            Layout.alignment: Qt.AlignHCenter
            spacing: Theme.dimensions.spacingMd

            ToggleButton {
                label: "AC"
                active: climateViewModel.acOn
                onToggled: climateViewModel.toggleAc()
            }

            ToggleButton {
                label: "AUTO"
                active: climateViewModel.autoMode
                onToggled: climateViewModel.toggleAutoMode()
            }

            ToggleButton {
                label: "RECIRC"
                active: climateViewModel.recirculationOn
                onToggled: climateViewModel.toggleRecirculation()
            }
        }

        Item { Layout.fillHeight: true }
    }
}
```

Note: `qml/climate/ClimatePage.qml` is already registered in `resources/resources.qrc` from Phase 1 (`<file alias="climate/ClimatePage.qml">../qml/climate/ClimatePage.qml</file>`) — no `.qrc` change needed for this file.

- [ ] **Step 2: Rebuild**

```bash
cd build && make -j$(sysctl -n hw.ncpu)
```

Expected: clean build (no `.pro` changes since Task 4, so no need to re-run `qmake` — the resource file changed in Task 5, and `make` picks that up via the `resources.qrc` dependency).

- [ ] **Step 3: Run and verify every control end-to-end**

```bash
./SmartCarDashboard.app/Contents/MacOS/SmartCarDashboard
```

Manually verify, per the spec's Testing/Verification section:
1. Navigate to Climate via the nav bar's "AC" tab — the page shows two temperature steppers (Driver/Passenger, both starting at 22.0°C), a fan speed bar (starting at level 3), an air direction selector (Face selected), and AC/AUTO/RECIRC toggle pills (AC active, AUTO and RECIRC inactive).
2. Tap driver `+`/`-` repeatedly — confirm the readout moves in 0.5°C steps and stops changing at 30.0°C (upper clamp) and 16.0°C (lower clamp). Repeat for passenger.
3. Tap fan speed bars — confirm `fanSpeed` updates immediately and the "Level N" / "OFF" label updates.
4. Tap AC toggle — confirm it visually switches active/inactive.
5. Tap AUTO toggle — confirm it activates, then watch the fan speed bar for a few seconds: since both temps start at the neutral 22°C baseline, fan speed should drift down toward level 1. Push driver/passenger temp away from 22°C (e.g. to 28°C) while AUTO is on and confirm fan speed drifts back up.
6. Tap RECIRC toggle — confirm it visually switches active/inactive.
7. Tap each air direction option (Face/Feet/Face+Feet) — confirm the selected one highlights and the others don't.
8. Navigate to Dashboard, then back to Climate — confirm every value set in steps 2–7 is unchanged (state persists because `ClimateViewModel` lives in `main.cpp`, not per-page).
9. Confirm zero QML console errors throughout.

- [ ] **Step 4: Commit**

```bash
git add qml/climate/ClimatePage.qml
git commit -m "Implement Climate page: dual-zone temp, fan, AC/AUTO/recirc, air direction"
```

---

## Self-Review Notes

- **Spec coverage:** every item in the spec's "In scope" list (dual-zone temp, fan speed, AC on/off, AUTO, recirculation, air direction) has a corresponding property/control across Tasks 1–6. The spec's "Out of scope" items (defrost, heated seats/wheel) and "Explicitly not touched" items (Media/Radio/Navigation/More) are intentionally absent from this plan.
- **Type consistency:** `airDirection` is a `QString` end-to-end (C++ properties, QML bindings, and the `"face"`/`"feet"`/`"both"` string literals) — no enum/int mismatch. `fanSpeed` is `int` end-to-end. Method names match exactly between `ClimateViewModel`'s declared `Q_INVOKABLE`s (Task 3) and `ClimatePage.qml`'s calls (Task 6): `incrementDriverTemp`, `decrementDriverTemp`, `incrementPassengerTemp`, `decrementPassengerTemp`, `setFanSpeed`, `toggleAc`, `toggleAutoMode`, `toggleRecirculation`, `setAirDirection`.
- **No placeholders:** every task has complete, runnable code — no TBD/TODO or "similar to Task N" shortcuts.
