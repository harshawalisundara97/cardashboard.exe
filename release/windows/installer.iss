; Inno Setup script for the Windows installer. Built by
; .github/workflows/windows-build.yml from the windeployqt output folder:
;   iscc /DAppVersion=1.0.0 /DSourceDir=<dist\SmartCarDashboard> installer.iss
#ifndef AppVersion
  #define AppVersion "1.0.0"
#endif
#ifndef SourceDir
  #error SourceDir must point at the deployed SmartCarDashboard folder
#endif

[Setup]
AppId={{6F3C2B1E-8D4A-4E2B-9C61-5A7D3E2F9B10}
AppName=Smart Car Dashboard
AppVersion={#AppVersion}
AppPublisher=Harsha
DefaultDirName={autopf}\SmartCarDashboard
DefaultGroupName=Smart Car Dashboard
UninstallDisplayIcon={app}\SmartCarDashboard.exe
OutputBaseFilename=SmartCarDashboard-Windows-x64-Setup
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
MinVersion=10.0
PrivilegesRequired=lowest
PrivilegesRequiredOverridesAllowed=dialog
Compression=lzma2
SolidCompression=yes
WizardStyle=modern

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"

[Files]
Source: "{#SourceDir}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{group}\Smart Car Dashboard"; Filename: "{app}\SmartCarDashboard.exe"
Name: "{group}\Uninstall Smart Car Dashboard"; Filename: "{uninstallexe}"
Name: "{autodesktop}\Smart Car Dashboard"; Filename: "{app}\SmartCarDashboard.exe"; Tasks: desktopicon

[Run]
Filename: "{app}\SmartCarDashboard.exe"; Description: "{cm:LaunchProgram,Smart Car Dashboard}"; Flags: nowait postinstall skipifsilent
