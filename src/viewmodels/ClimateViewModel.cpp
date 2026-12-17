#include "ClimateViewModel.h"

#include <algorithm>
#include <cmath>

namespace {
constexpr double kMinTemp = 16.0;
constexpr double kMaxTemp = 28.0;
}

ClimateViewModel::ClimateViewModel(VehicleService *vehicleService, QObject *parent)
    : QObject(parent)
    , m_vehicleService(vehicleService)
{
    connect(this, &ClimateViewModel::changed, this, &ClimateViewModel::pushLoad);
    m_cabinTimer.setInterval(500);
    connect(&m_cabinTimer, &QTimer::timeout, this, &ClimateViewModel::stepCabin);
    m_cabinTimer.start();
    pushLoad();
}

int ClimateViewModel::effectiveFanSpeed() const
{
    if (!m_powerOn)
        return 0;
    if (!m_autoMode)
        return m_fanSpeed;
    // AUTO: fan follows how far the cabin is from the requested temperature.
    const double gap = std::abs(m_cabinTemp - (m_driverTemp + m_passengerTemp) / 2.0);
    return std::clamp(int(std::round(1.0 + gap * 1.4)), 1, 7);
}

double ClimateViewModel::loadKw() const
{
    if (!m_powerOn)
        return 0.35;
    double kw = 0.35;                               // electronics baseline
    kw += effectiveFanSpeed() * 0.06;               // blower
    if (m_acOn)
        kw += 0.6 + std::abs(m_cabinTemp - m_driverTemp) * 0.25; // heat pump / compressor
    kw += (m_driverSeatHeat + m_passengerSeatHeat) * 0.05;
    kw += (m_driverSeatVent + m_passengerSeatVent) * 0.02;
    kw += m_frontDefrost ? 0.8 : 0.0;
    kw += m_rearDefrost ? 0.6 : 0.0;
    kw += m_steeringHeat ? 0.08 : 0.0;
    return kw;
}

void ClimateViewModel::adjustDriverTemp(double delta)
{
    m_driverTemp = std::clamp(m_driverTemp + delta, kMinTemp, kMaxTemp);
    if (m_syncZones)
        m_passengerTemp = m_driverTemp;
    emit changed();
}

void ClimateViewModel::adjustPassengerTemp(double delta)
{
    m_passengerTemp = std::clamp(m_passengerTemp + delta, kMinTemp, kMaxTemp);
    m_syncZones = false;
    emit changed();
}

void ClimateViewModel::cycleSeatHeat(bool driver)
{
    int &level = driver ? m_driverSeatHeat : m_passengerSeatHeat;
    level = (level + 1) % 4;
    if (level > 0)
        (driver ? m_driverSeatVent : m_passengerSeatVent) = 0;
    emit changed();
}

void ClimateViewModel::cycleSeatVent(bool driver)
{
    int &level = driver ? m_driverSeatVent : m_passengerSeatVent;
    level = (level + 1) % 4;
    if (level > 0)
        (driver ? m_driverSeatHeat : m_passengerSeatHeat) = 0;
    emit changed();
}

void ClimateViewModel::stepCabin()
{
    const double outside = m_vehicleService->vehicleState()->outsideTemp();
    const double target = (m_driverTemp + m_passengerTemp) / 2.0;
    double next = m_cabinTemp;
    if (m_powerOn && (m_acOn || m_autoMode)) {
        const double rate = 0.004 + effectiveFanSpeed() * 0.006;
        next += (target - next) * rate;
    } else {
        next += (outside + 3.0 - next) * 0.003; // drift toward ambient (+solar gain)
    }
    if (std::abs(next - m_cabinTemp) > 0.0005) {
        const int fanBefore = effectiveFanSpeed();
        m_cabinTemp = next;
        emit cabinTempChanged();
        if (fanBefore != effectiveFanSpeed())
            emit changed();
    }
}

void ClimateViewModel::pushLoad()
{
    m_vehicleService->dataSource()->setAuxiliaryLoad(loadKw());
}
