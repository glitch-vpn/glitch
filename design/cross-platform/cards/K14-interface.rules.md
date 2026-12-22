# K14 · Interface — rules under the card
Status: approved 2026-12-02 B-0628

## Segments

- The UI kit has no segments — this card defines them. A row of segments, 32 high on the phone and 28 on the
  desktop, in a surface3 ring of 1px, radius 8. On a filled container (an F19 group: Priority on the phone) — a
  surface2 plate with no ring, and under the pointer the segment is surface3: a container has one sign. A segment
  has padding 0 12, a width from 88, and a label on one line — label-s, and label in a row of height 40. Words and
  product names (Engine: AUTO, XRAY-CORE…) are never mono. code-s is only Domain Strategy's values: they are
  config identifiers.
- One selected segment for every choice except an outbound (Engine, Domain Strategy): an accent-bg-green fill, the
  label accent-green. The others strong-muted on the container, surface2 under the pointer. An outbound's choice
  (K16) takes its outbound's colour. An engine the build does not have — 0.4 and the tip «Not in this build».

## Segments that do not fit

- One rule for the plain switch and K16's outbound one (#784, the person, 2026-12-16): one row while every label fits
  its natural width, then even rows while every label fits its cell, then a column with the check. A label beside the
  switch moves above it before the switch leaves its one row. At the ordinary text size a switch whose labels fit
  keeps the look it has. Tabs (K13) are outside the rule: their strip drops to icons.
- The order. The room is the width beside the label; once the label has moved above, it is the width of the column
  that holds them. 1: the natural widths — the label and its padding, without the least width of 88 — add up to no
  more than the room beside the label: today's row. 2: they add up to no more than the whole column: the label goes
  above, at the left, 8 over the switch, which keeps one row. 3: four choices or more, and the widest natural width is
  no more than (column − (c − 1)) / c, where c is half the choices rounded up: two even rows. 4: otherwise the
  column. The labels are measured at the text size in force, so each language and size finds its own form.
- One row that fills its width: the segments are equal while each holds its label; a longer label takes its natural
  width and the others share the rest equally. The least width of 88 gives way before the row does.
- Even rows: always two. The first holds c choices, the second the rest: four split 2 and 2, five 3 and 2, six 3 and
  3. The cells of a row share its whole width equally, so five are thirds over halves. The order reads along the
  first row, then the second. Two or three choices have no even rows: from one row they go to the column.
- The column: one choice a row across the whole width, the label at the left, and on the chosen one a check 16 at
  the right, in the label's colour, at least 12 from it. The check does not grow with the text. A label wider than its
  row wraps and the row grows; Action, the log level, the interval and the routing mode have none in 328 at 2.0.
- Heights. A row of the one-row form and of the even rows is the switch's own height (32 on the phone, 28 on the
  desktop, or the height it is given) plus what its one line grew; a row of the column is --control (40 and 32) plus
  the same. The line is 16 in label-s and 20 in label: at 1.4 a row is 38.4 and a column's row 46.4, at 2.0 they are
  48 and 56. The separators add 1 each: rows 77.8 and 97, a column of four 188.6 and 227, of five 236 and 284.
- Padding 0 12 in every form. Separators 1px surface3, between the rows and between the cells of a row, on the plate
  too; the one row has none. One track holds every form: radius 8 on its outer corners only, the surface3 ring of 1px
  drawn over it and adding no size, or on a filled container the surface2 plate with no ring. Colours are the one
  row's: chosen accent-bg-green and accent-green-fg; pressed surface3, on the plate border; under the pointer surface2,
  on the plate surface3; disabled 0.4, the whole switch or one choice.
- Focus is a ring of 2px focus inside the segment's edge, flush with it, 8 round where the segment is the track's
  corner and square elsewhere.
- Rejected (`explorations/784-segmented-large-text.html`): rows alone — Russian Action at 2.0 needs three uneven ones;
  a column alone — 284 for five short choices; the K14 select — it hides the choices behind a tap and loses the
  outbounds' colours.

## Tiles whose names do not fit

- Approved 2026-12-22, #909, for every picker of tiles: Mimic to app, Home style, Connect button (K43) and the first run's (K44).
  The tiles stand as they do while every name fits its tile on one line. Where one does not, the whole set becomes a
  column, as a switch does: one choice a row, 8 apart, padding 8, the picture at the left, the name 12 after it on as many
  lines as it takes, a caption under the name. The chosen row keeps the tile's ring. NM67.
- Rejected: a second line under the picture — «Weather» alone is wider than a tile of 96 at 2.0; wider tiles, fewer to a
  row — the width would follow the longest name and leave a hole beside the last.

## Mode

- The person's decision (q67, 2026-12-02, B-0618): Mode becomes the Advanced settings switch — it only opens the
  advanced settings and does not choose a layout. Home style chooses the home, and Connect button chooses the
  button's look (K43, NS17, NS18, NP37, NM52, NM53). Below is how it was drawn and approved before that.
- Mode is the first row of General in both desktop modes. There it switches both the home and the Connection tab.
  On the phone it is the first row of the INTERFACE group. There it changes the depth of Routing (DNS is part of
  it) and the CONNECTION rows (K15, B-0368). The row is like Language: a tune icon, the label and › 12. The
  current mode is a second line under the label (body-s muted-fg), on the phone and on the desktop. On the desktop
  the row is 48 in an F19 block (B-0370).
- A press on the row opens an F6 sheet with no × on the phone (NM34) and an F12 drawer in both desktop modes (NS9,
  NP24), titled Mode. In the body, two modes as K16 choice rows with a description: a radio, the name in
  row-title, and under it a line of body-s muted-fg — what the mode shows. The row is 56 on the phone and 48 on
  the desktop. The description wraps, and it is not cut. The current one is marked with the radio, with no fill.
  No footer, and no nested card.
- The descriptions are the same on both platforms: Standard «Essential settings and simple route setup», Advanced
  «Full control over routing, DNS and connection».
- A choice applies the mode at once and closes the container. Choosing the current one only closes it. Closing
  with no choice leaves the mode: on the phone a swipe down, Back or the scrim; on the desktop ×, Escape or the
  scrim.

## The engine and the balancer strategy

- Engine on the phone (B-0411) is Advanced only, a row of the CONNECTION group under Disable UDP (K15), like Mode:
  a build icon, the label Engine, the current engine on a second line (Auto, Xray-Core, Mihomo — body-s muted-fg)
  and › 12. A press raises an F6 sheet with no ×, «Engine» (the build icon): three K16 choice rows of 48, 8 apart
  — a radio and the engine's name. The current one is marked with the radio, with no fill. No footer, and no
  descriptions. An engine the build does not have — the row at 0.4, and at its end «Not in this build» in body-s
  muted-fg. The phone has no hover, so the desktop's tip stands in the row. A choice applies the engine at once
  and closes the sheet. Choosing the current one only closes it. A swipe down, Back or the scrim close it with no
  change. Standard has no row, and the engine chosen in Advanced stays in force: leaving Advanced changes only the
  mode, on the phone and on the desktop. The engines' names are their own, as in About. The row's «Auto» is a
  draft (the desktop segment's is «AUTO»).
- Each engine has its own strategy, for the pools it runs: across every provider, and inside one. The Auto rows
  (K10–K12) have no strategy menu, and they have no strategy label (K39).
- The General rows on the desktop are one F19 block (K13): 40, and 48 with a second line. Segments 28, themes 32.
  Desktop advanced: under Engine, a row per engine, «Xray balancer» and «Mihomo balancer» (vpn_lock). The label
  names the engine. The strategy in force is a second line (body-s muted-fg, the row 48) and › 12, as for Mode and
  Language. With Engine Auto both stand, one under the other. With an engine chosen, only its row. Simple does not
  show rows of its own, and neither does Engine: what was chosen in advanced is in force.
- Phone: the strategy rows follow the Engine row of the CONNECTION group at once, only in Advanced (B-0368), and
  they follow it as on the desktop. With Auto, two: Xray balancer, then Mihomo balancer. With an engine chosen,
  only its row. After them, TLS fingerprint (K15). The strategy in force is a second line (body-s muted-fg) and ›
  12, as for Engine. Standard has no rows, and the strategies chosen in Advanced stay in force.
- A press on a strategy row (B-0425) opens an F6 sheet with no × on the phone (the vpn_lock icon; NM40) and an F12
  drawer on desktop advanced (NP30). The title is that row's engine balancer: «Xray balancer» or «Mihomo
  balancer». In the body, that engine's strategies as K16 choice rows — a radio and the name. 48, 8 apart, in the
  sheet; 40 with no gap in the drawer. The current one is marked with the radio, with no fill. No descriptions, no
  footer, and no nested card. A choice applies the strategy at once and closes the container, as for Mode and
  Engine — there is no Save. Choosing the current one only closes it. Closing with no choice leaves the strategy:
  on the phone a swipe down, Back or the scrim; on the desktop ×, Escape or the scrim.
- Xray: Default, Least ping, Random, Round robin, and «Least ping» by default. Mihomo: URL test, Fallback, Load
  balance, Load balance (hash), and «URL test» by default — the engine's own strategy. The sheet and the drawer
  hold only that row's engine's strategies.

## Language

- The Language row: the current value on the right and › 12 muted-fg. A press on the row opens an F6 sheet with no
  × on the phone (NM27), and an F12 drawer in both desktop modes (NS8, NP18).
- The title is Language, six languages under their own names: English, Русский, Deutsch, Español, Türkçe, 中文. F18
  items, 48 high on the phone and 32 on the desktop. The current one is marked with check in accent-green. The
  list has no nested card and no footer.
- A choice applies the language at once, closes the container and updates the row's value. A press on the current
  language only closes the container. Closing with no choice keeps the language. On the phone — a swipe down, Back
  or the scrim. On the desktop — ×, Escape or the scrim.

## Theme, scale, Mimic

- Themes: four swatches at the control's height — 32 on the desktop, 40 on the phone (--control), radius 8, a glyph
  of 16. On the desktop and on the phone they stand 12 apart, side by side. On the phone, under the tall row's
  label, from its start. Swatches stretched to the row's full width were rejected (B-0601, the person,
  2026-11-30): the swatches read as four separate controls, not as one choice. On the desktop and on TV they
  already stand together. Also rejected: moving them to the end of the row, as on the desktop. The label App theme
  would not fit beside 196 of swatches in the phone's row in the long locales. At rest there is no ring: a swatch
  is its own colour. A ring only on the selected one, accent-green, and fg under the pointer. A swatch's colour is
  the main-*-theme tokens, the same in every theme. The name is the aria-label and the tip.
- Scale: a track of 4 in the four accents, an inset of 12 from the edges, dots from 12 to 18 with their accent's
  ring. The selected one — an accent-green fill of 14, its value accent-green. The values in code 14/20 under the
  dots. Keyboard focus is on the dot, not on the column of the dot and its value: an F1 ring of 2px focus
  (strong-muted) with an inset of 2 around the dot itself, round. The value under it has no ring. The arrows move
  the choice from dot to dot, and the focus goes with it.
- Mimic to app (the phone only): tiles 96 wide, radius 8, padding 8, gap 8. The app's icon is 32 — the app-icons
  pictures from Figma (assets/images/mimic), and under it the name in label-s. The tiles have no fill and no ring.
  Only the selected one has an accent-green ring, as a selected theme does.
- Changing the look asks (B-0378): a press on a tile, other than the selected one, opens a neutral F13 dialog over
  the settings (NM35). Changing the look destroys nothing: a visibility_off icon in fg on surface2, the verb
  Switch as an F1 primary. The title «Switch to Fast Weather?», the text «The app closes. The VPN stays on.»,
  Cancel and Switch. While the dialog is open the ring stays on the previous tile. Cancel leaves the look. Switch
  applies it — the app's window closes, and the tunnel keeps running. In Proxy the text ends «The proxy stays on.» (#34,
  a proposal, not drawn apart). The lines are DRAFTS until the copywriter.
- On the phone the themes, the scale and Mimic are tall rows of the INTERFACE group (F19): padding 12, a label
  line of 24, the control 12 under it at the row's full width of 334. They have no card of their own. That is how
  NM1 and NM51 are drawn (in the code). K43's layout on the phone (NM52 and on) replaces them with value rows —
  the next section.

## The row and the sheet on the phone (B-0628)

- Proposal B-0628. The person, 2026-12-02: «Settings for Theme, Scale and Mimic to app should go into a sheet on
  the phone too; on the desktop they can stay on the screen.» And, more precisely: «On a phone these have to be
  scrolled with a finger, and the page reads as one long sheet. On the desktop they are short, so a click is
  easier than a drawer, and scrolling with a mouse is cheaper than with a finger. Settings with many options are
  different: a drawer is easier on the desktop and on the phone (Language, or a balancer).» The input decides, not
  the width: the touch shells — the phone and the tablet — open such choices in a sheet. A desktop with a mouse
  keeps them in place, while they fit on one row (the person, 2026-12-02).
- The phone (and a tablet, which uses the phone's blocks): App theme, Interface scale and Mimic to app are value
  rows, like Language: an icon, the label, under it the value in force (body-s muted-fg) and › 12. The values: the
  theme's name (Dark, Light Neutral, Light Rose, Light Cyan), the scale as the choice writes it (0.75, 1, 1.25,
  1.5), the name of the app the app mimics (Glitch, Fast Weather, Easy Cam). A press opens an F6 sheet with no ×.
  The title and the icon are the row's. The frames: NM52, NM53 (the list), NM56 (the theme), NM57 (the scale),
  NM58 (after choosing 1.25), NM59 (Mimic), NM60 (the Mimic dialog).
- App theme: in the sheet, four K16 choice rows — a radio, a theme swatch of 24 (its own main-*-theme colour,
  radius 4, a glyph of 12 from the opposite swatch), the theme's name. The current one is marked with the radio,
  with no fill. A choice repaints the app at once and closes the sheet, as for Language. Choosing the current one
  only closes it. Rejected: tiles of 96, as for Mimic (four of 96 with gaps of 12 are 420, and they do not fit a
  column of 358; the row breaks into 3 + 1). Narrow tiles of 80 (the name «Light Neutral» in label-s does not fit
  in 64). A row of swatches with no names, as in the row (the name only in a tip, and a touch has no tip). A sheet
  that stays open after the choice, so the themes can be compared (every other value sheet closes on the choice,
  the whole app repaints, and the result is visible at once behind the sheet).
- Mimic to app: in the sheet, the line «Changes the app's name and icon» (body-s muted-fg) and 12 under it three
  tiles — the same tiles of 96 as Home style and Connect button in K43 (PickerTile: fields of 8, radius 8, an icon
  of 32 over the name in label-s, a picked ring on the selected one). The description left the row for the sheet:
  the row's second line is now the value, and without this phrase it is not clear that the launcher's label
  changes. A press on another tile opens the same neutral F13 dialog over the sheet (NM60), and the ring stays on
  the previous one. Cancel returns to the sheet. Switch applies the look — the app's window closes. A press on the
  current one closes the sheet.

## Scale: a choice that does not move under the hand (B-0628)

- The person, 2026-12-02: «better to rethink how scale is chosen». The trouble is that the scale rebuilds the page
  or the sheet under the finger or the pointer while it is being changed — in the phone's sheet, and in the
  desktop's row.
- The decision: the scale is chosen in a container that closes before the app rebuilds. The phone — an F6 sheet
  with no × and the four scales as K16 choice rows (NM57). The desktop — a K14 dropdown of 160 × 32 at the end of
  the Interface scale row. Its F18 list is the four scales, the current one with check (NS17, NS21). The choice
  closes the sheet or the list, and only then does the app take the new scale (NM58 — the phone after choosing
  1.25: no sheet, the app larger under the system status bar). At the moment of the change, nothing under the hand
  can move away. The scale is set once, and the whole app is its preview. To compare another, open it again.
- Each scale in the sheet opens with an «Aa» sample at that scale's row-title size (14 × the scale: 10.5, 14,
  17.5, 21) — four of them can be told apart before the choice, as the slider's dots grew from 12 to 18. This is a
  sample of the scale, not interface text: the type scale is not applied to it. The values are the same 0.75, 1,
  1.25, 1.5.
- The keyboard on the desktop: Enter or Space opens the list, the arrows move the highlight, Enter chooses and
  closes, Escape closes with no change. The scale changes after the close here too.
- Rejected: a slider that applies as it moves (each dot that is passed rebuilds the sheet and shifts the track
  under the finger — the finger is then over another dot, and the scale jumps). A slider that applies on release
  (after the release everything still rebuilds, the next touch starts from a control that has moved, and on the
  desktop the pointer is left over another place). Segments 0.75 | 1 | 1.25 | 1.5 that apply at once — in the
  desktop's row, or in a sheet that does not close (each press rebuilds the segments, and the next one is no
  longer where it was). A choice with a preview and an Apply button (a preview is a second copy of the interface,
  which has to be drawn and kept true, and Apply is an extra step for a setting that is made once; closing on the
  choice gives the same stillness in one press). Scaling around the pointer and scrolling to it (it holds only the
  vertical: the column is pinned to the left, and horizontally the control moves by (s′ − s) · x). Applying when
  the sheet closes, with the choice made blind (with no sample it is not clear what is being chosen).
- The slider stays in the frames that are already in the code (NS1, NS16, NM1, NM51), and in the specimens above
  on this card, until the code takes this choice. TV has no scale.

## Reduce motion (B-0579)

- Proposal B-0618 (2026-12-02): the mode stops the logo and the connect button, whatever look it has, and it
  substitutes nothing (K40). The line «Still logo, power button instead of the mascot» is no longer true. In the
  K43 frames a draft stands, «Still logo and Connect button», until the copywriter.
- Approved by the person on 2026-11-30 (q32): the row and its frames NS16, NM51, TV93.
- A row with an F3 toggle turns on «Reduce motion» (K40): a still logo, and the power button instead of the
  mascot. It stands after Interface scale: on the phone in the INTERFACE group, before Mimic to app; on the
  desktop last in General; on TV after App theme (NS16, NM51, TV93).
- The label is Reduce motion («Меньше анимации»), the person's term (2026-11-30, q33). The line is «Still logo,
  power button instead of the mascot», approved by the person (2026-11-30). The icon is speed. The line is needed:
  the label does not show that the mascot goes entirely.
- The toggle shows the look in force. Until the person has touched it — the device's decision. Once touched — the
  person's choice. The mode itself is on when the device is weak (the Android low-RAM flag, or under 1.5 GiB of
  memory) or when the system has animations off (q35, 2026-11-30). Otherwise it is off. Rejected: a third option,
  Auto, as a segment (the person asked for a toggle, and Auto is the state before the first touch, not a choice).
  A second line «On for this device» (it repeats what the toggle already shows).
- Rejected: «Simple mode» («Простой режим») — the first term that was approved, and the person replaced it with
  Reduce motion (q33). «Lite mode» — «Lite» is not used in the product. «Light look» — it collides with the themes
  Light Neutral, Light Rose and Light Cyan.
