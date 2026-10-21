# B-0224: A VLESS or Trojan link with kcp, h2 or quic connects as plain TCP on xray

Domain: vpn
Kind: defect
Weight: gets in the way
Found: 2026-10-21, core lane A2
Related: B-0173
Milestone: B-0068 (M2)
Size: S
Lands in: libglitchcore

## What happens

`buildStreamSettings` (`internal/xrayconfig/xrayconfig.go:260`) has no default case, so a transport it
does not know falls through to TCP silently. Read in the code, not run.

## What should happen

An unknown or unsupported transport is refused with a clear error, as the new VMess builder does.

## Done

core main 3266233: xray refuses a transport or security its builder does not map (kcp, h2, quic, a TCP HTTP header, an unknown security); `raw` and `splithttp` read as tcp and xhttp. Reviewed with the core's style and safety briefs.
