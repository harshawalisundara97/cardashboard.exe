#include "SettingsViewModel.h"

#include <QtGlobal>

SettingsViewModel::SettingsViewModel(VehicleService *vehicleService, QObject *parent)
    : QObject(parent)
    , m_vehicleService(vehicleService)
{
    // Scales live in the data source; re-notify when it reports new values.
    connect(m_vehicleService->vehicleState(), &VehicleState::changed, this, [this]() {
        const auto &t = m_vehicleService->vehicleState()->telemetry();
        if (t.driveEnergyScale != m_lastDriveScale || t.chargeTimeScale != m_lastChargeScale) {
            m_lastDriveScale = t.driveEnergyScale;
            m_lastChargeScale = t.chargeTimeScale;
            emit changed();
        }
    });
}

double SettingsViewModel::driveEnergyScale() const { return m_vehicleService->vehicleState()->driveEnergyScale(); }
double SettingsViewModel::chargeTimeScale() const { return m_vehicleService->vehicleState()->chargeTimeScale(); }

void SettingsViewModel::setDriveEnergyScale(double scale)
{
    m_vehicleService->dataSource()->setTimeScales(scale, chargeTimeScale());
}

void SettingsViewModel::setChargeTimeScale(double scale)
{
    m_vehicleService->dataSource()->setTimeScales(driveEnergyScale(), scale);
}

QString SettingsViewModel::qtVersion() const { return QString::fromLatin1(qVersion()); }

QString SettingsViewModel::dataSourceName() const
{
    return m_vehicleService->isSimulated() ? tr("Simulated vehicle (no hardware connected)") : tr("Vehicle bus");
}

void SettingsViewModel::checkForUpdates()
{
    m_vehicleService->postNotice(tr("Software %1 is up to date (simulated check)").arg(softwareVersion()));
}
