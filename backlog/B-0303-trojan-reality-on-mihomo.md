# B-0303: A Trojan link with REALITY runs as plain TLS on mihomo

Domain: vpn
Kind: defect
Weight: gets in the way
Found: 2026-10-28, B-0271 in the core
Related: B-0271
Milestone: B-0068 (M2)
Lands in: libglitchcore, then glitch_vpn_core_plugin, then this app

## What happens

`mihomoconfig`'s Trojan builder ignores `security=reality` (`pbk`, `sid`, `spx`), so a Trojan REALITY link
run on mihomo dials plain TLS to the SNI instead; xray carries REALITY for Trojan.

## What should happen

mihomo's Trojan gets `reality-opts` (public key, short id) from the link as its VLESS builder does, or the
link is refused on mihomo with a reason; a test builds the config through mihomo's parser.

## Done

Core v0.2.6 (36aa416, e0ca47a): Trojan REALITY runs on mihomo as `reality-opts` over tcp/raw and grpc,
refused without a public key, with `spx`, or over another transport; the app's mirror matches.
