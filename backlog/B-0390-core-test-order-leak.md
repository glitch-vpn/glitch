# B-0390: A core test fails when a routed xray config was built before it

Domain: vpn
Kind: debt
Weight: gets in the way
Found: 2026-11-11, the xray log-level fix (libglitchcore 6a6d616..29c1486)
Related: B-0392
Lands in: libglitchcore

## What happens

`TestXrayGeoFolderChange_NewFolderWithoutOldCodeStarts` (`internal/core`) fails when any test that builds a
routed xray config runs before it, so state leaks between tests. The new tests were named to sort after it
(`xray_sniff_access_test.go`, `xray_verbosity_test.go`); the leak itself is not found.

## What should happen

Each core test passes in any order (`go test -shuffle=on`), and the shared state that leaks is found and
reset or removed.

2026-11-15, the B-0459 agent: xray-core keeps one process-global system dialer (`transport/internet` DNS client and outbound manager), so a dial left retrying its lookup after an instance closes resolves through the next test's instance (a spurious `proxy:0.0.0.0` UDP associate seen in `TestXraySniffing_LocalNetworksStayDirect`); and smoke `TestSmoke_XrayStopDuringStartEndsTheSession` failed once at 0.00s on a full run and passed alone and on the rerun.

2026-11-15, core 96e32be: the `no_mihomo` unit matrix printed 4 FAIL lines once, while both mingw vets
compiled alongside it; four reruns, run alone, were clean. Which test failed was not kept — capture
`--- FAIL` lines the next time.
