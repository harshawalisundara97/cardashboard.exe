#pragma once

#include "../services/vehicle/VehicleService.h"

#include <QList>
#include <QObject>
#include <QPointF>
#include <QStringList>
#include <QVariantList>

// Offline, simulated navigation. The city is a fictional street grid (metres);
// routes follow the grid and the vehicle marker advances by the distance the
// simulated drivetrain actually covers, so speed, ETA and arrival charge agree
// with the rest of the cockpit. No GPS, map tiles or network are used.
class NavigationViewModel : public QObject
{
    Q_OBJECT

    Q_PROPERTY(double mapWidth READ mapWidth CONSTANT)
    Q_PROPERTY(double mapHeight READ mapHeight CONSTANT)
    Q_PROPERTY(double blockSize READ blockSize CONSTANT)
    Q_PROPERTY(QStringList streetNames READ streetNames CONSTANT)
    Q_PROPERTY(QStringList avenueNames READ avenueNames CONSTANT)
    Q_PROPERTY(QVariantList places READ places CONSTANT)
    Q_PROPERTY(QVariantList chargers READ chargers NOTIFY chargersChanged)

    Q_PROPERTY(double carX READ carX NOTIFY positionChanged)
    Q_PROPERTY(double carY READ carY NOTIFY positionChanged)
    Q_PROPERTY(double heading READ heading NOTIFY positionChanged)
    Q_PROPERTY(QString currentStreet READ currentStreet NOTIFY positionChanged)

    Q_PROPERTY(bool routeActive READ routeActive NOTIFY routeChanged)
    Q_PROPERTY(QVariantList routePoints READ routePoints NOTIFY routeChanged)
    Q_PROPERTY(QString destinationName READ destinationName NOTIFY routeChanged)
    Q_PROPERTY(double routeLengthKm READ routeLengthKm NOTIFY routeChanged)
    Q_PROPERTY(double remainingKm READ remainingKm NOTIFY progressChanged)
    Q_PROPERTY(double routeProgress READ routeProgress NOTIFY progressChanged)
    Q_PROPERTY(int remainingMinutes READ remainingMinutes NOTIFY progressChanged)
    Q_PROPERTY(QString arrivalTime READ arrivalTime NOTIFY progressChanged)
    Q_PROPERTY(double arrivalBattery READ arrivalBattery NOTIFY progressChanged)
    Q_PROPERTY(QVariantList maneuvers READ maneuvers NOTIFY progressChanged)

public:
    explicit NavigationViewModel(VehicleService *vehicleService, QObject *parent = nullptr);

    double mapWidth() const { return 6000.0; }
    double mapHeight() const { return 4000.0; }
    double blockSize() const { return 400.0; }
    QStringList streetNames() const { return m_streetNames; }
    QStringList avenueNames() const { return m_avenueNames; }
    QVariantList places() const { return m_places; }
    QVariantList chargers() const { return m_chargers; }

    double carX() const { return m_pos.x(); }
    double carY() const { return m_pos.y(); }
    double heading() const { return m_heading; }
    QString currentStreet() const;

    bool routeActive() const { return !m_route.isEmpty(); }
    QVariantList routePoints() const;
    QString destinationName() const { return m_destination; }
    double routeLengthKm() const { return m_routeLength / 1000.0; }
    double remainingKm() const { return remainingMetres() / 1000.0; }
    double routeProgress() const;
    int remainingMinutes() const;
    QString arrivalTime() const;
    double arrivalBattery() const;
    QVariantList maneuvers() const;

    Q_INVOKABLE QVariantList search(const QString &query) const;
    Q_INVOKABLE void navigateTo(const QString &name, double x, double y);
    Q_INVOKABLE void cancelRoute();
    Q_INVOKABLE double distanceTo(double x, double y) const;

signals:
    void positionChanged();
    void routeChanged();
    void progressChanged();
    void chargersChanged();

private:
    void onVehicleUpdated();
    void advance(double metres);
    void moveTowards(const QPointF &target, double &metres);
    QPointF nextFreeDriveTarget();
    double remainingMetres() const;
    QString streetAt(const QPointF &a, const QPointF &b) const;
    void refreshChargerDistances();
    double snap(double value) const;

    VehicleService *m_vehicleService;
    QStringList m_streetNames;
    QStringList m_avenueNames;
    QVariantList m_places;
    QVariantList m_chargers;

    QPointF m_pos { 1600.0, 2400.0 };
    QPointF m_dir { 1.0, 0.0 };
    double m_heading = 90.0;
    QPointF m_freeTarget { 1600.0, 2400.0 };
    int m_freeTurnCounter = 0;

    QList<QPointF> m_route;
    int m_routeIndex = 0;
    double m_routeLength = 0.0;
    QString m_destination;

    double m_lastOdometer = -1.0;
    int m_chargerRefreshCountdown = 0;
};
