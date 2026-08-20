QT += core gui qml quick quickcontrols2

CONFIG += c++17

# Qt 6.10.2's qyieldcpu.h calls a __yield() builtin that some newer macOS SDKs
# report as available via __has_builtin() but don't actually provide a
# declaration for, which Clang escalates to a default error. Downgrade it
# back to a warning until this ships fixed upstream.
macos: QMAKE_CXXFLAGS += -Wno-error=implicit-function-declaration

TEMPLATE = app
TARGET = SmartCarDashboard

SOURCES += \
    src/main.cpp \
    src/models/VehicleState.cpp \
    src/simulation/VehicleSimulator.cpp \
    src/services/vehicle/VehicleService.cpp \
    src/viewmodels/DashboardViewModel.cpp

HEADERS += \
    src/models/VehicleState.h \
    src/simulation/IVehicleDataSource.h \
    src/simulation/VehicleSimulator.h \
    src/services/vehicle/VehicleService.h \
    src/viewmodels/DashboardViewModel.h

RESOURCES += resources/resources.qrc

# Default rules for deployment.
qnx: target.path = /tmp/$${TARGET}/bin
else: unix:!android: target.path = /opt/$${TARGET}/bin
!isEmpty(target.path): INSTALLS += target
