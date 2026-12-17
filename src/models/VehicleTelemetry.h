#pragma once

#include <QString>

// Snapshot of everything the drivetrain / battery data source reports.
// Produced by an IVehicleDataSource (simulator today, a vehicle-bus bridge later).
struct VehicleTelemetry
{
    // Motion
    double speedKmh = 0.0;
    QString gear = QStringLiteral("P");
    QString driveMode = QStringLiteral("Comfort");
    double throttle = 0.0;      // 0..1, as applied by the powertrain
    double brake = 0.0;         // 0..1
    double maxPowerKw = 220.0;  // drive-mode dependent
    double topSpeedKmh = 190.0;

    // Energy
    double batteryCapacityKwh = 85.0;
    double batteryEnergyKwh = 61.2;
    double batteryPercent = 72.0;
    double rangeKm = 0.0;
    double powerKw = 0.0;            // >0 drawing from pack, <0 regenerating
    double regenPowerKw = 0.0;       // >=0, energy being recovered
    int regenLevel = 2;              // 0 off, 1 low, 2 standard, 3 high
    double avgConsumption = 17.0;    // kWh / 100 km (mode adjusted)
    double instantConsumption = 0.0; // kWh / 100 km
    double auxiliaryLoadKw = 0.4;

    // Trip / odometer
    double odometerKm = 12843.0;
    double tripKm = 0.0;
    double tripEnergyKwh = 0.0;
    double tripRegenKwh = 0.0;

    // Temperatures
    double outsideTempC = 17.0;
    double batteryTempC = 26.0;

    // Charging
    bool chargePortOpen = false;
    bool plugged = false;
    bool charging = false;
    QString chargeStatus = QStringLiteral("Disconnected"); // Disconnected, Connected, Charging, Complete, Stopped
    QString chargerType = QStringLiteral("DC Fast");
    double chargerMaxKw = 150.0;
    double chargePowerKw = 0.0;
    int chargeLimit = 80;
    int chargeMinutesRemaining = 0;
    double chargeAddedKwh = 0.0;
    double chargeAddedRangeKm = 0.0;

    // Simulation
    bool demoDrive = true;
    double driveEnergyScale = 3.0;
    double chargeTimeScale = 30.0;
};

// Relative energy use of each drive mode (Comfort = 1.0). Shared by the
// simulator and by range predictions so both always agree.
inline double consumptionFactorForMode(const QString &mode)
{
    if (mode == QLatin1String("Eco"))
        return 0.88;
    if (mode == QLatin1String("Sport"))
        return 1.10;
    if (mode == QLatin1String("Performance"))
        return 1.22;
    return 1.0;
}
