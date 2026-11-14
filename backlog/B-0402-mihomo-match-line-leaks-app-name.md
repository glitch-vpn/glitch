# B-0402: A mihomo dial warning carries an app name past the redactor

Domain: vpn
Kind: defect
Weight: gets in the way
Found: 2026-11-14, M9's design pass for B-0399, read at source
Related: B-0140, B-0399
Milestone: B-0401 (M9)

## What happens

mihomo v1.19.33 writes `dial %s (match %s/%s) …` (`tunnel/tunnel.go:631`), which comes out as
`… (match ProcessName/chrome.exe) …`. None of `RecordRedactor`'s app patterns (`_appMatcher`,
`_appRuleField`, `_appField` in `lib/data/vpn/record_redaction.dart`) matches the `ProcessName/<name>`
form, so the app name leaves in a shared or copied log line today, and would still leave with B-0399's
«Hide app names» on.

## What should happen

Every form in which either engine names an app or a process — `ProcessName/…`, `ProcessPath/…`,
`PackageName/…` included — is masked wherever app names are masked.

## How to see it

A mihomo session with a process rule; a connection that fails to dial; Logs → Share or Copy JSON.

## Evidence

mihomo `tunnel/tunnel.go:631` at v1.19.33; the three patterns in `record_redaction.dart`.

## Notes

Test with recorded lines of each engine's process-rule forms, as the redactor's other tests do.

## Done

The rebased a2b270b6. mihomo v1.19.33 names an app in three forms: the dial warning's `(match Type/payload)`
(`tunnel/tunnel.go:631`), the rule-matched line's `Type(payload)` (`:641`) and the source detail
`ip:port(name, uid=N)` (`constant/metadata.go:241-245`); every process, path, regex, wildcard and uid type
is masked in each. xray v1.260327.0 prints no process name in a log line. Shapes taken from the engines'
sources, not a recorded run.
