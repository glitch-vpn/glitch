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

## Card
Goal: On Windows one Wintun: the `wintun.dll` beside the core, loaded by full path; no copy built into a
binary and no second binding linked; and xray's TUN inbound named for what it is (B-0497).
Out of scope: keeping the adapter across a server switch (waits on the hotspot spike, B-0486); the
adapter's identity (B-0502: the fork already derives its GUID from its name — being checked).
Domains: vpn (the fork `glitch-vpn/sing-tun`, the core `glitch-vpn/libglitchcore`), release (where
`wintun.dll` ships: the release zip, the installer, a portable build).
Contract: the existing mechanism is the core's Windows TUN through the fork's `internal/wintun`; the
change is where its DLL comes from.
Runs:
1. Fork (`glitch` branch): `internal/wintun` loads `wintun.dll` from the directory of the module that
   holds the core (the DLL in the app, the service's executable) by full path (`LoadLibraryEx` with
   `LOAD_WITH_ALTERED_SEARCH_PATH` or the search-path flags), never from the search path; the embedded
   copies (`internal/wintun/{amd64,arm,arm64,x86}/wintun.dll`, `memmod`) go; a test of the path rule.
2. Core: takes the fork's tag; imports the xray packages it uses instead of `main/distro/all`, so
   `golang.zx2c4.com/wintun` is not linked, and the CI licence guard refuses it; the xray TUN inbound's
   tag in the main variant says what it is (B-0497); the notices file regenerated; where `wintun.dll`
   sits beside the core in each shipped layout is checked against the release zip and the installer.
Flows: the person's elevated Windows walk: connect on both engines, the adapter comes up, disconnect.
Done when: the fork's and the core's gates and CI green; `go version -m` of the Windows DLL shows no
`golang.zx2c4.com/wintun`; the release zip carries `wintun.dll` beside the DLL; the elevated walk passes.
Base: the fork at b3b8311 (v0.4.28-glitch.5), the core at 6686b87 (v0.2.24).

## Amended, 2026-11-17

xray-core's `infra/conf`, which the core imports everywhere, links `proxy/tun`, `proxy/wireguard` and
`proxy/masque`, so `golang.zx2c4.com/wintun` cannot be dropped by importing fewer packages without a
fork of xray-core. Instead the core replaces it with `third_party/wintun`: a stub that refuses in the main
variant (only a TUN inbound would call it, and the core builds none), the upstream binding under
`with_tun2socks`. The «Done when» line reads: `go list -deps` of the Windows targets shows the stub's
file alone, and a CI guard holds it there. Measured by the review: xray's WireGuard outbound runs on
gVisor on Windows and never calls the binding.

## Released, 2026-11-17

Fork v0.4.28-glitch.6 (fe049e1): `internal/wintun` loads `wintun.dll` from the directory of the module
that holds the code, by full path (`LoadLibraryEx` with `LOAD_LIBRARY_SEARCH_DLL_LOAD_DIR |
LOAD_LIBRARY_SEARCH_SYSTEM32`); the embedded copies and `memmod` are gone; tests with a loadable decoy in the
working directory and on PATH, and one beside the module. Core v0.2.25 (f2cc040): `golang.zx2c4.com/wintun`
replaced by `third_party/wintun` (a refusing stub in the main variant, WireGuard's binding under
`with_tun2socks`, listed with its licence), a CI guard holding the stub's file list; xray's inbounds tagged
`tun` and, in proxy mode, `socks` (B-0497). Plugin v0.2.27 (06ae637), app pin f6859c2d. The review
(Opus) planted `wintun.dll` and its dependencies in the working directory, on PATH and beside the host
executable: none was loaded. CI green on every composition.


- Cost: domain-dev (Sonnet), about 191k tokens over four rounds; review (Opus, high) about 177k.

## Done, 2026-11-17

Walked by the person, elevated, on a debug build of app f6859c2d with core v0.2.25 (fork v0.4.28-glitch.6,
`wintun.dll` beside `libglitchcore.dll`): Windows' network profile log shows the tunnel connected on xray five
times and on mihomo once between 22:06 and 22:09; after disconnect no Glitch adapter was left and the Wi-Fi
had internet. The Routing Inspector named xray's inbound `tun` (B-0497). The walk showed the engines bring up differently named adapters: B-0503.
