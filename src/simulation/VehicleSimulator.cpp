#include "VehicleSimulator.h"

#include <QRandomGenerator>
#include <QtMath>
#include <algorithm>

namespace {
constexpr int kTickMs = 50;
constexpr double kMassKg = 2150.0;
constexpr double kGravity = 9.81;
constexpr double kRollingCoeff = 0.010;
constexpr double kDragArea = 0.58;   // Cd * A
constexpr double kAirDensity = 1.2;
constexpr double kDriveEfficiency = 0.90;
constexpr double kRegenEfficiency = 0.70;
constexpr double kMaxBrakeForceN = 14000.0;
constexpr double kReverseLimitKmh = 20.0;

// One-pedal coast regen force and regen power cap per level (Off, Low, Standard, High)
constexpr double kCoastRegenN[] = { 0.0, 900.0, 1800.0, 2800.0 };
constexpr double kRegenCapKw[] = { 0.0, 60.0, 100.0, 150.0 };

double clamp01(double v) { return std::clamp(v, 0.0, 1.0); }
double approach(double current, double target, double maxStep)
{
    if (current < target)
        return std::min(current + maxStep, target);
    return std::max(current - maxStep, target);
}
double randomBetween(double lo, double hi)
{
    return lo + QRandomGenerator::global()->generateDouble() * (hi - lo);
}
}

VehicleSimulator::VehicleSimulator(QObject *parent)
    : IVehicleDataSource(parent)
{
    m_timer.setInterval(kTickMs);
    m_timer.setTimerType(Qt::PreciseTimer);
    connect(&m_timer, &QTimer::timeout, this, &VehicleSimulator::tick);
    const ModeProfile p = profile();
    m_t.maxPowerKw = p.maxPowerKw;
    m_t.topSpeedKmh = p.topSpeedKmh;
    updateDerived();
}

void VehicleSimulator::start()
{
    m_clock.start();
    m_timer.start();
    emit telemetryUpdated(m_t);
}

void VehicleSimulator::stop() { m_timer.stop(); }
bool VehicleSimulator::isRunning() const { return m_timer.isActive(); }

VehicleSimulator::ModeProfile VehicleSimulator::profile() const
{
    if (m_t.driveMode == QLatin1String("Eco"))
        return { 130.0, 4200.0, 150.0, consumptionFactorForMode(m_t.driveMode), 1.2 };
    if (m_t.driveMode == QLatin1String("Sport"))
        return { 340.0, 9000.0, 220.0, consumptionFactorForMode(m_t.driveMode), 3.0 };
    if (m_t.driveMode == QLatin1String("Performance"))
        return { 480.0, 12500.0, 250.0, consumptionFactorForMode(m_t.driveMode), 5.0 };
    return { 220.0, 6500.0, 190.0, consumptionFactorForMode(m_t.driveMode), 2.0 }; // Comfort
}

void VehicleSimulator::manualInput()
{
    if (m_t.demoDrive) {
        m_t.demoDrive = false;
        emit notice(tr("Manual control — demo drive paused"));
    }
}

void VehicleSimulator::setThrottle(double amount)
{
    if (amount > 0.0)
        manualInput();
    m_targetThrottle = clamp01(amount);
    if (m_targetThrottle > 0.0 && (m_t.gear == QLatin1String("P") || m_t.gear == QLatin1String("N")))
        emit notice(tr("Select D or R to drive"));
}

void VehicleSimulator::setBrake(double amount)
{
    if (amount > 0.0)
        manualInput();
    m_targetBrake = clamp01(amount);
}

void VehicleSimulator::selectGear(const QString &gear)
{
    static const QStringList valid = { QStringLiteral("P"), QStringLiteral("R"), QStringLiteral("N"), QStringLiteral("D") };
    if (!valid.contains(gear) || gear == m_t.gear)
        return;
    if (m_t.plugged && gear != QLatin1String("P")) {
        emit notice(tr("Unplug the charging cable before driving"));
        return;
    }
    const bool directionChange = (gear == QLatin1String("R") && m_t.gear == QLatin1String("D"))
                                 || (gear == QLatin1String("D") && m_t.gear == QLatin1String("R"));
    if ((gear == QLatin1String("P") || directionChange) && m_t.speedKmh > 3.0) {
        emit notice(tr("Bring the vehicle to a stop to select %1").arg(gear));
        return;
    }
    m_t.gear = gear;
    if (gear == QLatin1String("P"))
        m_velocity = 0.0;
    emit telemetryUpdated(m_t);
}

void VehicleSimulator::setDriveMode(const QString &mode)
{
    static const QStringList valid = { QStringLiteral("Eco"), QStringLiteral("Comfort"),
                                       QStringLiteral("Sport"), QStringLiteral("Performance") };
    if (!valid.contains(mode) || mode == m_t.driveMode)
        return;
    m_t.driveMode = mode;
    const ModeProfile p = profile();
    m_t.maxPowerKw = p.maxPowerKw;
    m_t.topSpeedKmh = p.topSpeedKmh;
    updateDerived();
    emit telemetryUpdated(m_t);
}

void VehicleSimulator::setRegenLevel(int level)
{
    m_t.regenLevel = std::clamp(level, 0, 3);
    emit telemetryUpdated(m_t);
}

void VehicleSimulator::setDemoDrive(bool enabled)
{
    if (enabled == m_t.demoDrive)
        return;
    if (enabled && m_t.plugged) {
        emit notice(tr("Unplug the charging cable to start the demo drive"));
        return;
    }
    m_t.demoDrive = enabled;
    m_targetThrottle = 0.0;
    m_targetBrake = 0.0;
    m_demoPhase = DemoPhase::Waiting;
    m_demoTimer = 0.8;
    emit telemetryUpdated(m_t);
}

void VehicleSimulator::setAuxiliaryLoad(double kw)
{
    m_t.auxiliaryLoadKw = std::max(0.0, kw);
}

void VehicleSimulator::setChargePortOpen(bool open)
{
    if (!open && m_t.plugged) {
        emit notice(tr("Unplug the cable before closing the charge port"));
        return;
    }
    m_t.chargePortOpen = open;
    emit telemetryUpdated(m_t);
}

void VehicleSimulator::setPlugged(bool plugged)
{
    if (plugged == m_t.plugged)
        return;
    if (plugged) {
        if (m_t.speedKmh > 0.5 || m_t.gear != QLatin1String("P")) {
            emit notice(tr("Shift to P before connecting a charger"));
            return;
        }
        if (m_t.demoDrive)
            m_t.demoDrive = false;
        m_targetThrottle = 0.0;
        m_t.chargePortOpen = true;
        m_t.plugged = true;
        m_t.chargeStatus = QStringLiteral("Connected");
    } else {
        if (m_t.charging)
            finishChargeSession(QStringLiteral("Stopped"));
        m_t.plugged = false;
        m_t.charging = false;
        m_t.chargePowerKw = 0.0;
        m_t.chargeStatus = QStringLiteral("Disconnected");
    }
    updateDerived();
    emit telemetryUpdated(m_t);
}

void VehicleSimulator::setChargerType(const QString &type)
{
    if (m_t.charging) {
        emit notice(tr("Stop charging before switching charger"));
        return;
    }
    if (type == QLatin1String("Home AC"))
        m_t.chargerMaxKw = 11.0;
    else if (type == QLatin1String("Ultra-Fast DC"))
        m_t.chargerMaxKw = 270.0;
    else
        m_t.chargerMaxKw = 150.0;
    m_t.chargerType = type;
    updateDerived();
    emit telemetryUpdated(m_t);
}

void VehicleSimulator::startCharging()
{
    if (!m_t.plugged) {
        emit notice(tr("Connect the charging cable first"));
        return;
    }
    if (m_t.batteryPercent >= m_t.chargeLimit - 0.2) {
        emit notice(tr("Battery already at the %1% charge limit").arg(m_t.chargeLimit));
        return;
    }
    m_t.charging = true;
    m_t.chargeStatus = QStringLiteral("Charging");
    m_t.chargeAddedKwh = 0.0;
    m_t.chargeAddedRangeKm = 0.0;
    m_sessionStartPercent = m_t.batteryPercent;
    m_sessionSimMinutes = 0.0;
    updateDerived();
    emit telemetryUpdated(m_t);
}

void VehicleSimulator::stopCharging()
{
    if (!m_t.charging)
        return;
    finishChargeSession(QStringLiteral("Stopped"));
    emit telemetryUpdated(m_t);
}

void VehicleSimulator::setChargeLimit(int percent)
{
    m_t.chargeLimit = std::clamp(percent, 50, 100);
    updateDerived();
    emit telemetryUpdated(m_t);
}

void VehicleSimulator::setTimeScales(double driveEnergyScale, double chargeTimeScale)
{
    m_t.driveEnergyScale = std::clamp(driveEnergyScale, 1.0, 20.0);
    m_t.chargeTimeScale = std::clamp(chargeTimeScale, 1.0, 120.0);
    emit telemetryUpdated(m_t);
}

void VehicleSimulator::tick()
{
    const double dt = kTickMs / 1000.0;
    m_simSeconds += dt;
    if (m_t.demoDrive)
        stepDemo(dt);
    stepDynamics(dt);
    stepCharging(dt);
    stepEnvironment(dt);
    updateDerived();
    emit telemetryUpdated(m_t);
}

void VehicleSimulator::stepDemo(double dt)
{
    m_demoTimer -= dt;
    const double speed = m_t.speedKmh;
    switch (m_demoPhase) {
    case DemoPhase::Waiting:
        m_targetThrottle = 0.0;
        m_targetBrake = 0.0;
        if (m_demoTimer <= 0.0) {
            if (m_t.gear != QLatin1String("D"))
                m_t.gear = QStringLiteral("D");
            m_demoTargetKmh = randomBetween(45.0, std::min(125.0, m_t.topSpeedKmh));
            m_demoPhase = DemoPhase::Accelerating;
        }
        break;
    case DemoPhase::Accelerating:
        m_targetBrake = 0.0;
        m_targetThrottle = speed < m_demoTargetKmh * 0.6 ? 0.62 : 0.38;
        if (speed >= m_demoTargetKmh) {
            m_demoPhase = DemoPhase::Cruising;
            m_demoTimer = randomBetween(7.0, 14.0);
        }
        break;
    case DemoPhase::Cruising: {
        // Gentle proportional speed hold with a little natural wander.
        const double wander = 2.5 * qSin(m_simSeconds * 0.35);
        const double error = (m_demoTargetKmh + wander) - speed;
        m_targetThrottle = std::clamp(0.12 + error * 0.04, 0.0, 0.5);
        m_targetBrake = 0.0;
        if (m_demoTimer <= 0.0) {
            const bool fullStop = QRandomGenerator::global()->bounded(3) == 0;
            m_demoTargetKmh = fullStop ? 0.0 : randomBetween(25.0, std::max(30.0, speed - 15.0));
            m_demoPhase = DemoPhase::Braking;
        }
        break;
    }
    case DemoPhase::Braking:
        m_targetThrottle = 0.0;
        m_targetBrake = speed > m_demoTargetKmh + 15.0 ? 0.18 : 0.06;
        if (speed <= m_demoTargetKmh + 1.0) {
            if (m_demoTargetKmh < 1.0) {
                m_demoPhase = DemoPhase::Stopped;
                m_demoTimer = randomBetween(3.0, 5.0);
            } else {
                m_demoTargetKmh = randomBetween(speed + 15.0, std::min(130.0, m_t.topSpeedKmh));
                m_demoPhase = DemoPhase::Accelerating;
            }
        }
        break;
    case DemoPhase::Stopped:
        m_targetThrottle = 0.0;
        m_targetBrake = 0.3;
        if (m_demoTimer <= 0.0) {
            m_demoTargetKmh = randomBetween(40.0, std::min(120.0, m_t.topSpeedKmh));
            m_demoPhase = DemoPhase::Accelerating;
        }
        break;
    }
}

void VehicleSimulator::stepDynamics(double dt)
{
    const ModeProfile p = profile();
    const bool forward = m_t.gear == QLatin1String("D");
    const bool reverse = m_t.gear == QLatin1String("R");
    const bool canDrive = (forward || reverse) && !m_t.plugged && m_t.batteryEnergyKwh > 0.05;

    m_t.throttle = approach(m_t.throttle, canDrive ? m_targetThrottle : 0.0, p.throttleResponse * dt);
    m_t.brake = approach(m_t.brake, m_targetBrake, 4.0 * dt);

    if (m_t.gear == QLatin1String("P")) {
        m_velocity = 0.0;
        m_t.regenPowerKw = 0.0;
        m_t.powerKw = m_t.auxiliaryLoadKw;
        m_t.speedKmh = 0.0;
        m_t.instantConsumption = 0.0;
        if (!m_t.charging)
            m_t.batteryEnergyKwh = std::max(0.0, m_t.batteryEnergyKwh - m_t.auxiliaryLoadKw * dt / 3600.0);
        return;
    }

    const double v = m_velocity;
    const double topSpeed = (reverse ? kReverseLimitKmh : p.topSpeedKmh) / 3.6;

    double driveForce = 0.0;
    if (canDrive && v < topSpeed) {
        const double powerLimited = p.maxPowerKw * 1000.0 / std::max(v, 1.5);
        driveForce = m_t.throttle * std::min(p.maxForceN, powerLimited);
    }

    const double resist = v > 0.01 ? (kRollingCoeff * kMassKg * kGravity + 0.5 * kAirDensity * kDragArea * v * v) : 0.0;

    // Regeneration: one-pedal coast regen plus blended brake regen, capped by level.
    double regenForce = 0.0;
    double frictionForce = 0.0;
    if (v > 0.5) {
        const double coast = (m_t.throttle < 0.03 && canDrive) ? kCoastRegenN[m_t.regenLevel] * std::min(1.0, v / 4.0) : 0.0;
        const double brakeDemand = m_t.brake * kMaxBrakeForceN;
        const double regenCapForce = kRegenCapKw[m_t.regenLevel] * 1000.0 / v;
        regenForce = std::min(coast + brakeDemand, regenCapForce);
        frictionForce = (coast + brakeDemand) - regenForce;
    } else {
        frictionForce = m_t.brake * kMaxBrakeForceN;
    }

    const double accel = (driveForce - resist - regenForce - frictionForce) / kMassKg;
    m_velocity = std::max(0.0, v + accel * dt);
    if (m_velocity < 0.05 && driveForce <= 0.0)
        m_velocity = 0.0;

    const double driveKw = driveForce * m_velocity / 1000.0 / kDriveEfficiency * p.consumptionFactor;
    const double regenKw = regenForce * m_velocity / 1000.0 * kRegenEfficiency;
    m_t.regenPowerKw = regenKw;
    m_t.powerKw = driveKw - regenKw + m_t.auxiliaryLoadKw;

    const double scale = m_t.driveEnergyScale;
    const double energyDelta = m_t.powerKw * dt / 3600.0 * scale;
    m_t.batteryEnergyKwh = std::clamp(m_t.batteryEnergyKwh - energyDelta, 0.0, m_t.batteryCapacityKwh);

    const double distanceKm = m_velocity * dt / 1000.0;
    m_t.speedKmh = m_velocity * 3.6;
    m_t.odometerKm += distanceKm;
    m_t.tripKm += distanceKm;
    m_t.tripEnergyKwh += energyDelta;
    m_t.tripRegenKwh += regenKw * dt / 3600.0 * scale;

    if (m_t.speedKmh > 5.0) {
        m_t.instantConsumption = std::clamp(m_t.powerKw * scale / m_t.speedKmh * 100.0, -60.0, 80.0);
        // Distance-weighted moving average of the mode-neutral consumption.
        const double neutral = m_t.instantConsumption / p.consumptionFactor;
        const double weight = std::min(1.0, distanceKm / 8.0);
        m_baseConsumption = std::clamp(m_baseConsumption + (neutral - m_baseConsumption) * weight, 11.0, 32.0);
    } else {
        m_t.instantConsumption = 0.0;
    }
}

double VehicleSimulator::chargeCurveKw(double percent) const
{
    const double max = m_t.chargerMaxKw;
    if (max <= 22.0) // AC: flat until the top, then a short taper
        return percent < 92.0 ? max : max * std::max(0.25, (100.0 - percent) / 8.0);
    // DC: peak up to ~25 %, steady taper to ~80 %, then trickle.
    const double packPeak = 250.0;
    const double peak = std::min(max, packPeak);
    if (percent < 25.0)
        return peak;
    if (percent < 80.0)
        return peak * (1.0 - (percent - 25.0) / 55.0 * 0.62);
    return std::max(9.0, peak * 0.38 * (1.0 - (percent - 80.0) / 22.0));
}

int VehicleSimulator::estimateChargeMinutes() const
{
    if (!m_t.plugged || m_t.batteryPercent >= m_t.chargeLimit)
        return 0;
    double minutes = 0.0;
    const double stepPct = 0.5;
    for (double pct = m_t.batteryPercent; pct < m_t.chargeLimit; pct += stepPct) {
        const double kwh = m_t.batteryCapacityKwh * stepPct / 100.0;
        minutes += kwh / std::max(1.0, chargeCurveKw(pct)) * 60.0;
    }
    return int(std::ceil(minutes));
}

void VehicleSimulator::stepCharging(double dt)
{
    if (!m_t.charging) {
        m_t.chargePowerKw = approach(m_t.chargePowerKw, 0.0, 60.0 * dt);
        return;
    }
    // Ramp toward the curve value, like a real charger handshake.
    const double target = chargeCurveKw(m_t.batteryPercent);
    m_t.chargePowerKw = approach(m_t.chargePowerKw, target, std::max(8.0, target * 0.6) * dt);

    const double simDt = dt * m_t.chargeTimeScale;
    const double addedKwh = m_t.chargePowerKw * 0.94 * simDt / 3600.0;
    m_t.batteryEnergyKwh = std::min(m_t.batteryCapacityKwh, m_t.batteryEnergyKwh + addedKwh);
    m_t.chargeAddedKwh += addedKwh;
    m_sessionSimMinutes += simDt / 60.0;
    m_t.batteryTempC = approach(m_t.batteryTempC, 24.0 + m_t.chargePowerKw / 18.0, 0.4 * dt);

    if (m_t.batteryEnergyKwh / m_t.batteryCapacityKwh * 100.0 >= m_t.chargeLimit)
        finishChargeSession(QStringLiteral("Complete"));
}

void VehicleSimulator::finishChargeSession(const QString &status)
{
    m_t.charging = false;
    m_t.chargeStatus = m_t.plugged ? status : QStringLiteral("Disconnected");
    const double endPercent = m_t.batteryEnergyKwh / m_t.batteryCapacityKwh * 100.0;
    if (m_t.chargeAddedKwh > 0.05) {
        emit chargeSessionFinished(m_sessionStartPercent, endPercent, m_t.chargeAddedKwh,
                                   m_t.chargerType, m_sessionSimMinutes);
    }
    if (status == QLatin1String("Complete"))
        emit notice(tr("Charging complete — %1% reached").arg(m_t.chargeLimit));
}

void VehicleSimulator::stepEnvironment(double dt)
{
    // Slow, believable ambient drift (about +/- 2 C over ~20 minutes).
    m_t.outsideTempC = 17.0 + 2.2 * qSin(m_simSeconds / 190.0) + 0.4 * qSin(m_simSeconds / 37.0);
    if (!m_t.charging) {
        const double target = 24.0 + std::max(0.0, m_t.powerKw) / 25.0;
        m_t.batteryTempC = approach(m_t.batteryTempC, target, 0.15 * dt);
    }
}

void VehicleSimulator::updateDerived()
{
    const ModeProfile p = profile();
    m_t.batteryPercent = m_t.batteryEnergyKwh / m_t.batteryCapacityKwh * 100.0;
    m_t.avgConsumption = m_baseConsumption * p.consumptionFactor;
    m_t.rangeKm = m_t.batteryEnergyKwh / (m_t.avgConsumption / 100.0);
    m_t.chargeMinutesRemaining = estimateChargeMinutes();
    if (m_t.charging)
        m_t.chargeAddedRangeKm = m_t.chargeAddedKwh / (m_t.avgConsumption / 100.0);
}
