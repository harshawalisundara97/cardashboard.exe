# Windows release

This folder holds the Windows packaging inputs. The binaries are produced by GitHub Actions on a real Windows runner, because the development machine is macOS and cannot build or test a Windows executable.

| File | Purpose |
|---|---|
| `README-Windows.txt` | End-user instructions, shipped inside the ZIP and installer |
| `installer.iss` | Inno Setup script for `SmartCarDashboard-Windows-x64-Setup.exe` |

## Getting the Windows build

1. Push this repository to GitHub, or run **Actions → Windows build → Run workflow**.
2. When the run is green, download from the run's **Artifacts**:
   - `SmartCarDashboard-Windows-x64`: contains `SmartCarDashboard-Windows-x64.zip`
   - `SmartCarDashboard-Windows-x64-Setup`: contains the installer
   - `windows-smoke-test-screenshots`: screens the packaged app captured on Windows
3. For a public download link, push a tag such as `v1.0.0`. The workflow attaches the ZIP and installer to that GitHub Release.

The ZIP contains `SmartCarDashboard.exe`, the Qt 6.10.2 DLLs, the `platforms`, `styles`, `imageformats` and other plugins, the `qml/` modules (QtQuick, Controls Basic, Layouts, Shapes, Particles and others), the MSVC runtime DLLs and `README-Windows.txt`. It needs no Qt install and no Visual C++ Redistributable.

Target: Windows 10/11 x64, built with Qt 6.10.2 and MSVC 2022 in Release mode.
