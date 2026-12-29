# K11 · Choosing a server — rules under the card
Status: proposal #1348

## Container

- Drawer F12 with ← and the title «Example VPN» on the desktop, sheet F6 with ← on the phone. The body is blocks 12 apart: the summary, an F2 search
  «Search in Example VPN», the list.
- The list is the provider's one-line Auto (K39, no strategy label and no menu) and the servers: 8 apart on the phone, no gap in the
  drawer. In simple the servers stay sorted by ping.
- ← and the system's Back return to the providers (K10), the list there where it was left; × and Esc on the desktop, a swipe
  on the phone and the scrim close the whole (F6, F12; the person, 2026-12-27, #1287).

## The servers move in the sheet and the drawer (the person, 2026-12-27, #1285)

- When Ping all ends, the servers move to their new places by K8's rule and numbers («The servers move to their places»): 300 ms, 30
  servers at most, more at once. The same in Favourites and My own servers. The window is the container's body under its title row.
- Ping all stands in the summary, or in the count's row, and scrolls away with it: somebody presses it at the top and scrolls on. The
  order changes at the run's end wherever the list is by then, and the list stands. Rejected: scrolling back to the top — the fastest
  would be in sight, and the server somebody was looking at would not.
- Auto stays first, chosen or not: only its best ping changes, as the numbers land. It does not count towards the 30. The summary, the
  search and Auto scroll with the list and do not move; a server that passes them goes behind.
- There are no countries here: the servers go by ping through the whole list, and those that do not answer go to its end.
- The search: what it finds is the list that counts, so ten found of 60 move. What is typed while the run goes shows in the order
  that stands and is sorted at its end; the text and the caret stay.
- The sheet dragged by its head: the servers go with it and keep moving inside. That finger is not on the list, so it neither holds the
  change nor puts the servers in their places.
- Closed, or left by ← or Back, while the servers move or the run goes: at once, waiting for nothing. The run goes on, and the list
  opened next stands sorted, with no movement. Rejected: holding the close until the servers stand — who closes it is done with the list.
- A press on a server in the 300 ms of the change chooses nothing, so the container does not close on a server nobody aimed at; the
  next press chooses and closes it.
- The container's height does not change: the list is as long as it was.
- Live: `design/explorations/1285-servers-move.html`, «Phone, the sheet» and «Desktop, the drawer».

## Subscription summary

- Rows 8 apart. The K4 traffic bar (4, a border track at 70%) and, on the right, the code-s value «20 GB / 20 GB»; the bar's colour follows
  the use, as in K4.
- Under it a row: the status on the left, the reset on the right, body-s. Below, F1 ghost icon-btn (32 on the phone, 28 in the drawer):
  account_circle and help_center on the left, reset (update the subscription now) and pulse (ping) on the right, 16 apart — the hit
  targets of 48 meet. While a request runs, reset shows a loader.
- The last row, body-s muted-fg: the provider's server count on the left («30 servers»), «Updated at 13:04 26.08» on the right.
- Where the two texts of the status row do not fit one line with 12 between them — a spent plan at a large text size, «Limit (reached)» beside
  «Expires in 22 minutes» — the right one goes onto a line of its own, 4 under, at the left edge, whole. The last row does the same.
- reset updates the subscription here and in its details (the UPDATES section: AS12, AP10, AM14, and Interval there): the same result
  toasts.
- Phone: pulling down a provider's servers updates that subscription alone, as with the summary's reset.
  The indicator is the same as in K10. My own servers and Favourites have no subscription to refresh.

## Refused update with servers (proposal #1348)
- SM103, SM104 and SS68. The provider's reply wraps on K3's raised plate 8 below the refusal in
  danger-fg. Account, Support, Update and Ping all stay below. The phone's Home and the TV's Details
  also show the reply in a card. Without a reply the refusal stands alone.
- TB58 and LS36. A separate card on Home would push the servers out of view. The provider's words
  use the space left on the last line of the warning. The chevron stays at the end even when no
  words fit. Press the warning to open the full reply in a drawer.
- TV212. The same preview ends in an ellipsis when cut. The warning takes no focus and stays
  visible as the shelf folds. Open Details to read the whole reply.
- K12 quotes the reply under the expanded group. Both desktops show the full text on hover.
  Previews and tooltips show link labels without markup.
- A trip to Notifications hides the reason for a refusal. Showing a provider's reply for a network
  failure would attribute the wrong cause. A restored network leaves the retry schedule alone.

## One's own servers

- My own servers has no subscription, and in the summary's place one row: the server count, body-s muted-fg, on the left («5 servers»),
  pulse (ping) on the right — an F1 ghost icon-btn, 32 on the phone, 28 in the drawer. Blocks 12 apart, as with a summary.
- While the list's ping runs, pulse in the summary or the count head is F1's stop, the ring gauge of the share
  measured, accessibility name and tip «Stop ping, 2 of 5» with the run's own count, and a press ends the run; each row not measured yet keeps the loader in its ping slot until its own result
  lands, the order holds, and a stopped run leaves the rows it did not reach as they were (K8 «Ping all runs», a
  proposal, #725; SM10, the summary's specimen «Ping all runs»). At its end the servers move to their places (above).
- One's own server is pinged as a provider's server is: by the pulse button, and by itself, straight after the server is added. The reading
  runs with no connection; the result stands in the server row, on My own servers in K10 (the best), on Home's button (SM6) and in
  the K12 table.
- The Auto of one's own servers chooses by this ping, as a provider's Auto does.

## Summary states

- normal — the bar and «Expires: …»; unlimited — only «Expires: …»; limit reached — a danger bar, «Limit (reached)» and
  «Expired» in danger.
- with refill — as limit reached, and on the right the reset date in warning-fg: in the flow, «Expired» and «refill 12.08».
- payment required — one danger row, «Payment required. Contact the provider»; insecure — above the summary, a
  warning-fg row, «Warning: the provider uses an insecure connection (http)».

## Server row

- A flag of 16, the name in row-title over the K8 protocol line, the K8 ping; a server with no country (one's own config, a name with no flag) has, in the
  flag's place, a public glyph of 12 in muted-fg, a slot of the same width. After the ping — the row's actions (below); Auto has, in their place, an empty
  slot of the same width, and the pings stand on one right edge.
- When the server is not chosen for Home (Route to, K16) there are no actions: a provider's servers have nothing after the ping, one's own has ⋮ with
  the options of one's own configs.
- One's own server — a rename state with an F2 field. On the phone rename takes the row: the flag stays, the ping and the actions go,
  × and ✓ are icon-btn 32 with a hit target of 48 beside the field (F2, rename · phone); the same for a provider in K10.
- The states are as in K10: default with no ring and no fill, hover surface2, pressed surface3 (one step above the container's
  surface), selected — a surface3 fill with no ring.

## Favourites and options (B-0471, B-0472)

- The star is F1 icon-btn · toggle: an outline star_outline — not a favourite, a filled star — a favourite; one press marks
  and clears, with no toast. The glyph carries the state, not the colour, as on TV and the tablet (K33, K36).
- Phone: a star on every row, outline muted-fg, fill fg; no ⋮ on any row, one's own server included. Any server's options
  are a long press on the row: the row goes pressed, an F18 panel under it, its right edge on the buttons, as on the
  tablet; one's own also has Rename, Edit config, Share, Send to TV and Delete there.
- Desktop: a star slot of 28 and a ⋮ of 32, 8 apart, on every row; they fill in under the pointer, in keyboard focus, and while the menu
  is open — the outline is fg then too; a favourite's fill stays always. A right-click on the row opens the same options.
- A server's options (F18): «Add to favourites» / «Remove from favourites», «Check ping», and for one's own also Rename, Edit config (K7, B-0691), Share, Send to
  TV and Delete (last, danger-fg: F13 «Delete server?», then a toast «Server deleted» with Undo). Check ping closes the
  menu; an F1 loader of 3 bars stands in the ping's slot until a number arrives. The list does not re-sort.
- Send to TV (B-0559) sits straight after Share: both items pass the server on, Share to anyone by a QR code or a link,
  Send to TV to one's own TV, which cannot read that QR. It opens Send to TV K38 with this server already chosen,
  one step deeper in the same container, with ← back to the list, as Share does (SS16, SM23 → SM24, SM25); in advanced a table row's ⋮
  opens a drawer with no ← (SP13). Rejected: Send to TV before Share — Share would leave its usual place, and a person has one TV and
  the item is rarer; a «Send to TV» button on the Share screen K29 — Share is the QR and the link, a third path there hides
  a step deeper, and the person decided: beside Share, in the options.
- Favourites (from K10): ← and «Favourites», and in the summary's place the server count and pulse (Ping all), a search «Search in
  Favourites», and first a one-line Auto (K39): favourites have Auto, as a provider does, over their servers
  (the person's request, 2026-11-17; it replaces «no Auto — favourites are not a pool»); then every provider's servers and one's own, by
  ping; the second line is the provider, then the protocol (the rule below). A star cleared here leaves the row in place with an
  outline until the list is left: the rows do not jump, and the same star brings it back.
- The server's second line, in a list that gathers servers from several providers (Favourites; the search across every server, K42):
  the provider, body-s muted-fg, then 8 — the K8 protocol line with its unencrypted mark (the person's decision, 2026-12-03,
  B-0646: favourites are a group of servers, like a provider, and the row shows the protocol, as any server row does). Where
  the line is short (phone 320, a narrow window), the provider yields — down to an ellipsis; the protocol and the mark do not shrink: a
  server is chosen by its protocol, and the provider is also named by the tile and by its group. The gap of 8 is the icon-to-text step, the same as the
  unencrypted mark's; a different font and colour (Fira Sans muted-fg against JetBrains Mono in the family's colour) set them
  apart with no mark. Rejected: the provider in the protocol's place (the old rule: a favourites row lost the protocol that
  the same row has under its provider); the protocol first (the provider is what sets a favourites row apart from a provider's
  row, and the person named the order); a gap of 4 (two values read as one phrase) and of 12 (it looks like columns); cutting
  the protocol first (a provider's name is longer and less needed when choosing). The advanced table (K12) keeps the protocol in its own
  column, and the provider after the name.
- Rejected: an outline on the desktop at rest (a column of outlines by the pings is noisy, and a mouse has hover); a ⋮ on every phone
  row (dozens of glyphs for a rare action); a ⋮ only on one's own server on the phone (the person's decision, 2026-11-17:
  a ⋮ slot took 48 from every row of the list, and the Auto label in My own servers was cut; a long press already opens
  a provider server's options, and one gesture for every server is simpler than two); a visible pulse in a phone row, as on the tablet
  (a third glyph in 334, and pinging one server is a rare action).
