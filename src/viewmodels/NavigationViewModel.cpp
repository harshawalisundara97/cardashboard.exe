#include "NavigationViewModel.h"

#include <QLineF>
#include <QTime>
#include <QVariantMap>
#include <QtMath>
#include <algorithm>
#include <iterator>

namespace {
constexpr double kEpsilon = 0.5;

QVariantMap place(const char *name, const char *category, const char *address, double x, double y)
{
    return { { QStringLiteral("name"), QString::fromUtf8(name) },
             { QStringLiteral("category"), QString::fromUtf8(category) },
             { QStringLiteral("address"), QString::fromUtf8(address) },
             { QStringLiteral("x"), x }, { QStringLiteral("y"), y } };
}

QVariantMap charger(const char *name, double x, double y, int kw, int available, int total)
{
    return { { QStringLiteral("name"), QString::fromUtf8(name) },
             { QStringLiteral("x"), x }, { QStringLiteral("y"), y },
             { QStringLiteral("powerKw"), kw },
             { QStringLiteral("available"), available }, { QStringLiteral("total"), total },
             { QStringLiteral("distanceKm"), 0.0 } };
}

bool onLine(double v, double spacing) { return std::abs(std::remainder(v, spacing)) < kEpsilon; }
}

NavigationViewModel::NavigationViewModel(VehicleService *vehicleService, QObject *parent)
    : QObject(parent)
    , m_vehicleService(vehicleService)
{
    m_streetNames = { "Harbor Rd", "1st Street", "Maple Street", "Ridge Street", "Cedar Street", "Elm Street",
                      "Kingsway", "Willow Street", "Orchard Street", "Bay Street", "Shore Rd" };
    m_avenueNames = { "West Loop", "Granite Ave", "Linden Ave", "Park Ave", "Beacon Ave", "Oak Ave", "Union Ave",
                      "Central Ave", "Foundry Ave", "Mercer Ave", "Summit Ave", "Lantern Ave", "Quarry Ave",
                      "Aster Ave", "Pier Ave", "East Loop" };

    m_places = {
        place("Home", "Saved", "Kingsway & Beacon Ave", 1600, 2400),
        place("Aurelia Tower", "Work", "1st Street & Summit Ave", 4000, 400),
        place("Harbor Market", "Food & Market", "Orchard Street & Pier Ave", 5600, 3200),
        place("Central Station", "Transit", "Cedar Street & Central Ave", 2800, 1600),
        place("Riverside Park", "Park", "Orchard Street & Union Ave", 2400, 3200),
        place("City Hospital", "Health", "Ridge Street & Lantern Ave", 4400, 1200),
        place("Museum of Light", "Culture", "Maple Street & Mercer Ave", 3600, 800),
        place("Lakeside Mall", "Shopping", "Bay Street & Granite Ave", 400, 3600),
        place("Airport Terminal", "Travel", "1st Street & East Loop", 6000, 400),
        place("Northgate Hub", "EV Charging", "1st Street & Linden Ave", 800, 400),
        place("Grand Theatre", "Entertainment", "Elm Street & Foundry Ave", 3200, 2000),
        place("Sunrise Café", "Food & Market", "Willow Street & Oak Ave", 2000, 2800),
    };

    m_chargers = {
        charger("Northgate Hub", 800, 400, 270, 4, 8),
        charger("Lakeside Mall", 400, 3600, 150, 2, 6),
        charger("Central Station Garage", 2800, 1600, 50, 1, 4),
        charger("Harbor Point", 5200, 2800, 270, 6, 10),
        charger("Museum Quarter", 3600, 1200, 22, 3, 4),
        charger("Eastside Depot", 5600, 2000, 150, 0, 4),
    };

    m_freeTarget = nextFreeDriveTarget();
    refreshChargerDistances();
    connect(m_vehicleService->vehicleState(), &VehicleState::changed, this, &NavigationViewModel::onVehicleUpdated);
}

double NavigationViewModel::snap(double value) const
{
    return std::round(value / blockSize()) * blockSize();
}

QString NavigationViewModel::streetAt(const QPointF &a, const QPointF &b) const
{
    if (std::abs(a.y() - b.y()) < kEpsilon)
        return m_streetNames.value(int(std::round(a.y() / blockSize())));
    return m_avenueNames.value(int(std::round(a.x() / blockSize())));
}

QString NavigationViewModel::currentStreet() const
{
    const QPointF ahead = m_pos + m_dir * 10.0;
    return streetAt(m_pos, ahead);
}

QVariantList NavigationViewModel::routePoints() const
{
    QVariantList points;
    for (int i = m_routeIndex; i < m_route.size(); ++i)
        points.append(QVariantMap { { QStringLiteral("x"), m_route.at(i).x() }, { QStringLiteral("y"), m_route.at(i).y() } });
    return points;
}

double NavigationViewModel::remainingMetres() const
{
    if (m_route.isEmpty())
        return 0.0;
    double total = QLineF(m_pos, m_route.at(m_routeIndex)).length();
    for (int i = m_routeIndex; i + 1 < m_route.size(); ++i)
        total += QLineF(m_route.at(i), m_route.at(i + 1)).length();
    return total;
}

double NavigationViewModel::routeProgress() const
{
    if (m_routeLength <= 0.0)
        return 0.0;
    return std::clamp(1.0 - remainingMetres() / m_routeLength, 0.0, 1.0);
}

int NavigationViewModel::remainingMinutes() const
{
    const double speed = std::max(42.0, m_vehicleService->vehicleState()->speed());
    return int(std::ceil(remainingKm() / speed * 60.0));
}

QString NavigationViewModel::arrivalTime() const
{
    return QTime::currentTime().addSecs(remainingMinutes() * 60).toString(QStringLiteral("HH:mm"));
}

double NavigationViewModel::arrivalBattery() const
{
    const VehicleState *s = m_vehicleService->vehicleState();
    const double usedKwh = remainingKm() * s->avgConsumption() / 100.0;
    return std::max(0.0, s->batteryPercent() - usedKwh / s->batteryCapacityKwh() * 100.0);
}

QVariantList NavigationViewModel::maneuvers() const
{
    QVariantList list;
    if (m_route.isEmpty())
        return list;
    double distance = QLineF(m_pos, m_route.at(m_routeIndex)).length();
    QPointF prev = m_pos;
    for (int i = m_routeIndex; i < m_route.size(); ++i) {
        const QPointF corner = m_route.at(i);
        QVariantMap m;
        m[QStringLiteral("distance")] = distance;
        if (i + 1 >= m_route.size()) {
            m[QStringLiteral("direction")] = QStringLiteral("arrive");
            m[QStringLiteral("street")] = m_destination;
        } else {
            const QPointF in = corner - (i == m_routeIndex ? prev : m_route.at(i - 1));
            const QPointF out = m_route.at(i + 1) - corner;
            const double cross = in.x() * out.y() - in.y() * out.x(); // y grows downwards
            m[QStringLiteral("direction")] = std::abs(cross) < 1.0 ? QStringLiteral("straight")
                                             : (cross > 0 ? QStringLiteral("right") : QStringLiteral("left"));
            m[QStringLiteral("street")] = streetAt(corner, m_route.at(i + 1));
            distance += QLineF(corner, m_route.at(i + 1)).length();
        }
        list.append(m);
        prev = corner;
    }
    return list;
}

QVariantList NavigationViewModel::search(const QString &query) const
{
    const QString q = query.trimmed();
    QVariantList results;
    for (const QVariant &v : m_places) {
        QVariantMap p = v.toMap();
        if (q.isEmpty() || p.value(QStringLiteral("name")).toString().contains(q, Qt::CaseInsensitive)
            || p.value(QStringLiteral("category")).toString().contains(q, Qt::CaseInsensitive)
            || p.value(QStringLiteral("address")).toString().contains(q, Qt::CaseInsensitive)) {
            p[QStringLiteral("distanceKm")] = distanceTo(p.value(QStringLiteral("x")).toDouble(), p.value(QStringLiteral("y")).toDouble());
            results.append(p);
        }
    }
    return results;
}

double NavigationViewModel::distanceTo(double x, double y) const
{
    // Manhattan distance: the grid allows no diagonal shortcuts.
    return (std::abs(x - m_pos.x()) + std::abs(y - m_pos.y())) / 1000.0;
}

void NavigationViewModel::navigateTo(const QString &name, double x, double y)
{
    const QPointF dest(snap(x), snap(y));
    if (QLineF(m_pos, dest).length() < 20.0) {
        m_vehicleService->postNotice(tr("You are already at %1").arg(name));
        return;
    }
    QList<QPointF> pts;
    const bool onStreet = onLine(m_pos.y(), blockSize()); // travelling east-west
    if (onStreet) {
        const double midX = snap((m_pos.x() + dest.x()) / 2.0);
        pts << QPointF(midX, m_pos.y()) << QPointF(midX, dest.y()) << dest;
    } else {
        const double midY = snap((m_pos.y() + dest.y()) / 2.0);
        pts << QPointF(m_pos.x(), midY) << QPointF(dest.x(), midY) << dest;
    }
    m_route.clear();
    QPointF last = m_pos;
    for (const QPointF &p : pts) {
        if (QLineF(last, p).length() > kEpsilon) {
            m_route.append(p);
            last = p;
        }
    }
    m_routeIndex = 0;
    m_destination = name;
    m_routeLength = remainingMetres();
    emit routeChanged();
    emit progressChanged();
}

void NavigationViewModel::cancelRoute()
{
    if (m_route.isEmpty())
        return;
    m_route.clear();
    m_routeIndex = 0;
    m_routeLength = 0.0;
    m_destination.clear();
    m_freeTarget = nextFreeDriveTarget();
    emit routeChanged();
    emit progressChanged();
}

QPointF NavigationViewModel::nextFreeDriveTarget()
{
    // Cruise the grid: mostly straight, turning every few blocks, never off-map.
    const QPointF base(snap(m_pos.x()), snap(m_pos.y()));
    QPointF dir = m_dir;
    static const int pattern[] = { 0, 0, 1, 0, -1, 0, 0, 1, 0, -1, 0, 1 };
    const int turn = pattern[m_freeTurnCounter++ % int(std::size(pattern))];
    if (turn != 0)
        dir = turn > 0 ? QPointF(-dir.y(), dir.x()) : QPointF(dir.y(), -dir.x());
    for (int attempt = 0; attempt < 4; ++attempt) {
        const QPointF candidate = base + dir * blockSize();
        if (candidate.x() >= 0 && candidate.x() <= mapWidth() && candidate.y() >= 0 && candidate.y() <= mapHeight())
            return candidate;
        dir = QPointF(-dir.y(), dir.x());
    }
    return base;
}

void NavigationViewModel::moveTowards(const QPointF &target, double &metres)
{
    const QLineF line(m_pos, target);
    const double length = line.length();
    if (length < 1e-6)
        return;
    const QPointF unit = (target - m_pos) / length;
    m_dir = unit;
    m_heading = qRadiansToDegrees(std::atan2(unit.x(), -unit.y()));
    if (metres >= length) {
        m_pos = target;
        metres -= length;
    } else {
        m_pos += unit * metres;
        metres = 0.0;
    }
}

void NavigationViewModel::advance(double metres)
{
    int guard = 0;
    while (metres > 1e-6 && guard++ < 32) {
        if (!m_route.isEmpty()) {
            moveTowards(m_route.at(m_routeIndex), metres);
            if (QLineF(m_pos, m_route.at(m_routeIndex)).length() < 1e-3) {
                if (++m_routeIndex >= m_route.size()) {
                    const QString arrived = m_destination;
                    m_route.clear();
                    m_routeIndex = 0;
                    m_routeLength = 0.0;
                    m_destination.clear();
                    m_freeTarget = nextFreeDriveTarget();
                    m_vehicleService->postNotice(tr("You have arrived at %1").arg(arrived));
                    emit routeChanged();
                    break;
                }
                emit routeChanged();
            }
        } else {
            moveTowards(m_freeTarget, metres);
            if (QLineF(m_pos, m_freeTarget).length() < 1e-3)
                m_freeTarget = nextFreeDriveTarget();
        }
    }
}

void NavigationViewModel::onVehicleUpdated()
{
    const VehicleState *s = m_vehicleService->vehicleState();
    const double odometer = s->odometer();
    if (m_lastOdometer < 0.0)
        m_lastOdometer = odometer;
    const double metres = (odometer - m_lastOdometer) * 1000.0;
    m_lastOdometer = odometer;
    if (metres > 0.0 && s->gear() != QLatin1String("R")) {
        advance(metres);
        emit positionChanged();
    }
    if (!m_route.isEmpty())
        emit progressChanged();
    if (--m_chargerRefreshCountdown <= 0) {
        m_chargerRefreshCountdown = 40; // every ~2 s
        refreshChargerDistances();
    }
}

void NavigationViewModel::refreshChargerDistances()
{
    for (QVariant &v : m_chargers) {
        QVariantMap c = v.toMap();
        c[QStringLiteral("distanceKm")] = distanceTo(c.value(QStringLiteral("x")).toDouble(), c.value(QStringLiteral("y")).toDouble());
        v = c;
    }
    std::sort(m_chargers.begin(), m_chargers.end(), [](const QVariant &a, const QVariant &b) {
        return a.toMap().value(QStringLiteral("distanceKm")).toDouble() < b.toMap().value(QStringLiteral("distanceKm")).toDouble();
    });
    emit chargersChanged();
}
