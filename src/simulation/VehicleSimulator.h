#pragma once

#include "IVehicleDataSource.h"

#include <QTimer>

class VehicleSimulator : public IVehicleDataSource
{
    Q_OBJECT

public:
    explicit VehicleSimulator(QObject *parent = nullptr);

    void start() override;
    void stop() override;
    bool isRunning() const override;

private:
    enum class Phase {
        Accelerating,
        Cruising,
        Braking,
        Idle
    };

    void tick();
    void advancePhaseIfNeeded();
    QString gearForSpeed(double speedKmh) const;
    int rpmForSpeedAndGear(double speedKmh, const QString &gear) const;

    QTimer m_timer;
    Phase m_phase = Phase::Idle;
    int m_phaseTicksRemaining = 0;

    double m_speed = 0.0;
    double m_targetSpeed = 0.0;
    int m_rpm = 800;
    double m_fuelLevel = 100.0;
    double m_engineTemperature = 20.0;
    double m_batteryVoltage = 12.6;
    QString m_gear = QStringLiteral("P");
    double m_odometer = 0.0;
};
