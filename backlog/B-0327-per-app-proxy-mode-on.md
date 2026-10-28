# B-0327: A provider's `per-app-proxy-mode: on` is ignored

Domain: data, vpn
Kind: decision
Weight: gets in the way
Found: 2026-10-28, the person's review of how strict the rules are against other clients
Related: B-0320, B-0025
Milestone: B-0067 (M1)

## What happens

Of `per-app-proxy-mode`, only `bypass` acts (the listed Android apps leave the tunnel); `on`, where in
Happ only the listed apps go through the VPN, is ignored, though `bypass` is taken without asking.

## What should happen

The person, 2026-10-28: support `on` — the provider's group then sends only its listed apps through the
VPN, and that list loses to the user's groups by the group order (B-0320). `off` is not explicit and
stays unsupported. The published pages say so.

## Done

b86f1b15, 0b2546af on oss. The provider page says so (docs repo). Android whitelist safety waits on B-0328.
