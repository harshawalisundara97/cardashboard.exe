#include "simulation/VehicleSimulator.h"
#include "services/vehicle/VehicleService.h"
#include "viewmodels/ChargingViewModel.h"
#include "viewmodels/ClimateViewModel.h"
#include "viewmodels/DashboardViewModel.h"
#include "viewmodels/MediaViewModel.h"
#include "viewmodels/NavigationViewModel.h"
#include "viewmodels/SettingsViewModel.h"
#include "viewmodels/VehicleControlsViewModel.h"

#include <QCommandLineParser>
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

    QCommandLineParser parser;
    parser.addHelpOption();
    QCommandLineOption captureOption(QStringLiteral("capture"),
        QStringLiteral("Visit every screen, save a PNG of each into <dir>, then quit."),
        QStringLiteral("dir"));
    parser.addOption(captureOption);
    QCommandLineOption showcaseOption(QStringLiteral("showcase"),
        QStringLiteral("Stage presentable states, save portfolio screenshots into <dir>, then quit."),
        QStringLiteral("dir"));
    parser.addOption(showcaseOption);
    QCommandLineOption showcaseHoldOption(QStringLiteral("showcase-hold"),
        QStringLiteral("With --showcase, pause 15 s on each staged screen for visual review."));
    parser.addOption(showcaseHoldOption);
    parser.process(app);

    auto *simulator = new VehicleSimulator(&app);
    auto *vehicleService = new VehicleService(simulator, &app);
    auto *dashboardViewModel = new DashboardViewModel(vehicleService, &app);
    auto *chargingViewModel = new ChargingViewModel(vehicleService, &app);
    auto *climateViewModel = new ClimateViewModel(vehicleService, &app);
    auto *mediaViewModel = new MediaViewModel(&app);
    auto *navigationViewModel = new NavigationViewModel(vehicleService, &app);
    auto *vehicleControls = new VehicleControlsViewModel(vehicleService, &app);
    auto *settingsViewModel = new SettingsViewModel(vehicleService, &app);

    QQmlApplicationEngine engine;
    engine.addImportPath(QStringLiteral(":/qml"));
    QQmlContext *context = engine.rootContext();
    context->setContextProperty(QStringLiteral("vehicle"), vehicleService->vehicleState());
    context->setContextProperty(QStringLiteral("dashboardViewModel"), dashboardViewModel);
    context->setContextProperty(QStringLiteral("chargingViewModel"), chargingViewModel);
    context->setContextProperty(QStringLiteral("climateViewModel"), climateViewModel);
    context->setContextProperty(QStringLiteral("mediaViewModel"), mediaViewModel);
    context->setContextProperty(QStringLiteral("navigationViewModel"), navigationViewModel);
    context->setContextProperty(QStringLiteral("vehicleControls"), vehicleControls);
    context->setContextProperty(QStringLiteral("settingsViewModel"), settingsViewModel);
    context->setContextProperty(QStringLiteral("captureDirectory"), parser.value(captureOption));
    context->setContextProperty(QStringLiteral("showcaseDirectory"), parser.value(showcaseOption));
    context->setContextProperty(QStringLiteral("showcaseHoldMs"), parser.isSet(showcaseHoldOption) ? 15000 : 0);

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
