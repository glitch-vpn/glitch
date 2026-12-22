# K4 · bottom-status-bar — rules under the card

## Desktop, simple

- The bar is the full window width: surface fill, no line on top (K2), padding 12 / 16. On the left, 24 apart: the session duration in code
  (JetBrains Mono 14/20) accent-green — only while connected; with no connection the bar starts at the provider's name; the provider's
  name is body strong-muted, subscription-info at full opacity: the text holds 4.5:1, and only the token
  (muted-fg) quiets it.
- subscription-info: a traffic bar 100 × 4 (border track at 70%), the amount and the reset line «resets on: 12.08.2026 22:30» —
  body-s (Fira Sans 12/16), 8 apart, no dividers. Bar groups are 24 apart. An elapsed date is not a word of its own:
  the bar's colour and the amount show it.
- On the right, «Details» body-s with a chevron 12: collapsed — keyboard_arrow_up; open — keyboard_arrow_down and, above the bar, a panel
  of ip v4 / ip v6 with copy (copy 12), Protocol («vless xhttp»: vless accent-blue, xhttp muted-fg, one space),
  Downloaded / Uploaded: labels label-s, values code.
- On the add screens (AS0–AS7) there is no bar: there is no subscription yet, and the body takes its height.

## Mobile — shown when it matters

- To save space, the subscription status is conditional. With under a week left, the traffic reset date's place shows
  «expires in X days». With more than a week — the reset date. With no reset date — the expiry again.
  With unlimited traffic — only the expiry.

## Dates and colours

- Reset and expiry dates: DD.MM in this year; MM.YYYY in the next; HH:MM today. The device's
  time zone. The prepositions on / at for the date and the time in en, and their equivalents in the other languages.
- The reset date is warning-fg at 70–100% of traffic used, and muted-fg below 70%.
- Expiry is muted-fg from two weeks down to a week, warning-fg from a week down to 4 days, danger under 4 days.
- A bar of nearly used traffic is accent-yellow, its figures warning-fg: the fill stays an accent, the text takes
  the warning's text colour.

## Advanced

- The details column's footer is 64: a border on top, padding 16, the title Subscriptions (overline) and a label-s count; with no
  subscriptions — «none yet».
- With subscriptions — rows the full column width, 392, all text body-s: the name up to 80 and yields first (cut with
  an ellipsis), the bar takes the rest, then the amount, a note from 96 at the right edge — no narrower than its word, the word is not
  cut. The ones running low stand first, three rows at most. Top right, «Manage all» with a chevron 12; at the bottom
  «4 more», and «nothing running low» where no subscription is.

## Advanced: the mode chip (B-0030, #34, approved 2026-12-17)

- The last row of the details column, under the subscriptions footer, across a border line: 40, padding 0 16 — the connection-mode chip
  (K15) and, in proxy mode, 8 further on, the address for apps as an F1 link · code, as under the mascot (K9): it opens the drawer
  K22 with the address and the credentials («127.0.0.1:10808»). The row is always there, with subscriptions and without: the mode is the window's state,
  not the subscription's.
- The address stands there only while the proxy runs: at rest nothing listens on it, and the details above read «Proxy
  not running» (SP29, #34).
- The chip is the K12 chip: 24, radius 8, padding 0 8, label-s, bg fill, a strong-muted ring and text, surface under the pointer; in front,
  lan 12 — the glyph of the mode row in Connection — and at the end ⌄ 12, 4 apart. Open — an fg ring, and ⌄ becomes ⌃.
- The menu is an F18 panel, 4 above the chip, its left edge on the chip (the row is the bottom of the window): VPN, Proxy, System proxy, the current one with a check
  accent-green. The choice applies at once; while connected — a reconnect in the new mode, no dialog: changing mode
  loses nothing. The login, the password and the port live in Connection; the chip has none of them.
- Advanced desktop only: in simple, on the phone and the tablet, the mode is only in settings; the TV has none (K15). Rejected: a chip in the details header
  beside «● Amsterdam 1» — that is the server's state, and the mode belongs to the whole window; a switch on the mascot —
  Home has no switch, by decision; segments instead of a chip — three labels take 280 of 392 for a setting
  that rarely changes.
