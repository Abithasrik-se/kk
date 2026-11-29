#define AppName "Kudukudupukaaran"
#define AppVersion "1.0.0"

[Setup]
AppId={{77D2977E-8591-4CE7-9F86-4B032EDC2341}
AppName={#AppName}
AppVersion={#AppVersion}
AppPublisher=Kudukudupukaaran
DefaultDirName={autopf}\Kudukudupukaaran
DefaultGroupName={#AppName}
UninstallDisplayIcon={app}\kudukudupukaaran.exe
OutputDir=..\..\dist
OutputBaseFilename=Kudukudupukaaran-Setup-{#AppVersion}
SetupIconFile=..\..\windows\runner\resources\app_icon.ico
ArchitecturesAllowed=x64
ArchitecturesInstallIn64BitMode=x64
PrivilegesRequired=admin
Compression=lzma2
SolidCompression=yes
WizardStyle=modern

[Files]
Source: "..\..\build\windows\x64\runner\Release\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs
Source: "..\..\dist\vc_redist.x64.exe"; DestDir: "{tmp}"; Flags: deleteafterinstall

[Icons]
Name: "{autoprograms}\{#AppName}"; Filename: "{app}\kudukudupukaaran.exe"
Name: "{autodesktop}\{#AppName}"; Filename: "{app}\kudukudupukaaran.exe"; Tasks: desktopicon

[Tasks]
Name: "desktopicon"; Description: "Create a desktop shortcut"; GroupDescription: "Additional shortcuts:"

[Run]
Filename: "{tmp}\vc_redist.x64.exe"; Parameters: "/install /quiet /norestart"; StatusMsg: "Installing Microsoft Visual C++ runtime..."; Flags: waituntilterminated runhidden; Check: not IsVCRedistInstalled
Filename: "{app}\kudukudupukaaran.exe"; Description: "Launch {#AppName}"; Flags: nowait postinstall skipifsilent

[Code]
function IsVCRedistInstalled: Boolean;
var
  Installed: Cardinal;
begin
  Result := RegQueryDWordValue(HKLM64, 'SOFTWARE\Microsoft\VisualStudio\14.0\VC\Runtimes\x64', 'Installed', Installed) and (Installed = 1);
end;
