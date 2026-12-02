#include "VehicleSimulator.h"

#include <QRandomGenerator>
#include <QtGlobal>
#include <QtMath>

namespace {
constexpr int kTickIntervalMs = 100;
constexpr double kTickSeconds = kTickIntervalMs / 1000.0;
constexpr double kMaxSpeedKmh = 200.0;
constexpr double kAccelKmhPerSec = 12.0;
constexpr double kBrakeKmhPerSec = 18.0;
constexpr int kIdleRpm = 800;
constexpr int kRedlineRpm = 6500;
constexpr double kOperatingTemp = 90.0;
}

VehicleSimulator::VehicleSimulator(QObject *parent)
    : IVehicleDataSource(parent)
{
    m_timer.setInterval(kTickIntervalMs);
    connect(&m_timer, &QTimer::timeout, this, &VehicleSimulator::tick);
}

void VehicleSimulator::start()
{
    if (m_timer.isActive())
        return;

    m_phase = Phase::Idle;
    m_phaseTicksRemaining = 0;
    m_timer.start();
}

void VehicleSimulator::stop()
{
    m_timer.stop();
}

bool VehicleSimulator::isRunning() const
{
    return m_timer.isActive();
}

void VehicleSimulator::advancePhaseIfNeeded()
{
    if (m_phaseTicksRemaining > 0) {
        --m_phaseTicksRemaining;
        return;
    }

    auto *rng = QRandomGenerator::global();

    switch (m_phase) {
    case Phase::Idle:
        m_phase = Phase::Accelerating;
        m_targetSpeed = 20.0 + rng->bounded(100);
        m_phaseTicksRemaining = 30 + rng->bounded(50);
        break;
    case Phase::Accelerating:
        m_phase = Phase::Cruising;
        m_phaseTicksRemaining = 50 + rng->bounded(150);
        break;
    case Phase::Cruising:
        m_phase = Phase::Braking;
        m_targetSpeed = rng->bounded(2) == 0 ? 0.0 : 5.0 + rng->bounded(30);
        m_phaseTicksRemaining = 30 + rng->bounded(60);
        break;
    case Phase::Braking:
        m_phase = Phase::Idle;
        m_targetSpeed = 0.0;
        m_phaseTicksRemaining = 20 + rng->bounded(60);
        break;
    }
}

QString VehicleSimulator::gearForSpeed(double speedKmh) const
{
    if (speedKmh < 0.5)
        return QStringLiteral("P");
    if (speedKmh < 20.0)
        return QStringLiteral("1");
    if (speedKmh < 40.0)
        return QStringLiteral("2");
    if (speedKmh < 65.0)
        return QStringLiteral("3");
    if (speedKmh < 95.0)
        return QStringLiteral("4");
    if (speedKmh < 130.0)
        return QStringLiteral("5");
    return QStringLiteral("6");
}

int VehicleSimulator::rpmForSpeedAndGear(double speedKmh, const QString &gear) const
{
    if (gear == QStringLiteral("P"))
        return kIdleRpm;

    const int gearNumber = gear.toInt();
    const double gearSpan = kMaxSpeedKmh / 6.0;
    const double speedWithinGear = speedKmh - gearSpan * (gearNumber - 1);
    const double ratio = qBound(0.0, speedWithinGear / gearSpan, 1.0);
    return kIdleRpm + static_cast<int>(ratio * (kRedlineRpm - kIdleRpm));
}

void VehicleSimulator::tick()
{
    advancePhaseIfNeeded();

    const double maxDelta = (m_phase == Phase::Braking ? kBrakeKmhPerSec : kAccelKmhPerSec) * kTickSeconds;
    const double diff = m_targetSpeed - m_speed;
    if (qAbs(diff) <= maxDelta)
        m_speed = m_targetSpeed;
    else
        m_speed += (diff > 0 ? maxDelta : -maxDelta);
    m_speed = qBound(0.0, m_speed, kMaxSpeedKmh);

    m_gear = gearForSpeed(m_speed);
    m_rpm = rpmForSpeedAndGear(m_speed, m_gear);

    const double fuelBurnPerSecond = 0.0006 + (m_speed / kMaxSpeedKmh) * 0.0025;
    m_fuelLevel = qMax(0.0, m_fuelLevel - fuelBurnPerSecond * kTickSeconds);

    const double tempTarget = m_speed > 0.5 ? kOperatingTemp : kOperatingTemp * 0.6;
    m_engineTemperature += (tempTarget - m_engineTemperature) * 0.01;

    const double voltageTarget = m_speed > 0.5 ? 14.2 : 12.6;
    m_batteryVoltage += (voltageTarget - m_batteryVoltage) * 0.02;
    m_batteryVoltage += (QRandomGenerator::global()->bounded(21) - 10) / 1000.0;

    m_odometer += m_speed * (kTickSeconds / 3600.0);

    emit speedChanged(m_speed);
    emit rpmChanged(m_rpm);
    emit fuelLevelChanged(m_fuelLevel);
    emit engineTemperatureChanged(m_engineTemperature);
    emit batteryVoltageChanged(m_batteryVoltage);
    emit gearChanged(m_gear);
    emit odometerChanged(m_odometer);
}
