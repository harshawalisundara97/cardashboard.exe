#pragma once

#include "../../simulation/IVehicleDataSource.h"
#include "../../models/VehicleState.h"

#include <QObject>
#include <QString>

// Owns the vehicle state and is the single gateway from view models to the
// data source (simulated or real). View models never talk to the source.
class VehicleService : public QObject
{
    Q_OBJECT

    Q_PROPERTY(QString errorMessage READ errorMessage NOTIFY errorMessageChanged)

public:
    explicit VehicleService(IVehicleDataSource *dataSource, QObject *parent = nullptr);

    VehicleState *vehicleState() const;
    IVehicleDataSource *dataSource() const;
    bool isSimulated() const;

    QString errorMessage() const;

    void start();
    void stop();

    // Lets any view model surface a transient message (toast) to the driver.
    void postNotice(const QString &message);

signals:
    void errorMessageChanged();
    void notice(const QString &message);
    void chargeSessionFinished(double startPercent, double endPercent, double addedKwh,
                               const QString &chargerType, double durationMinutes);

private:
    IVehicleDataSource *m_dataSource;
    VehicleState *m_vehicleState;
    QString m_errorMessage;
};
