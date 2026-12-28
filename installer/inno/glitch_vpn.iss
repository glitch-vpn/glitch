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
; windows/runner/Runner.rc, kRunValue in windows/runner/windows_tray.cpp, and
; CFBundleDisplayName and CFBundleName in ios/Runner/Info.plist.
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
; A file's version resource holds numbers only: a candidate's "-rc.1" is left out of it.
#define MyAppNumericVersion Copy(MyAppVersion, 1, Pos("-", MyAppVersion + "-") - 1)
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
VersionInfoVersion={#MyAppNumericVersion}
VersionInfoCompany={#MyAppPublisher}
VersionInfoProductName={#MyAppName}
Compression=lzma2/ultra64
SolidCompression=yes
WizardStyle=modern
; Shown on an update alone (ShouldSkipPage), which closes a running app.
DisableWelcomePage=no
MinVersion=10.0
CloseApplications=yes
; PrepareToInstall ends the app, so Restart Manager has no process to bring
; back. An app that was running is started after the service, as the person.
RestartApplications=no
UsePreviousAppDir=yes
; Explorer caches an executable's icon by its path, which an update keeps. This
; has Setup tell Explorer to read the icons again; a button pinned to the taskbar
; keeps its picture until Explorer starts again.
ChangesAssociations=yes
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
; Shown on the welcome page when an existing install is found.
english.UpdateWelcome=Setup will update %1 to version %2.%n%nIf %1 is running, it will close and open again.%n%nClick Next to continue.
russian.UpdateWelcome=Установщик обновит %1 до версии %2.%n%nЕсли %1 запущен, он закроется и откроется снова.%n%nНажмите «Далее», чтобы продолжить.
turkish.UpdateWelcome=Kurulum, %1 uygulamasını %2 sürümüne güncelleyecek.%n%n%1 çalışıyorsa kapanıp yeniden açılacak.%n%nDevam etmek için İleri'ye tıklayın.
chinesesimplified.UpdateWelcome=安装程序会将 %1 更新到版本 %2。%n%n如果 %1 正在运行，它将关闭并重新打开。%n%n单击“下一步”继续。
spanish.UpdateWelcome=El programa actualizará %1 a la versión %2.%n%nSi %1 está abierto, se cerrará y se volverá a abrir.%n%nHaga clic en Siguiente para continuar.
german.UpdateWelcome=Das Setup aktualisiert %1 auf Version %2.%n%nWenn %1 läuft, wird es geschlossen und wieder geöffnet.%n%nKlicken Sie auf Weiter, um fortzufahren.

; Asked by the uninstaller, after its own question, about the servers and settings of the person who runs it.
english.Removing=%1 will be removed from this computer.
english.DeleteUserData=Delete servers, subscriptions and settings too
russian.Removing=%1 будет удалён с этого компьютера.
russian.DeleteUserData=Удалить также серверы, подписки и настройки
turkish.Removing=%1 bu bilgisayardan kaldırılacak.
turkish.DeleteUserData=Sunucuları, abonelikleri ve ayarları da sil
chinesesimplified.Removing=%1 将从此计算机中移除。
chinesesimplified.DeleteUserData=同时删除服务器、订阅和设置
spanish.Removing=%1 se eliminará de este equipo.
spanish.DeleteUserData=Eliminar también servidores, suscripciones y ajustes
german.Removing=%1 wird von diesem Computer entfernt.
german.DeleteUserData=Auch Server, Abos und Einstellungen löschen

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
Source: "start_as_desktop_user.ps1"; DestDir: "{tmp}"; Flags: dontcopy
; The uninstaller runs it from {app}, where it can still read it.
Source: "desktop_user_is_current.ps1"; DestDir: "{app}"; Flags: ignoreversion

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
; [Run] — the last page offers to start Glitch. Hidden when the installer has
; already started the app. Inno's LaunchProgram. Explorer opens the path in the
; desktop's own session, so the app is the person's and unelevated even when
; Setup itself is elevated.
; ============================================================================
[Run]
Filename: "{win}\explorer.exe"; Parameters: """{app}\{#MyAppExeName}"""; Description: "{cm:LaunchProgram,{#MyAppName}}"; Flags: postinstall nowait skipifsilent; Check: ShouldOfferLaunch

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
  { The service's own home folder, defined by libglitchcore. }
  SERVICE_HOME_NAME = 'GlitchVpnCore';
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
  { The app's data folders under %APPDATA% and %LOCALAPPDATA%, named by the
    executable's CompanyName in windows/runner/Runner.rc, then ProductName; and
    the key of windows/runner/windows_tray.cpp, which holds the Debug build's
    below it. }
  DATA_COMPANY_FOLDER = 'app.glitch.vpn';
  DATA_COMPANY_FOLDER_DEBUG = 'app.glitch.vpn.debug';
  DATA_PRODUCT_FOLDER = 'Glitch';
  SETTINGS_KEY = 'Software\Glitch';
  { From windows/runner/system_proxy_windows.cpp: kSavedProxyKey, kRestoreSwitch,
    and a PowerShell pattern for a command line with nothing but one of its
    switches after the executable. }
  SYSTEM_PROXY_KEY = 'Software\Glitch\SystemProxy';
  SYSTEM_PROXY_SWITCH_PATTERN = '^(\x22[^\x22]*\x22|\S+)\s+--(watch|restore|keep)-system-proxy[-=:\w]*\s*$';
  RESTORE_SYSTEM_PROXY_SWITCH = '--restore-system-proxy';
  { From windows/runner/hotspot_switch.cpp: kStopHotspotSwitch, and the exit code
    kHotspotOfAnotherCopy. }
  STOP_HOTSPOT_SWITCH = '--stop-hotspot';
  HOTSPOT_OF_ANOTHER_COPY = 3;
  { RunAppSwitch's own, for a switch that did not end in time. }
  SWITCH_TIMED_OUT = 258;
  { SavedStatePath in the core plugin's windows/hotspot.cpp: the person's own
    Mobile hotspot settings, there from the hotspot's start until its stop has
    put them back. }
  HOTSPOT_SAVED_FOLDER = '{localappdata}\glitch_vpn_core';
  HOTSPOT_SAVED_FILE = '{localappdata}\glitch_vpn_core\hotspot-saved.bin';

var
  { Running in Setup's own session. Kept when a later PrepareToInstall finds the
    app already closed. }
  AppWasRunning: Boolean;
  { Whether the installer really started the app after the update. }
  AppStarted: Boolean;
  { The person ticked the servers, subscriptions and settings to go too. }
  DeleteUserData: Boolean;
  { Why the person's own hotspot settings were not put back, for the log. }
  HotspotNotRestored: String;

// ---------------------------------------------------------------------------
//  Windows' own tools and modules
// ---------------------------------------------------------------------------
function SetEnvironmentVariable(Name, Value: String): Integer;
  external 'SetEnvironmentVariableW@kernel32.dll stdcall';

{ The same function: a null Value removes the variable. }
function RemoveEnvironmentVariable(Name: String; Value: Cardinal): Integer;
  external 'SetEnvironmentVariableW@kernel32.dll stdcall';

function GetEnvironmentStrings: Cardinal;
  external 'GetEnvironmentStringsW@kernel32.dll stdcall';

function FreeEnvironmentStrings(Variables: Cardinal): Integer;
  external 'FreeEnvironmentStringsW@kernel32.dll stdcall';

function TextLength(Text: Cardinal): Integer;
  external 'lstrlenW@kernel32.dll stdcall';

function CopyText(Copied: String; Text: Cardinal; Size: Integer): Cardinal;
  external 'lstrcpynW@kernel32.dll stdcall';

{ Removes every variable that chooses the .NET runtime, or what is loaded into it. }
procedure RemoveRuntimeVariables;
var
  Variables, Next: Cardinal;
  Variable, Name: String;
begin
  Variables := GetEnvironmentStrings;
  Next := Variables;
  while TextLength(Next) > 0 do
  begin
    SetLength(Variable, TextLength(Next));
    CopyText(Variable, Next, Length(Variable) + 1);
    Next := Next + Cardinal(Length(Variable) + 1) * 2;
    Name := Uppercase(Copy(Variable, 1, Pos('=', Variable) - 1));
    if (Pos('COR_', Name) = 1) or (Pos('COMPLUS_', Name) = 1) or (Pos('APPDOMAIN_MANAGER_', Name) = 1) then
      RemoveEnvironmentVariable(Name, 0);
  end;
  FreeEnvironmentStrings(Variables);
end;

{ Every program started from here on inherits this. PowerShell extends a
  PSModulePath equal to the machine's value, which may be Windows' folder alone:
  the folder twice equals neither that nor the usual one, and to it PowerShell
  adds only the folder under Program Files. }
procedure UseWindowsOwnToolsAndModules;
var
  Modules: String;
begin
  Modules := ExpandConstant('{sys}\WindowsPowerShell\v1.0\Modules');
  SetEnvironmentVariable('SystemRoot', ExpandConstant('{win}'));
  SetEnvironmentVariable('windir', ExpandConstant('{win}'));
  SetEnvironmentVariable('PATH', ExpandConstant('{sys};{win};{sys}\wbem'));
  SetEnvironmentVariable('PSModulePath', Modules + ';' + Modules);
  RemoveRuntimeVariables;
end;

function InitializeSetup: Boolean;
begin
  UseWindowsOwnToolsAndModules;
  Result := True;
end;

function InitializeUninstall: Boolean;
begin
  UseWindowsOwnToolsAndModules;
  Result := True;
end;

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

{ The exit code, or -1 when it could not start. }
function RunAndLog(const FileName, Params, Description: String): Integer;
var
  RC: Integer;
begin
  Result := -1;
  if not Exec(FileName, Params, '', SW_HIDE, ewWaitUntilTerminated, RC) then
  begin
    Log(Description + ' could not start: ' + SysErrorMessage(RC));
    Exit;
  end;
  Result := RC;
  if RC <> 0 then
    Log(Description + ' exited ' + IntToStr(RC))
  else
    Log(Description + ' succeeded');
end;

{ This install's app, by the path it runs from, in Setup's own session. A
  portable copy is another program and is left alone, and so is an app running
  for another person: it is closed with the rest but not started again in their
  name. The system proxy's helpers, the same executable, are not the app. The
  earlier layout's executable counts: an update replaces it in this same
  directory. }
function ThisInstallsAppIsRunning: Boolean;
var
  RC: Integer;
  AppExe, LegacyExe: String;
begin
  Result := False;
  AppExe := QuoteForPowerShell(ExpandConstant('{app}\{#MyAppExeName}'));
  LegacyExe := QuoteForPowerShell(ExpandConstant('{app}\{#LegacyAppExeName}'));
  if not Exec(ExpandConstant('{sys}\WindowsPowerShell\v1.0\powershell.exe'),
       '-NoProfile -NonInteractive -Command "' +
       '$session = (Get-Process -Id $PID).SessionId; ' +
       '$running = @(Get-CimInstance Win32_Process | Where-Object { $_.ExecutablePath -and ' +
       '$_.CommandLine -notmatch ''' + SYSTEM_PROXY_SWITCH_PATTERN + ''' -and (' +
       '$_.ExecutablePath.Equals(''' + AppExe + ''', [StringComparison]::OrdinalIgnoreCase) -or ' +
       '$_.ExecutablePath.Equals(''' + LegacyExe + ''', [StringComparison]::OrdinalIgnoreCase)) }); ' +
       'if ($running | Where-Object { $_.SessionId -eq $session }) { exit 0 } ' +
       'elseif ($running) { exit 2 } else { exit 1 }"',
       '', SW_HIDE, ewWaitUntilTerminated, RC) then
  begin
    Log('Could not tell whether {#MyAppName} is running: ' + SysErrorMessage(RC));
    Exit;
  end;
  Result := RC = 0;
  case RC of
    0: Log('{#MyAppName} is running');
    1: Log('{#MyAppName} is not running');
    2: Log('{#MyAppName} is running in another session and is not started again');
  else
    Log('Checking whether {#MyAppName} is running exited ' + IntToStr(RC));
  end;
end;

{ The same literal is afterUpdateArgument in lib/app/windows_tray.dart. The
  desktop's own shell starts it, so it runs as the person signed in and never
  elevated, however Setup was started. With no desktop shell in the session
  nothing starts. }
procedure StartAppAfterUpdate;
var
  RC: Integer;
begin
  ExtractTemporaryFile('start_as_desktop_user.ps1');
  if Exec(ExpandConstant('{sys}\WindowsPowerShell\v1.0\powershell.exe'),
       '-NoProfile -NonInteractive -ExecutionPolicy Bypass -File "' +
       ExpandConstant('{tmp}\start_as_desktop_user.ps1') + '" ' +
       '-File "' + ExpandConstant('{app}\{#MyAppExeName}') + '" ' +
       '-Arguments "--after-update" -Folder "' + RemoveBackslash(ExpandConstant('{app}')) + '"',
       '', SW_HIDE, ewWaitUntilTerminated, RC) and (RC = 0) then
  begin
    AppStarted := True;
    Log('Started {#MyAppName} after the update');
  end
  else
    Log('Did not start {#MyAppName} after the update: no desktop shell answered (' + IntToStr(RC) + ')');
end;

{ The last page's offer. Absent when the installer already started the app. }
function ShouldOfferLaunch: Boolean;
begin
  Result := not AppStarted;
end;

{ Force-closes the app, whose window may only hide to the tray, and the earlier
  layout's executable, by the path they run from: another vendor's program of the
  same name is left alone. The system proxy's helpers are the same executable and
  go last, with five seconds to put the proxy setting back: an app closed in
  another person's session is not started again to do it. }
procedure StopAppProcesses;
var
  RC: Integer;
  AppDir: String;
begin
  AppDir := QuoteForPowerShell(ExpandConstant('{app}\'));
  Exec(ExpandConstant('{sys}\WindowsPowerShell\v1.0\powershell.exe'),
       '-NoProfile -NonInteractive -Command "$ours = { Get-CimInstance Win32_Process | ' +
       'Where-Object { $_.ExecutablePath -and ' +
       '$_.ExecutablePath.StartsWith(''' + AppDir + ''', [StringComparison]::OrdinalIgnoreCase) -and ' +
       '($_.Name -ieq ''{#MyAppExeName}'' -or $_.Name -ieq ''{#LegacyAppExeName}'') } }; ' +
       '& $ours | Where-Object { $_.CommandLine -notmatch ''' + SYSTEM_PROXY_SWITCH_PATTERN + ''' } | ' +
       'ForEach-Object { Stop-Process -Id $_.ProcessId -Force }; ' +
       'for ($i = 0; $i -lt 20 -and (& $ours); $i++) { Start-Sleep -Milliseconds 250 }; ' +
       '& $ours | ForEach-Object { Stop-Process -Id $_.ProcessId -Force }"',
       '', SW_HIDE, ewWaitUntilTerminated, RC);
  Sleep(1000);
end;

{ Runs the app's own executable with one of its switches, for fifteen seconds at
  most. Only this version's is run, from the files Setup installed: an earlier
  one may not know the switch and would open its window. }
function RunAppSwitch(const Switch, Description: String): Integer;
begin
  Result := RunAndLog(ExpandConstant('{sys}\WindowsPowerShell\v1.0\powershell.exe'),
    '-NoProfile -NonInteractive -Command "$process = Start-Process -PassThru -FilePath ''' +
    QuoteForPowerShell(ExpandConstant('{app}\{#MyAppExeName}')) + ''' -ArgumentList ''' +
    Switch + '''; if (-not $process) { exit 1 }; $null = $process.Handle; ' +
    'if (-not $process.WaitForExit(15000)) { $process.Kill(); exit ' + IntToStr(SWITCH_TIMED_OUT) + ' }; exit $process.ExitCode"',
    Description);
end;

{ The hotspot outlives the app that started it. The stop deletes the saved file
  once the settings in it are back, so nothing runs when there is none. An
  uninstaller elevated with another account's credentials finds none in that
  account and leaves the hotspot as it is. }
procedure StopHotspot;
var
  RC: Integer;
begin
  if not FileExists(ExpandConstant(HOTSPOT_SAVED_FILE)) then
    Exit;
  RC := RunAppSwitch(STOP_HOTSPOT_SWITCH, 'Stopping the hotspot');
  case RC of
    0: HotspotNotRestored := 'the file could not be read';
    HOTSPOT_OF_ANOTHER_COPY: HotspotNotRestored := 'another copy of {#MyAppName} runs';
    SWITCH_TIMED_OUT: HotspotNotRestored := 'the stop did not end in time';
  else
    HotspotNotRestored := 'the stop failed with ' + IntToStr(RC);
  end;
end;

{ Windows pointed at a port nobody serves leaves a person without internet. Each
  account's own watcher puts its setting back while the app closes; this does it
  once more for the account that runs Setup, in case its watcher died. A setting
  of a copy that still runs, a portable one, is left alone. }
procedure RestoreSystemProxy;
begin
  RunAppSwitch(RESTORE_SYSTEM_PROXY_SWITCH, 'Restoring the system proxy');
end;

{ The app writes its own Run value, so the installer has none to remove. }
procedure RemoveLaunchAtSignIn;
begin
  if RegDeleteValue(HKCU, RUN_KEY, RUN_VALUE) then
    Log('Removed Run entry ' + RUN_VALUE);
  if RegDeleteValue(HKCU, RUN_KEY, RUN_VALUE_DEBUG) then
    Log('Removed Run entry ' + RUN_VALUE_DEBUG);
end;

{ Windows' own, by its full path, as every program Setup starts. }
function ServiceControlTool: String;
begin
  Result := ExpandConstant('{sys}\sc.exe');
end;

function IsServiceInstalled: Boolean;
var
  RC: Integer;
begin
  if Exec(ServiceControlTool, 'query ' + SERVICE_NAME, '', SW_HIDE, ewWaitUntilTerminated, RC) then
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
  Exec(ServiceControlTool, 'stop ' + SERVICE_NAME, '', SW_HIDE, ewWaitUntilTerminated, RC);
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
  Exec(ServiceControlTool, 'delete ' + SERVICE_NAME, '', SW_HIDE, ewWaitUntilTerminated, RC);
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
end;

{ The data of the person who runs the uninstaller is deleted only when that is
  the person at the desktop: an uninstaller elevated with another
  administrator's credentials resolves %APPDATA% to that account's folders. }
function RunsAsDesktopUser: Boolean;
var
  RC: Integer;
begin
  Result := Exec(ExpandConstant('{sys}\WindowsPowerShell\v1.0\powershell.exe'),
       '-NoProfile -NonInteractive -ExecutionPolicy Bypass -File "' +
       ExpandConstant('{app}\desktop_user_is_current.ps1') + '"',
       '', SW_HIDE, ewWaitUntilTerminated, RC) and (RC = 0);
  if not Result then
    Log('The uninstaller does not run as the desktop''s user (' + IntToStr(RC) + ')');
end;

procedure CloseOnEscape(Sender: TObject; var Key: Char);
begin
  if Key = #27 then
    TForm(Sender).Close;
end;

{ A box that starts empty and one button, not a second Yes and No: the standard
  question before this one is another width in every language, so its Yes would
  lie under either answer, and a second press on the same place would choose. }
procedure AskWhetherToDeleteUserData;
var
  Form: TSetupForm;
  Removing: TNewStaticText;
  DeleteToo: TNewCheckBox;
  OKButton: TNewButton;
begin
  DeleteUserData := False;
  if UninstallSilent or not RunsAsDesktopUser then
    Exit;

  Form := CreateCustomForm(ScaleX(480), ScaleY(150), False, False);
  try
    { The function scales the size it is given once more, so it is set again. }
    Form.Width := Form.Width - Form.ClientWidth + ScaleX(480);
    Form.Height := Form.Height - Form.ClientHeight + ScaleY(150);
    Form.Caption := UninstallProgressForm.Caption;
    Form.KeyPreview := True;
    Form.OnKeyPress := @CloseOnEscape;

    Removing := TNewStaticText.Create(Form);
    Removing.Parent := Form;
    Removing.Left := ScaleX(16);
    Removing.Top := ScaleY(16);
    Removing.Caption := FmtMessage(CustomMessage('Removing'), ['{#MyAppName}']);

    DeleteToo := TNewCheckBox.Create(Form);
    DeleteToo.Parent := Form;
    DeleteToo.Left := ScaleX(16);
    DeleteToo.Top := ScaleY(46);
    DeleteToo.Width := Form.ClientWidth - 2 * ScaleX(16);
    DeleteToo.Height := ScaleY(20);
    DeleteToo.Caption := CustomMessage('DeleteUserData');

    OKButton := TNewButton.Create(Form);
    OKButton.Parent := Form;
    OKButton.Caption := SetupMessage(msgButtonOK);
    OKButton.Width := Form.CalculateButtonWidth([OKButton.Caption]);
    OKButton.Height := ScaleY(23);
    OKButton.Left := Form.ClientWidth - OKButton.Width - ScaleX(16);
    OKButton.Top := Form.ClientHeight - OKButton.Height - ScaleY(14);
    OKButton.ModalResult := mrOk;
    OKButton.Default := True;

    Form.ActiveControl := OKButton;
    Form.FlipAndCenterIfNeeded(True, UninstallProgressForm, False);

    { Closed without the button, it keeps them. }
    DeleteUserData := (Form.ShowModal() = mrOk) and DeleteToo.Checked;
  finally
    Form.Free();
  end;
  Log('Delete servers, subscriptions and settings: ' + IntToStr(Ord(DeleteUserData)));
end;

{ Deletes Root\Company\Product, then Company when nothing else is in it. }
procedure RemoveDataFolder(const Root, Company: String);
var
  CompanyDir: String;
begin
  CompanyDir := AddBackslash(Root) + Company;
  Log('Removing ' + CompanyDir + '\{#MyAppName}');
  DelTree(CompanyDir + '\' + DATA_PRODUCT_FOLDER, True, True, True);
  RemoveDir(CompanyDir);
end;

procedure RemoveUserData;
begin
  RemoveDataFolder(ExpandConstant('{userappdata}'), DATA_COMPANY_FOLDER);
  RemoveDataFolder(ExpandConstant('{userappdata}'), DATA_COMPANY_FOLDER_DEBUG);
  RemoveDataFolder(ExpandConstant('{localappdata}'), DATA_COMPANY_FOLDER);
  RemoveDataFolder(ExpandConstant('{localappdata}'), DATA_COMPANY_FOLDER_DEBUG);
  { The only copy of the person's own hotspot name and password: the stop deletes
    it once they are back, and nothing here does. }
  if FileExists(ExpandConstant(HOTSPOT_SAVED_FILE)) then
    Log('Kept the saved hotspot settings, not put back: ' + HotspotNotRestored)
  else
    RemoveDir(ExpandConstant(HOTSPOT_SAVED_FOLDER));
  { Still there when a portable copy is connected: it needs the record to put the
    proxy setting back. }
  if RegKeyExists(HKCU, SYSTEM_PROXY_KEY) then
    Log('Kept HKCU\' + SETTINGS_KEY + ': the system proxy is in use')
  else if RegDeleteKeyIncludingSubkeys(HKCU, SETTINGS_KEY) then
    Log('Removed HKCU\' + SETTINGS_KEY);
end;

procedure InstallAndStartService;
var
  RC: Integer;
  BinPath: String;
begin
  BinPath := ExpandConstant('{app}\glitch_vpn_core_service.exe');

  { The path holds a space, so the service's record keeps it in quotes: sc takes
    the escaped pair below as part of the value. }
  if IsServiceInstalled then
  begin
    StopService;
    Log('Service exists — updating binPath, display name and description');
    RunAndLog(ServiceControlTool, 'config ' + SERVICE_NAME + ' binPath= "\"' + BinPath + '\""',
      'sc config ' + SERVICE_NAME + ' binPath');
    Exec(ServiceControlTool,
         'config ' + SERVICE_NAME + ' DisplayName= "{#ServiceDisplayName}"',
         '', SW_HIDE, ewWaitUntilTerminated, RC);
    Exec(ServiceControlTool,
         'description ' + SERVICE_NAME + ' "{#ServiceDescription}"',
         '', SW_HIDE, ewWaitUntilTerminated, RC);
  end
  else
  begin
    Log('Creating service ' + SERVICE_NAME);
    RunAndLog(ServiceControlTool,
      'create ' + SERVICE_NAME +
      ' binPath= "\"' + BinPath + '\""' +
      ' start= auto obj= LocalSystem' +
      ' DisplayName= "{#ServiceDisplayName}"',
      'sc create ' + SERVICE_NAME);
    Exec(ServiceControlTool,
         'description ' + SERVICE_NAME + ' "{#ServiceDescription}"',
         '', SW_HIDE, ewWaitUntilTerminated, RC);
  end;

  { The service SID is in the process token only after a start with this type,
    and BFE hands the kill switch's boot-time filters to the service. Create and
    update both reach this before that start. }
  RunAndLog(ServiceControlTool, 'sidtype ' + SERVICE_NAME + ' unrestricted',
    'sc sidtype ' + SERVICE_NAME + ' unrestricted');
  RunAndLog(ServiceControlTool, 'config ' + SERVICE_NAME + ' start= auto depend= BFE',
    'sc config ' + SERVICE_NAME + ' start= auto depend= BFE');
  { A service that dies is started again: while it is down the kill switch holds
    WSL and other guests off the network, and nothing else would restart it. }
  RunAndLog(ServiceControlTool, 'failure ' + SERVICE_NAME + ' reset= 86400 actions= restart/1000/restart/1000/restart/5000',
    'sc failure ' + SERVICE_NAME + ' restart');

  { Windows' default list, with the right to start it (RP) added for interactive
    users (IU): the app starts a stopped service on Connect with no administrator
    prompt. Stopping, changing and deleting stay with administrators. }
  RunAndLog(ServiceControlTool,
    'sdset ' + SERVICE_NAME + ' D:(A;;CCLCSWRPWPDTLOCRRC;;;SY)(A;;CCDCLCSWRPWPDTLOCRSDRCWDWO;;;BA)(A;;CCLCSWRPLOCRRC;;;IU)(A;;CCLCSWLOCRRC;;;SU)',
    'sc sdset ' + SERVICE_NAME + ' start for interactive users');

  Log('Starting service ' + SERVICE_NAME);
  { A service that was not created does not start either, so this one answer tells
    of both. }
  if not Exec(ServiceControlTool, 'start ' + SERVICE_NAME, '', SW_HIDE, ewWaitUntilTerminated, RC) or (RC <> 0) then
  begin
    Log('Starting service ' + SERVICE_NAME + ' failed: ' + IntToStr(RC));
    if not WizardSilent then
      MsgBox(FmtMessage(SetupMessage(msgErrorFunctionFailed), ['sc start ' + SERVICE_NAME, IntToStr(RC)]), mbError, MB_OK);
  end;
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
    Exec(ExpandConstant('{sys}\msiexec.exe'), '/x' + ProductCode + ' /qn', '', SW_HIDE, ewWaitUntilTerminated, RC);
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
  { AppId is written with the escaped brace of a [Setup] value. }
  InnoKey := ExpandConstant('SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\{#SetupSetting("AppId")}_is1');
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
  end
  else
    Result := PageID = wpWelcome;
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
      FmtMessage(CustomMessage('UpdateWelcome'), ['{#MyAppName}', '{#MyAppVersion}']);
end;

// ---------------------------------------------------------------------------
//  Installer event hooks
// ---------------------------------------------------------------------------

{ Called before files are copied }
function PrepareToInstall(var NeedsRestart: Boolean): String;
begin
  Result := '';
  if not AppWasRunning then
    AppWasRunning := ThisInstallsAppIsRunning;
  StopAppProcesses;
  if IsServiceInstalled and not StopService then
  begin
    Result := 'The service ' + SERVICE_NAME + ' did not stop.';
    Exit;
  end;
  UninstallOldMsi;
  Result := SecureServiceHome;
end;

{ Called after files are copied -- create/update & start the service, then
  bring back an app that was running, as the person. }
procedure CurStepChanged(CurStep: TSetupStep);
begin
  if CurStep = ssPostInstall then
  begin
    InstallAndStartService;
    RestoreSystemProxy;
    if AppWasRunning then
      StartAppAfterUpdate;
  end;
end;

{ The hotspot stops first, while the core still blocks its devices, and once more
  when the app has ended, for one the app was starting meanwhile. Repair runs
  while the service binary is still there. A close request only hides the window to
  the tray, so the process is ended before the service and the files go, and the
  Run entry is removed while nothing remains to write it. }
procedure CurUninstallStepChanged(CurUninstallStep: TUninstallStep);
begin
  if CurUninstallStep = usUninstall then
  begin
    AskWhetherToDeleteUserData;
    StopHotspot;
    RepairKillSwitchFilters;
    StopAppProcesses;
    StopHotspot;
    RestoreSystemProxy;
    RemoveLaunchAtSignIn;
    if IsServiceInstalled then
    begin
      StopService;
      DeleteService;
    end;
    RemoveServiceHome;
  end;
  if (CurUninstallStep = usPostUninstall) and DeleteUserData then
    RemoveUserData;
end;
