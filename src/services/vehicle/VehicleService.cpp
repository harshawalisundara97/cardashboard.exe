#include "VehicleService.h"

VehicleService::VehicleService(IVehicleDataSource *dataSource, QObject *parent)
    : QObject(parent)
    , m_dataSource(dataSource)
    , m_vehicleState(new VehicleState(this))
{
    connect(m_dataSource, &IVehicleDataSource::telemetryUpdated, m_vehicleState, &VehicleState::update);
    connect(m_dataSource, &IVehicleDataSource::notice, this, &VehicleService::notice);
    connect(m_dataSource, &IVehicleDataSource::chargeSessionFinished, this, &VehicleService::chargeSessionFinished);
    connect(m_dataSource, &IVehicleDataSource::errorOccurred, this, [this](const QString &message) {
        m_errorMessage = message;
        emit errorMessageChanged();
        emit notice(message);
    });
}

VehicleState *VehicleService::vehicleState() const { return m_vehicleState; }
IVehicleDataSource *VehicleService::dataSource() const { return m_dataSource; }
bool VehicleService::isSimulated() const { return m_dataSource->isSimulated(); }
QString VehicleService::errorMessage() const { return m_errorMessage; }

void VehicleService::start() { m_dataSource->start(); }
void VehicleService::stop() { m_dataSource->stop(); }
void VehicleService::postNotice(const QString &message) { emit notice(message); }
