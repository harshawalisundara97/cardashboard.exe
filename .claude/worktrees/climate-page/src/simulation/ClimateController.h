#pragma once

#include <QObject>
#include <QString>
#include <QTimer>

class ClimateController : public QObject
{
    Q_OBJECT

    Q_PROPERTY(double driverTemp READ driverTemp WRITE setDriverTemp NOTIFY driverTempChanged)
    Q_PROPERTY(double passengerTemp READ passengerTemp WRITE setPassengerTemp NOTIFY passengerTempChanged)
    Q_PROPERTY(int fanSpeed READ fanSpeed WRITE setFanSpeed NOTIFY fanSpeedChanged)
    Q_PROPERTY(bool acOn READ acOn WRITE setAcOn NOTIFY acOnChanged)
    Q_PROPERTY(bool autoMode READ autoMode WRITE setAutoMode NOTIFY autoModeChanged)
    Q_PROPERTY(bool recirculationOn READ recirculationOn WRITE setRecirculationOn NOTIFY recirculationOnChanged)
    Q_PROPERTY(QString airDirection READ airDirection WRITE setAirDirection NOTIFY airDirectionChanged)

public:
    explicit ClimateController(QObject *parent = nullptr);

    double driverTemp() const;
    void setDriverTemp(double celsius);

    double passengerTemp() const;
    void setPassengerTemp(double celsius);

    int fanSpeed() const;
    void setFanSpeed(int speed);

    bool acOn() const;
    void setAcOn(bool on);

    bool autoMode() const;
    void setAutoMode(bool on);

    bool recirculationOn() const;
    void setRecirculationOn(bool on);

    QString airDirection() const;
    void setAirDirection(const QString &direction);

signals:
    void driverTempChanged();
    void passengerTempChanged();
    void fanSpeedChanged();
    void acOnChanged();
    void autoModeChanged();
    void recirculationOnChanged();
    void airDirectionChanged();

private slots:
    void autoModeTick();

private:
    QTimer m_autoTimer;

    double m_driverTemp = 22.0;
    double m_passengerTemp = 22.0;
    int m_fanSpeed = 3;
    bool m_acOn = true;
    bool m_autoMode = false;
    bool m_recirculationOn = false;
    QString m_airDirection = QStringLiteral("face");
};
