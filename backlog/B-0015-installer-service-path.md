# B-0015: The installer takes the service binary from a folder that no longer exists

Domain: release, platform
Kind: defect
Weight: blocks a release
Found: 2026-10-20, the restructure inventory, `installer/inno/glitch_vpn.iss:21`
Related: B-0014
Milestone: B-0076 (M10)
Depends on: B-0099
Size: S

## What happens

`installer/inno/glitch_vpn.iss` defaults `ServiceSource` to
`..\..\plugins\glitch_vpn_core\libxrayawg\build_output\ffi\windows\glitch_vpn_core_service.exe`,
the submodule layout of the proprietary app. A WiX template, `installer/wix/Product.wxs.template`,
sits beside the Inno script, built by nothing.

## What should happen

The script takes the service binary from where the Windows build places the core today, and the
release workflow passes it explicitly. The WiX template goes, unless the person keeps it for a reason
of their own.

## How to see it

Compile the script against a release build with `ISCC.exe` and no `/DServiceSource=`: it fails to find
the file. Installing it is UC-04.

## Notes

The installer installs a LocalSystem service and deletes it on removal: a change here is reviewed as
high-risk.

## Scope, 2026-10-20

This card is the app's half: the installer takes the service from the build output, where B-0099 puts
it, and the WiX template goes.

## Seen again, 2026-10-28

A release build with plugin v0.2.6 already places `glitch_vpn_core_service.exe` in
`build\windows\x64\runner\Release`, which `[Files]` takes whole, so a separate `ServiceSource` only
repeats it. An update over an install of the proprietary layout leaves `glitch_vpn.exe`,
`libxrayawg.dll` and `glitch_vpn_core_plugin.dll` in `{app}`: `[InstallDelete]` removes them.

## Done, 2026-11-16

With B-0014 (82238cf0): the script takes the service from the build folder with no `/D` defines, and
the WiX template is gone. The install is walked elevated in M12 (UC-04).
