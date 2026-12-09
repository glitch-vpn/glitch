# K25 · Record details — rules under the card

## The advanced column

- A click on a row selects it and opens a column of 344 on the right — an inline panel of advanced, like K5's
  details column, not a drawer: a border line of 1px on the left, with no fill, scrim or shadow. The table narrows
  to 780 and stays live: a click on another row changes what the column holds. The column stands under the toolbar.
  The Logs and Inspector toolbars run the full width of the body, over the table and the column, and do not narrow
  (K24, «The short desktop toolbar»).
- Padding 16, gap 12. The header is 32: the record's name in code 14/20 fg with an ellipsis — a log's time, a
  route's host — and an icon-btn × on the right. × and Esc close the column.
- An F1 secondary compact «Copy JSON» with copy is pinned at the bottom. After the copy, the icon becomes check in
  accent-green for 1s, the label stays (F1 «Copied»), and there is no toast.

## The simple window (approved 2026-12-02 B-0632)

- The simple window (body 688) has no column beside the table. A click on a record selects the row and opens the
  details in an F12 drawer over the page — 536, a scrim of 152 over the strip, the tabs and the table, the rail
  outside it, down to the status bar (IS2). The title is the record's name in F12's title role. It wraps to 2 lines
  and is not cut, as in the phone's sheet. × is on the right. The fields are the same, in the drawer's body. «Copy
  JSON» is the footer, an F1 secondary 32 at full width, the same «Copied». ×, Esc and a click on the scrim close
  it. The row stays selected while the drawer is open.
- It follows the rules already approved. On the phone, details are an F6 sheet, and F12 on the desktop takes
  everything the sheet does on the phone (F12, «when»). A tablet opens a K25 record's details in a drawer (K36,
  TB24, TB25, approved 2026-12-01 B-0477). On the same Info page, Share K31 already opens in an F12 drawer (IP4,
  IP5). There is no new container: in the simple window every secondary panel is a drawer.
- The cost: while the drawer is open, another route cannot be chosen — close it first. In the Table window the
  column stays live. In the simple window one route is read at a time.
- A rule about the container, not about the kind of record: a log in the simple window opens in the same drawer
  (not drawn: Logs is outside the B-0632 card).
- Rejected: a column beside the table, narrower than 344. Even at 296 (a label of 96 and «Amsterdam 1 Amsterdam 2»
  in code 14) the table keeps 344: Time and Host of about 110 and Outbound, the rule goes, and the column's values
  are still cut. A column over the table with no scrim — a new kind of panel the system does not have. Details
  under the row, opened in place — a table row would change height and shift the list, and Info's table keeps a row
  of 32 always.

## Fields

- Rows of 20, 12 apart: a label-s muted-fg label in a column of 96, then 8, then the value in code 14/20 fg on one
  line. Level and the outcome take their own colours (K23, K16). A named server, group or chain is its name in fg
  with its mark, as in the K24 table. A chain is whole, as in K16: the servers one per line of 20, a muted number
  before each, the Outbound label on the first line — the exit server is always visible.
- A log: Level, Component, Message. The time is the record's name in the header, and it is not repeated as a field.
  The message stands under its label, 4 below, and wraps whole, with no input field.
- A route: Port, Network, Source, Inbound, Outbound, Engine, Time, Rule. The core reports the rule only on Mihomo.
  On Xray-Core the value's place is one line of body-s muted-fg, «Not reported by Xray-Core».

## Phone

- The same fields in an F6 sheet with no × (a swipe, Back, the scrim). The title is the record's name in F6's title
  role. It wraps to 2 lines of 32 characters and is not cut. By content, up to 80% (675).
- «Copy JSON» is the sheet's footer, an F1 secondary at full width, the same «Copied».
