#include "DashboardViewModel.h"

namespace {
constexpr double kLowFuelThreshold = 15.0;
constexpr double kHighTempThreshold = 115.0;
constexpr double kLowBatteryThreshold = 11.8;
}

DashboardViewModel::DashboardViewModel(VehicleService *vehicleService, QObject *parent)
    : QObject(parent)
    , m_vehicleService(vehicleService)
{
    VehicleState *state = m_vehicleService->vehicleState();

    connect(state, &VehicleState::speedChanged, this, &DashboardViewModel::speedChanged);
    connect(state, &VehicleState::rpmChanged, this, &DashboardViewModel::rpmChanged);
    connect(state, &VehicleState::gearChanged, this, &DashboardViewModel::gearChanged);
    connect(state, &VehicleState::odometerChanged, this, &DashboardViewModel::odometerChanged);

    connect(state, &VehicleState::fuelLevelChanged, this, [this]() {
        emit fuelLevelChanged();
        updateWarnings();
    });
    connect(state, &VehicleState::engineTemperatureChanged, this, [this]() {
        emit engineTemperatureChanged();
        updateWarnings();
    });
    connect(state, &VehicleState::batteryVoltageChanged, this, [this]() {
        emit batteryVoltageChanged();
        updateWarnings();
    });
}

double DashboardViewModel::speed() const
{
    return m_vehicleService->vehicleState()->speed();
}

int DashboardViewModel::rpm() const
{
    return m_vehicleService->vehicleState()->rpm();
}

double DashboardViewModel::fuelLevel() const
{
    return m_vehicleService->vehicleState()->fuelLevel();
}

double DashboardViewModel::engineTemperature() const
{
    return m_vehicleService->vehicleState()->engineTemperature();
}

double DashboardViewModel::batteryVoltage() const
{
    return m_vehicleService->vehicleState()->batteryVoltage();
}

QString DashboardViewModel::gear() const
{
    return m_vehicleService->vehicleState()->gear();
}

double DashboardViewModel::odometer() const
{
    return m_vehicleService->vehicleState()->odometer();
}

bool DashboardViewModel::lowFuelWarning() const
{
    return m_lowFuelWarning;
}

bool DashboardViewModel::highTempWarning() const
{
    return m_highTempWarning;
}

bool DashboardViewModel::lowBatteryWarning() const
{
    return m_lowBatteryWarning;
}

void DashboardViewModel::updateWarnings()
{
    VehicleState *state = m_vehicleService->vehicleState();

    const bool lowFuel = state->fuelLevel() <= kLowFuelThreshold;
    if (lowFuel != m_lowFuelWarning) {
        m_lowFuelWarning = lowFuel;
        emit lowFuelWarningChanged();
    }

    const bool highTemp = state->engineTemperature() >= kHighTempThreshold;
    if (highTemp != m_highTempWarning) {
        m_highTempWarning = highTemp;
        emit highTempWarningChanged();
    }

    const bool lowBattery = state->batteryVoltage() <= kLowBatteryThreshold;
    if (lowBattery != m_lowBatteryWarning) {
        m_lowBatteryWarning = lowBattery;
        emit lowBatteryWarningChanged();
    }
}
