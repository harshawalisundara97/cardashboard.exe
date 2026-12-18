# Build and release guide

The app uses Qt **6.10.2** and qmake. All QML is compiled into the binary, so a deployed build needs only the Qt runtime, plugins and QML modules next to it.

## macOS

Requirements: Xcode (or its command line tools) and Qt 6.10 for macOS (`~/Qt/6.10.2/macos` below).

### Development build
```bash
mkdir -p build && cd build
~/Qt/6.10.2/macos/bin/qmake ../SmartCarDashboard.pro
make -j$(sysctl -n hw.ncpu)
./SmartCarDashboard.app/Contents/MacOS/SmartCarDashboard
```

### Release package
```bash
scripts/package-macos.sh ~/Qt/6.10.2/macos
```
This script:
1. Builds Release in `build/release/`.
2. Copies the app to `build/macpkg/` and runs `macdeployqt -qmldir=qml`.
3. Removes Qt modules the app never imports (Qt 3D, SQL, Virtual Keyboard, other Controls styles and so on), then checks that no plugin is left without its framework.
4. Ad-hoc signs the bundle and writes `release/macOS/SmartCarDashboard-macOS.zip` (about 35 MB, with `README-macOS.txt`).

Verified on macOS (Apple silicon): the unzipped bundle passes all `--capture` behaviour checks when run with an empty environment. `DYLD_PRINT_LIBRARIES` shows every Qt library loading from inside the bundle and none from the Qt install.

The bundle is arm64 only and not notarized. Recipients open it the first time with right-click → **Open**.

> Note: Qt 6.10.2's `qyieldcpu.h` trips a `__yield` implicit-declaration error with some newer macOS SDKs. `SmartCarDashboard.pro` downgrades it to a warning on macOS.

## Windows

### With GitHub Actions (recommended)
`.github/workflows/windows-build.yml` runs on `windows-2022` for pushes to `main`, pull requests, `v*` tags and manual runs (**Actions → Windows build → Run workflow**). It:

1. Installs Qt 6.10.2 `win64_msvc2022_64` and sets up MSVC x64.
2. Runs `qmake CONFIG+=release` and `nmake`.
3. Runs `windeployqt --release --qmldir qml` and copies the MSVC runtime DLLs next to the exe, so no Visual C++ Redistributable install is needed.
4. Checks that the package contains the required DLLs, the `qwindows` platform plugin and the QML modules (Controls Basic, Layouts, Shapes, Particles).
5. Creates `SmartCarDashboard-Windows-x64.zip` and builds `SmartCarDashboard-Windows-x64-Setup.exe` with Inno Setup (`release/windows/installer.iss`).
6. Smoke-tests the packaged exe with a `PATH` that contains only Windows system folders. It runs the `--capture` tour and fails on any `CHECK FAIL`, then uploads the screenshots it took on Windows.
7. Uploads the ZIP and installer as run artifacts, and attaches them to a GitHub Release when the ref is a `v*` tag.

To publish a release:
```bash
git tag v1.0.0
git push origin v1.0.0
```

### Locally on Windows 10/11
Requirements: Visual Studio 2022 (Desktop C++ workload) and Qt 6.10.2 MSVC 2022 64-bit. In an **x64 Native Tools Command Prompt for VS 2022**:
```bat
set PATH=C:\Qt\6.10.2\msvc2022_64\bin;%PATH%
mkdir build-win && cd build-win
qmake ..\SmartCarDashboard.pro "CONFIG-=debug_and_release" "CONFIG+=release"
nmake
mkdir ..\dist\SmartCarDashboard
copy SmartCarDashboard.exe ..\dist\SmartCarDashboard\
windeployqt --release --qmldir ..\qml --no-translations ..\dist\SmartCarDashboard\SmartCarDashboard.exe
```
Then copy `%VCToolsRedistDir%x64\Microsoft.VC143.CRT\*.dll` and `release\windows\README-Windows.txt` into `dist\SmartCarDashboard`, and zip the folder.

## Screenshots

```bash
# Portfolio set (15 images, file names used by the README)
./SmartCarDashboard.app/Contents/MacOS/SmartCarDashboard --showcase "$PWD/../showcase/screenshots"
# QA tour with behaviour checks (12 images, used in docs/screenshots)
./SmartCarDashboard.app/Contents/MacOS/SmartCarDashboard --capture /path/to/output
```
Both modes render the live window with `grabToImage`, at the display's pixel ratio (2880 × 1556 on a Retina display at the default window size). There is no cursor or desktop in the frame, and no Screen Recording permission is needed. `--showcase-hold` pauses 15 s on each staged screen for visual review.

Rebuild the screenshot ZIP after re-capturing:
```bash
cd showcase && rm -f SmartCarDashboard-Screenshots.zip && zip -X -r SmartCarDashboard-Screenshots.zip screenshots -x '*.DS_Store'
```
