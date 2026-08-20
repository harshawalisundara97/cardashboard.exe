#include "VehicleState.h"

#include <QtGlobal>

VehicleState::VehicleState(QObject *parent)
    : QObject(parent)
{
}

double VehicleState::speed() const
{
    return m_speed;
}

void VehicleState::setSpeed(double kmh)
{
    if (qFuzzyCompare(m_speed + 1.0, kmh + 1.0))
        return;
    m_speed = kmh;
    emit speedChanged();
}

int VehicleState::rpm() const
{
    return m_rpm;
}

void VehicleState::setRpm(int rpm)
{
    if (m_rpm == rpm)
        return;
    m_rpm = rpm;
    emit rpmChanged();
}

double VehicleState::fuelLevel() const
{
    return m_fuelLevel;
}

void VehicleState::setFuelLevel(double percent)
{
    if (qFuzzyCompare(m_fuelLevel + 1.0, percent + 1.0))
        return;
    m_fuelLevel = percent;
    emit fuelLevelChanged();
}

double VehicleState::engineTemperature() const
{
    return m_engineTemperature;
}

void VehicleState::setEngineTemperature(double celsius)
{
    if (qFuzzyCompare(m_engineTemperature + 1.0, celsius + 1.0))
        return;
    m_engineTemperature = celsius;
    emit engineTemperatureChanged();
}

double VehicleState::batteryVoltage() const
{
    return m_batteryVoltage;
}

void VehicleState::setBatteryVoltage(double volts)
{
    if (qFuzzyCompare(m_batteryVoltage + 1.0, volts + 1.0))
        return;
    m_batteryVoltage = volts;
    emit batteryVoltageChanged();
}

QString VehicleState::gear() const
{
    return m_gear;
}

void VehicleState::setGear(const QString &gear)
{
    if (m_gear == gear)
        return;
    m_gear = gear;
    emit gearChanged();
}

double VehicleState::odometer() const
{
    return m_odometer;
}

void VehicleState::setOdometer(double kilometers)
{
    if (qFuzzyCompare(m_odometer + 1.0, kilometers + 1.0))
        return;
    m_odometer = kilometers;
    emit odometerChanged();
}
