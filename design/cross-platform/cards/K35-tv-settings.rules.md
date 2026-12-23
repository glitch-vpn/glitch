# K35 · Android TV, Settings and Info — the rules under the card
Status: approved 2026-12-01 B-0593

## What stays on TV

- Sections: Interface (Language, App theme, Reduce motion), Connection (start-up, Share HWID with providers, TLS
  fingerprint and own traffic),
  Routing in Standard (Routing mode, Ads and trackers, Split tunneling, DNS server: presets and one's own
  address, Custom), Announcements (K30's switches; that is the section's name in the app,
  settings.announcementsSection), About (K20's versions, nothing to copy, Collect diagnostics, and the
  licences). In Connection Kill switch cannot be opened on TV
  (the stick has no ACTION_VPN_SETTINGS); of the rest of that section, Advanced on the phone, the TV takes HWID and
  TLS fingerprint.
- Share HWID with providers (#934, the person, 2026-12-23): K15's row as the phone has it — person_alert, the words, the line «Lets providers
  enforce device limits», the switch, on by default. The TV sends the value, so it has to be able to stop. It stands after Start
  automatically and before TLS fingerprint, the phone's order (TV175, TV158). ↑↓ walk the list: Connect on launch, Start
  automatically, Share HWID with providers, TLS fingerprint, App's own traffic. OK toggles it in place, the focus
  stays, and there is no toast: the value goes with the next subscription update, not with the connection.
  Rejected: last in the list — it would part from the phone's order and follow the row the toast's Settings leads to (TV148);
  an Advanced depth on the TV for one switch.
- TLS fingerprint (the person's decision, 2026-11-23) is one shared setting, not a choice per provider:
  subscription details on TV do not have it (TV63). The phone's K15 row (shield_lock, «TLS fingerprint», the
  value on the second line, ›) stands after Share HWID with providers. OK opens the choice in place
  (TV66), as language does (TV24): «From the server» and K15's names at Engine Auto
  (tlsFingerprintsFor('auto'): TV has no Engine row), K16's choice rows, the one in force marked with a radio
  and focused on entry. A list longer than the column runs off the bottom into a fade; the D-pad scrolls.
  Choosing applies and returns to the row; Back returns to the row unchanged. Rejected: a K14 select in the
  row, as on the desktop — eleven items open on a remote is the same sheet, with no place of its own;
  segments — eleven names do not fit in a row.
- No proxy mode (the person, 2026-12-22, #34): the TV offers the VPN alone, so Connection has no Connection mode and no
  Proxy row. It holds Connect on launch and Start automatically (K51), Share HWID with providers, TLS fingerprint, and the app's own traffic (K50):
  TV158. Why, and what was rejected: K15, «No proxy mode on the TV».
- Rejected on TV: Mode Advanced and everything in it (rules, Geo files, Ping address, Download updates — all
  of it is typed), scale (TV is fixed, K32), Mimic (it is the phone's app).

## A section is a plain list; the choice opens in place (B-0593)

- The person's decision (2026-12-01, q40, option 2): Settings stay a full-screen page — navigation and
  sections in the lead column, as on Home; main is a plain list, and a choice opens in place, in that
  column, not as a screen. The person: "option 2 is closer to Google TV after all; the drawer looks very dated".
- Sections sit in lead, under the logo and the navigation. A section sits in main from the top of the safe
  area, as F19 rows (desktop density: 40, or 48 with a second line; ×1.25), 4 apart, no F19 blocks and no
  overlines: the column is the list, as on Google TV. Fill only on the row under the D-pad — hover
  (surface2) and K32's ring, flush, at the list row's radius. ↑↓ on the sections change main at once; →
  enters it.
- A row does one thing. A switch switches in place; a row with a value and › opens what it sets. So nothing
  on a row is walked with ←→: the Routing mode segments and the App theme swatches
  became rows with a value, and their choice opens in place. → on a row with › is OK, as on Google TV.
- The choice in place (Language TV24, App theme TV106, TLS fingerprint TV66, DNS server TV39, Routing mode
  TV107): above it, main shows the section's name as a body-s muted-fg caption —
  where Back and ← lead — and the setting's title in display. Lead keeps the sections; the open one is
  marked (surface3), and focus is not there. Options are K16 choice rows; a radio marks the one in force;
  the level opens on it. OK applies and returns to the row with the new value (tunnel up — a toast, below);
  Back and ← return to the row unchanged; ↑ from the first option goes nowhere. App theme carries a swatch
  at the start of the row (K14's colour, 24, radius 4) — the four themes still read by colour. A list longer
  than the column fades off the bottom and scrolls with the D-pad (TV66).
- Its own screen under Settings (K32: «Settings» in the band) is only what is more than a choice: Split
  tunneling (TV60), licences (TV40, TV41) and diagnostics (TV37, TV38, TV28) — they
  need two columns, or the whole safe area. Back: choice → row → section → navigation.
- Rejected: Settings as a panel on the right, over the current screen, level by level, on drawer F12
  (option 1, B-0593) — the person: "the drawer looks very dated"; option 2 is closer to Google TV;
  Split tunneling at 320 would have stood in one column. Rejected: choice screens with a band and a back
  button (TV24, TV39, TV66, as they were) — an extra level, and a second layout for the same list; ← from a
  choice straight into lead — the open choice would leave from under the D-pad along with the row that
  opened it, and the way back to the list would be two steps; F18 items with a check, for language and for
  TLS fingerprint, as they were — two looks for one kind of choice; F19 blocks and a «Block» overline in
  main — on black, a block reads as a frame round the rows, which Google TV does not draw; a fill instead of
  the ring on the focused row — K32.

## Diagnostics, logs, the Inspector

- About › Support › Collect diagnostics runs the K26–K28 wizard as three TV screens under «Settings», with a
  step indicator. Step 1 (TV37): providers as K10 choice rows, and Check addresses, in main; Run under them,
  where the D-pad ends. OK on a provider sets the radio and moves focus to Run. Step 2 (TV38): the run at
  the screen's width, Stop at the right of the band and in focus; the back button and Back also stop, and
  lead to the result. The result (TV28) has, instead of Save and Share, one F1 primary «Send» at the right
  of the band; it opens the K34 link, the screen «Send to another device» (TV29). Back, or «Settings», on a
  result not yet sent — F13 «Discard the report?».
- Info: Logs and Routing Inspector are rows in lead, under the navigation, where Settings keeps its
  sections; the K22 connection card is in main. The glyphs are Info's on the phone and the desktop
  (INFO_TABS: clarify, category_search): one role, one glyph. route is the glyph of Routing in Settings'
  lead. The logs screen (TV32): «Info» at the left of the band, «Send» at the right, the K23 level above K23
  rows of 32 (code-s ×1.25 = 15 dp: readable, and nothing to search with — search is not shown on TV). The
  table is as wide as the safe area, like the band, and has no Component column: Time 88, Level 56, Message
  the rest, 467 of 691 (584 dp, about 64 characters of code-s). With Component (136, plus a gap of 24) the
  message had 307 left, and in main alone 39: a line could not be read. Without it, main alone would still
  have 199 (249 dp). The component is not lost: it leaves with «Send» (K31). Rejected: the component as a
  prefix in the message cell — it spends the width of what is read; two lines a record, as on the phone — 5
  records on screen instead of 8; the table only in main, under the title — the message 199 instead of 467,
  and empty under the back button. The Inspector (TV36) is the same: K24's outcome tabs instead of the
  level, an Xray-Core session with no Rule column. It writes during a recording the person started — 5
  minutes, and while another app is in front; status, and Start recording or Stop, at the end of the tab row
  (K24, the Recording block; TV76–TV80). «Send» opens the K34 link with «Hide app names» (K31) above the code.

## Split tunneling (B-0469, 2026-11-23)

- OK on Split tunneling in Routing (TV25) opens a screen under Settings (TV60), not the phone's sheet: TV
  has no touch, the D-pad moves a row per press, and typing is only through the K34 overlay.
- Two columns. Lead holds what builds the list, and stays in view while the list scrolls. At the top, «Hide
  system apps», the phone's F3 checkbox, on by default and not remembered. On — what launches from the TV's
  home (the Leanback launcher), the preinstalled among them (YouTube). Off — every package (TV61), which is
  how a system one is reached, for example Chromecast built-in, the one a cast from the phone goes through.
  Under it, at 24, the rule type (the person's decision, 2026-11-23): a «Rule type» overline and K16 choice
  rows in one F19 block — «Bypass VPN» and «Through VPN», the names of Standard's lists on the phone
  (routing.list), not Advanced's direct / proxy. The type is which list a check joins. A row is checked when
  the app is in the list in force; an app in the other list shows the K18 row «Moves from Through VPN» (or
  «Moves from Bypass VPN»), and checking it moves the app.
- D-pad on the rule type. ↑↓ move along the rows and change nothing: the ring can sit on «Through VPN» while
  the radio and the list stay on «Bypass VPN» (TV67). OK chooses: the radio moves, the list is read again —
  the same rows, the same order, the checks and the «Moves from …» rows change (TV68); focus stays on the
  row that was pressed. → from lead is the list's first row; ← from the list returns to the lead row the
  D-pad left (the first time, the type in force). The screen opens on the list that matters for the Routing
  mode in force: Bypass VPN when it is All through VPN, Through VPN when it is Selected only. The choice is
  not remembered. Rejected: K14 or K16 segments — arrows along them change the choice, so → toward the list
  would cross the second segment and switch it on the way; a row with a value and › opening a choice, as TLS
  fingerprint does — an extra step for two values better seen beside the list they fill; always Bypass VPN
  on open, as on the phone — under Selected only the list wanted is Through VPN, and it would be chosen
  every time.
- Main holds K18 rows (icon 32, name, package, checkbox) in one F19 block under the overline «Choose apps»
  (routing.chooseApps, as on the phone). The row under the D-pad has a hover fill and a ring outside; OK
  sets or clears the check, and the row stays. Order is by name; checked rows do not rise (the person's
  decision, 2026-11-23): a row leaves neither after OK nor after the type changes.
- The K16 toast «Applies on next connection», with «Reconnect», rises once when the tunnel is up — on
  leaving the screen for Routing after an edit (TV62). Focus is on «Reconnect», then on the Split tunneling
  row. Not on every check: a toast on TV takes the focus, and every check would cost a Back.
- Rejected: the phone's sheet as it stands — a search field the remote cannot type in without the overlay,
  and a sheet built for touch; search itself — few apps launch on TV (the person's decision, 2026-11-23);
  checked rows first — the person: the list runs by name; sorting again the moment OK lands — the row would
  leave from under the ring; «Hide system apps» as a switch — it filters the view, it is not a setting, as
  on the phone.

## Ads and trackers waits for its geo file

- Approved 2026-12-23, #1001; K16 «A rule that waits for its geo file». The row's second line is «Downloading…» with the bar and the
  size (TV181), then the reason in danger-fg if the file did not come (TV183). The D-pad stays where it is
  until the toast, and OK works the switch all along.
- After a failure OK turns the preset off and OK again turns it on and fetches the file. There is no Refresh: a row does
  one thing. Rejected: Refresh reached with → — nothing on a row is walked with ←→; a row of its own under the
  preset — the list would shift under the D-pad, and it costs the same two presses.
- The toast comes seconds after the press, when the person may be somewhere else. It still takes the focus, as the person
  decided (below; TV182), but only once the remote has been still for a second, so an OK on its way does not land on
  «Reconnect», and not over a choice in place, the typing overlay or Split tunneling: it waits for them to
  close. OK and Back return the focus to the row it was taken from.

## A toast with an action

- The person's decision (2026-11-17). An edit that applies on the next connection — Routing mode and DNS
  server (a choice in place, once focus is back on the row), Ads and trackers, Split tunneling (on leaving
  the screen, TV62) — raises, while the tunnel is up, the K16 toast «Applies on next connection» with
  «Reconnect» (TV44). On TV it takes focus onto «Reconnect» at once (an F1 ring) and stays until OK
  reconnects, or Back closes it without reconnecting; the arrows do not move focus off the toast. After OK
  and after Back, focus returns to the row that raised it. No timer and no × (F8 remote): the remote's Back
  closes it.
- It sits at the bottom of the safe area, on main's left edge, under the section's rows, so the row with the
  new value stays visible while it stands. No scrim: it is not a dialog, and the page under it is the same.
- Width and text (B-0608, approved 2026-12-01; flow U, step 5, TV109–TV113): the toast sizes to its content,
  from 328 to 420, the width of main; past that the title wraps, up to 6 lines, and is not cut with «…». A
  toast with no action (an error saving the routing) stands in the same place, with no × — the remote cannot
  reach it — and leaves on the desktop's timer: 3 s, and 2 s more for each line after the first.
- Rejected: a toast the focus never reaches, as on the desktop (it leaves in 5 s, and «Reconnect» cannot be
  pressed from the remote — the edit waits for the next connection, and the person does not know why); × as
  a second D-pad stop — it does what Back does, and it is an extra stop on the only action; the toast at the
  top, as on the phone — it covers the first rows of main, the ones that raised it; a toast in the centre,
  with a scrim — it reads as an F13 dialog, and it asks nothing.
