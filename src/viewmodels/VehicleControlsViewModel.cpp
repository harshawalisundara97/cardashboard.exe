#include "VehicleControlsViewModel.h"

#include <QTime>
#include <algorithm>

VehicleControlsViewModel::VehicleControlsViewModel(VehicleService *vehicleService, QObject *parent)
    : QObject(parent)
    , m_vehicleService(vehicleService)
{
    // Auto headlights follow vehicle motion, so re-evaluate on telemetry.
    connect(m_vehicleService->vehicleState(), &VehicleState::changed, this, [this]() {
        const bool on = headlightsOn();
        if (on != m_lastHeadlightsOn) {
            m_lastHeadlightsOn = on;
            emit changed();
        }
    });
}

bool VehicleControlsViewModel::anyOpening() const
{
    return m_doors[0] || m_doors[1] || m_doors[2] || m_doors[3] || m_frunk || m_trunk;
}

bool VehicleControlsViewModel::headlightsOn() const
{
    if (m_headlightMode == QLatin1String("On"))
        return true;
    if (m_headlightMode == QLatin1String("Off"))
        return false;
    // Auto: on while moving and after dusk.
    const int hour = QTime::currentTime().hour();
    return m_vehicleService->vehicleState()->speed() > 1.0 || hour >= 18 || hour < 7;
}

bool VehicleControlsViewModel::parkedOrNotice(const QString &what)
{
    if (m_vehicleService->vehicleState()->speed() > 1.0) {
        m_vehicleService->postNotice(tr("Stop the vehicle to open the %1").arg(what));
        return false;
    }
    return true;
}

void VehicleControlsViewModel::toggleLock()
{
    if (!m_locked && anyOpening()) {
        m_vehicleService->postNotice(tr("Close all doors, frunk and trunk to lock"));
        return;
    }
    m_locked = !m_locked;
    if (m_locked)
        m_mirrorsFolded = true;
    else
        m_mirrorsFolded = false;
    m_vehicleService->postNotice(m_locked ? tr("Vehicle locked") : tr("Vehicle unlocked"));
    emit changed();
}

void VehicleControlsViewModel::toggleDoor(int index)
{
    if (index < 0 || index > 3)
        return;
    if (!m_doors[index]) {
        if (m_locked) {
            m_vehicleService->postNotice(tr("Unlock the vehicle first"));
            return;
        }
        if (!parkedOrNotice(tr("door")))
            return;
    }
    m_doors[index] = !m_doors[index];
    emit changed();
}

void VehicleControlsViewModel::toggleFrunk()
{
    if (!m_frunk && (m_locked || !parkedOrNotice(tr("frunk")))) {
        if (m_locked)
            m_vehicleService->postNotice(tr("Unlock the vehicle first"));
        return;
    }
    m_frunk = !m_frunk;
    emit changed();
}

void VehicleControlsViewModel::toggleTrunk()
{
    if (!m_trunk && (m_locked || !parkedOrNotice(tr("trunk")))) {
        if (m_locked)
            m_vehicleService->postNotice(tr("Unlock the vehicle first"));
        return;
    }
    m_trunk = !m_trunk;
    emit changed();
}

void VehicleControlsViewModel::setWindow(int index, int percentOpen)
{
    if (index < 0 || index > 3)
        return;
    m_windows[index] = std::clamp(percentOpen, 0, 100);
    emit changed();
}

void VehicleControlsViewModel::ventWindows()
{
    std::fill(std::begin(m_windows), std::end(m_windows), 12);
    emit changed();
}

void VehicleControlsViewModel::closeWindows()
{
    std::fill(std::begin(m_windows), std::end(m_windows), 0);
    emit changed();
}
