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
