# B-0705: Sharing the Logs, the Inspector or a diagnostics report does not hold up the interface

Domain: vpn, app-ui
Kind: defect
Weight: gets in the way
Found: 2026-12-11, B-0169's sweep of the UI isolate
Related: B-0169, B-0702

## What happens

Pressing Share in Logs or the Routing Inspector redacts every line twice on the UI isolate before the panel opens
(`lib/features/connection_info/presentation/record_share.dart:41`: `linesFor(hideAppNames: false)` and
`linesFor(hideAppNames: true)`). Each line runs about thirteen `replaceAll` passes in `RecordRedactor.text`
(`lib/data/vpn/record_redaction.dart:343`), two of them alternations of every stored host and every stored proxy name
(`_storedHostPattern` `:425`, `_proxyNamePattern` `:398`), so the cost grows with the lines and with the servers. The
TV's send of the same records does it on the TV's UI isolate (`tv_link_send.dart:78`, `:173`). A diagnostics report
re-encodes itself with `JsonEncoder.withIndent` on every read of `bytes` (`lib/data/vpn/diagnostics_report.dart:92`;
read at `diagnostics_result.dart:127`, `:137` and the TV's send), and a run redacts each kept core line with the same
patterns (`diagnostics_run.dart:251`).

## What should happen

Share opens at once; the redaction runs on a worker, and the hidden-apps variant only when that toggle is turned. The
report is encoded once, on a worker. Matching stored hosts and names costs the same with ten servers or five thousand.

## Evidence

2026-12-11, the container, warm JIT, 2 000 made-up log lines, both variants: 432 ms with the 4 183 servers of the
person's list stored, 238 ms with 10. A phone is several times slower.

## Card

Goal: Share in Logs, the Inspector and a diagnostics result opens without a pause, whatever is stored.
Out of scope: when the redactor is rebuilt (B-0702); the lists themselves (already lazy).
Domains:
- vpn — 1. `RecordRedactor` matches stored hosts and proxy names without an alternation of every one: one fixed
  pattern for host-shaped and name-shaped tokens and a lookup in a `Set`, giving the same output (the
  `record_redaction_test.dart` cases hold it; add one with thousands of names and hosts that are prefixes of each
  other, since the alternation sorts longest first for that). 2. `DiagnosticsReport.bytes` is computed once.
- app-ui — 3. `showRecordShare` takes the lines from a worker (`Isolate.run`, the redactor's sets and the records are
  plain data), showing the panel's loading state meanwhile, and computes the hidden-apps lines when the toggle is
  first turned. The same for the TV's send. 4. The report's bytes are encoded on a worker before save, share or send.
Contract: none.
Design: the share panel's loading state as the pages draw it; if there is none, the coordinator asks before drawing.
Copy: none.
Flows: the Logs and Inspector share sections of `docs/qa/` (named by `dart run tool/areas.dart --files`).
Done when: the redaction tests pass with the new matcher; a test shows Share builds its panel before the lines
arrive; `report.md` has the 2 × 2 000-line time on 4 000 made-up servers before and after.
Base: oss at the time of launch

## Done

The pull request for `b0705`, 14 Dec 2026. The redactor matches stored hosts with token and set lookups and a case-folded
prefix trie for proxy names instead of compiling an alternation of every stored server; Share opens at once on its
loader and redacts on a worker, the hidden-app lines only on the first toggle; the TV send and the diagnostics report
redact, clip and encode on workers; Save and Share stay off while a report encodes. On 4 000 made-up servers and 2 × 2 000
log lines: about 2 s on the UI isolate before (1.8 s of it compiling expressions), under 1 s after and none of it on the
UI isolate. A security review fuzzed the new redactor against the old over 4 × 300 000 lines and 51 hostile cases: no
line the old one masked is left unmasked. Share's failure toast reuses the device link's «Data can't be read» (B-0718).

## Cost

- builder: agy (Gemini 4 Neon medium) after a Claude run in agy stopped at its first shell search; two rounds, the last
  commits made by the coordinator after agy refused a commit message.
- reviewers: security-reviewer (Claude Code, Opus) twice, 123k then 136k tokens, one blocking finding (a host with a
  non-ASCII capital was never masked) and two should-fix, all fixed; domain review in Cursor (Grok 4.7 high), one
  should-fix (Save and Share during encoding), fixed.
