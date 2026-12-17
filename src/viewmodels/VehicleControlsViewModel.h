#pragma once

#include "../services/vehicle/VehicleService.h"

#include <QObject>
#include <QString>
#include <QVariantList>

// Body controls: locks, doors, windows, lighting and tyres. All simulated —
// there is no body-control-module integration in this build.
class VehicleControlsViewModel : public QObject
{
    Q_OBJECT

    Q_PROPERTY(bool locked READ locked NOTIFY changed)
    Q_PROPERTY(QVariantList doors READ doors NOTIFY changed)       // FL, FR, RL, RR (bool open)
    Q_PROPERTY(QVariantList windows READ windows NOTIFY changed)   // FL, FR, RL, RR (0..100 % open)
    Q_PROPERTY(bool frunkOpen READ frunkOpen NOTIFY changed)
    Q_PROPERTY(bool trunkOpen READ trunkOpen NOTIFY changed)
    Q_PROPERTY(bool anyOpening READ anyOpening NOTIFY changed)
    Q_PROPERTY(QString headlightMode MEMBER m_headlightMode NOTIFY changed) // Off, Auto, On
    Q_PROPERTY(bool headlightsOn READ headlightsOn NOTIFY changed)
    Q_PROPERTY(bool highBeam MEMBER m_highBeam NOTIFY changed)
    Q_PROPERTY(bool fogLights MEMBER m_fogLights NOTIFY changed)
    Q_PROPERTY(bool hazards MEMBER m_hazards NOTIFY changed)
    Q_PROPERTY(bool ambientLighting MEMBER m_ambientLighting NOTIFY changed)
    Q_PROPERTY(QString ambientColor MEMBER m_ambientColor NOTIFY changed)
    Q_PROPERTY(bool childLock MEMBER m_childLock NOTIFY changed)
    Q_PROPERTY(bool sentryMode MEMBER m_sentryMode NOTIFY changed)
    Q_PROPERTY(bool mirrorsFolded MEMBER m_mirrorsFolded NOTIFY changed)
    Q_PROPERTY(QVariantList tyrePressures READ tyrePressures CONSTANT) // bar: FL, FR, RL, RR

public:
    explicit VehicleControlsViewModel(VehicleService *vehicleService, QObject *parent = nullptr);

    bool locked() const { return m_locked; }
    QVariantList doors() const { return { m_doors[0], m_doors[1], m_doors[2], m_doors[3] }; }
    QVariantList windows() const { return { m_windows[0], m_windows[1], m_windows[2], m_windows[3] }; }
    bool frunkOpen() const { return m_frunk; }
    bool trunkOpen() const { return m_trunk; }
    bool anyOpening() const;
    bool headlightsOn() const;
    QVariantList tyrePressures() const { return { 2.9, 2.9, 2.8, 2.85 }; }

    Q_INVOKABLE void toggleLock();
    Q_INVOKABLE void toggleDoor(int index);
    Q_INVOKABLE void toggleFrunk();
    Q_INVOKABLE void toggleTrunk();
    Q_INVOKABLE void setWindow(int index, int percentOpen);
    Q_INVOKABLE void ventWindows();
    Q_INVOKABLE void closeWindows();

signals:
    void changed();

private:
    bool parkedOrNotice(const QString &what);

    VehicleService *m_vehicleService;
    bool m_locked = false;
    bool m_doors[4] = { false, false, false, false };
    int m_windows[4] = { 0, 0, 0, 0 };
    bool m_frunk = false;
    bool m_trunk = false;
    QString m_headlightMode = QStringLiteral("Auto");
    bool m_highBeam = false;
    bool m_fogLights = false;
    bool m_hazards = false;
    bool m_ambientLighting = true;
    QString m_ambientColor = QStringLiteral("#5EEAD4");
    bool m_childLock = true;
    bool m_sentryMode = false;
    bool m_mirrorsFolded = false;
    bool m_lastHeadlightsOn = false;
};
