# B-0392: A core sniffing test fails now and then in the xray-only build

Domain: vpn
Kind: debt
Weight: gets in the way
Found: 2026-11-13, the core's CI on main for v0.2.17 (run 43473726423, job xray-only (no_mihomo))
Related: B-0390
Lands in: libglitchcore

## What happens

`TestXraySniffing_LocalNetworksStayDirect/localNetworks=false` (`internal/core`, `xray_sniff_test.go:239`)
failed once in the `xray-only (no_mihomo)` job and passed when the job was rerun, on a commit that changed
only how the release tag is stamped into the library.

## What should happen

The test passes on every run of every build composition, or the cause of the flake is found and fixed.

## How to see it

`gh run view 43473726423 --log-failed` in libglitchcore (the first attempt); locally, run the package
repeatedly with `-tags=with_gvisor,no_mihomo -count=20 -run TestXraySniffing`.

## Evidence

```
--- FAIL: TestXraySniffing_LocalNetworksStayDirect/localNetworks=false (3.70s)
    xray_sniff_test.go:239: per-app flow to a public IP naming blocked.test -> proxy:0.0.0.0, want it blocked
```

## Notes

The flow went to the proxy instead of the block rule, as if the sniffed domain arrived after the routing
decision, or state from an earlier test was still in place (B-0390 is a known leak between this package's
tests). Not reproduced locally.
