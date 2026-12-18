Smart Car Dashboard (Smart EV Cockpit) - Windows x64
====================================================

A simulated electric-vehicle digital cockpit built with Qt 6, QML and C++.
All vehicle data is simulated: no car, CAN bus, GPS or audio hardware is used.

Requirements
  - Windows 10 or Windows 11, 64-bit
  - A GPU/driver with Direct3D 11 (any PC from the last decade)
  - Nothing else: the Qt runtime and the Visual C++ runtime are included.

Run it
  1. Unzip the whole folder anywhere (for example to your Desktop).
     Do not move SmartCarDashboard.exe out of the folder.
  2. Double-click SmartCarDashboard.exe.
  If Windows SmartScreen says "Windows protected your PC", click
  "More info" then "Run anyway". The app is not code-signed.

Controls
  - Click anything on screen. The left rail switches screens.
  - Up / W accelerate, Down / S brake, 1-4 switch drive mode
    (Eco, Comfort, Sport, Performance).
  - Demo drive is on at start; using the pedals turns it off.

Optional
  SmartCarDashboard.exe --capture <folder>
    Runs a scripted tour of every screen, saves PNG screenshots to <folder>
    and quits.

Troubleshooting
  - Blank or black window on very old or virtual GPUs: run from a command
    prompt with software rendering:
        set QT_QUICK_BACKEND=software
        SmartCarDashboard.exe
  - Fonts look different from the macOS screenshots: the app uses Segoe UI on
    Windows because the macOS fonts (Avenir Next, Helvetica Neue) are not
    available.
