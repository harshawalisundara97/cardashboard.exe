#pragma once

#include "IVehicleDataSource.h"

#include <QElapsedTimer>
#include <QTimer>

// Physics-based EV simulation: longitudinal dynamics, drive-mode power
// limits, one-pedal regenerative braking, pack energy accounting and a
// DC/AC charging curve. A "demo drive" autopilot keeps the dashboard alive
// until the driver takes over with the accelerator / brake controls.
class VehicleSimulator : public IVehicleDataSource
{
    Q_OBJECT

public:
    explicit VehicleSimulator(QObject *parent = nullptr);

    void start() override;
    void stop() override;
    bool isRunning() const override;
    bool isSimulated() const override { return true; }

    void setThrottle(double amount) override;
    void setBrake(double amount) override;
    void selectGear(const QString &gear) override;
    void setDriveMode(const QString &mode) override;
    void setRegenLevel(int level) override;
    void setDemoDrive(bool enabled) override;
    void setAuxiliaryLoad(double kw) override;

    void setChargePortOpen(bool open) override;
    void setPlugged(bool plugged) override;
    void setChargerType(const QString &type) override;
    void startCharging() override;
    void stopCharging() override;
    void setChargeLimit(int percent) override;

    void setTimeScales(double driveEnergyScale, double chargeTimeScale) override;

private:
    struct ModeProfile {
        double maxPowerKw;
        double maxForceN;
        double topSpeedKmh;
        double consumptionFactor;
        double throttleResponse; // per second
    };

    enum class DemoPhase { Waiting, Accelerating, Cruising, Braking, Stopped };

    void tick();
    void stepDemo(double dt);
    void stepDynamics(double dt);
    void stepCharging(double dt);
    void stepEnvironment(double dt);
    void updateDerived();
    void finishChargeSession(const QString &status);

    ModeProfile profile() const;
    double chargeCurveKw(double percent) const;
    int estimateChargeMinutes() const;
    void manualInput();

    QTimer m_timer;
    QElapsedTimer m_clock;
    VehicleTelemetry m_t;

    double m_targetThrottle = 0.0;
    double m_targetBrake = 0.0;
    double m_velocity = 0.0; // m/s
    double m_baseConsumption = 17.0; // mode-neutral kWh/100km moving average
    double m_simSeconds = 0.0;

    DemoPhase m_demoPhase = DemoPhase::Waiting;
    double m_demoTimer = 1.5;
    double m_demoTargetKmh = 60.0;

    double m_sessionStartPercent = 0.0;
    double m_sessionSimMinutes = 0.0;
};
