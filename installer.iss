[Setup]
AppId={{B2C3D4E5-F6A7-8901-BCDE-F12345678901}
AppName=OpenClaw管理器
AppVersion=1.1.0
AppVerName=OpenClaw管理器 1.1.0
AppPublisher=Openclaw
DefaultDirName={autopf}\OpenClaw管理器
DefaultGroupName=OpenClaw管理器
OutputDir=..\build\windows\installer
OutputBaseFilename=OpenClaw管理器_1.1.0_Setup
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
Uninstallable=yes

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked

[Files]
Source: "build\windows\x64\runner\Release\data\*"; DestDir: "{app}\data"; Flags: ignoreversion recursesubdirs createallsubdirs
Source: "build\windows\x64\runner\Release\flutter_windows.dll"; DestDir: "{app}"; Flags: ignoreversion
Source: "build\windows\x64\runner\Release\openclaw_manager.exe"; DestDir: "{app}"; DestName: "OpenClaw管理器.exe"; Flags: ignoreversion

[Icons]
Name: "{group}\OpenClaw管理器"; Filename: "{app}\OpenClaw管理器.exe"
Name: "{autodesktop}\OpenClaw管理器"; Filename: "{app}\OpenClaw管理器.exe"; Tasks: desktopicon

[Run]
Filename: "{app}\OpenClaw管理器.exe"; Description: "{cm:LaunchProgram,OpenClaw管理器}"; Flags: nowait postinstall skipifsilent