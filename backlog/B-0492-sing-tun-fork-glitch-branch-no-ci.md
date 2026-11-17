# B-0492: The sing-tun fork's `glitch` branch runs no CI

Domain: vpn, repo
Kind: debt
Weight: gets in the way
Found: 2026-11-17, B-0246's fork run, `glitch-vpn/sing-tun` `.github/workflows`
Related: B-0246, B-0493

## What happens
The fork's workflows trigger on `main` and `dev` only. The core pins tags cut from `glitch`
(v0.4.28-glitch.4 and .5 for B-0246), so no tag the core builds against has been tested in CI; races that
only show on Linux reached the core's CI first.

## What should happen
A push to `glitch` and a pull request into it run the fork's lint and tests on Linux, Windows and macOS,
and a `glitch` tag is cut only on green.

## How to see it
`gh run list -R glitch-vpn/sing-tun --branch glitch` lists nothing.

## Notes
The test that panics on every base (B-0493) has to be fixed or skipped first, or the new CI starts red.
