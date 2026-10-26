# B-0274: mihomo's log level races its own logging under the race detector

Domain: vpn
Kind: debt
Weight: cosmetic
Found: 2026-10-27, B-0270's `-race` run (it fails the same way on d96c003)
Milestone: B-0068 (M2)
Lands in: libglitchcore

## What happens

`go test -race` fails in `TestMihomoBridge_AnswersTheAppsDNSInProcess`: mihomo's `log.SetLevel` races its
own logging goroutines.

## What should happen

The core sets mihomo's level once, before any of its goroutines run, or the test isolates it; the core
package passes `-race` whole.
