#pragma once

#include <QObject>
#include <QString>

class IVehicleDataSource : public QObject
{
    Q_OBJECT

public:
    explicit IVehicleDataSource(QObject *parent = nullptr) : QObject(parent) {}
    ~IVehicleDataSource() override = default;

    virtual void start() = 0;
    virtual void stop() = 0;
    virtual bool isRunning() const = 0;

signals:
    void speedChanged(double speedKmh);
    void rpmChanged(int rpm);
    void fuelLevelChanged(double percent);
    void engineTemperatureChanged(double celsius);
    void batteryVoltageChanged(double volts);
    void gearChanged(const QString &gear);
    void odometerChanged(double kilometers);
    void errorOccurred(const QString &message);
};
