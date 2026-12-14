# B-0714: On a clean Windows the installed app does not start: the installer brings no VC++ runtime

Domain: release, platform
Kind: defect
Weight: blocks a release
Found: 2026-12-14, B-0187's walk in the virtual machine (B-0697), `installer/inno/glitch_vpn.iss`
Related: B-0166, B-0076, B-0697

## What happens
Installed on a fresh Windows 11 (the walk machine's `clean` checkpoint, nothing else installed), `glitch.exe` exits at
once with `0xC0000135` (a DLL not found): the Flutter runner and its plugins link the Visual C++ runtime
(`vcruntime140.dll`, `msvcp140.dll`, `vcruntime140_1.dll`), which a clean Windows does not have and the installer
neither ships nor installs. The walk went on only after installing `vc_redist.x64.exe` in the machine by hand.

## What should happen
The installed app starts on a Windows with nothing else installed: the installer either installs the VC++
redistributable when it is missing or ships the runtime DLLs beside `glitch.exe` (app-local), as Flutter's Windows
deployment notes allow. A portable copy needs the same answer.

## How to see it
Restore the walk machine's `clean` checkpoint, run the installer silently as administrator, start Glitch.

## Notes
The script has no mention of `vc_redist`, `vcruntime` or `msvcp` (grep, 2026-12-14). Developer machines and CI
runners have Visual Studio and never show it. The licence of the redistributable allows shipping it; check it against
B-0159's list either way.

## Done

The pull request for `b0714`, 14 Dec 2026. The Windows build copies `vcruntime140.dll`, `vcruntime140_1.dll` and
`msvcp140.dll` from the Visual C++ redistributable folder beside `glitch.exe` (app-local, as Flutter's Windows
deployment guide describes), and stops with a clear error when it cannot find them; the installer packs them with the
rest and the uninstaller removes them; About › Open-source licences lists the runtime. Walked in the walk machine's
`clean` checkpoint with no redistributable installed: the installed app and a copy run from a plain folder both start
and show their window, loading the DLLs beside them; the uninstall leaves nothing.

## Cost

- builder: fullstack (Claude Code, Sonnet), 99k tokens, 14 calls, 4 minutes, after an agy run (Claude) was refused its
  first command; qa (Claude Code, Opus, medium) for the walk in the machine. The coordinator read the change.
