---
name: windows-vm
description: The throwaway Windows 11 virtual machine in Hyper-V where the walks the host must not take run — the kill switch's filters and its sink adapter, a machine without the service, launch at sign-in, reboots and uninstalls (B-0697). Making it from the evaluation image and an answer file, driving it unelevated with PowerShell Direct, screenshots, checkpoints, WSL inside it, installing the core's service as the installer does and sending it requests, and the traps met on the way. Load it before a walk that installs filters, a service or an adapter, reboots, or uninstalls.
---

# The walk machine

The walks that can lock a PC out, reboot it, or need it without the service run in a Windows 11 virtual machine, never on
the host (B-0697). `AGENTS.local.md` says where the image and the machine live on this host, whether the contributor is in
«Hyper-V Administrators», and what the machine is called. Its administrator's password lives only in the session's
scratchpad or the contributor's password manager, never in a file in the checkout.

## Access

Hyper-V's PowerShell module works unelevated once the account is in «Hyper-V Administrators» (S-1-5-32-578) and has signed
in again: `whoami /groups` shows the SID, and `Get-VM` answers. PowerShell Direct (`New-PSSession -VMName <name>
-Credential <admin>`) goes over VMBus, not the network, so it keeps working while the kill switch blocks the machine's
network — drive walks with it rather than SSH.

## Making it

1. **The image:** Windows 11 Enterprise evaluation (90 days) from Microsoft's Evaluation Center; the page lists one
   `go.microsoft.com/fwlink` per language. The fetch of the page itself fails now and then with a 502: try again.
2. **The answer file:** `autounattend.xml` on a second ISO, built unelevated with the `IMAPI2FS.MsftFileSystemImage` COM
   object (an `IStream` written out through a small `Add-Type` helper compiled with `/unsafe`). It wipes disk 0 into EFI,
   MSR and an NTFS primary; adds `HKLM\SYSTEM\Setup\LabConfig` bypasses (TPM, Secure Boot, RAM) in case the virtual TPM is
   refused; creates a local administrator with auto-logon; sets `ConsentPromptBehaviorAdmin` 0 and
   `LocalAccountTokenFilterPolicy` 1; turns Windows Update's automatic install and reboot off and the lock screen off;
   and in the first logon turns the monitor and standby time-outs off, enables PowerShell remoting and installs the
   OpenSSH server.
3. **The machine:** Generation 2, `Set-VMFirmware -EnableSecureBoot On -SecureBootTemplate MicrosoftWindows`,
   `Set-VMKeyProtector -NewLocalKeyProtector` and `Enable-VMTPM` (both work unelevated), 4 processors, 4 GB, a 64 GB dynamic
   disk, the Default Switch, `-CheckpointType Standard`, automatic checkpoints off, the guest service interface on, both
   ISOs as DVD drives and the Windows one first in the boot order.
4. **The boot key:** the DVD waits for «Press any key». Send Enter through `Msvm_Keyboard.TypeKey` (`root\virtualization\v2`,
   the `Msvm_ComputerSystem` whose `ElementName` is the machine) every half second for twenty seconds after `Start-VM`.
   Later reboots fall through to the disk by themselves.
5. **After setup:** wait until a PowerShell Direct session opens and the first logon's marker file exists, remove both DVD
   drives (the answer file holds the password), and take a checkpoint, `clean`, at the desktop. Two
   machines can be made from the one image and run side by side, each with its own `clean` checkpoint.

On a Windows whose system locale is not English, Hyper-V's own object names come localized: select an integration
service by its `Id` (the guest service interface ends in `6C09BB55-D683-4DA0-8931-C9BF705F6480`), never by name.

## WSL inside it

WSL 2 needs nested virtualization: with the machine off (a restored Standard checkpoint comes back running — shut it
down first), `Set-VMProcessor -ExposeVirtualizationExtensions $true`, static memory (`Set-VMMemory -DynamicMemoryEnabled
$false -StartupBytes 6GB`), and `Set-VMNetworkAdapter -MacAddressSpoofing On`. Inside: enable `Microsoft-Windows-Subsystem-Linux`
and `VirtualMachinePlatform` with DISM and reboot; the in-box `wsl.exe` only knows `--install`, so install the WSL MSI from
the `microsoft/WSL` GitHub release with `msiexec /qn`, then `wsl --import` Alpine's minirootfs (its name comes from
`latest-releases.yaml`, whose content may arrive as bytes). Windows PowerShell 5.1 mangles `wsl -- sh -c '…'`: put the
commands in a script on `C:` and run `wsl -d alpine -e sh /mnt/c/…`. Take a second checkpoint, `clean-wsl`.

## Driving it

- **Screenshots:** `Msvm_VirtualSystemManagementService.GetVirtualSystemThumbnailImage` with the realized
  `Msvm_VirtualSystemSettingData` returns RGB565 bytes (a few bytes more than width × height × 2); copy them row by row
  into a `Format16bppRgb565` bitmap.
- **Waiting for a reboot:** compare the guest's `LastBootUpTime` with the moment the restart was sent — a session can open
  before the old boot has gone down, and «booted in the last five minutes» matches the previous boot after a quick one.
- **After restoring a checkpoint:** read `(Get-VM).State` and `Start-VM` if it is off — `clean` came back off on
  14 Dec 2026, though a Standard checkpoint taken while running usually comes back running. What was copied in since is gone, and so is the machine-wide execution policy: copy
  the payload again and `Set-ExecutionPolicy -Scope LocalMachine Bypass -Force`.
- **An unelevated run as the console user:** a scheduled task with `-LogonType Interactive -RunLevel Limited` running a
  script file (JSON passed on its command line loses its quotes).
- **Timing a block:** a probe that waits for TCP, DNS and HTTP time-outs takes about fourteen seconds a round while the
  block holds; time a short window (the keep's fifteen seconds) by counting the provider's filters in
  `netsh wfp show filters file=…` alone.

## The app in it

- The app brings its Visual C++ runtime beside `glitch.exe` (B-0714), so a clean machine needs nothing installed first.
- Drive the app through Marionette from the host with a profile build of `tool/qa/main_marionette.dart` (installed, or
  copied in). Before the app starts, set machine variables so every start gets them, a start at sign-in too:
  `FLUTTER_ENGINE_SWITCHES` `2`, `FLUTTER_ENGINE_SWITCH_1` `vm-service-port=18600`, `FLUTTER_ENGINE_SWITCH_2`
  `disable-service-auth-codes`. Forward the port to the machine's Default Switch address (`netsh interface portproxy
  add v4tov4 listenaddress=<that address> listenport=18600 connectaddress=127.0.0.1 connectport=18600`, which needs
  `iphlpsvc`) and open it (`New-NetFirewallRule -Direction Inbound -Protocol TCP -LocalPort 18600 -Action Allow`).
  Marionette's URI is then `ws://<that address>:18600/ws`, with no token. It keeps working while the kill switch holds,
  since local networks stay reachable (2026-12-14, B-0187's walk).
- Start the app as the console user through a scheduled task whose action is `explorer.exe "<path to glitch.exe>"`
  (`-LogonType Interactive -RunLevel Limited`). An action that runs `glitch.exe` itself leaves a process with no window
  and no VM service.
- Marionette's `take-screenshots` fails in a profile build (`LateInitializationError`): take the machine's thumbnail at
  1024×768 instead (at 1280×800 it comes back black). The tray icon, its menu and its tooltip are reached with
  `Msvm_SyntheticMouse` (`SetAbsolutePosition`, then `ClickButton` 1 or 2).

## The core's service in it

- Build on the host with mingw and the Flutter SDK's Dart headers (`CGO_CFLAGS=-I<flutter>/bin/cache/dart-sdk/include`),
  the Makefile's tags and `-tags service`; while the sing-tun fork is unreleased, point the core at its worktree with a
  `go.work` that is never committed. Copy it in with `Copy-Item -ToSession`, add a Defender exclusion for its folder.
- Install it as the installer does: `sc create GlitchVpnCore binPath= … start= auto obj= LocalSystem`, `sc sidtype
  GlitchVpnCore unrestricted`, `sc config … depend= BFE`, then start it — the SID is in the token only after a start with
  that type.
- Send it requests the way the app's DLL does from a probe test in the core's package (a build tag of the walk's own, kept
  untracked): `useServiceIPC` is false in the package's tests, so the probe sets it true. A session through the service
  can be started the same way, with the core's link parser, config builder and `EngineStart`.
- A service has no stderr, so a crash leaves only Service Control Manager's 7034 and nothing in Windows Error Reporting
  (Go handles the exception). Redirect the process's stderr to a file from an untracked file built into the walk's
  binary, or the cause stays invisible.
- `glitch_vpn_core_service.exe repair` (elevated, inside the machine) removes every filter of ours; leave the machine with
  the switch off and turn it off when the walk is done: it holds 4–6 GB of the host's memory.
