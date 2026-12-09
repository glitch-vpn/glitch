# K24 · Routing Inspector, the recording (B-0577) — rules under the card

## Recording (the person's decision, 2026-11-25)

- The inspector writes only during a recording the person started: Start recording. A recording runs for 5 minutes
  by the clock, and in the background too — whether the Inspector screen is open, and whether the app is in front.
  After 5 minutes it stops on its own. What was recorded stays — to read, to Share, and on TV to Send.
- The inspector shows routes, not connections (the person, 2026-11-25). The words were approved by the person:
  Start recording, Stop, «4:12 left», «284 routes» (one is «1 route»), an empty buffer — «Nothing recorded»
  (Russian «Ничего не записано»), a tab or a search with no match — «No routes», what arrived from the TV —
  «Routes».
- One buffer — the last 2000 routes. A new recording writes into the same buffer: the earlier records stay in the
  list, new ones join its end, and the oldest leave when the buffer is full. There is no warning that it is full:
  the count on the recording's row stays 2,000.
- Stop stops it early. What was recorded stays. Clear empties the buffer: during a recording the list is empty
  until the next route («Nothing recorded»), and the recording goes on. With no recording — the Inspector before
  the first recording again (IM10, IP8, TV76).
- Share and Send take the buffer's rows that the tab and the search are showing at that moment, during a
  recording too. The recording goes on after that. On a tab with no rows, Send is off, even when the buffer holds
  others.
- While there is no connection, nothing arrives, but the clock runs. Disconnect does not stop the recording. A
  reconnect and a change of server during these 5 minutes keep writing into the same buffer. Start is always
  available.
- The order is the logs' order: the old at the top, the new at the bottom. While the view sits at the end of the
  list, it follows the new rows. If the person scrolled up, the list under them does not move. A stopped buffer
  opens at the end.
- Nothing leaves the device except what the person gave away through Share or Send (K31, K34), as before.

## Where Start, Stop and the time stand

- The recording stands in the logs' pause place. Clear and Share stay where they are for Logs, on every shell.
  The Inspector no longer has a pause: stopping the recording is Stop, and reading during a recording is held by
  the scroll (above).
- Desktop: in the toolbar of 48, after the search — the status and the button, 12 apart. Running — the dot, «4:12
  left» and Stop. Stopped — the route count and Start recording. The search yields them width, but not below 248.
  Clear and Share do not move. Shorter — the block «The short desktop toolbar» below.
- Phone: its own row of 32, first in the toolbar, above the outcome tabs: the status on the left, an F1 secondary
  compact on the right. Clear and Share are icon-btns in the screen's header, in the same places at the right edge
  as for Logs.
- TV: on the outcome tabs' row, at its end — the status and the button, 12 apart. → from the last tab onto the
  button. Send stays on the right of the bar. Not in the bar: «Start recording» beside Send leaves no room for the
  title (it was cut to «Routing Inspect…»), and above the list the time is read together with the rows it fills.
- The time — a dot of 8 in danger (the only sign of a recording that runs; it breathes from 1 to 0.35 over 1.6 s,
  and under Reduce motion it stands still), 8, and «4:12 left»: the minutes and seconds in code-s fg, so the
  digits do not jump, the word in body-s strong-muted. One line with the time inside it. In Russian the word comes
  first, «Осталось 4:12».
- The count — body-s muted-fg, «1,284 routes» (one is «1 route»): how many of the 2000 are taken. During a
  recording it is absent — the list grows in front of you, and the time matters more.
- Before the first recording (and after a Clear with no recording) — the Inspector as with an empty buffer. Start
  recording already stands on the recording's row, in its place, as in IM12, and the status is empty. The list is
  the head and one row, «Nothing recorded», K24's ordinary empty list, with no second row and no button in the
  middle. Off (0.4): the tabs, the search, Clear, Share, and on TV Send — they have nothing to act on. With the
  first record nothing shifts. On TV the focus is on Start recording in the tabs' row.
- Focus on TV: after Start — on Stop (the button took Start's place). The recording ended while the screen was
  open — the focus is on Start recording in the same place. Coming back from another app — the focus is where it
  was.

## In the background, and what shows off the screen

- Coming back to the app during a recording (IM13, IP11, TV79): the screen is the same, the list is filled with
  other apps' traffic (video, a messenger, the system's checks), the view is at the end, and the time is less. The
  recording ended while the person was away — that is the stopped buffer (IM12, IP10, TV78).
- A recording shows only in the app: in the Inspector, and on the Routing Inspector row of the Info screen — a
  second line, the dot and «2:31 left» (phone IM14, TV TV80). Desktop advanced: the Info › Routing Inspector tab
  is the same page, and there is no separate sign.
- Outside the app — nothing, on any shell. The tunnel notification on Android belongs to the plugin, and it
  carries only the tunnel (docs/map/vpn.md, «What the plugin already has, and what it does not do»). On Windows
  the tray has no standing line, and a recording ends on its own after 5 minutes and does not leave the computer.
  Android TV does not show current notifications on the screen.

## The short desktop toolbar (2026-11-26)

- The toolbar stands the full width of the Info page's body (1124), over the table and over K25's details column.
  An open record narrows the table to 780, and the toolbar does not move (IP3, IP12, IP13). A click on a row does
  not reflow the controls above it, and the tabs, the search, the recording, Clear and Share act on the whole
  buffer, not on the open record. The same for Logs (IP2).
- At 1124 one line fits in every locale, and the search is no narrower than 248. The longest is Russian: the
  search is 372 while a recording runs («Осталось 4:12» 99, «Остановить» 109), 364 when it has stopped («1 284
  маршрута» 86, «Начать запись» 129). Clear «Очистить» 116. German: 459 and 357 («Aufzeichnung starten» 173 — the
  longest button).
- A line is shorter from the interface scale — 1.25 leaves the toolbar 899 logical pixels, 1.5 leaves 749 — and
  from large system text. 780 in the K24 specimens is 1124 at a scale of about 1.44. The threshold is the width,
  not the scale or the language: what yields is decided by what does not fit.
- Step 1. The search has less than 248 (F2: 200 of text and 48 of the field) — the toolbar becomes two lines of
  48 (padding 8 24, 16 between the lines, height 96, a border line under it). The first: the outcome tabs at the
  left edge; the recording, Clear and Share at the right, in the same places as on one line. The second: the
  search alone at the full width, over the table it narrows — as on the phone, where the tabs stand above the
  search. At 899 it is so in all three locales that were checked: with a stopped recording the search keeps 139 in
  Russian, 132 in German, 194 in English.
- Step 2. The first line is tight, and the tabs would be squeezed below 288 — Clear gives up its word: an icon-btn
  of 32 with delete_forever and the tip «Очистить», like Share beside it and Clear in the phone's header. At 749
  it is so in Russian and in German. At 780 it is not needed.
- The time of a running recording never yields: the dot and «Осталось 4:12» are the only sign that a recording is
  running. The stopped count and the recording's button also stay whole: their lines are approved, and there are
  no shortened ones.
- The toolbar's height changes only with the window's width or the scale — not from a click on a row, and not from
  a change of the recording's state. The threshold is counted on the longest pair of status and button, so Start
  and Stop do not move the lines.

## Rejected

- Start recording as a large button in the middle of an empty Inspector, with a heading and a line about the
  recording (the first drawing) — the person, 2026-11-25: «too grand; we already have the empty screen, and the
  start and stop control is already drawn on IM11–IM12». Start stands on the recording's row, where it stands
  when there are records.
- A line «Recording connections» with a countdown, and an action «Stop recording», in the tunnel notification on
  Android (the first drawing, the former IM14) — the person, 2026-11-25: there is no notification on Android at
  all. The tunnel notification belongs to the plugin and carries only the tunnel. A notification of one's own for
  the recording was rejected by the same decision.
- A tip «Records for 5 minutes» beside Start before the first recording — an empty Inspector is one heading, with
  no second line (the copywriter). The 5 minutes show in the time as soon as the recording has started.
- A pause beside the recording — two stops with different meanings (do not show, or do not write). A pause of the
  view loses its point when the buffer holds everything.
- Start and Stop as icons in the phone's header — the font has no record and stop glyphs, and «Routing
  Inspector», the recording, Clear and Share do not fit a header of 358.
- A floating mini-panel of the recording over the phone's navigation, as players have — a second floating layer
  over a list that already ends under the navigation.
- A progress bar instead of the time — the time says the same thing as a number, and it is read from a TV.
- The word «Recording» beside the dot — the dot, the time and Stop say it together, and the row on the phone is
  shorter.
- A separator «Recording started 12:52» between recordings in one buffer — the rows' times already say it.
- A recording that stops on Disconnect — then the 5 minutes depend on the network, and a diagnosis is often about
  the reconnect itself.
- The short toolbar: the toolbar in the table's column, 780 while a record is open — a click on a row would
  reflow the controls above it. The search would narrow by 344, to 28 in Russian and to 24 in German (the field
  would overflow), and it would return when the column closed. The filter bars of DevTools and Wireshark also
  stand over the list and the details at once.
- The short toolbar: a shortened status («4:12» with no word, a count with no «routes») — new lines, and there
  are no approved shortenings. A time with no word reads as a clock.
- The short toolbar: the search folded into an icon until a click — the query that was typed hides with the
  field, and the field can be opened only over the tabs. A second state of the toolbar, which jumps on focus.
- The short toolbar: the status hidden while the details column is open — the time is the only sign of a
  recording that runs, and the recording runs while the person reads a row. The stopped count would disappear for
  no reason.
- The short toolbar: outcome tabs sized to their words instead of 72 — a gain of about 40, the tabs change width
  with the language, and at 749 the search is still under 248.
- The short toolbar: the recording on K13's tab row «Logs | Routing Inspector» — the row is shared with Logs, and
  K13 has no actions.
