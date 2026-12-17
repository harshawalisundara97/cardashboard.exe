#pragma once

#include "../services/vehicle/VehicleService.h"

#include <QObject>
#include <QStringList>
#include <QVariantList>

// Charging session control, charge history and scheduled charging.
class ChargingViewModel : public QObject
{
    Q_OBJECT

    Q_PROPERTY(QVariantList history READ history NOTIFY historyChanged)
    Q_PROPERTY(double totalEnergyKwh READ totalEnergyKwh NOTIFY historyChanged)
    Q_PROPERTY(QStringList chargerTypes READ chargerTypes CONSTANT)

    Q_PROPERTY(bool scheduleEnabled MEMBER m_scheduleEnabled NOTIFY scheduleChanged)
    Q_PROPERTY(int scheduleStartMinutes MEMBER m_scheduleStartMinutes NOTIFY scheduleChanged)
    Q_PROPERTY(int departureMinutes MEMBER m_departureMinutes NOTIFY scheduleChanged)
    Q_PROPERTY(QVariantList scheduleDays MEMBER m_scheduleDays NOTIFY scheduleChanged)
    Q_PROPERTY(bool offPeakOnly MEMBER m_offPeakOnly NOTIFY scheduleChanged)
    Q_PROPERTY(bool preconditionCabin MEMBER m_preconditionCabin NOTIFY scheduleChanged)

public:
    explicit ChargingViewModel(VehicleService *vehicleService, QObject *parent = nullptr);

    QVariantList history() const { return m_history; }
    double totalEnergyKwh() const;
    QStringList chargerTypes() const;

    Q_INVOKABLE void setChargePortOpen(bool open);
    Q_INVOKABLE void setPlugged(bool plugged);
    Q_INVOKABLE void setChargerType(const QString &type);
    Q_INVOKABLE void startCharging();
    Q_INVOKABLE void stopCharging();
    Q_INVOKABLE void setChargeLimit(int percent);
    Q_INVOKABLE void toggleScheduleDay(int dayIndex);
    Q_INVOKABLE void adjustScheduleStart(int deltaMinutes);
    Q_INVOKABLE void adjustDeparture(int deltaMinutes);
    Q_INVOKABLE QString formatMinutes(int minutesOfDay) const;
    Q_INVOKABLE double pricePerKwh(const QString &chargerType) const;

signals:
    void historyChanged();
    void scheduleChanged();

private:
    void addSession(double startPercent, double endPercent, double addedKwh,
                    const QString &chargerType, double durationMinutes);

    VehicleService *m_vehicleService;
    QVariantList m_history;

    bool m_scheduleEnabled = true;
    int m_scheduleStartMinutes = 23 * 60;
    int m_departureMinutes = 7 * 60 + 30;
    QVariantList m_scheduleDays = { true, true, true, true, true, false, false };
    bool m_offPeakOnly = true;
    bool m_preconditionCabin = true;
};
