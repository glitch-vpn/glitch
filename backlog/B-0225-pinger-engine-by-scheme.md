# B-0225: The pinger picks the engine by scheme alone, so a mihomo-only VMess link pings as failed

Domain: vpn
Kind: defect
Weight: cosmetic
Found: 2026-10-21, core lane A2
Related: B-0173
Milestone: B-0068 (M2)
Size: S
Lands in: libglitchcore

## What happens

A `vmess://` link always pings on xray; one only mihomo carries (alterId above 0, h2, the tcp HTTP header,
skip-verification) reports a ping error though it would connect on mihomo.

## What should happen

The pinger picks the engine the link would connect on.
