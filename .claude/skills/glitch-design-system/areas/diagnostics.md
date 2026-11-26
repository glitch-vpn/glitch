# Diagnostics for support (flow D)

Part of the `glitch-design-system` skill; read `../SKILL.md` first. The pages win over this digest.

**Flow D — Diagnostics for support.** Diagnostics collects a report on a provider's servers for that
provider's support. The entry is Settings › About › Support; on simple it is the only way to support:
its rail has two items, home and settings. The «Diagnostics» wizard has three steps — the provider and
the check addresses, the run, the result — in the F12 drawer on desktop in both modes and in the F6
sheet without × on the phone, over the About tab. Nothing starts on its own; checks go only through
a relay on the server being checked, and the user's connection stays as it is; the report leaves the
device only by Save or Share. The flow also holds the other end of the device link, Receive from TV (steps 5
and 6, K38): what a TV sends — its diagnostics report, logs or connections — opens from the same About tab.

- **Desktop simple:** the About tab (NS7) under the F12 drawer «Diagnostics», 536, the scrim over the
  body; the two-item rail. The provider is Glitch VPN, which has a support-url.
- **Desktop advanced:** the same About tab (NP7) and the same drawer, the scrim over the tab. The
  provider is SecureNet VPN, 50 servers, no support-url. The expanded addresses are not drawn — they
  are as in simple.
- **Mobile:** the settings home scrolled to ABOUT (`ABOUT_CUT`: the page ends before ABOUT can reach the top,
  and the cut falls on the 24 above the Routing row), over it the F6 sheet «Diagnostics» without ×,
  by content up to 80 % (675). The provider is My own servers: own configs never have a support-url.
  DM5 is the addresses' Edit mode, the sheet's body scrolled down to them, the toast over the sheet.
- **Receive from TV:** DS6–DS8 on desktop simple (the About tab under the drawer), DP4 on advanced, DM6–DM9
  and DM11 on the phone (the same cut as above, under the sheet).

| step | name | frames |
|---|---|---|
| 0 | Entry | NS7, NP7; on the phone the ABOUT section under the sheet of DM1 |
| 1 | Provider | DS1, DP1, DM1 |
| 2 | Check addresses | DS2, DM2; DM5 the Edit mode, an address just removed |
| 3 | Run | DS3, DP2, DM3 |
| 4 | Result | DS4 (with the support link), DP3, DM4; DS5 closing without saving |
| 5 | Receive from TV | DS6 (address and code), DM6 (address and code, the «Scan QR code» link), DM7 (receiving), DM11 (receiving from a TV with no name) |
| 6 | Arrived from the TV | DS7 and DM8 the report, DS8 the connections, DP4 and DM9 the logs |

Step rules:

0. **Entry.** Settings › About › Support: under the K20 versions a «Support» row with the F1 secondary
   «Collect diagnostics» — on simple and advanced in the 400 column (NS7, NP7), on the phone the ABOUT
   section of the settings home (K20; under the sheet of DM1). Only the user starts a run: it never starts by itself.
   The button opens the «Diagnostics» wizard — the F12 drawer on desktop, the F6 sheet without × on the
   phone; the step indicator is Add rule's, three bars.
1. **Provider.** Providers as K10 choice rows, My own servers too; a provider with no servers is not listed; one is chosen, the choice is marked
   by the F3 radio alone, with no fill. Under the list the collapsed section «Check addresses» — an
   overline with a ⌄ disclosure, no card. At the bottom the F1 primary «Run», full width; while the list of
   check addresses is empty it is disabled.
2. **Check addresses.** The section «Check addresses» expanded (overline and ⌃, the fields under it): six default addresses — generate_204 at Google and
   Cloudflare, connecttest.txt at Microsoft, captive at Apple, and the exit address echo for IPv4 and
   IPv6 — as F2 config fields, each address wrapped at its tokens and seen whole, each field with its
   own message line; below them «Add address». Removal on desktop is the icon-btn `delete_forever` on
   the field's first line. On the phone each field takes the sheet's whole column (358) with no removal,
   and the overline's line carries «Edit», an F1 secondary compact: in the Edit mode each field has the
   `dense` ghost icon-btn × with a 12 glyph in `muted-fg` on its first line and narrows to 318, the
   button reads «Done» (DM5); × removes the address at once, with no dialog,
   and the toast «Address removed» with Undo, as a removed K16 rule. Each address is
   requested only through the server being checked and never directly, so none of them sees the
   user's address. The frame is from the top of the step: the expanded section goes under the footer
   with «Run».
3. **Run.** The provider's servers are checked in turn: for each a ping without connecting, then, through a
   relay on that server, each check address; the user's connection stays as it is. A progress line «12 of
   30 servers», under it the servers one per row: Waiting in `muted-fg`, the one being checked the F1
   loader, done — ping (not measured: «n/a» in `danger`), Connect (the time to the first check's response through the server, handshake
   included) and «6/6» in code-s, failed — the reason in the app's words (`diagnostics.failure.*`; a
   timeout is `addConfig.failure.timeout`) in `danger`. The list keeps the server being checked in
   view, the progress stays in place. The F1 secondary «Stop» ends the run at once: the relay closes
   and the wizard goes to the result with what was collected. × and Esc during the run (on the phone,
   which has no ×, swipe and back) do the same: they stop the run and lead to the result; nothing
   closes and nothing is lost. The run does not continue in the background.
4. **Result.** The summary «28 of 30 servers answering» and the failures by kind, under it the rows with
   results. Nothing leaves the device before Save or Share: on
   desktop Save is primary and Share secondary, on the phone the other way round. The report is one
   JSON: app, core and engine versions, OS, routing mode, the provider's name; for each server its
   name, protocol, host, ping, Connect or the failure, each check and the exit address; the core's log
   at Debug — for each server only the lines naming that server's host or a check address's host, the last
   300 — sanitised by construction. It holds no keys, UUIDs, passwords, subscription
   address, other providers or HWID. «Open provider support» is an external F1 link, only when the
   provider set a support-url (DS4). A stopped run writes «Stopped at 12 of 30 servers» under the
   summary, and the list holds only the servers checked. Closing the result (×, Esc, scrim; on the
   phone swipe and back) while the report is neither saved nor shared opens the F13 dialog «Discard
   the report?» with «Cancel» and «Discard» (danger), DS5; after Save or Share × closes at once.

K-card rules of the flow (from the cards in `design/cross-platform/cards/K26-diagnostics-provider.jsx` to `K28-diagnostics-result.jsx`,
`design/cross-platform/kit-settings-about.jsx` and `design/cross-platform/cards/K10-provider-choice.jsx`):

- **K20 Support:** the entry to diagnostics for a provider's support (K26–K28): the «Support» row with
  the F1 secondary «Collect diagnostics». Diagnostics itself starts nothing: a run begins only with
  «Run» in the wizard. Desktop — 24 under the versions in the same 400 column: a block of one 40 row,
  `surface`, padding 0 4 0 12, the label in row-title at the left, the 32 button at the right edge;
  simple and advanced are the same. Phone — the ABOUT section at the end of the settings home: an F19
  group of one 48 row — `support_agent`, «Support» and an F1 secondary compact 32 at the right edge.
- **K20 Receive from TV (B-0473, K38):** what a TV sends — a diagnostics report, logs, the Routing Inspector's
  connections — is received here: an F19 link row, `devices`, «Receive from TV», › 12, in a block of its own 24
  under Support; 40 on the desktop, 48 on the phone (`ReceiveFromTvRow`). It opens «Receive from TV» (K38): the
  F12 drawer on the desktop, the F6 sheet without × on the phone.
- **K20 Receive from TV, why in About:** it is the one place on all three shells (simple has no Info), and the
  TV sends what support needs — its report is collected in About › Support on the TV itself. A block of its
  own, not a second row of Support: a button and › in one block give two right edges (the same decision as the
  licences').
- **K20 Receive from TV, rejected:** Info — simple has none, and received logs would read as this device's
  logs; the add sheet — this is not adding a config; a button in Home's header — a rare action in the most
  expensive place.
- **K10 choice:** the same provider row in a single choice of a provider (diagnostics, K26): no ⋮, ping
  or chevron; the F3 radio stands in the ⋮'s place and the radio alone marks the picked one, with no
  fill. The meta is the same one fact.
- **K26 provider:** providers are K10 rows in the choice variant, `LIST_GAP` apart (8 on the phone, none
  in the drawer), My own servers too, but not a provider with no servers (nothing to check): one is chosen, marked by its
  radio. The run starts only by «Run» — an F1 primary full width at the bottom, the drawer's and the
  sheet's footer; the button is inset 3 at each side so the aberration stays in the column. While the
  list of check addresses is empty «Run» is disabled (F1 disabled).
- **K26 check addresses:** «Check addresses», a section with no card: a 32 line with the overline and,
  at its right, the disclosure glyph in its 32 slot — ⌄ collapsed (the default), ⌃ expanded. Expanded,
  12 under the line, the addresses 4 apart (each field's reserved message line keeps them 24 apart) and
  under them the F1 link with an icon «Add address» (`add`). Desktop: an F2 config field and an icon-btn
  `delete_forever` on the field's first line, always. Phone: each row is the field alone across the
  sheet's 358, with no removal; the expanded line carries the F1 secondary compact «Edit»
  (`ListEditButton`) before ⌃: in its mode each field has the `dense` ghost icon-btn × (`close`) 24 with a 12
  glyph in `muted-fg` on its first line, 8 from it, centred in a 32 slot, and narrows to 318; the button
  reads «Done» and leaves the mode. × removes the address at once, with no dialog: the F8 success toast
  «Address removed» with Undo, K16's `UndoToast`, 5s (DM5). The list is visible and
  editable, like the geo addresses. An address is seen whole (F2, «Width and wrap»): the field wraps it
  at `/ . : ,`, grows by lines of 20, does not scroll or cut. Every field has its own message line,
  always reserved, so the addresses stand 4 apart and show 24 apart. An address that does not read: a
  `danger` ring and, in the message line, «Only http and https addresses are supported»
  (`url.schemeUnsupported`; the budget by the field's width: on the phone 358 — 56 characters, in the
  Edit mode 318 — 52).
- **K26 connection:** a run does not touch the user's connection: each server is checked through a relay
  on that server, and the connection stays as it is — before, during and after the run.
- **K27 run:** under the indicator the progress line «12 of 30 servers» in body-s `muted-fg` — no bar of
  its own; the only bar is the step indicator's. Below, the head and the provider's servers one per
  row; the list scrolls by itself, the progress stays. The servers are checked in turn: a ping without
  connecting (`measurePings`), then each check address through a relay on that server (`openRelay`);
  the run does not touch the user's connection. The list keeps the server being checked in view; the
  cut at the top falls between rows. At the bottom the F1 secondary «Stop», full width: the run ends
  at once, the relay closes, and the wizard goes to step 3 with what was collected. × and Esc during
  the run (on the phone swipe and back; the sheet has no ×) do the same: they stop the run and lead
  to step 3; the wizard does not close, and what was collected is not lost. The run does not continue
  in the background.
- **K27 row:** 32 (the desktop grid), padding 0 12, radius 12, no ring or zebra: flag 16, 8 to the name in body `fg` on one
  line with an ellipsis, then the state. Head 24: overline `muted-fg` SERVER, PING, CONNECT, CHECKS, a
  `border` line under it; columns 56, 72, 56, 12 apart, numbers right-aligned. CONNECT is the time to
  the first check's response through the server: the first connection through it, handshake included.
  Waiting — body-s
  `muted-fg`. Checking — the F1 loader. Done — the K8 ping in its level colour, connect time in code-s
  with ms in `muted-fg`, checks passed «6/6» — all in `accent-green`, some («4/6») in `accent-yellow`.
  Failed — the reason in the app's words, body-s `danger`: `diagnostics.failure.*` («TLS handshake
  failed», «Connection refused»), a timeout `addConfig.failure.timeout` («Timed out»). A state that is
  not a result takes all three columns from the right edge.
- **K27 ping not measured:** the ping failed but the checks through the server answered: the server is
  done, its PING reads «n/a» in `danger` (`ping.unavailable`), as K8 writes an unmeasured ping; Connect
  and the checks are as for any done row. K28's summary counts it among the answering.
- **K27 what leaves the device:** the checks go only through the server being checked, never directly;
  the results accumulate in the report on the device; only the user
  sends it out — Save or Share on step 3.
- **K28 result:** the summary «28 of 30 servers answering» in the title role; under it the failures by
  kind: the kind label-s `muted-fg`, 8 to the count code-s `danger`, kinds 24 apart; no failures, no
  line. Below, the same K27 rows with results, from the top of the list; Connect is the time to the first
  check's response through the server, handshake included. A stopped run: under the summary a body-s `muted-fg` line «Stopped
  at 12 of 30 servers» — checked out of all the provider's servers; the list holds only those checked.
  Closing step 3 (×, Esc, scrim; on the phone swipe and back) while the report is neither saved nor
  shared opens the F13 dialog «Discard the report?», body «It is not saved or shared yet.» (one
  sentence), with «Cancel» and «Discard» (danger). After Save
  or Share × closes at once, with no dialog (DS5). The dialog is `DiscardReportDialog` (K28).
- **K28 actions:** two F1 buttons of equal width, gap 12, the main one at the right. Desktop: Share
  secondary, Save primary (the save-file dialog). Phone: Save secondary, Share primary (the system
  Share). «Open provider support» — the F1 link in its external form (`arrow_outward` 12) above the
  buttons, only when the provider set a support-url; it opens the browser on a tap. My own servers
  never have it.
- **K28 report:** one JSON file: app, core and engine versions, OS, routing mode, the provider's name;
  for each server name, protocol and host, ping, Connect (the time to the first check's response, or
  the failure's kind and code), each check's status and time, the exit address; the core's log at Debug — for each
  server only the lines naming that server's host or a check address's host, the last 300 — sanitised
  by construction. No keys, UUIDs, passwords or subscription address, no other providers, no
  HWID.
