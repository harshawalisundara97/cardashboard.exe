#pragma once

#include "../services/vehicle/VehicleService.h"

#include <QObject>
#include <QString>
#include <QTimer>

// Cabin climate. Settings are simulated (no HVAC hardware), but they feed a
// realistic auxiliary load back into the drivetrain so climate use costs range.
class ClimateViewModel : public QObject
{
    Q_OBJECT

    Q_PROPERTY(bool powerOn MEMBER m_powerOn NOTIFY changed)
    Q_PROPERTY(double driverTemp READ driverTemp NOTIFY changed)
    Q_PROPERTY(double passengerTemp READ passengerTemp NOTIFY changed)
    Q_PROPERTY(bool syncZones MEMBER m_syncZones NOTIFY changed)
    Q_PROPERTY(int fanSpeed MEMBER m_fanSpeed NOTIFY changed)
    Q_PROPERTY(bool acOn MEMBER m_acOn NOTIFY changed)
    Q_PROPERTY(bool autoMode MEMBER m_autoMode NOTIFY changed)
    Q_PROPERTY(bool recirculation MEMBER m_recirculation NOTIFY changed)
    Q_PROPERTY(bool frontDefrost MEMBER m_frontDefrost NOTIFY changed)
    Q_PROPERTY(bool rearDefrost MEMBER m_rearDefrost NOTIFY changed)
    Q_PROPERTY(int driverSeatHeat MEMBER m_driverSeatHeat NOTIFY changed)
    Q_PROPERTY(int passengerSeatHeat MEMBER m_passengerSeatHeat NOTIFY changed)
    Q_PROPERTY(int driverSeatVent MEMBER m_driverSeatVent NOTIFY changed)
    Q_PROPERTY(int passengerSeatVent MEMBER m_passengerSeatVent NOTIFY changed)
    Q_PROPERTY(bool steeringHeat MEMBER m_steeringHeat NOTIFY changed)
    Q_PROPERTY(QString airflow MEMBER m_airflow NOTIFY changed)
    Q_PROPERTY(double cabinTemp READ cabinTemp NOTIFY cabinTempChanged)
    Q_PROPERTY(double loadKw READ loadKw NOTIFY changed)
    Q_PROPERTY(int effectiveFanSpeed READ effectiveFanSpeed NOTIFY changed)

public:
    explicit ClimateViewModel(VehicleService *vehicleService, QObject *parent = nullptr);

    double driverTemp() const { return m_driverTemp; }
    double passengerTemp() const { return m_passengerTemp; }
    double cabinTemp() const { return m_cabinTemp; }
    double loadKw() const;
    int effectiveFanSpeed() const;

    Q_INVOKABLE void adjustDriverTemp(double delta);
    Q_INVOKABLE void adjustPassengerTemp(double delta);
    Q_INVOKABLE void cycleSeatHeat(bool driver);
    Q_INVOKABLE void cycleSeatVent(bool driver);

signals:
    void changed();
    void cabinTempChanged();

private:
    void stepCabin();
    void pushLoad();

    VehicleService *m_vehicleService;
    QTimer m_cabinTimer;

    bool m_powerOn = true;
    double m_driverTemp = 21.5;
    double m_passengerTemp = 21.5;
    bool m_syncZones = true;
    int m_fanSpeed = 3;
    bool m_acOn = true;
    bool m_autoMode = true;
    bool m_recirculation = false;
    bool m_frontDefrost = false;
    bool m_rearDefrost = false;
    int m_driverSeatHeat = 0;
    int m_passengerSeatHeat = 0;
    int m_driverSeatVent = 0;
    int m_passengerSeatVent = 0;
    bool m_steeringHeat = false;
    QString m_airflow = QStringLiteral("face");
    double m_cabinTemp = 24.5;
};
