#include "DashboardViewModel.h"

namespace {
constexpr double kLowBatteryPercent = 20.0;
constexpr double kCriticalBatteryPercent = 8.0;
constexpr double kHighBatteryTempC = 45.0;
}

DashboardViewModel::DashboardViewModel(VehicleService *vehicleService, QObject *parent)
    : QObject(parent)
    , m_vehicleService(vehicleService)
{
    connect(m_vehicleService->vehicleState(), &VehicleState::changed, this, &DashboardViewModel::updateWarnings);
    connect(m_vehicleService, &VehicleService::notice, this, [this](const QString &message) {
        m_lastNotice = message;
        emit noticePosted(message);
    });

    // Rolling one-minute power trace (1 sample per second) for the energy charts.
    for (int i = 0; i < 60; ++i)
        m_powerHistory.append(0.0);
    m_sampleTimer.setInterval(1000);
    connect(&m_sampleTimer, &QTimer::timeout, this, [this]() {
        m_powerHistory.removeFirst();
        m_powerHistory.append(m_vehicleService->vehicleState()->powerKw());
        emit powerHistoryChanged();
    });
    m_sampleTimer.start();
}

VehicleState *DashboardViewModel::vehicle() const { return m_vehicleService->vehicleState(); }
bool DashboardViewModel::simulated() const { return m_vehicleService->isSimulated(); }

void DashboardViewModel::setThrottle(double amount) { m_vehicleService->dataSource()->setThrottle(amount); }
void DashboardViewModel::setBrake(double amount) { m_vehicleService->dataSource()->setBrake(amount); }
void DashboardViewModel::selectGear(const QString &gear) { m_vehicleService->dataSource()->selectGear(gear); }
void DashboardViewModel::setDriveMode(const QString &mode) { m_vehicleService->dataSource()->setDriveMode(mode); }
void DashboardViewModel::setRegenLevel(int level) { m_vehicleService->dataSource()->setRegenLevel(level); }
void DashboardViewModel::setDemoDrive(bool enabled) { m_vehicleService->dataSource()->setDemoDrive(enabled); }

void DashboardViewModel::updateWarnings()
{
    const VehicleState *state = m_vehicleService->vehicleState();
    const bool low = state->batteryPercent() < kLowBatteryPercent;
    const bool critical = state->batteryPercent() < kCriticalBatteryPercent;
    const bool hot = state->batteryTemp() > kHighBatteryTempC;
    if (low == m_lowBattery && critical == m_criticalBattery && hot == m_batteryTemp)
        return;
    m_lowBattery = low;
    m_criticalBattery = critical;
    m_batteryTemp = hot;
    emit warningsChanged();
}

double DashboardViewModel::rangeForMode(const QString &mode) const
{
    const VehicleState *s = m_vehicleService->vehicleState();
    const double neutral = s->avgConsumption() / consumptionFactorForMode(s->driveMode());
    return s->batteryEnergyKwh() / (neutral * consumptionFactorForMode(mode) / 100.0);
}
