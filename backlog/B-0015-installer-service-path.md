# B-0015: The installer takes the service binary from a folder that no longer exists

Domain: release, platform
Kind: defect
Weight: blocks a release
Found: 2026-10-20, the restructure inventory, `installer/inno/glitch_vpn.iss:21`
Related: B-0014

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

The installer installs a LocalSystem service with an unauthenticated pipe and deletes it on removal:
a change here is reviewed as high-risk.
