#include "VehicleService.h"

VehicleService::VehicleService(IVehicleDataSource *dataSource, QObject *parent)
    : QObject(parent)
    , m_dataSource(dataSource)
    , m_vehicleState(new VehicleState(this))
{
    connect(m_dataSource, &IVehicleDataSource::speedChanged, m_vehicleState, &VehicleState::setSpeed);
    connect(m_dataSource, &IVehicleDataSource::rpmChanged, m_vehicleState, &VehicleState::setRpm);
    connect(m_dataSource, &IVehicleDataSource::fuelLevelChanged, m_vehicleState, &VehicleState::setFuelLevel);
    connect(m_dataSource, &IVehicleDataSource::engineTemperatureChanged, m_vehicleState, &VehicleState::setEngineTemperature);
    connect(m_dataSource, &IVehicleDataSource::batteryVoltageChanged, m_vehicleState, &VehicleState::setBatteryVoltage);
    connect(m_dataSource, &IVehicleDataSource::gearChanged, m_vehicleState, &VehicleState::setGear);
    connect(m_dataSource, &IVehicleDataSource::odometerChanged, m_vehicleState, &VehicleState::setOdometer);

    connect(m_dataSource, &IVehicleDataSource::errorOccurred, this, [this](const QString &message) {
        m_errorMessage = message;
        emit errorMessageChanged();
    });
}

VehicleState *VehicleService::vehicleState() const
{
    return m_vehicleState;
}

QString VehicleService::errorMessage() const
{
    return m_errorMessage;
}

void VehicleService::start()
{
    m_dataSource->start();
}

void VehicleService::stop()
{
    m_dataSource->stop();
}
