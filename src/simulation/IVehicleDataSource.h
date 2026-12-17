#pragma once

#include "../models/VehicleTelemetry.h"

#include <QObject>
#include <QString>

// Hardware abstraction for the EV drivetrain, battery and charger.
// VehicleSimulator implements it today; a CAN / vehicle-bus bridge could
// implement it later without any change to services, view models or QML.
class IVehicleDataSource : public QObject
{
    Q_OBJECT

public:
    explicit IVehicleDataSource(QObject *parent = nullptr) : QObject(parent) {}
    ~IVehicleDataSource() override = default;

    virtual void start() = 0;
    virtual void stop() = 0;
    virtual bool isRunning() const = 0;
    virtual bool isSimulated() const = 0;

    // Driver inputs
    virtual void setThrottle(double amount) = 0;
    virtual void setBrake(double amount) = 0;
    virtual void selectGear(const QString &gear) = 0;
    virtual void setDriveMode(const QString &mode) = 0;
    virtual void setRegenLevel(int level) = 0;
    virtual void setDemoDrive(bool enabled) = 0;
    virtual void setAuxiliaryLoad(double kw) = 0;

    // Charging
    virtual void setChargePortOpen(bool open) = 0;
    virtual void setPlugged(bool plugged) = 0;
    virtual void setChargerType(const QString &type) = 0;
    virtual void startCharging() = 0;
    virtual void stopCharging() = 0;
    virtual void setChargeLimit(int percent) = 0;

    // Simulation pacing (ignored by real hardware)
    virtual void setTimeScales(double driveEnergyScale, double chargeTimeScale) = 0;

signals:
    void telemetryUpdated(const VehicleTelemetry &telemetry);
    void chargeSessionFinished(double startPercent, double endPercent, double addedKwh,
                               const QString &chargerType, double durationMinutes);
    void notice(const QString &message);
    void errorOccurred(const QString &message);
};
