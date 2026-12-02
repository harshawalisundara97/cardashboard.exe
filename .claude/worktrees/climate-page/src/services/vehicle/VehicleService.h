#pragma once

#include "../../simulation/IVehicleDataSource.h"
#include "../../models/VehicleState.h"

#include <QObject>
#include <QString>

class VehicleService : public QObject
{
    Q_OBJECT

    Q_PROPERTY(QString errorMessage READ errorMessage NOTIFY errorMessageChanged)

public:
    explicit VehicleService(IVehicleDataSource *dataSource, QObject *parent = nullptr);

    VehicleState *vehicleState() const;

    QString errorMessage() const;

    void start();
    void stop();

signals:
    void errorMessageChanged();

private:
    IVehicleDataSource *m_dataSource;
    VehicleState *m_vehicleState;
    QString m_errorMessage;
};
