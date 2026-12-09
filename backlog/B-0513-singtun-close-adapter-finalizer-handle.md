# B-0513: The sing-tun fork's adapter finalizer closes handle 1 instead of the adapter

Domain: vpn
Kind: defect
Weight: gets in the way
Found: 2026-11-18, the review of the fork's TUN timing (glitch-vpn/sing-tun eb2b428, B-0509)
Related: B-0509

## What happens

`internal/wintun/wintun_windows.go:73` (fork at v0.4.28-glitch.6, from upstream 6c2c28da, 2022):
`closeAdapter`, the finalizer of an `Adapter`, calls
`syscall.SyscallN(procWintunCloseAdapter.Addr(), 1, wintun.handle, 0, 0)` — a `Syscall`-style argument
count left in a `SyscallN` call, so `WintunCloseAdapter` receives `1` as the adapter handle. The finalizer
runs for an adapter dropped without `Close`, and `tun_windows.go:80-82` drops one exactly when
`StartSession` fails. A failed session start would then close handle 1: by the code an access violation
in the core's process, and the real adapter left open.

## What should happen

`syscall.SyscallN(procWintunCloseAdapter.Addr(), wintun.handle)`, and the failed session start closes its
adapter explicitly.

## How to see it

Not triggered: it needs `WintunStartSession` to fail on a created adapter. A unit test can call the
finalizer on an adapter over a stand-in DLL and check the argument.

## Notes

Also seen in the same review: the fork's `TestMipsWindowsReadFailureExitsReadLoop` panics with a nil
dereference in `mipstack.(*Stack).SetRXChecksumOffload`, at eb2b428 and at its parent alike.
