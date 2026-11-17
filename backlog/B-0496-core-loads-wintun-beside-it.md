# B-0496: The core loads the wintun.dll beside it, not a copy built into sing-tun

Domain: vpn, release
Kind: decision
Weight: gets in the way
Found: 2026-11-17, B-0246's review; decided by the person the same day
Related: B-0246, B-0159

## What happens
On Windows, sing-tun (the fork `glitch-vpn/sing-tun`) carries Wintun's prebuilt DLL inside the core's
binary (`internal/wintun/dll_windows_*.go`, `go:embed`) and loads it from memory (`memmod`). The core's
release also ships `wintun.dll` as a file beside the binary. So the GPL-3.0 core holds a second, embedded
copy of a binary under Wintun's own licence, and every engine or protocol that wants Wintun brings its own
copy or binding. xray-core's binding (`golang.zx2c4.com/wintun`, through `main/distro/all`) is linked too,
and never called.

## What should happen
One Wintun on Windows: the `wintun.dll` file beside the core, loaded by sing-tun from the core's own
directory (never from the search path), and by anything added later the same way. No copy embedded in a
binary. xray's unused binding is not linked.

## Notes
The person, 2026-11-17: «если получится научить брать файл рядом — будет супер»: it settles the question
once for every protocol or engine added later that needs Wintun. The fork's change replaces the embed
with a load by full path (the directory of the core's own module); the core's tests on Windows and the
elevated walk show the adapter comes up. Dropping xray's binding means importing xray's packages the
core uses instead of `main/distro/all`, with the licence guard in CI extended to refuse
`golang.zx2c4.com/wintun`.
