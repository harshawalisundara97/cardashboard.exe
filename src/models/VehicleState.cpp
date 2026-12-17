#include "VehicleState.h"

VehicleState::VehicleState(QObject *parent)
    : QObject(parent)
{
}

void VehicleState::update(const VehicleTelemetry &telemetry)
{
    m_t = telemetry;
    emit changed();
}
