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

## Geo files of the provider

- Approved 2026-12-23, #1012. A provider's rules may need geo files that come only after its subscription: a second to a minute, or not at all.
  Until they are here the provider's line says so where its date stands: «Geo files» in strong-muted and, 8 after it,
  «Downloading…» in muted-fg (SM64, SM65, SS49). The date gives way, the traffic stays, the line keeps its height, and
  Connect stays as it is: a press connects without those rules.
- The other Homes say it the same way, at the provider's own line: after the traffic in the open provider's head on Home with
  Play (LM32, LS15), the tablet (TB47) and the TV (TV184), and in the group's header of the table, in the count's place (SP35).
  Each has the provider's Refresh beside it. While another provider is open the head is that one's: on the desktop List the bar at
  the bottom says it then, and elsewhere the line waits in its own provider's head, the one Home opens on.
- It did not come — «Not downloaded yet» in danger-fg, and Refresh, which on Button stands after the words (SM66, SS50, LM33,
  LS16, SP36, TB48, TV185). Refresh is the provider's own: it updates the subscription and fetches the files again, and the words
  are «Downloading…» at once. The reason stands with the rules in Settings (K16). On the phone the note is one target of 48 with
  the Refresh in it.
- They came — the date comes back. A session begun without the rules gets the toast «Applies on next connection» with
  Reconnect (SM73, SS55, TB49, TV186), K16's and once for all that waited; with no session nothing more is said.
- A remote: the line takes no focus, and the D-pad stays where it is as the line comes, changes and goes. Refresh is the Update
  beside Auto: ↓ from the shelf to Auto, → to Update (TV185); OK leaves the focus on it. Only the toast takes the
  focus, by K35's rules for one that comes late: once the remote has been still for a second, not over a dialog, a menu or the
  typing overlay, and OK or Back returns the focus to where it was taken from.
- Connect raises no toast about them, neither while they come nor after they did not: the line has said it before the press and
  goes on saying it. «Couldn't prepare the geo databases. Check your settings» stays for what Home does not say: a rule of the
  user's own left out, whose row in Settings says why (K16), and files that are here and cannot be read. Rejected: the toast
  beside the line — one thing said twice, and in Settings there is nothing to change; no toast at all — a rule of the
  user's own would be left out in silence.
- Shown only when a rule waits for a file that is not on the device. A newer copy of a file that is here comes silently, so a
  usual refresh shows nothing, and the line changes once in a provider's life.
- Whose files: the provider in use, since a provider's rules hold on its own servers only. Under Auto across providers
  the note leads with the provider's name; with several waiting it names one that did not come first, then the ones coming,
  one at a time.
- A line that is not there — a provider with neither traffic nor a date, or Auto across providers before it connects: on the
  phone the note stands over the server's button, 8 above it, in room that is empty (SM67), and nothing moves. Where the status
  over it leaves less than 32, on a short screen or at a large text size, the note is a line of the column, and what is above
  scrolls.
- Held back — the kill switch holds, or downloads wait for the VPN: «Not downloaded yet» in muted-fg with Refresh.
- The words change with a fade of 200 ms; with Reduce motion at once. A screen reader hears each state once.
- Not enough width: the note is longer than the date, and its words are never cut. On Button the bar gets shorter; where it
  would fall under 48 it goes, and the figures stay at the left edge (SM74, 360 wide). Where the figures do not fit beside the
  note either — a phone of 320, a large text size — the note takes a line of its own under the traffic, 4 below, at the left
  edge, and the bar is back; a note longer than that line puts the state under the name, Refresh with it (SM75). In the head of
  List the bar goes first (LM34), then the traffic whole, since the head has one line of facts, then the state goes under the
  name (LM35).
- Rejected: the note under Connect's status — it reads as the state of the connection, takes the session's traffic away on the
  phone, and the kill switch's line wants the same place. A toast that stays for the wait — it covers the header for up to a
  minute, needs a fourth kind of toast, and after a failure leaves nothing on Home. A bar with megabytes, as in Settings —
  beside the traffic bar it reads as traffic. A loader on the bell — it does not say for whom. Connect waiting for the files — a
  provider whose file never comes would keep the person without the VPN. An ellipsis on a narrow phone — it cuts the one word
  that tells coming from not here.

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
