#include "simulation/VehicleSimulator.h"
#include "services/vehicle/VehicleService.h"
#include "viewmodels/DashboardViewModel.h"
#include "simulation/ClimateController.h"
#include "services/climate/ClimateService.h"
#include "viewmodels/ClimateViewModel.h"

#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QQuickStyle>
#include <QUrl>

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);
    QQuickStyle::setStyle(QStringLiteral("Basic"));
    QGuiApplication::setApplicationName(QStringLiteral("SmartCarDashboard"));
    QGuiApplication::setOrganizationName(QStringLiteral("SmartCarDashboard"));

    auto *simulator = new VehicleSimulator(&app);
    auto *vehicleService = new VehicleService(simulator, &app);
    auto *dashboardViewModel = new DashboardViewModel(vehicleService, &app);
    auto *climateController = new ClimateController(&app);
    auto *climateService = new ClimateService(climateController, &app);
    auto *climateViewModel = new ClimateViewModel(climateService, &app);

    QQmlApplicationEngine engine;
    engine.addImportPath(QStringLiteral(":/qml"));
    engine.rootContext()->setContextProperty(QStringLiteral("dashboardViewModel"), dashboardViewModel);
    engine.rootContext()->setContextProperty(QStringLiteral("climateViewModel"), climateViewModel);

    QObject::connect(
        &engine, &QQmlApplicationEngine::objectCreationFailed,
        &app, []() { QCoreApplication::exit(-1); },
        Qt::QueuedConnection);

    engine.load(QUrl(QStringLiteral("qrc:/qml/Main.qml")));

    if (engine.rootObjects().isEmpty())
        return -1;

    vehicleService->start();

    return app.exec();
}
