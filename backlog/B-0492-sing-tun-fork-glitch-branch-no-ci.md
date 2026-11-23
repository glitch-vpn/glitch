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

## Done

2026-11-23, on the fork's `glitch` (fa997b6..5b36ace, pushed): `.github/workflows/glitch.yml` runs the
fork's tests on push and pull request to `glitch` on the platforms the core builds (Linux amd64, Windows
amd64, Android arm64, arm and amd64) and golangci-lint v2.15.0 (pinned) on what the fork added after
upstream's `v0.4.28` (`--new-from-rev`); B-0493's test is skipped with a pointer, and the `winipcfg`
tests that need their own adapter skip themselves without it. The fork's own lint findings were fixed
(format, one staticcheck, `t.Parallel()` where a test shares no process state). The first run was green
on every job after one alignment fix CI found and Windows' line endings hid. A tag is cut only on green
(`task` skill, §8a).
- Built by another agent, reviewed (Opus, high: one blocking, three to fix), fixed by fullstack (Sonnet).
