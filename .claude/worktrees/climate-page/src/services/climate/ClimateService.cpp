#include "ClimateService.h"

#include <QStringList>
#include <QtGlobal>

namespace {
constexpr double kMinTemp = 16.0;
constexpr double kMaxTemp = 30.0;
constexpr int kMinFanSpeed = 0;
constexpr int kMaxFanSpeed = 7;
}

ClimateService::ClimateService(ClimateController *controller, QObject *parent)
    : QObject(parent)
    , m_controller(controller)
{
}

ClimateController *ClimateService::controller() const
{
    return m_controller;
}

QString ClimateService::errorMessage() const
{
    return m_errorMessage;
}

void ClimateService::setDriverTemp(double celsius)
{
    m_controller->setDriverTemp(qBound(kMinTemp, celsius, kMaxTemp));
}

void ClimateService::setPassengerTemp(double celsius)
{
    m_controller->setPassengerTemp(qBound(kMinTemp, celsius, kMaxTemp));
}

void ClimateService::setFanSpeed(int speed)
{
    m_controller->setFanSpeed(qBound(kMinFanSpeed, speed, kMaxFanSpeed));
}

void ClimateService::setAcOn(bool on)
{
    m_controller->setAcOn(on);
}

void ClimateService::setAutoMode(bool on)
{
    m_controller->setAutoMode(on);
}

void ClimateService::setRecirculationOn(bool on)
{
    m_controller->setRecirculationOn(on);
}

void ClimateService::setAirDirection(const QString &direction)
{
    static const QStringList validDirections = { QStringLiteral("face"), QStringLiteral("feet"), QStringLiteral("both") };
    if (validDirections.contains(direction))
        m_controller->setAirDirection(direction);
}
