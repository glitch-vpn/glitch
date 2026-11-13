# B-0390: A core test fails when a routed xray config was built before it

Domain: vpn
Kind: debt
Weight: gets in the way
Found: 2026-11-11, the xray log-level fix (libglitchcore e0f78f2..76081fe)
Related: B-0392
Lands in: libglitchcore

## What happens

`TestXrayGeoFolderChange_NewFolderWithoutOldCodeStarts` (`internal/core`) fails when any test that builds a
routed xray config runs before it, so state leaks between tests. The new tests were named to sort after it
(`xray_sniff_access_test.go`, `xray_verbosity_test.go`); the leak itself is not found.

## What should happen

Each core test passes in any order (`go test -shuffle=on`), and the shared state that leaks is found and
reset or removed.
