# B-0234: A failed mihomo start on Android leaves the tunnel up with no engine, so the phone has no traffic

Domain: vpn
Kind: defect
Weight: blocks a release
Found: 2026-10-21, the TUN walk on the phone before the core tag (core 1955346)
Related: B-0227, B-0102, B-0104
Milestone: B-0068 (M2)
Size: S
Lands in: libglitchcore

## What happens

`mihomoStart` (`internal/core/engine_mihomo.go`, ~:357 on main) dups the platform's TUN fd for sing-tun,
and its error returns before `ApplyConfig` (the home directory, the config build) never close that dup.
The plugin finalises and closes its own fd, but the dup keeps the VPN network up: tun0 stays, the status
bar keeps the VPN icon, DNS and traffic fail, until the app is force-stopped. Under lockdown the phone
is offline. On main it happens on every mihomo start on Android without a geo directory (B-0227) and on
every link that fails the config build. The same pattern may exist where `awg_android.go:26` and
`tun2socks_bridge.go:95` dup the fd.

## What should happen

Every error path after a dup closes it (one deferred close that is cancelled once the engine owns the
fd), on mihomo, awg and the tun2socks bridge; a test fails each start late and proves the fd is closed.

## How to see it

The plugin's example app on Android, mihomo engine, an empty geo directory: connect, then `curl` fails
and `dumpsys connectivity` still shows the VPN network on tun0.

## Done

core 78b3115: `mihomoStart` closes its duplicated TUN fd by a deferred call cleared once `ApplyConfig`
takes it, and `TestMihomoStart_FailedStartClosesTunDup` fails without the fix and passes with it.
core 954ae45: `platformAwgStart` has the same shape, the hand-off being the moment
`CreateUnmonitoredTUNFromFD` wraps the fd in an `os.File`; before it, a close here closed a number the
file's finalizer closed again. Vetted with the NDK, not run on a device. The tun2socks bridge has no
synchronous error after its dup on Android; what can fail there is B-0235.

Left as they are: after `CreateUnmonitoredTUNFromFD` fails past its wrap, the fd closes only when the
`os.File` is finalised; and `sing_tun.New` can fail before it wraps mihomo's fd, after the hand-off.
Neither is reachable with the configs the app builds.
