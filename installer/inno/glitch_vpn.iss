; ============================================================================
; Glitch — Inno Setup 6 Installer
; ============================================================================
; Build:  flutter build windows --release, then ISCC /DMyAppVersion=x.y.z glitch_vpn.iss
; ============================================================================

; --- Preprocessor defines (override via /D on ISCC command line) ------------
; The name a user reads. Also appName in lib/i18n, clientName in
; lib/core/client_name.dart, app_name in
; android/app/src/main/res/values/strings.xml, kGlitchWindowTitle in
; windows/runner/win32_window.h, FileDescription and ProductName in
; windows/runner/Runner.rc, kRunValue in windows/runner/windows_tray.cpp, the
; title in web/index.html, name in web/manifest.json, and CFBundleDisplayName
; and CFBundleName in ios/Runner/Info.plist.
#define MyAppName      "Glitch"
; Shown for GlitchVpnCore. The service's own name stays GlitchVpnCore.
#define ServiceDisplayName MyAppName + " Core Service"
#define ServiceDescription "Manages VPN tunnels for " + MyAppName
; The DisplayName the WiX package registers. An Inno upgrade is matched by AppId.
#define MsiDisplayName "Glitch VPN"
; MyAppExeName is also in lib/data/vpn/routing_rules_service.dart (ownExecutableNames).
#define MyAppExeName   "glitch.exe"
; The proprietary layout's executable; also in ownExecutableNames, beside MyAppExeName.
#define LegacyAppExeName "glitch_vpn.exe"
#define MyAppPublisher "The Glitch Authors"
#define MyAppURL       "https://glitch-vpn.github.io/docs"

#ifndef MyAppVersion
  #define MyAppVersion "0.0.0"
#endif
#ifndef SourceDir
  #define SourceDir "..\..\build\windows\x64\runner\Release"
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
; A LocalSystem service binary must not land in a folder that users can write.
DisableDirPage=yes
RedirectionGuard=yes
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
PrivilegesRequired=admin
OutputDir={#OutputPath}
OutputBaseFilename=Glitch-setup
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
; [CustomMessages] — the Start-menu item that turns the kill switch off. Each holds the locale's
; term for the setting (settings.killSwitch.title in lib/i18n), so a Start-menu search for it finds the item.
; ============================================================================
[CustomMessages]
english.KillSwitchOffItem=Turn off Glitch kill switch
russian.KillSwitchOffItem=Выключить kill switch Glitch
turkish.KillSwitchOffItem=Glitch kill switch'i kapat
chinesesimplified.KillSwitchOffItem=关闭 Glitch 断网保护
spanish.KillSwitchOffItem=Desactivar Kill switch de Glitch
german.KillSwitchOffItem=Glitch Kill Switch ausschalten

; ============================================================================
; [Tasks] — optional extras during installation
; ============================================================================
[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"

; ============================================================================
; [Files] — the Windows build folder, which holds the service binary beside the app
; ============================================================================
[Files]
; The portable marker and user data belong beside an unpacked copy only.
; Same names as lib/data/app_folders.dart, windows/runner/utils.cpp, and .github/workflows/release.yml.
Source: "{#SourceDir}\*"; DestDir: "{app}"; Excludes: "portable,userdata"; Flags: recursesubdirs ignoreversion

; ============================================================================
; [InstallDelete] — files of the earlier layout, which an update leaves behind
; ============================================================================
[InstallDelete]
Type: files; Name: "{app}\{#LegacyAppExeName}"
Type: files; Name: "{app}\libxrayawg.dll"
Type: files; Name: "{app}\glitch_vpn_core_plugin.dll"

; ============================================================================
; [Icons] — Start Menu + optional Desktop shortcut
; ============================================================================
[Icons]
Name: "{group}\{#MyAppName}";       Filename: "{app}\{#MyAppExeName}"
Name: "{group}\{cm:KillSwitchOffItem}"; Filename: "{app}\glitch_vpn_core_service.exe"; Parameters: "repair"; AfterInstall: SetShortcutRunAsAdministrator; Flags: createonlyiffileexists
Name: "{commondesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon

; ============================================================================
; [Registry] — glitch:// deep-link protocol handler
; ============================================================================
[Registry]
Root: HKA; Subkey: "Software\Classes\glitch";                       ValueType: string; ValueData: "URL:Glitch Protocol"; Flags: uninsdeletekey
Root: HKA; Subkey: "Software\Classes\glitch";                       ValueName: "URL Protocol"; ValueType: string; ValueData: ""
Root: HKA; Subkey: "Software\Classes\glitch\DefaultIcon";           ValueType: string; ValueData: "{app}\{#MyAppExeName},0"
Root: HKA; Subkey: "Software\Classes\glitch\shell\open\command";    ValueType: string; ValueData: """{app}\{#MyAppExeName}"" ""%1"""

; ============================================================================
; [Code] — service management + MSI-to-Inno migration
; ============================================================================
[Code]
const
  SERVICE_NAME = 'GlitchVpnCore';
  { The service's own home folder and registry key, defined by libglitchcore. }
  SERVICE_HOME_NAME = 'GlitchVpnCore';
  SERVICE_REGISTRY_KEY = 'SOFTWARE\glitch_vpn_core';
  { Owner and group Administrators and SYSTEM; a protected DACL of SYSTEM and
    Administrators with full control, inherited by children. }
  SERVICE_HOME_DESCRIPTOR = 'O:BAG:SYD:PAI(A;OICI;FA;;;SY)(A;OICI;FA;;;BA)';
  SDDL_REVISION_1 = 1;
  { Second byte of the shortcut's LinkFlags dword at offset $14. Bit $20 is
    SLDF_RUNAS_USER, which Explorer reads as Run as administrator. }
  SHORTCUT_RUN_AS_ADMINISTRATOR_OFFSET = 21;
  SHORTCUT_RUN_AS_ADMINISTRATOR_BIT = $20;
  { kRunKey and kRunValue in windows/runner/windows_tray.cpp. A release build
    writes Glitch; a debug build writes GlitchDebug. }
  RUN_KEY = 'Software\Microsoft\Windows\CurrentVersion\Run';
  RUN_VALUE = 'Glitch';
  RUN_VALUE_DEBUG = 'GlitchDebug';

// ---------------------------------------------------------------------------
//  Service helpers
// ---------------------------------------------------------------------------
{ Text for a single-quoted PowerShell string: it ends the string at the ASCII
  apostrophe and at the typographic single quotes U+2018 to U+201B alike, and a
  doubled one stands for itself. }
function QuoteForPowerShell(const Text: String): String;
begin
  Result := Text;
  StringChangeEx(Result, '''', '''''', True);
  StringChangeEx(Result, #$2018, #$2018#$2018, True);
  StringChangeEx(Result, #$2019, #$2019#$2019, True);
  StringChangeEx(Result, #$201A, #$201A#$201A, True);
  StringChangeEx(Result, #$201B, #$201B#$201B, True);
end;

procedure RunAndLog(const FileName, Params, Description: String);
var
  RC: Integer;
begin
  if not Exec(FileName, Params, '', SW_HIDE, ewWaitUntilTerminated, RC) then
    Log(Description + ' could not start: ' + SysErrorMessage(RC))
  else if RC <> 0 then
    Log(Description + ' exited ' + IntToStr(RC))
  else
    Log(Description + ' succeeded');
end;

{ Force-closes the app, whose window may only hide to the tray, and the earlier
  layout's executable, by the path they run from: another vendor's program of the
  same name is left alone. }
procedure StopAppProcesses;
var
  RC: Integer;
  AppDir: String;
begin
  AppDir := QuoteForPowerShell(ExpandConstant('{app}\'));
  Exec(ExpandConstant('{sys}\WindowsPowerShell\v1.0\powershell.exe'),
       '-NoProfile -NonInteractive -Command "Get-CimInstance Win32_Process | ' +
       'Where-Object { $_.ExecutablePath -and ' +
       '$_.ExecutablePath.StartsWith(''' + AppDir + ''', [StringComparison]::OrdinalIgnoreCase) -and ' +
       '($_.Name -ieq ''{#MyAppExeName}'' -or $_.Name -ieq ''{#LegacyAppExeName}'') } | ' +
       'ForEach-Object { Stop-Process -Id $_.ProcessId -Force }"',
       '', SW_HIDE, ewWaitUntilTerminated, RC);
  Sleep(1000);
end;

{ The app writes its own Run value, so the installer has none to remove. }
procedure RemoveLaunchAtSignIn;
begin
  if RegDeleteValue(HKCU, RUN_KEY, RUN_VALUE) then
    Log('Removed Run entry ' + RUN_VALUE);
  if RegDeleteValue(HKCU, RUN_KEY, RUN_VALUE_DEBUG) then
    Log('Removed Run entry ' + RUN_VALUE_DEBUG);
end;

function IsServiceInstalled: Boolean;
var
  RC: Integer;
begin
  if Exec('sc.exe', 'query ' + SERVICE_NAME, '', SW_HIDE, ewWaitUntilTerminated, RC) then
    Result := (RC = 0)
  else
    Result := False;
end;

{ Stops the service and waits up to 30 seconds for it to read Stopped: a file it
  holds open, such as the core's cache, blocks the move of its home. A service
  that does not exist counts as stopped. False when it is still running. }
function StopService: Boolean;
var RC: Integer;
begin
  Log('Stopping service ' + SERVICE_NAME);
  Exec('sc.exe', 'stop ' + SERVICE_NAME, '', SW_HIDE, ewWaitUntilTerminated, RC);
  Result := Exec(ExpandConstant('{sys}\WindowsPowerShell\v1.0\powershell.exe'),
                 '-NoProfile -NonInteractive -Command "$service = Get-Service ' + SERVICE_NAME +
                 ' -ErrorAction SilentlyContinue; if ($service) { try { ' +
                 '$service.WaitForStatus(''Stopped'', ''00:00:30'') } catch { exit 1 } }; exit 0"',
                 '', SW_HIDE, ewWaitUntilTerminated, RC) and (RC = 0);
  if not Result then
    Log('Service ' + SERVICE_NAME + ' did not stop');
end;

procedure DeleteService;
var RC: Integer;
begin
  Log('Deleting service ' + SERVICE_NAME);
  Exec('sc.exe', 'delete ' + SERVICE_NAME, '', SW_HIDE, ewWaitUntilTerminated, RC);
  Sleep(1000);
end;

{ The kill switch's persistent and boot-time filters keep the machine offline
  with no service left to remove them. A failing repair is logged and does not
  stop the caller. }
procedure RepairKillSwitchFilters;
var
  ServiceBinary: String;
begin
  ServiceBinary := ExpandConstant('{app}\glitch_vpn_core_service.exe');
  if not FileExists(ServiceBinary) then
  begin
    Log('glitch_vpn_core_service.exe repair skipped: the service binary is absent');
    Exit;
  end;
  RunAndLog(ServiceBinary, 'repair', 'glitch_vpn_core_service.exe repair');
end;

procedure SetShortcutRunAsAdministrator;
var
  LinkPath: String;
  Stream: TFileStream;
  Flag: AnsiString;
begin
  LinkPath := ExpandConstant('{group}\') + CustomMessage('KillSwitchOffItem') + '.lnk';
  try
    Stream := TFileStream.Create(LinkPath, fmOpenReadWrite);
    try
      if Stream.Size <= SHORTCUT_RUN_AS_ADMINISTRATOR_OFFSET then
      begin
        Log('Shortcut is too short to mark Run as administrator: ' + LinkPath);
        Exit;
      end;
      if Stream.Seek(SHORTCUT_RUN_AS_ADMINISTRATOR_OFFSET, soFromBeginning) <> SHORTCUT_RUN_AS_ADMINISTRATOR_OFFSET then
      begin
        Log('Could not reach the shortcut flag: ' + LinkPath);
        Exit;
      end;
      SetLength(Flag, 1);
      Stream.ReadBuffer(Flag, Length(Flag));
      Flag[1] := Chr(Ord(Flag[1]) or SHORTCUT_RUN_AS_ADMINISTRATOR_BIT);
      if Stream.Seek(SHORTCUT_RUN_AS_ADMINISTRATOR_OFFSET, soFromBeginning) <> SHORTCUT_RUN_AS_ADMINISTRATOR_OFFSET then
      begin
        Log('Could not reach the shortcut flag: ' + LinkPath);
        Exit;
      end;
      Stream.WriteBuffer(Flag, Length(Flag));
      Log('Shortcut runs as administrator: ' + LinkPath);
    finally
      Stream.Free;
    end;
  except
    Log('Could not mark the shortcut Run as administrator: ' + GetExceptionMessage);
  end;
end;

// ---------------------------------------------------------------------------
//  Service home — %ProgramData%\GlitchVpnCore, reachable by SYSTEM and the
//  Administrators alone. The service runs as LocalSystem and trusts what is in
//  it, so no standard user may create, own or write into it. Accounts are named
//  by well-known SID aliases: built-in accounts have localised names.
// ---------------------------------------------------------------------------
function ServiceHomeDir: String;
begin
  Result := ExpandConstant('{commonappdata}\') + SERVICE_HOME_NAME;
end;

type
  { The setup program is a 32-bit process: a pointer is a Cardinal. }
  TSecurityAttributes = record
    Length: Cardinal;
    SecurityDescriptor: Cardinal;
    InheritHandle: Cardinal;
  end;

function ConvertStringSecurityDescriptorToSecurityDescriptorW(
  StringSecurityDescriptor: String; StringSDRevision: Cardinal;
  var SecurityDescriptor: Cardinal; SecurityDescriptorSize: Cardinal): Integer;
  external 'ConvertStringSecurityDescriptorToSecurityDescriptorW@advapi32.dll stdcall';

function CreateDirectoryW(PathName: String; var Attributes: TSecurityAttributes): Integer;
  external 'CreateDirectoryW@kernel32.dll stdcall';

function LocalFree(Memory: Cardinal): Cardinal;
  external 'LocalFree@kernel32.dll stdcall';

{ Creates Dir holding its descriptor from the first instant, so there is no moment at
  which another user could reach it. False when it already exists or cannot be made. }
function CreateRestrictedDirectory(const Dir: String): Boolean;
var
  Attributes: TSecurityAttributes;
  Descriptor: Cardinal;
begin
  Result := False;
  if ConvertStringSecurityDescriptorToSecurityDescriptorW(
       SERVICE_HOME_DESCRIPTOR, SDDL_REVISION_1, Descriptor, 0) = 0 then
  begin
    Log('Cannot build the security descriptor');
    Exit;
  end;
  try
    Attributes.Length := SizeOf(Attributes);
    Attributes.SecurityDescriptor := Descriptor;
    Attributes.InheritHandle := 0;
    Result := CreateDirectoryW(Dir, Attributes) <> 0;
    if not Result then
      Log('CreateDirectoryW failed: ' + SysErrorMessage(DLLGetLastError));
  finally
    LocalFree(Descriptor);
  end;
end;

{ True when something, a link included, is at Path. FindFirst sees a link itself
  where a plain existence check follows it. }
function PathHoldsAnything(const Path: String): Boolean;
var Find: TFindRec;
begin
  Result := FindFirst(Path, Find);
  if Result then
    FindClose(Find);
end;

{ Returns an error message, or '' once a fresh home holds its descriptor.
  Whatever is at the path, a folder, a link or a file, may have been made by a
  user: it is renamed aside, never adopted, since its owner could keep a handle
  that rewrites its ACL. A rename moves a link itself, not its target. }
function SecureServiceHome: String;
var
  Dir, Aside: String;
begin
  Result := '';
  Dir := ServiceHomeDir;
  Aside := '';

  if PathHoldsAnything(Dir) then
  begin
    Aside := Dir + '.old-' + GetDateTimeString('yyyymmddhhnnss', #0, #0) + '-' + IntToStr(Random(1000000000));
    Log('Moving ' + Dir + ' to ' + Aside);
    if not RenameFile(Dir, Aside) then
    begin
      Result := 'Cannot move ' + Dir + ' aside';
      Exit;
    end;
  end;

  if not CreateRestrictedDirectory(Dir) then
  begin
    Result := 'Cannot create ' + Dir;
    Exit;
  end;

  { DelTree does not follow a junction. }
  if Aside <> '' then
    DelTree(Aside, True, True, True);
end;

procedure RemoveServiceHome;
begin
  Log('Removing ' + ServiceHomeDir);
  DelTree(ServiceHomeDir, True, True, True);
  RegDeleteKeyIncludingSubkeys(HKLM64, SERVICE_REGISTRY_KEY);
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
    Log('Service exists — updating binPath, display name and description');
    Exec('sc.exe', 'config ' + SERVICE_NAME + ' binPath= "' + BinPath + '"',
         '', SW_HIDE, ewWaitUntilTerminated, RC);
    Exec('sc.exe',
         'config ' + SERVICE_NAME + ' DisplayName= "{#ServiceDisplayName}"',
         '', SW_HIDE, ewWaitUntilTerminated, RC);
    Exec('sc.exe',
         'description ' + SERVICE_NAME + ' "{#ServiceDescription}"',
         '', SW_HIDE, ewWaitUntilTerminated, RC);
  end
  else
  begin
    Log('Creating service ' + SERVICE_NAME);
    Exec('sc.exe',
         'create ' + SERVICE_NAME +
         ' binPath= "' + BinPath + '"' +
         ' start= auto obj= LocalSystem' +
         ' DisplayName= "{#ServiceDisplayName}"',
         '', SW_HIDE, ewWaitUntilTerminated, RC);
    Exec('sc.exe',
         'description ' + SERVICE_NAME + ' "{#ServiceDescription}"',
         '', SW_HIDE, ewWaitUntilTerminated, RC);
  end;

  { The service SID is in the process token only after a start with this type,
    and BFE hands the kill switch's boot-time filters to the service. Create and
    update both reach this before that start. }
  RunAndLog('sc.exe', 'sidtype ' + SERVICE_NAME + ' unrestricted',
    'sc sidtype ' + SERVICE_NAME + ' unrestricted');
  RunAndLog('sc.exe', 'config ' + SERVICE_NAME + ' start= auto depend= BFE',
    'sc config ' + SERVICE_NAME + ' start= auto depend= BFE');
  { A service that dies is started again: while it is down the kill switch holds
    WSL and other guests off the network, and nothing else would restart it. }
  RunAndLog('sc.exe', 'failure ' + SERVICE_NAME + ' reset= 86400 actions= restart/1000/restart/5000/restart/30000',
    'sc failure ' + SERVICE_NAME + ' restart');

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
        if (DisplayName = '{#MsiDisplayName}') then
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
        if (DisplayName = '{#MsiDisplayName}') then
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

{ Called before files are copied }
function PrepareToInstall(var NeedsRestart: Boolean): String;
begin
  Result := '';
  StopAppProcesses;
  if IsServiceInstalled and not StopService then
  begin
    Result := 'The service ' + SERVICE_NAME + ' did not stop.';
    Exit;
  end;
  UninstallOldMsi;
  Result := SecureServiceHome;
end;

{ Called after files are copied -- create/update & start the service }
procedure CurStepChanged(CurStep: TSetupStep);
begin
  if CurStep = ssPostInstall then
    InstallAndStartService;
end;

{ Repair runs first, while the service binary is still there. A close request
  only hides the window to the tray, so the process is ended before the service
  and the files go, and the Run entry is removed while nothing remains to write it. }
procedure CurUninstallStepChanged(CurUninstallStep: TUninstallStep);
begin
  if CurUninstallStep = usUninstall then
  begin
    RepairKillSwitchFilters;
    StopAppProcesses;
    RemoveLaunchAtSignIn;
    if IsServiceInstalled then
    begin
      StopService;
      DeleteService;
    end;
    RemoveServiceHome;
  end;
end;
