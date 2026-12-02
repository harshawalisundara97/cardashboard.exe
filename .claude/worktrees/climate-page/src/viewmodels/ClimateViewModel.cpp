#include "ClimateViewModel.h"

namespace {
constexpr double kTempStep = 0.5;
}

ClimateViewModel::ClimateViewModel(ClimateService *climateService, QObject *parent)
    : QObject(parent)
    , m_climateService(climateService)
{
    ClimateController *controller = m_climateService->controller();

    connect(controller, &ClimateController::driverTempChanged, this, &ClimateViewModel::driverTempChanged);
    connect(controller, &ClimateController::passengerTempChanged, this, &ClimateViewModel::passengerTempChanged);
    connect(controller, &ClimateController::fanSpeedChanged, this, &ClimateViewModel::fanSpeedChanged);
    connect(controller, &ClimateController::acOnChanged, this, &ClimateViewModel::acOnChanged);
    connect(controller, &ClimateController::autoModeChanged, this, &ClimateViewModel::autoModeChanged);
    connect(controller, &ClimateController::recirculationOnChanged, this, &ClimateViewModel::recirculationOnChanged);
    connect(controller, &ClimateController::airDirectionChanged, this, &ClimateViewModel::airDirectionChanged);
}

double ClimateViewModel::driverTemp() const
{
    return m_climateService->controller()->driverTemp();
}

double ClimateViewModel::passengerTemp() const
{
    return m_climateService->controller()->passengerTemp();
}

int ClimateViewModel::fanSpeed() const
{
    return m_climateService->controller()->fanSpeed();
}

bool ClimateViewModel::acOn() const
{
    return m_climateService->controller()->acOn();
}

bool ClimateViewModel::autoMode() const
{
    return m_climateService->controller()->autoMode();
}

bool ClimateViewModel::recirculationOn() const
{
    return m_climateService->controller()->recirculationOn();
}

QString ClimateViewModel::airDirection() const
{
    return m_climateService->controller()->airDirection();
}

void ClimateViewModel::incrementDriverTemp()
{
    m_climateService->setDriverTemp(driverTemp() + kTempStep);
}

void ClimateViewModel::decrementDriverTemp()
{
    m_climateService->setDriverTemp(driverTemp() - kTempStep);
}

void ClimateViewModel::incrementPassengerTemp()
{
    m_climateService->setPassengerTemp(passengerTemp() + kTempStep);
}

void ClimateViewModel::decrementPassengerTemp()
{
    m_climateService->setPassengerTemp(passengerTemp() - kTempStep);
}

void ClimateViewModel::setFanSpeed(int speed)
{
    m_climateService->setFanSpeed(speed);
}

void ClimateViewModel::toggleAc()
{
    m_climateService->setAcOn(!acOn());
}

void ClimateViewModel::toggleAutoMode()
{
    m_climateService->setAutoMode(!autoMode());
}

void ClimateViewModel::toggleRecirculation()
{
    m_climateService->setRecirculationOn(!recirculationOn());
}

void ClimateViewModel::setAirDirection(const QString &direction)
{
    m_climateService->setAirDirection(direction);
}
