# K13 · The settings page — rules under the card

Status: approved 2026-12-23 #963

## Tabs

- The tabs are K14 segments (Segmented tabs): one row in a surface3 ring of 1px, radius 8, a tab of 32 (--tab), padding 0 12,
  an icon of 16 and a label of 14/20, 8 apart (Tektur stays on the tabs); the row is as wide as the labels, inset 16 from the left.
  A label is never cut: when the labels do not fit whole in the body (simple with a panel open), the tabs show
  icons only (32×32, --tab), and the label is the tooltip and the aria-label; as soon as there is room, the icon and the label return.
- The selected one is the K14 green plate: an accent-bg-green fill, the icon and the label accent-green; the others strong-muted, and under
  the pointer a surface2 fill. The same component on the Info page (Logs, Routing Inspector).
- The tab strip is 40: the row centred, padding 4 16 — the page's side inset; there is no line under the strip — the row is itself one
  sign. On the settings pages (clear) there is an inset of 12 under the window header, so the tabs stand 16 from it, as from the left (K2); the Info
  page's strip has none. Simple has no Connection tab.

## Desktop rows

- The pages General, Connection, Routing and About are one column of 656 at the left edge, in simple and in advanced, with a page inset of
  16 at the sides and 24 under the tabs. Each section is one F19 group block (`SettingsGroup`, a surface fill, no ring, radius 8): rows of 40, 48 with a
  second line (density desktop, padding 4 12), and between them a border line inset 12. The control sits at the row's right inset
  — 12 from the block's edge: a toggle, segments, theme tiles, a dropdown; a tall control (the scale) grows its own
  row.
- A choice's value (Mode, Language, the balancer's strategy) is a second line under the label, with › at the right inset, as on the
  phone. Settings text is not cut: the label, the value and the description wrap and grow the row. A section's title
  (Announcements) is an overline above the block, 12 before the block, and the blocks are 24 apart.
- A row with a field (FieldRow; DNS servers and records in a routing group): the label in a column of 240, centred on the field's first line
  of 32, the field on the rest of the column, padding 8 0, no gap between rows. One setting is a row, not a card
  (F19).

## Phone

- General keeps Language and Advanced settings within reach in either mode (NM1, NM69). One F19 group follows, 24 below it.
  Interface, Notifications, Connection and Routing use the section glyphs and the same ›. About stays below.
  A second line would push Routing down without helping someone who already knows its name.
- Each link opens a K21 screen. Its title names the block, so the first block needs no overline.
  Back restores the list position and keyboard focus to the section link. A link to a row replaces the open section and reveals the row.
  Interface (NM52) and Notifications (UM9) are identical in both modes. Connection (NM2, NM33) and Routing change depth.

- One section's settings are one block, an F19 settings group (UI-kit): a surface fill, no ring, radius 12; the row labels
  are Fira Sans 500 14/20; rows from 48, from 56 with a second line, padding 8 12, and between them a border line inset 12
  on the left. The label, the chosen value and the description wrap and are not cut; the value is a second line under the label, not
  on the right, and the label keeps the row's width (F19, «Wrap»). A large control (themes, scale, Mimic) is a tall row of the
  same block, not a card of its own.
- A chevron of 12, muted-fg, at the row's right inset: › opens its own screen, ⌄ opens in place, ⌃ is open,
  collapse; there is no chevron to the left.
- A section's title (GENERAL, ABOUT, SYSTEM NOTIFICATIONS) is an overline in muted-fg, 12 before the block, and the blocks are 24 apart.
  A card of its own (SettingCard: a surface fill, no ring, radius 12 on the phone and 8 on the desktop, padding 12, a header of
  32) is only for a thing with contents and a state of its own: the K22 connection card.
