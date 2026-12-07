# B-0674: On mihomo a VLESS REALITY link without its public key sends the UUID to the camouflage site

Domain: vpn
Kind: defect
Weight: blocks a release
Found: 2026-12-06, the review of B-0667 (Claude), libglitchcore v0.2.40 `internal/mihomoconfig/mihomoconfig.go` ~1100
Related: B-0667

## What happens
A VLESS link with `security=reality` and no `pbk` is built for mihomo as plain TLS to the camouflage site's name: the
handshake reaches that site, and the VLESS header with the user's UUID goes to it. The new guard covers only splithttp
and links with `extra`.

## What should happen
On mihomo (and on xray, if it does not already) a REALITY link without its public key is refused with its reason; it
never falls back to TLS.

## How to see it
Build a mihomo config from `vless://<uuid>@example.com:443?security=reality&sni=www.example.org&type=tcp` and read the
proxy: `tls` without `reality-opts`.

## Evidence
`review-claude-1.md` in the session scratchpad's `b0667/`, SHOULD 6, measured in a scratch copy.

## Notes
Fixed with B-0667.

## Done
libglitchcore v0.2.41 (`b6c8473`): a VLESS REALITY link without its public key is refused on both engines with its
reason. In the app with B-0669's pin (plugin v0.2.43 over core v0.2.42, oss `c9e033f69`, 2026-12-07). Its cost is
B-0667's.
