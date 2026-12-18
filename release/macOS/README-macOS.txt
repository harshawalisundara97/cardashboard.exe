Smart Car Dashboard (Smart EV Cockpit) - macOS
==============================================

A simulated electric-vehicle digital cockpit built with Qt 6, QML and C++.
All vehicle data is simulated: no car, CAN bus, GPS or audio hardware is used.

Requirements
  - macOS 13 Ventura or later on Apple silicon (arm64).
  - Nothing else: Qt is bundled inside SmartCarDashboard.app.

Run it
  1. Unzip SmartCarDashboard-macOS.zip and drag SmartCarDashboard.app
     to Applications (or anywhere).
  2. The app is ad-hoc signed, not notarized, so the first launch is blocked.
     Right-click (Control-click) the app, choose Open, then Open again.
     On recent macOS versions you may instead need:
     System Settings > Privacy & Security > "Open Anyway".

Controls
  - Click anything on screen. The left rail switches screens.
  - Up / W accelerate, Down / S brake, 1-4 switch drive mode.

Optional
  SmartCarDashboard.app/Contents/MacOS/SmartCarDashboard --capture <folder>
    Scripted tour of every screen with behaviour checks; saves PNGs and quits.
