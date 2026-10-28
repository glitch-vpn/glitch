# B-0246: xray's own TUN inbound could replace the tun2socks bridge for xray

Domain: vpn
Kind: idea
Weight: gets in the way
Found: 2026-10-26, reading Xray-core v26.3.27..v26.10.21 for the engine bump (B-0243)
Related: B-0235, B-0244, B-0243

## What happens

On xray the core bridges the platform TUN through tun2socks (our fork) into the xray instance. Xray now
has a TUN inbound with its own TCP/IP stack (#7130), takes the Android/Linux fd through
`XRAY_TUN_FD`, drives Wintun on Windows with `autoSystemWfpBlockLeak` against DNS and traffic leaks, and
counts traffic itself.

## What should happen

Decide, by a spike, whether xray's TUN inbound replaces the bridge for xray. What the bridge does today
and the inbound would have to cover: dispatch by tag into the instance (app traffic, force-proxy, the
exit echo) with sniffing; direct versus proxied by process name; the server IPs excluded; DNS hijacked
to the core's resolver; the per-session UDP timeout and MTU; the connection inspector (event 402) and
the stats events (300) from inbound counters; marking the engine's own sockets (`DirectInterface`,
`SendThrough` on Windows); the Wintun adapter, routes and DNS on Windows; the Android fd hand-off.
mihomo keeps its own TUN (sing-tun), so the core would have one TUN path per engine and no tun2socks.

## Notes

Not a drop-in swap; the win is one dependency and one fork less, and xray's leak blocking on Windows.

2026-10-27: on Android mihomo runs on its own sing-tun (the bridge only with
`GLITCH_MIHOMO_ANDROID_BRIDGE=1`); on Windows it uses the bridge for the Wintun conflict, so replacing
the bridge for xray alone keeps the fork for Windows. The spike counts eventfds across sessions on
xray's own stack too: B-0276's leak is gVisor's `fdbased` stop fd, and the inbound may build on the
same.
The reason mihomo is bridged on Windows is two Wintun bindings in one binary: sing-tun's own and
wireguard-go's (`golang.zx2c4.com/wintun`, through tun2socks) fought over the adapter («duplicate
name», the device-installation mutex; `tun2socks_bridge.go`). xray's inbound drives Wintun through its
own binding, so the spike checks it beside the bridge mihomo keeps, in one process, start after start.

2026-10-28, the person: on Android mihomo left the bridge because fake-ip stopped resolving addresses
through it; the `packages.xml` block the core's comment (`engine_mihomo_bridge_multi.go`) gives was not
the main reason. The comment is corrected in the core.
