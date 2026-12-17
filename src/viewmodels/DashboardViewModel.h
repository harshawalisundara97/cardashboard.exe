#pragma once

#include "../services/vehicle/VehicleService.h"

#include <QObject>
#include <QString>
#include <QTimer>
#include <QVariantList>

// Driving controls and derived driver warnings for the cockpit (Home) screen.
// Raw telemetry is read from `vehicle` (VehicleState); this view model owns
// interpretation (warnings) and routes driver input to the vehicle service.
class DashboardViewModel : public QObject
{
    Q_OBJECT

    Q_PROPERTY(VehicleState *vehicle READ vehicle CONSTANT)
    Q_PROPERTY(bool simulated READ simulated CONSTANT)
    Q_PROPERTY(bool lowBatteryWarning READ lowBatteryWarning NOTIFY warningsChanged)
    Q_PROPERTY(bool criticalBatteryWarning READ criticalBatteryWarning NOTIFY warningsChanged)
    Q_PROPERTY(bool batteryTempWarning READ batteryTempWarning NOTIFY warningsChanged)
    Q_PROPERTY(QString lastNotice READ lastNotice NOTIFY noticePosted)
    Q_PROPERTY(QVariantList powerHistory READ powerHistory NOTIFY powerHistoryChanged)

public:
    explicit DashboardViewModel(VehicleService *vehicleService, QObject *parent = nullptr);

    VehicleState *vehicle() const;
    bool simulated() const;
    bool lowBatteryWarning() const { return m_lowBattery; }
    bool criticalBatteryWarning() const { return m_criticalBattery; }
    bool batteryTempWarning() const { return m_batteryTemp; }
    QString lastNotice() const { return m_lastNotice; }
    QVariantList powerHistory() const { return m_powerHistory; }

    Q_INVOKABLE void setThrottle(double amount);
    Q_INVOKABLE void setBrake(double amount);
    Q_INVOKABLE void selectGear(const QString &gear);
    Q_INVOKABLE void setDriveMode(const QString &mode);
    Q_INVOKABLE void setRegenLevel(int level);
    Q_INVOKABLE void setDemoDrive(bool enabled);
    Q_INVOKABLE double rangeForMode(const QString &mode) const;

signals:
    void warningsChanged();
    void noticePosted(const QString &message);
    void powerHistoryChanged();

private:
    void updateWarnings();

    VehicleService *m_vehicleService;
    bool m_lowBattery = false;
    bool m_criticalBattery = false;
    bool m_batteryTemp = false;
    QString m_lastNotice;
    QVariantList m_powerHistory;
    QTimer m_sampleTimer;
};
