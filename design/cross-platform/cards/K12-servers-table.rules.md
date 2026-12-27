# K12 · The advanced servers table — rules under the card
Status: approved 2026-12-23 #968

## Columns

- Above the table — the search with two icon-btn, and the K5 header. Columns: Server 208 (a flag of 16, gap 8, the name in row-title), ping 56 to the
  right, Protocol 120, Updated 80 to the right, code-s muted-fg, an actions cell of 64 (a star of 24, then 8, a ⋮ of 32); gap 24, padding 0 16 0
  8.
- Server 208 is what remains in 648 inside the column of 680: 8 + 208 + 56 + 120 + 80 + 64 + 4 × 24 + 16 = 648.
- Every row has an actions cell, and Auto's is empty — the columns do not shift.
- Proposal: a group of a subscription with no servers has its last try in the count's place, Refresh and ⋮, no Ping and no Automatic; why it has none stands under it (SP37, K3).
- Column widths (B-0436): the edge of ping, Protocol and Updated can be dragged in the header; the handle sits in the gap of 24 before the column, a zone of 24
  × 24 of the header, a hairline of 1 × 12 centred on the line: border, muted-fg under the pointer, fg while dragging. The pointer on it is
  a column resize (col-resize). Dragging left makes the column wider, and Server gives up the width: it takes what the others left.
  Minimums: Server 80, ping 48, Protocol 96, Updated 76 — the header's label and the row's contents stay whole; the table does not scroll
  sideways, and a column does not grow past what is left. A double-click on the handle returns the column to its default width (56, 120, 80).
  The widths are kept on the device between launches, in the layout's pixels, and they do not follow the interface scale.

## Rows

- A row of 32 — the desktop's 32 grid, radius 12, no ring. The table lies on bg, so hover is surface, pressed is
  surface2, one step above; selected is surface3 with no ring (surface2 in the dark theme cannot be told from hover), and under the pointer
  it does not change.
- Actions (B-0471, B-0472): the star is F1 icon-btn · toggle dense 24, an outline — not a favourite, a fill — a favourite; ⋮ is
  the server's options, F18: «Add to favourites» / «Remove from favourites», «Check ping», and for one's own also Rename, Edit config (K7, B-0691), Share, Send to
  TV and Delete (last, danger-fg: F13 «Delete server?», then a toast «Server deleted» with Undo). Both show under
  the pointer, in keyboard focus, and while the menu is open (the outline is fg then too); a favourite's fill stays always. A right-click
  on the row opens the same menu. Check ping — an F1 loader of 3 bars at the right edge of the ping column, until a number
  arrives; the table does not re-sort. Rejected: a ⋮ on one's own servers at rest (one rule for every row: dozens of ⋮
  at rest are noisy, and a mouse has hover).
- rename — an F2 rename field after the flag, in the place of the columns Server…Updated (536); the actions cell stays: the name is not edited in
  the Server column (F2, «Width and wrap»: a name is from 200).
- Auto 32 (K39): a one-line row «Auto», the ping, the protocol, «-», an empty ⋮ slot: Auto has no strategy label and no menu,
  and the strategy is set per engine in Settings. The states are the same as in K10.

## A group

- A header of 40: keyboard_arrow_down (open) or arrow_forward_ios (collapsed), 12 in 32; the name, label strong-muted, and «30
  servers», body-s muted-fg; a 1px border line on the rest; reset — update the subscription now, only on a subscription's group (My
  own servers has none), and while the request runs a loader stands in the icon's place; pulse — ping the group's servers; both are F1 ghost
  icon-btn 28, tips «Update» and «Check ping»; the chip; ⋮ → the provider's options (on My own servers, the options of one's own configs).
  gap 12. Every group has pulse, one's own servers included: advanced has no other place to take a reading.
- While a group's ping runs its pulse is F1's stop, the ring gauge of the group's share measured, tip
  «Stop ping, 1,800 of 4,241», and a click ends the run; the lines not measured
  yet keep the loader at the ping column's edge until their own result lands, and the order holds (K8 «Ping all runs»,
  a proposal, #725; specimens «Ping all runs», «runs · hover», «runs · the lines»).
- Collapsed — the header only. 8 between groups.
- The order of groups (B-0395) is the order they were added: a subscription added later stands lower. My own servers moves to the very
  top when the user adds a server to it. A choice moves nothing: neither choosing a server, nor the Automatic chip, nor
  connecting changes a group's place — the table does not jump under the pointer. Only the provider
  choice in Standard (K10) is ordered by last use, not the table.
- in use — the group the connection goes through: only its chip in selected shows it. The group itself has no fill and no
  ring, like the others, and it stays in its place.
- The provider's geo files still coming, or not here: K4's note in the count's place, a long name giving way to it (SP35,
  SP36; K4 «Geo files of the provider», #1012).

## The head holds while its servers scroll (approved 2026-12-27, #1235)

- While a group's lines scroll, its header stands at the top of the table, right under the columns' names (SP50; the person, 2026-12-27: «scrolled down, and it is not clear whose servers these are, and it cannot be folded»). It is the header itself,
  with everything it does there: fold, Update, Ping, the chip, ⋮. Its band is bg, so the lines pass behind it unseen; it has no shadow and no line of its own, since the rule after the name and the columns' border already part it.
- The next group's header pushes it out: when it comes up to 8 under the held one, the two go up together, and it takes the place (SP52). Every group holds, Favourites and My own servers too; the Auto line does not, being
  one line and not a group. A folded group has no lines to scroll, so it never holds.
- Folding from there leaves the person at that provider (SP53): its header stays on the same line under the pointer, folded, and the next groups come up under it. The table's offset becomes the header's own place in it; a table too short to stand there
  goes to its end. A second press on the same spot opens it again, from its first line.
- The keyboard: a line that takes the focus is never left behind the held header; the table scrolls 40 further. The header is one stop of the keyboard, before its lines, held or not.
- In the search's results the headers hold the same way. Folding one there folds that result only: nothing is stored, another query opens every result again and starts at the first, and with the search cleared each group is as it was before it. The column heads' width drag is over it, as over any line.
- Rejected: the provider's name on every line, as in Favourites — it takes room from the servers' names and folds nothing; the name alone in the columns' heads — the second thing asked for, folding, is not there; holding the header under a shadow or a fade — it dims the first line,
  and nothing here but the bar and the toasts casts a shadow.
- Back to top is K42's button, over the foot of the table (SP50; K42-to-top.rules.md).

## The servers move to their places (the person, 2026-12-27, #1285)

- When a ping of a group or of the whole table ends, the lines move to their new places inside their own group, 300 ms on ease (K8 «The servers move to their places»). The groups, Auto and the column heads stay, the table's scroll does not change, and lines pass
  behind a held head.
- They move while 30 lines or fewer are listed, counted over every open group, Favourites too; with more, the order changes at once. A folded group lists none, so folding a large provider brings the movement back.
- A line that does not answer goes to its group's end.

## Favourites (B-0471)

- The group sits straight after Auto, before the provider groups — the TV and tablet order. The header is a group's, without what
  belongs to a provider: no reset (there is nothing to update) and no ⋮; pulse is Ping all.
- Favourites have Auto, as a provider does — over their servers. In the table a group's Auto is chosen by the Automatic chip, so the
  Favourites header has the same chip after pulse; selected — the tunnel goes through the favourites' Auto. There is no Auto row of its own in the
  group: provider groups have none, and a second way to choose the same thing is extra. Replaced (the person's request,
  2026-11-17): «no Automatic chip — favourites are not a pool».
- The rows are the starred servers of every group, by ping; 8 after the name — the provider, body-s muted-fg, and it yields
  first. The same server also stands in its own group, with the star filled. The choice remembers where it was made: a row chosen in
  Favourites is selected (surface3) only here, and the same row in the provider's group is not (SP12); one chosen in the provider's
  group is selected only there.
- A star cleared in Favourites leaves the row in place with an outline, until Home is left or the group is collapsed:
  rows under the pointer do not jump, and the same star brings it back.
- K10 decides which groups appear. The first star adds a folded header so the row under the pointer
  moves down just one place. Fold the last outlined row away and the group leaves with it unless
  chosen or in use. Deleting the last outlined server has the same effect. When a focused group leaves,
  the keyboard goes to Auto or, without an Auto row, to search.

## The Automatic chip

- 24, radius 8, padding 0 8, label-s. default — bg and a strong-muted ring, strong-muted text; hover — surface; pressed —
  accent-bg-green.
- selected — accent-bg-green, an accent-green-fg ring and text: the tunnel goes through the group's balancer
  (table_group.dart).
- The chip's label is always «Automatic».
