#pragma once

#include "VehicleTelemetry.h"

#include <QObject>
#include <QString>

// QML-facing, read-only view of the latest vehicle telemetry.
// All properties share one notify signal: the data source publishes a full
// snapshot per tick, so per-field signals would only add overhead.
class VehicleState : public QObject
{
    Q_OBJECT

    Q_PROPERTY(double speed READ speed NOTIFY changed)
    Q_PROPERTY(QString gear READ gear NOTIFY changed)
    Q_PROPERTY(QString driveMode READ driveMode NOTIFY changed)
    Q_PROPERTY(double throttle READ throttle NOTIFY changed)
    Q_PROPERTY(double brake READ brake NOTIFY changed)
    Q_PROPERTY(double maxPowerKw READ maxPowerKw NOTIFY changed)
    Q_PROPERTY(double topSpeed READ topSpeed NOTIFY changed)

    Q_PROPERTY(double batteryCapacityKwh READ batteryCapacityKwh NOTIFY changed)
    Q_PROPERTY(double batteryEnergyKwh READ batteryEnergyKwh NOTIFY changed)
    Q_PROPERTY(double batteryPercent READ batteryPercent NOTIFY changed)
    Q_PROPERTY(double range READ range NOTIFY changed)
    Q_PROPERTY(double powerKw READ powerKw NOTIFY changed)
    Q_PROPERTY(double regenPowerKw READ regenPowerKw NOTIFY changed)
    Q_PROPERTY(bool regenActive READ regenActive NOTIFY changed)
    Q_PROPERTY(int regenLevel READ regenLevel NOTIFY changed)
    Q_PROPERTY(double avgConsumption READ avgConsumption NOTIFY changed)
    Q_PROPERTY(double instantConsumption READ instantConsumption NOTIFY changed)
    Q_PROPERTY(double auxiliaryLoadKw READ auxiliaryLoadKw NOTIFY changed)

    Q_PROPERTY(double odometer READ odometer NOTIFY changed)
    Q_PROPERTY(double tripKm READ tripKm NOTIFY changed)
    Q_PROPERTY(double tripEnergyKwh READ tripEnergyKwh NOTIFY changed)
    Q_PROPERTY(double tripRegenKwh READ tripRegenKwh NOTIFY changed)

    Q_PROPERTY(double outsideTemp READ outsideTemp NOTIFY changed)
    Q_PROPERTY(double batteryTemp READ batteryTemp NOTIFY changed)

    Q_PROPERTY(bool chargePortOpen READ chargePortOpen NOTIFY changed)
    Q_PROPERTY(bool plugged READ plugged NOTIFY changed)
    Q_PROPERTY(bool charging READ charging NOTIFY changed)
    Q_PROPERTY(QString chargeStatus READ chargeStatus NOTIFY changed)
    Q_PROPERTY(QString chargerType READ chargerType NOTIFY changed)
    Q_PROPERTY(double chargerMaxKw READ chargerMaxKw NOTIFY changed)
    Q_PROPERTY(double chargePowerKw READ chargePowerKw NOTIFY changed)
    Q_PROPERTY(int chargeLimit READ chargeLimit NOTIFY changed)
    Q_PROPERTY(int chargeMinutesRemaining READ chargeMinutesRemaining NOTIFY changed)
    Q_PROPERTY(double chargeAddedKwh READ chargeAddedKwh NOTIFY changed)
    Q_PROPERTY(double chargeAddedRange READ chargeAddedRange NOTIFY changed)

    Q_PROPERTY(bool demoDrive READ demoDrive NOTIFY changed)
    Q_PROPERTY(double driveEnergyScale READ driveEnergyScale NOTIFY changed)
    Q_PROPERTY(double chargeTimeScale READ chargeTimeScale NOTIFY changed)

public:
    explicit VehicleState(QObject *parent = nullptr);

    void update(const VehicleTelemetry &telemetry);
    const VehicleTelemetry &telemetry() const { return m_t; }

    double speed() const { return m_t.speedKmh; }
    QString gear() const { return m_t.gear; }
    QString driveMode() const { return m_t.driveMode; }
    double throttle() const { return m_t.throttle; }
    double brake() const { return m_t.brake; }
    double maxPowerKw() const { return m_t.maxPowerKw; }
    double topSpeed() const { return m_t.topSpeedKmh; }

    double batteryCapacityKwh() const { return m_t.batteryCapacityKwh; }
    double batteryEnergyKwh() const { return m_t.batteryEnergyKwh; }
    double batteryPercent() const { return m_t.batteryPercent; }
    double range() const { return m_t.rangeKm; }
    double powerKw() const { return m_t.powerKw; }
    double regenPowerKw() const { return m_t.regenPowerKw; }
    bool regenActive() const { return m_t.regenPowerKw > 1.0; }
    int regenLevel() const { return m_t.regenLevel; }
    double avgConsumption() const { return m_t.avgConsumption; }
    double instantConsumption() const { return m_t.instantConsumption; }
    double auxiliaryLoadKw() const { return m_t.auxiliaryLoadKw; }

    double odometer() const { return m_t.odometerKm; }
    double tripKm() const { return m_t.tripKm; }
    double tripEnergyKwh() const { return m_t.tripEnergyKwh; }
    double tripRegenKwh() const { return m_t.tripRegenKwh; }

    double outsideTemp() const { return m_t.outsideTempC; }
    double batteryTemp() const { return m_t.batteryTempC; }

    bool chargePortOpen() const { return m_t.chargePortOpen; }
    bool plugged() const { return m_t.plugged; }
    bool charging() const { return m_t.charging; }
    QString chargeStatus() const { return m_t.chargeStatus; }
    QString chargerType() const { return m_t.chargerType; }
    double chargerMaxKw() const { return m_t.chargerMaxKw; }
    double chargePowerKw() const { return m_t.chargePowerKw; }
    int chargeLimit() const { return m_t.chargeLimit; }
    int chargeMinutesRemaining() const { return m_t.chargeMinutesRemaining; }
    double chargeAddedKwh() const { return m_t.chargeAddedKwh; }
    double chargeAddedRange() const { return m_t.chargeAddedRangeKm; }

    bool demoDrive() const { return m_t.demoDrive; }
    double driveEnergyScale() const { return m_t.driveEnergyScale; }
    double chargeTimeScale() const { return m_t.chargeTimeScale; }

signals:
    void changed();

private:
    VehicleTelemetry m_t;
};
