#include "ChargingViewModel.h"

#include <QDateTime>
#include <QVariantMap>

ChargingViewModel::ChargingViewModel(VehicleService *vehicleService, QObject *parent)
    : QObject(parent)
    , m_vehicleService(vehicleService)
{
    connect(m_vehicleService, &VehicleService::chargeSessionFinished, this, &ChargingViewModel::addSession);

    // Seed history so the screen is meaningful on first launch (simulated data).
    struct Seed { int daysAgo; const char *location; const char *charger; double start; double end; double minutes; };
    const Seed seeds[] = {
        { 1, "Home Garage", "Home AC", 34.0, 80.0, 212.0 },
        { 3, "Northgate Hub", "Ultra-Fast DC", 12.0, 78.0, 24.0 },
        { 5, "Home Garage", "Home AC", 41.0, 80.0, 181.0 },
        { 8, "Lakeside Mall", "DC Fast", 26.0, 72.0, 31.0 },
        { 12, "Home Garage", "Home AC", 22.0, 90.0, 316.0 },
    };
    const QDateTime now = QDateTime::currentDateTime();
    const double capacity = m_vehicleService->vehicleState()->batteryCapacityKwh();
    for (const Seed &s : seeds) {
        const double kwh = capacity * (s.end - s.start) / 100.0 / 0.94;
        QVariantMap entry;
        entry[QStringLiteral("date")] = now.addDays(-s.daysAgo).toString(QStringLiteral("ddd d MMM"));
        entry[QStringLiteral("location")] = QString::fromLatin1(s.location);
        entry[QStringLiteral("charger")] = QString::fromLatin1(s.charger);
        entry[QStringLiteral("startPercent")] = s.start;
        entry[QStringLiteral("endPercent")] = s.end;
        entry[QStringLiteral("energyKwh")] = kwh;
        entry[QStringLiteral("minutes")] = s.minutes;
        entry[QStringLiteral("cost")] = kwh * pricePerKwh(QString::fromLatin1(s.charger));
        m_history.append(entry);
    }
}

double ChargingViewModel::totalEnergyKwh() const
{
    double total = 0.0;
    for (const QVariant &v : m_history)
        total += v.toMap().value(QStringLiteral("energyKwh")).toDouble();
    return total;
}

QStringList ChargingViewModel::chargerTypes() const
{
    return { QStringLiteral("Home AC"), QStringLiteral("DC Fast"), QStringLiteral("Ultra-Fast DC") };
}

double ChargingViewModel::pricePerKwh(const QString &chargerType) const
{
    if (chargerType == QLatin1String("Home AC"))
        return 0.28;
    if (chargerType == QLatin1String("Ultra-Fast DC"))
        return 0.59;
    return 0.49;
}

void ChargingViewModel::setChargePortOpen(bool open) { m_vehicleService->dataSource()->setChargePortOpen(open); }
void ChargingViewModel::setPlugged(bool plugged) { m_vehicleService->dataSource()->setPlugged(plugged); }
void ChargingViewModel::setChargerType(const QString &type) { m_vehicleService->dataSource()->setChargerType(type); }
void ChargingViewModel::startCharging() { m_vehicleService->dataSource()->startCharging(); }
void ChargingViewModel::stopCharging() { m_vehicleService->dataSource()->stopCharging(); }
void ChargingViewModel::setChargeLimit(int percent) { m_vehicleService->dataSource()->setChargeLimit(percent); }

void ChargingViewModel::toggleScheduleDay(int dayIndex)
{
    if (dayIndex < 0 || dayIndex >= m_scheduleDays.size())
        return;
    m_scheduleDays[dayIndex] = !m_scheduleDays.at(dayIndex).toBool();
    emit scheduleChanged();
}

void ChargingViewModel::adjustScheduleStart(int deltaMinutes)
{
    m_scheduleStartMinutes = ((m_scheduleStartMinutes + deltaMinutes) % 1440 + 1440) % 1440;
    emit scheduleChanged();
}

void ChargingViewModel::adjustDeparture(int deltaMinutes)
{
    m_departureMinutes = ((m_departureMinutes + deltaMinutes) % 1440 + 1440) % 1440;
    emit scheduleChanged();
}

QString ChargingViewModel::formatMinutes(int minutesOfDay) const
{
    return QStringLiteral("%1:%2").arg(minutesOfDay / 60, 2, 10, QLatin1Char('0'))
                                  .arg(minutesOfDay % 60, 2, 10, QLatin1Char('0'));
}

void ChargingViewModel::addSession(double startPercent, double endPercent, double addedKwh,
                                   const QString &chargerType, double durationMinutes)
{
    QVariantMap entry;
    entry[QStringLiteral("date")] = tr("Today, %1").arg(QTime::currentTime().toString(QStringLiteral("HH:mm")));
    entry[QStringLiteral("location")] = chargerType == QLatin1String("Home AC") ? tr("Home Garage") : tr("Current location");
    entry[QStringLiteral("charger")] = chargerType;
    entry[QStringLiteral("startPercent")] = startPercent;
    entry[QStringLiteral("endPercent")] = endPercent;
    entry[QStringLiteral("energyKwh")] = addedKwh;
    entry[QStringLiteral("minutes")] = durationMinutes;
    entry[QStringLiteral("cost")] = addedKwh * pricePerKwh(chargerType);
    m_history.prepend(entry);
    emit historyChanged();
}
