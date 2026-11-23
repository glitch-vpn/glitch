# B-0526: The link relay may close a refused client before it reads its reply

Domain: vpn
Kind: defect
Weight: cosmetic
Found: 2026-11-23, the review of the core's test branches (`internal/linkrelay/relay_test.go:189, 213`)
Related: B-0495

## What happens

`TestRelayAnswersARefusedClientBeforeItDialsAnything` and `TestRelayRefusesEveryCommandButConnect` fail
on main under `-race` on Windows, 6 times in 300, with «wsarecv: An existing connection was forcibly
closed»: the relay seems to close a refused client before the client has read the refusal.

## What should happen

A refused client always reads the relay's refusal before the connection closes.

## How to see it

In the core: `go test -race -count=300 -run 'TestRelayAnswersARefusedClient|TestRelayRefusesEveryCommand' ./internal/linkrelay/` on Windows.
