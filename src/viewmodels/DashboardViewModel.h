#pragma once

#include "../services/vehicle/VehicleService.h"

#include <QObject>
#include <QString>

class DashboardViewModel : public QObject
{
    Q_OBJECT

    Q_PROPERTY(double speed READ speed NOTIFY speedChanged)
    Q_PROPERTY(int rpm READ rpm NOTIFY rpmChanged)
    Q_PROPERTY(double fuelLevel READ fuelLevel NOTIFY fuelLevelChanged)
    Q_PROPERTY(double engineTemperature READ engineTemperature NOTIFY engineTemperatureChanged)
    Q_PROPERTY(double batteryVoltage READ batteryVoltage NOTIFY batteryVoltageChanged)
    Q_PROPERTY(QString gear READ gear NOTIFY gearChanged)
    Q_PROPERTY(double odometer READ odometer NOTIFY odometerChanged)

    Q_PROPERTY(bool lowFuelWarning READ lowFuelWarning NOTIFY lowFuelWarningChanged)
    Q_PROPERTY(bool highTempWarning READ highTempWarning NOTIFY highTempWarningChanged)
    Q_PROPERTY(bool lowBatteryWarning READ lowBatteryWarning NOTIFY lowBatteryWarningChanged)

public:
    explicit DashboardViewModel(VehicleService *vehicleService, QObject *parent = nullptr);

    double speed() const;
    int rpm() const;
    double fuelLevel() const;
    double engineTemperature() const;
    double batteryVoltage() const;
    QString gear() const;
    double odometer() const;

    bool lowFuelWarning() const;
    bool highTempWarning() const;
    bool lowBatteryWarning() const;

signals:
    void speedChanged();
    void rpmChanged();
    void fuelLevelChanged();
    void engineTemperatureChanged();
    void batteryVoltageChanged();
    void gearChanged();
    void odometerChanged();

    void lowFuelWarningChanged();
    void highTempWarningChanged();
    void lowBatteryWarningChanged();

private:
    void updateWarnings();

    VehicleService *m_vehicleService;

    bool m_lowFuelWarning = false;
    bool m_highTempWarning = false;
    bool m_lowBatteryWarning = false;
};
