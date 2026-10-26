# B-0007: Land the deadline, usage and ping formatting as pure, tested logic

Domain: app-ui
Kind: debt
Weight: gets in the way
Found: 2026-10-20, the uncommitted work's analysis (W6)
Related: B-0012
Milestone: B-0071 (M5)
Size: S

## What happens

The uncommitted work holds presentation logic with no clock and no words, well tested:

- `lib/core/format/deadline.dart` (with `test/core/format/deadline_test.dart`): a subscription's refill
  and expiry resolved to a form and a tone — `12.08` this year, `08.2026` beyond, `HH:MM` today, the
  full `12.08.2026 22:30` on a desktop; on the phone, an expiry within a week replaces the refill; a
  refill within days is counted; tones calm, warning (a week to four days) and danger (under four days);
  days counted between UTC midnights of local days, so a daylight-saving change cannot shift them.
- `lib/core/format/subscription_usage.dart`: spent at 100 % or more, near at 70 %, calm otherwise.
- `formatBytes` drops a trailing `.0`.
- `pingGradeColor`: the worst grade and an unmeasured server draw `danger`.
- `protocolAccent`: one palette for the protocol, as a function.
- `lib/core/ui/json_highlight.dart`: a JSON tokenizer and a highlighting `TextEditingController`, for
  the custom hosts field.

## What should happen

Land it, after checking each threshold and form against the pages: the K10 provider-meta rule (expiry
`danger` under four days and `accent-yellow` under seven, traffic 70–100 % `accent-yellow`), the ping
grades in the `glitch-design-system` skill (green to 150, yellow to 500, `danger` above) against
`PingGrade.forLatency`, and K10's "one most urgent fact" rather than a refill and an expiry together.
`json_highlight.dart` lands with the custom hosts validation or on its own in `lib/core/ui/`.

Two answers the old Figma file left open, to settle against the pages before landing: whether the
compact date forms are the phone's alone (the old description said so, and its desktop sample drew the
full date), and whether a refill a day away has a positive tone — the old provider row drew «refill
in 1 day» in `accent-green`, and `DeadlineTone` has only calm, warning and danger.

## Notes

The day-count rule is in `docs/map/app-ui.md`, *Dates and deadlines*.

## Done in part

`a500c4d`: `formatBytes` drops a trailing `.0`, which the routing and subscription-card screens draw.

## Parked, 2026-10-20

The rest is on branch `parked/B-0007-slot-formats` (one commit on the landing line): the deadline,
usage, ping and protocol logic by slot, as the pages draw it (K5, K10, K11), with its tests. It
lands with the screens that draw those slots. Nothing in the app calls it yet, and a function with
no caller is dead code (CLAUDE.md, *Hard rules*). What the branch settled against the pages:

- forms follow the slot, not the platform: K5's desktop bar shows the full date and time, K5's
  phone bar and the advanced subscription rows show the short note, K11 shows the expiry in full,
  muted, and «Expired» in `danger` once past, the refill short and only once the limit is reached,
  and K10 counts days;
- a refill has no positive tone;
- K10 shows one fact, in the pages' order;
- an unmeasured ping is `danger`.

`json_highlight.dart` stays on `wip/old-figma-ui`, because the pages draw the custom hosts field
plain.

## Cost

From the agents' notifications.

| Role | Model | Effort | Tokens | Tool calls | Minutes | Blocking findings |
|---|---|---|---|---|---|---|
| fullstack | opus | medium | 186k | 93 | 20.2 | 0 (read by the coordinator; the dead code found by B-0011's review) |

## Scope, 2026-10-20

The parked branch lands with the screens that draw its slots: K5 and K4 with B-0116, K10 with B-0117,
K11 with B-0118.

## Done

927e25a..b63c0d5 (flow S provider and server choice, B-0117): see the commits named on the board. Goldens server_selection_* in every shell, read against SS3/SS4/SM3/SM4. Not walked live.
