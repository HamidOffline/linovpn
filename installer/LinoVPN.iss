#define MyAppName "LinoVPN"
#define MyAppVersion "4.0.0"
#define MyAppPublisher "LinoVPN"
#ifndef SourceDir
  #define SourceDir "client\build\windows\x64\runner\Release"
#endif
#ifndef OutputDir
  #define OutputDir "artifacts\packages"
#endif

[Setup]
AppId={{B1A91A0C-4D10-47A4-9D53-4C5F8A8F0E21}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppPublisher={#MyAppPublisher}
DefaultDirName={autopf}\LinoVPN
DefaultGroupName=LinoVPN
DisableProgramGroupPage=yes
PrivilegesRequired=admin
PrivilegesRequiredOverridesAllowed=dialog
ArchitecturesAllowed=x64
ArchitecturesInstallIn64BitMode=x64
UninstallDisplayName={#MyAppName}
UninstallDisplayIcon={app}\LinoVPN.exe
OutputDir={#OutputDir}
OutputBaseFilename=LinoVPN-Setup-x64
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
CloseApplications=yes
RestartApplications=no
SetupLogging=yes
VersionInfoVersion={#MyAppVersion}.0
VersionInfoCompany={#MyAppPublisher}
VersionInfoDescription=LinoVPN Windows VPN client
VersionInfoProductName={#MyAppName}

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "Create a desktop shortcut"; GroupDescription: "Additional icons:"; Flags: unchecked

[Files]
Source: "{#SourceDir}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{autoprograms}\LinoVPN"; Filename: "{app}\LinoVPN.exe"; WorkingDir: "{app}"
Name: "{autodesktop}\LinoVPN"; Filename: "{app}\LinoVPN.exe"; WorkingDir: "{app}"; Tasks: desktopicon

[Run]
Filename: "{app}\LinoVPN.exe"; Description: "Launch LinoVPN"; Flags: postinstall nowait skipifsilent
