# K10 · Choosing a provider — rules under the card
Status: approved 2026-12-23 #968

## What it holds

- An F2 search, «Search by name, protocol or country», then 12 — the Auto row and the providers. Providers stay sorted
  by last use.
- In the container's title row (the sheet and the drawer), after the name and before × — two F1 ghost icon-btn (ListHeadActions,
  `actions` on Sheet and RightDrawer): reset updates every subscription, pulse pings every server; on the phone 16 apart,
  so the 48 hit targets meet, on the desktop 8 apart; tips «Update all» and «Ping all». While the update
  runs reset shows a loader in the icon's place; while the ping runs pulse is F1's stop, the ring gauge of the share measured, tip «Stop ping, 1,800 of
  4,241», and a press ends it (K8 «Ping all runs», a proposal, #725; the head's specimens); the other stays available. The title «Choose a provider» stays one line. In a list where
  the provider is not chosen for Home (Route to, Download updates), these buttons are absent.
- Phone: pulling down the provider list or its search results updates every subscription, as with the header's reset; the gesture's indicator is a ring, fg
  on surface2, while the request runs. The result is a toast only on failure: «N subscriptions couldn’t be updated».
- Inside drawer F12 (body 504) on the desktop, inside sheet F6 (body 358) on the phone.
- It is the first step: the system's Back closes the container here, and from a provider's servers (K11) returns here, as ← does,
  the list where it was left (F6, F12; the person, 2026-12-27, #1287).

## The order holds through Ping all (the person, 2026-12-27, #1285)

- Ping all here measures every provider, and the providers stay where they are, by last use: only the best pings change, Auto's among
  them. Rejected: sorting the providers by their best ping — the one used every day would stand in another place each time.
- What the search finds is a list of servers, by ping, and it moves as one: 30 found or fewer move to their places at the run's end,
  more change at once (K8 «The servers move to their places»). Ping all stays in sight there, in the container's title row.

## Rows

- A two-line row: 56 on the phone, 48 in the drawer (LIST_ROW_TALL), padding 0 12, radius 12, gap 12; the name is row-title
  (Fira Sans 500 14/20), then 4 — meta body-s 12/16. On the phone the rows are 8 apart; in the drawer there is no gap — their own
  padding divides them (LIST_GAP).
- Auto (K39): a one-line row (LIST_ROW), vpn_lock 16 centred in a column of 32 — the same column as the providers' ⋮, so
  the names line up; «Auto» and the best ping. Auto has no menu and no strategy label: each engine has its own balancer
  strategy, set in Settings (K14, K15).
- A provider: ⋮ on the left (the provider's options; on My own servers, the options of one's own configs), the name over the meta,
  the provider's best ping, arrow_forward_ios 12 centred in a slot of 32 opens K11.
- A provider's options (F18): Account and Support — only if the subscription gave a link; Details — always, and it opens the subscription's
  details (AS12, AP10, AM14); Send to TV — always, after Details: it opens Send to TV K38 with this subscription already
  chosen, and sends its address (SS17, SS18, SM26); Delete — last. Send to TV stands after Details, not first:
  Account and Support leave for the browser and are not on every subscription, Details and Send to TV work in the app — so the item stands in
  one place on any subscription.
- After the ping, every row has a slot of 32: a chevron 12 on providers, empty on Auto and on a provider's servers (K11) — the pings stand
  on one right edge.
- choice — the same row in a single choice of provider (diagnostics, K26): no ⋮, no ping, no chevron; an F3 radio in the ⋮'s place, and
  only the radio marks the choice — no selected fill. The meta is the same one fact.

## Favourites (B-0471)

- The row sits straight after Auto, before the providers — only in the choice for Home; in Route to
  (K16) and Download updates (K15) it is absent. The order is the same as the TV and tablet tiles (K33, K36): Auto, Favourites,
  providers.
- star 16 centred in a column of 32 — as vpn_lock on Auto; «Favourites» over the server count, body-s muted-fg; the best ping
  of the favourites; a chevron 12 in a slot of 32 opens the favourites in the same container (K11, ←).
- Favourites have Auto, as a provider does — over their servers. While the favourites' Auto is chosen, the Favourites row is
  selected (surface3), like the provider row whose Auto is chosen. Replaced (the person's request, 2026-11-17: «where is Auto in
  favourites?»): «it is never selected» and «no Auto: favourites are not a pool» — the designer's decision, not the person's.
- The choice remembers where it was made: a server chosen from favourites leaves the Favourites row selected, not its
  provider's row (SS15, SM21; the person's decision, 2026-11-17: highlighting a row the person did not choose is poor
  UX). In the open favourites that server's row is selected (SM22); on its provider neither the provider row nor the
  server row is selected — one choice, one path. The same server, chosen under its own provider, selects the provider,
  as before.
- The first star puts Favourites after Auto, moving each provider one place. Keep it while open, chosen or in use
  by the session. An outline star in the open list restores the mark. The star on each server introduces the
  feature, so a row with nothing to open would only take space.
- My own servers appears with the first server. Keep the group while open or while Undo can restore its last
  server. A subscription with no servers keeps its place and its Update action. Adding a group leaves
  an explicitly opened tile in place.
- When the focused group disappears, focus Auto. If Auto has no row, only the desktop focuses search.
- An outlined star keeps a row available to mark again. Only marked servers count towards Favourites'
  Auto, which needs at least two. The same rule applies on the shelf and in the table.

## States

- default — no ring and no fill: one sign per container, and the row shows itself by the fill under the pointer. hover and pressed are one
  step above the container: the drawer and the sheet are surface, so hover is surface2, pressed is surface3, like the UI-kit rows
  F5. selected — the provider of the current choice: a neutral surface3 fill, one step above hover, no ring and no colour.
- A selected row does not change under the pointer: hover and pressed do not touch its fill.
- rename — an F2 rename field in place of the name and the meta, focused; the row does not grow, so the field has no message line here.
- rename on the phone fills the row: ⋮, the ping and the chevron go, and the field has × and ✓ — icon-btn 32 with a hit target of 48, 16 apart
  (F2, rename · phone), the field 238 of 334. ✓, the keyboard's Done and leaving the focus save it; × and back cancel it (SM11).

## Meta

- The meta is one fact, the most urgent, in the K4 colour, one form in the drawer 504 and in the sheet 358. The detail is in the subscription
  summary, K11.
- While servers remain, the provider's reply comes first. Show «Payment required» even if the saved end has passed,
  or «Expired» if the provider says the subscription ended, even without a date. Both take one line in danger-fg.
  A screen reader reads the same fact with the provider's name, including in a radio choice.
- Next comes «Expired» if the saved end has passed, then «traffic ended», both in danger-fg. Then count down an
  end less than a week away. Under 4 days use danger-fg («Expires in 3 days», «Expires in 5 hours», «Expires in
  22 minutes»), otherwise warning-fg («Expires in 6 days»). A date a week or more away stays in K11.
- A count to the end is never cut: in a list too narrow for it, as the sheet's 288 on a phone of 320 is beside a long ping, it takes a second line,
  broken before the number, which stays with its unit; the phone's row of 56 holds it at the ordinary text size. The other facts keep to one line.
- Then show traffic in warning-fg from 70% until spent («17 of 20 GB»), otherwise in muted-fg («2.3 of 30 GB»).
  Without a cap show the server count in muted-fg.
- After «traffic ended» there is nothing: the reset date is in the K11 summary. No dividers: one fact in the row.
