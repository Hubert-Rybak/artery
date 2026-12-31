; Inno Setup packages the same binary as the portable zip.
#ifndef AppVersion
  #error AppVersion must be supplied by the release build
#endif
[Setup]
AppId={{0841810B-17BD-46EF-8931-42ACFAFFA099}
AppName=Artery
AppVersion={#AppVersion}
VersionInfoVersion={#AppVersion}.0
AppPublisher=Artery contributors
AppPublisherURL=https://github.com/Hubert-Rybak/artery
AppSupportURL=https://github.com/Hubert-Rybak/artery/issues
DefaultDirName={localappdata}\Programs\Artery
DisableProgramGroupPage=yes
PrivilegesRequired=lowest
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
MinVersion=10.0
SetupIconFile=..\assets\artery.ico
UninstallDisplayIcon={app}\Artery.exe
OutputDir=..\dist
OutputBaseFilename=Artery-Windows-x64-Setup
Compression=lzma2
SolidCompression=yes
WizardStyle=modern

[Files]
Source: "..\build\windows\Artery.exe"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\build\windows\vcruntime140.dll"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\build\windows\licenses\*"; DestDir: "{app}\licenses"; Flags: ignoreversion

[Icons]
Name: "{userprograms}\Artery"; Filename: "{app}\Artery.exe"

[Run]
Filename: "{app}\Artery.exe"; Description: "Open Artery"; Flags: nowait postinstall skipifsilent
