# B-0051: The app's strings say what the pages said before their copy rounds

Domain: copy, app-ui
Kind: debt
Weight: gets in the way
Found: 20 Oct 2026, the design copy rounds on the Cross-platform app page
Related: B-0020, B-0027
Milestone: B-0069 (M3)
Size: S

## What happens

The frames on the Cross-platform app page were rewritten to the copy rule (standard terms, no restated
labels, one-line descriptions, no separator glyphs). `lib/i18n/en.i18n.json` still holds the earlier
wording, and the other five locales follow it.

## What should happen

Every string a frame shows reads in the app as the frame has it, in all six locales.

## How to see it

Open a settings or server-selection frame (`NS*`, `NP*`, `NM*`, `SS*`, `SM*`) next to the same screen's
keys in `lib/i18n/en.i18n.json`.

## Evidence

Known so far, frame text first:

- `subscription.paymentRequired`: «Payment required. Contact the provider» (K11), where the app has
  "Payment required — contact the provider".
- `settings.routing.geo.downloading`, `.updated`, `.never`: sentence case (K17).
- Connection descriptions (K15): HWID «Lets providers enforce device limits», IPv6 «Prevents IPv6
  leaks», the UDP warning «Breaks QUIC, DoH and WebRTC»; and Mimic «Changes the app's name and icon»
  (K14).
- Routing (K16): `settings.routing.applyOnConnect` and a new reconnect action,
  `settings.routing.overrideGroup.description` and `.exception`, `settings.routing.textView.*`.
- DNS: the Standard mode's Automatic / Provider / Custom choice and its presets (K19).

2026-10-21, the golden pass after B-0018/B-0019: `subscription_card_payment_*.png` reads «Payment required — contact the provider»; the pages ban a separator glyph.

2026-10-21, after B-0019: at `bodyS` (12) the routing row descriptions «Where traffic goes when no rule matches it», «Both sets of rules…» and «Exception…» wrap to two lines on the phone; they fitted only at the old 10. A description is one short line.

## Notes

The list is what the copy rounds touched, not a full comparison. The task starts with the copywriter
reading every frame against the locale file; keys a frame needs that the app lacks belong to the card
that builds that screen, not to this one.

## Scope, 2026-10-20

This card is now the shared keys only. Each flow's own lines go to its copy card: B-0110, B-0115 (K11),
B-0121 (K14-K19), B-0135 and B-0141. It closes when those land.
