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
