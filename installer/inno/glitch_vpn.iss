; ============================================================================
; Glitch VPN — Inno Setup 6 Installer
; ============================================================================
; Build:  ISCC /DMyAppVersion=x.y.z glitch_vpn.iss
; Or use: dart run tools/release.dart --platform windows
; ============================================================================

; --- Preprocessor defines (override via /D on ISCC command line) ------------
#define MyAppName      "Glitch VPN"
; MyAppExeName is also in lib/data/vpn/routing_rules_service.dart (ownExecutableNames).
#define MyAppExeName   "glitch.exe"
#define MyAppPublisher "Glitch VPN"
#define MyAppURL       "https://app.glitch.zone"

#ifndef MyAppVersion
  #define MyAppVersion "0.0.0"
#endif
#ifndef SourceDir
  #define SourceDir "..\..\build\windows\x64\runner\Release"
#endif
#ifndef ServiceSource
  #define ServiceSource "..\..\plugins\glitch_vpn_core\libxrayawg\build_output\ffi\windows\glitch_vpn_core_service.exe"
#endif
#ifndef OutputPath
  #define OutputPath "..\..\build\installers\inno"
#endif

; ============================================================================
; [Setup]
; ============================================================================
[Setup]
AppId={{E7D81312-2FF2-49F9-AD6E-7DD6FBF31E75}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppVerName={#MyAppName} {#MyAppVersion}
AppPublisher={#MyAppPublisher}
AppPublisherURL={#MyAppURL}
AppSupportURL={#MyAppURL}
DefaultDirName={autopf}\{#MyAppName}
DefaultGroupName={#MyAppName}
DisableProgramGroupPage=yes
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
PrivilegesRequired=admin
OutputDir={#OutputPath}
OutputBaseFilename=glitch_vpn_setup
SetupIconFile=..\..\windows\runner\resources\app_icon.ico
UninstallDisplayIcon={app}\{#MyAppExeName}
VersionInfoVersion={#MyAppVersion}
VersionInfoCompany={#MyAppPublisher}
VersionInfoProductName={#MyAppName}
Compression=lzma2/ultra64
SolidCompression=yes
WizardStyle=modern
MinVersion=10.0
CloseApplications=yes
RestartApplications=yes
UsePreviousAppDir=yes
; Optional wizard images (recommended sizes: 164x314 and 55x58)
; WizardImageFile=..\..\assets\wizard_sidebar.bmp
; WizardSmallImageFile=..\..\assets\wizard_small.bmp

; ============================================================================
; [Languages] — all six supported locales
; ============================================================================
[Languages]
Name: "english";           MessagesFile: "compiler:Default.isl";
Name: "russian";           MessagesFile: "compiler:Languages\Russian.isl";
Name: "turkish";           MessagesFile: "compiler:Languages\Turkish.isl";
Name: "chinesesimplified"; MessagesFile: "compiler:Languages\ChineseSimplified.isl";
Name: "spanish";           MessagesFile: "compiler:Languages\Spanish.isl";
Name: "german";            MessagesFile: "compiler:Languages\German.isl";

; ============================================================================
; [Tasks] — optional extras during installation
; ============================================================================
[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"

; ============================================================================
; [Files] — application files + service binary
; ============================================================================
[Files]
Source: "{#SourceDir}\*";    DestDir: "{app}"; Flags: recursesubdirs ignoreversion
Source: "{#ServiceSource}";  DestDir: "{app}"; Flags: ignoreversion

; ============================================================================
; [Icons] — Start Menu + optional Desktop shortcut
; ============================================================================
[Icons]
Name: "{group}\{#MyAppName}";       Filename: "{app}\{#MyAppExeName}"
Name: "{commondesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon

; ============================================================================
; [Registry] — glitchvpn:// deep-link protocol handler
; ============================================================================
[Registry]
Root: HKA; Subkey: "Software\Classes\glitchvpn";                       ValueType: string; ValueData: "URL:Glitch VPN Protocol"; Flags: uninsdeletekey
Root: HKA; Subkey: "Software\Classes\glitchvpn";                       ValueName: "URL Protocol"; ValueType: string; ValueData: ""
Root: HKA; Subkey: "Software\Classes\glitchvpn\DefaultIcon";           ValueType: string; ValueData: "{app}\{#MyAppExeName},0"
Root: HKA; Subkey: "Software\Classes\glitchvpn\shell\open\command";    ValueType: string; ValueData: """{app}\{#MyAppExeName}"" ""%1"""

; ============================================================================
; [Code] — service management + MSI-to-Inno migration
; ============================================================================
[Code]
const
  SERVICE_NAME = 'GlitchVpnCore';

// ---------------------------------------------------------------------------
//  Service helpers
// ---------------------------------------------------------------------------
function IsServiceInstalled: Boolean;
var
  RC: Integer;
begin
  if Exec('sc.exe', 'query ' + SERVICE_NAME, '', SW_HIDE, ewWaitUntilTerminated, RC) then
    Result := (RC = 0)
  else
    Result := False;
end;

procedure StopService;
var RC: Integer;
begin
  Log('Stopping service ' + SERVICE_NAME);
  Exec('sc.exe', 'stop ' + SERVICE_NAME, '', SW_HIDE, ewWaitUntilTerminated, RC);
  Sleep(3000);
end;

procedure DeleteService;
var RC: Integer;
begin
  Log('Deleting service ' + SERVICE_NAME);
  Exec('sc.exe', 'delete ' + SERVICE_NAME, '', SW_HIDE, ewWaitUntilTerminated, RC);
  Sleep(1000);
end;

procedure InstallAndStartService;
var
  RC: Integer;
  BinPath: String;
begin
  BinPath := ExpandConstant('{app}\glitch_vpn_core_service.exe');

  if IsServiceInstalled then
  begin
    StopService;
    Log('Service exists — updating binPath');
    Exec('sc.exe', 'config ' + SERVICE_NAME + ' binPath= "' + BinPath + '"',
         '', SW_HIDE, ewWaitUntilTerminated, RC);
  end
  else
  begin
    Log('Creating service ' + SERVICE_NAME);
    Exec('sc.exe',
         'create ' + SERVICE_NAME +
         ' binPath= "' + BinPath + '"' +
         ' start= auto obj= LocalSystem' +
         ' DisplayName= "Glitch VPN Core Service"',
         '', SW_HIDE, ewWaitUntilTerminated, RC);
    Exec('sc.exe',
         'description ' + SERVICE_NAME + ' "Manages VPN tunnels for Glitch VPN"',
         '', SW_HIDE, ewWaitUntilTerminated, RC);
  end;

  Log('Starting service ' + SERVICE_NAME);
  Exec('sc.exe', 'start ' + SERVICE_NAME, '', SW_HIDE, ewWaitUntilTerminated, RC);
end;

// ---------------------------------------------------------------------------
//  MSI migration — find & silently uninstall old WiX-based MSI
// ---------------------------------------------------------------------------
function GetMsiProductCode: String;
var
  SubKey: String;
  Keys: TArrayOfString;
  I: Integer;
  DisplayName, UninstallStr: String;
begin
  Result := '';
  SubKey := 'SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall';
  if RegGetSubkeyNames(HKLM, SubKey, Keys) then
  begin
    for I := 0 to GetArrayLength(Keys) - 1 do
    begin
      if RegQueryStringValue(HKLM, SubKey + '\' + Keys[I], 'DisplayName', DisplayName) then
      begin
        if (DisplayName = '{#MyAppName}') then
        begin
          if RegQueryStringValue(HKLM, SubKey + '\' + Keys[I], 'UninstallString', UninstallStr) then
          begin
            if Pos('MsiExec', UninstallStr) > 0 then
            begin
              Result := Keys[I];
              Log('Found old MSI product code: ' + Result);
              Exit;
            end;
          end;
        end;
      end;
    end;
  end;
end;

procedure UninstallOldMsi;
var
  ProductCode: String;
  RC: Integer;
begin
  ProductCode := GetMsiProductCode;
  if ProductCode <> '' then
  begin
    Log('Removing old MSI installation: ' + ProductCode);
    Exec('msiexec.exe', '/x' + ProductCode + ' /qn', '', SW_HIDE, ewWaitUntilTerminated, RC);
    Sleep(3000);
  end;
end;

// ---------------------------------------------------------------------------
//  Update detection — find existing install (Inno or MSI)
// ---------------------------------------------------------------------------
function GetExistingInstallDir: String;
var
  InnoKey, MsiKey: String;
  Keys: TArrayOfString;
  I: Integer;
  DisplayName, InstallDir: String;
begin
  Result := '';

  { Check previous Inno Setup install via AppId }
  InnoKey := 'SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\{#SetupSetting("AppId")}_is1';
  if RegQueryStringValue(HKLM, InnoKey, 'InstallLocation', InstallDir) then
  begin
    if InstallDir <> '' then
    begin
      Result := RemoveBackslashUnlessRoot(InstallDir);
      Log('Found existing Inno install at: ' + Result);
      Exit;
    end;
  end;

  { Check old MSI install }
  MsiKey := 'SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall';
  if RegGetSubkeyNames(HKLM, MsiKey, Keys) then
  begin
    for I := 0 to GetArrayLength(Keys) - 1 do
    begin
      if RegQueryStringValue(HKLM, MsiKey + '\' + Keys[I], 'DisplayName', DisplayName) then
      begin
        if (DisplayName = '{#MyAppName}') then
        begin
          if RegQueryStringValue(HKLM, MsiKey + '\' + Keys[I], 'InstallLocation', InstallDir) then
          begin
            if InstallDir <> '' then
            begin
              Result := RemoveBackslashUnlessRoot(InstallDir);
              Log('Found existing MSI install at: ' + Result);
              Exit;
            end;
          end;
        end;
      end;
    end;
  end;
end;

function IsUpgrade: Boolean;
begin
  Result := (GetExistingInstallDir <> '') or (GetMsiProductCode <> '');
end;

// ---------------------------------------------------------------------------
//  Wizard customization — skip pages on upgrade
// ---------------------------------------------------------------------------
function ShouldSkipPage(PageID: Integer): Boolean;
begin
  Result := False;
  if IsUpgrade then
  begin
    if (PageID = wpLicense) or (PageID = wpSelectDir) or (PageID = wpSelectProgramGroup) then
      Result := True;
  end;
end;

procedure InitializeWizard;
var
  ExistingDir: String;
begin
  ExistingDir := GetExistingInstallDir;
  if ExistingDir <> '' then
  begin
    WizardForm.DirEdit.Text := ExistingDir;
    Log('Pre-filled install dir from existing installation: ' + ExistingDir);
  end;

  if IsUpgrade then
    WizardForm.WelcomeLabel2.Caption :=
      'Setup will update {#MyAppName} to version {#MyAppVersion}.'#13#10#13#10 +
      'Click Next to continue.';
end;

// ---------------------------------------------------------------------------
//  Installer event hooks
// ---------------------------------------------------------------------------

{ Called before files are copied -- kill app, stop service, remove old MSI }
function PrepareToInstall(var NeedsRestart: Boolean): String;
var
  RC: Integer;
begin
  Result := '';
  { Force-close the GUI app -- WM_CLOSE may just hide to tray }
  Exec('taskkill.exe', '/F /IM {#MyAppExeName}', '', SW_HIDE, ewWaitUntilTerminated, RC);
  Sleep(1000);
  if IsServiceInstalled then
    StopService;
  UninstallOldMsi;
end;

{ Called after files are copied -- create/update & start the service }
procedure CurStepChanged(CurStep: TSetupStep);
begin
  if CurStep = ssPostInstall then
    InstallAndStartService;
end;

{ Called during uninstall -- stop & remove the service }
procedure CurUninstallStepChanged(CurUninstallStep: TUninstallStep);
begin
  if CurUninstallStep = usUninstall then
  begin
    if IsServiceInstalled then
    begin
      StopService;
      DeleteService;
    end;
  end;
end;
