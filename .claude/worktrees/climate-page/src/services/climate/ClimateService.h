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
