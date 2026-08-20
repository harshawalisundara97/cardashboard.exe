#pragma once

#include <QObject>
#include <QString>

class VehicleState : public QObject
{
    Q_OBJECT

    Q_PROPERTY(double speed READ speed WRITE setSpeed NOTIFY speedChanged)
    Q_PROPERTY(int rpm READ rpm WRITE setRpm NOTIFY rpmChanged)
    Q_PROPERTY(double fuelLevel READ fuelLevel WRITE setFuelLevel NOTIFY fuelLevelChanged)
    Q_PROPERTY(double engineTemperature READ engineTemperature WRITE setEngineTemperature NOTIFY engineTemperatureChanged)
    Q_PROPERTY(double batteryVoltage READ batteryVoltage WRITE setBatteryVoltage NOTIFY batteryVoltageChanged)
    Q_PROPERTY(QString gear READ gear WRITE setGear NOTIFY gearChanged)
    Q_PROPERTY(double odometer READ odometer WRITE setOdometer NOTIFY odometerChanged)

public:
    explicit VehicleState(QObject *parent = nullptr);

    double speed() const;
    void setSpeed(double kmh);

    int rpm() const;
    void setRpm(int rpm);

    double fuelLevel() const;
    void setFuelLevel(double percent);

    double engineTemperature() const;
    void setEngineTemperature(double celsius);

    double batteryVoltage() const;
    void setBatteryVoltage(double volts);

    QString gear() const;
    void setGear(const QString &gear);

    double odometer() const;
    void setOdometer(double kilometers);

signals:
    void speedChanged();
    void rpmChanged();
    void fuelLevelChanged();
    void engineTemperatureChanged();
    void batteryVoltageChanged();
    void gearChanged();
    void odometerChanged();

private:
    double m_speed = 0.0;
    int m_rpm = 0;
    double m_fuelLevel = 100.0;
    double m_engineTemperature = 20.0;
    double m_batteryVoltage = 12.6;
    QString m_gear = QStringLiteral("P");
    double m_odometer = 0.0;
};
