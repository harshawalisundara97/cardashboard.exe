#pragma once

#include "../services/vehicle/VehicleService.h"

#include <QObject>
#include <QString>

// Driver preferences, assistance features, display, connectivity and
// software information. Assistance toggles are simulated preferences only.
class SettingsViewModel : public QObject
{
    Q_OBJECT

    // Display
    Q_PROPERTY(int brightness MEMBER m_brightness NOTIFY changed)
    Q_PROPERTY(bool autoBrightness MEMBER m_autoBrightness NOTIFY changed)
    Q_PROPERTY(bool reduceMotion MEMBER m_reduceMotion NOTIFY changed)
    Q_PROPERTY(bool clock24h MEMBER m_clock24h NOTIFY changed)

    // Driving
    Q_PROPERTY(QString steeringMode MEMBER m_steeringMode NOTIFY changed)
    Q_PROPERTY(bool creepMode MEMBER m_creepMode NOTIFY changed)
    Q_PROPERTY(bool autoHold MEMBER m_autoHold NOTIFY changed)
    Q_PROPERTY(int speedLimitOffset MEMBER m_speedLimitOffset NOTIFY changed)

    // Safety & assistance
    Q_PROPERTY(bool laneKeepAssist MEMBER m_laneKeepAssist NOTIFY changed)
    Q_PROPERTY(bool collisionWarning MEMBER m_collisionWarning NOTIFY changed)
    Q_PROPERTY(bool blindSpotMonitor MEMBER m_blindSpotMonitor NOTIFY changed)
    Q_PROPERTY(bool adaptiveCruise MEMBER m_adaptiveCruise NOTIFY changed)
    Q_PROPERTY(bool speedLimitWarning MEMBER m_speedLimitWarning NOTIFY changed)
    Q_PROPERTY(bool driverAttention MEMBER m_driverAttention NOTIFY changed)

    // Connectivity
    Q_PROPERTY(bool bluetooth MEMBER m_bluetooth NOTIFY changed)
    Q_PROPERTY(bool wifi MEMBER m_wifi NOTIFY changed)
    Q_PROPERTY(bool mobileData MEMBER m_mobileData NOTIFY changed)

    // Simulation pacing (forwarded to the data source)
    Q_PROPERTY(double driveEnergyScale READ driveEnergyScale WRITE setDriveEnergyScale NOTIFY changed)
    Q_PROPERTY(double chargeTimeScale READ chargeTimeScale WRITE setChargeTimeScale NOTIFY changed)

    // Software / vehicle information
    Q_PROPERTY(QString vehicleName READ vehicleName CONSTANT)
    Q_PROPERTY(QString vin READ vin CONSTANT)
    Q_PROPERTY(QString softwareVersion READ softwareVersion CONSTANT)
    Q_PROPERTY(QString qtVersion READ qtVersion CONSTANT)
    Q_PROPERTY(QString dataSourceName READ dataSourceName CONSTANT)

public:
    explicit SettingsViewModel(VehicleService *vehicleService, QObject *parent = nullptr);

    double driveEnergyScale() const;
    void setDriveEnergyScale(double scale);
    double chargeTimeScale() const;
    void setChargeTimeScale(double scale);

    QString vehicleName() const { return QStringLiteral("Aurelia GT · Dual Motor"); }
    QString vin() const { return QStringLiteral("SIM0AUR3L1A000742"); }
    QString softwareVersion() const { return QStringLiteral("2026.12.1"); }
    QString qtVersion() const;
    QString dataSourceName() const;

    Q_INVOKABLE void checkForUpdates();

signals:
    void changed();

private:
    VehicleService *m_vehicleService;

    int m_brightness = 85;
    bool m_autoBrightness = true;
    bool m_reduceMotion = false;
    bool m_clock24h = true;
    QString m_steeringMode = QStringLiteral("Standard");
    bool m_creepMode = false;
    bool m_autoHold = true;
    int m_speedLimitOffset = 5;
    bool m_laneKeepAssist = true;
    bool m_collisionWarning = true;
    bool m_blindSpotMonitor = true;
    bool m_adaptiveCruise = true;
    bool m_speedLimitWarning = false;
    bool m_driverAttention = true;
    bool m_bluetooth = true;
    bool m_wifi = false;
    bool m_mobileData = true;
    double m_lastDriveScale = -1.0;
    double m_lastChargeScale = -1.0;
};
