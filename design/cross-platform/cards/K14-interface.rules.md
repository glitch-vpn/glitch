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

## Disguise on Android (approved 2026-12-29, #1383, NM99–NM105)
- Limit the row to the Home screen name and icon. Before switching to either disguise, keep the
  session-specific sentence below and add «Android still shows Glitch in notifications and the app list.»
  Back to Glitch needs no disclosure. Keep the ring on the current choice until Switch.
- While disguised, the VPN notification title is the current state alone. Show it once. Keep traffic
  and Disconnect. Android supplies its own Glitch header. Other notices, the shortcut and the app tile stay hidden.
- Name the VPN session «VPN» when it is established. Android can still list Glitch as the installed app.
  A change of look never interrupts a live connection to rename it. Update the ongoing notification
  at once and use the session name on the next connection. NM104 and NM105 show that connection, with illustrative
  system chrome. A proxy has no VPN session and keeps its mode and address.
- Rejected the alias in either place. Beside Glitch it would reveal which launcher icon opens it.
- Rejected a second Glitch label. Android already names the app.
- Rejected hiding status or Disconnect. The person must see and stop the active connection.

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
- Mimic to app (the phone and the tablet; the app's words are «Disguise as app»): tiles 96 wide, radius 8, padding 8. The app's icon is 32 — the app-icons
  pictures from Figma (assets/images/mimic), and under it the name in label-s. The tiles have no fill and no ring.
  Only the selected one has an accent-green ring, as a selected theme does.
- Changing the look asks (B-0378): a press on a tile, other than the selected one, opens a neutral F13 dialog over
  the settings (NM35). Changing the look destroys nothing: a visibility_off icon in fg on surface2, the verb
  Switch as an F1 primary. The title names the new look, «Switch to Fast Weather?».
  The body follows the session even while the question stands. Without one, including while connecting,
  «The app closes.» (NM60). While connected or switching servers, add «The VPN stays on.» (NM87) or,
  for a proxy session, «The proxy stays on.» (NM86). The selected tile keeps its ring until Switch.
  Cancel leaves the look alone. Switch changes it and closes the window.

## The page on the phone and the tablet

- Approved 2026-12-27, #1239. The person: «The phone, the Interface settings: since the settings have a page of their
  own now, I would take Home style, App theme, Connect button and the disguise out of the sheet, straight onto the page.
  There is room for them here now, without a jumble.» It takes back the sheets of B-0628 (2026-12-02), asked for when every setting stood in
  one long list. The rule «a touch shell opens a short choice in a sheet» holds elsewhere; this page is its exception.
- The order and the blocks are the desktop's General: a block of what Home looks like — Home style and Connect button
  (K43); 24 under it a block of what the app looks like — App theme, Interface scale, Reduce motion; 24 under it Mimic
  to app, alone and last, since its pick closes the app. A row's icon and label are its heading. Rejected: an overline
  over each block (it repeats the row's label); one block of six rows (720 with no pause, the tiles of
  four choices run together); App theme first (the desktop starts with Home style, and Connect button must follow it).
- A tall row (F19): padding 12, the label line, the control 12 under it. The heights in 358: Home style 188, Connect button 156,
  App theme 116, Interface scale 56, Reduce motion 56 (72 where its line wraps, Russian at 360), Mimic to app 148. The page is
  768, so at 390 × 844 Mimic to app is partly under the bottom bar until the page is scrolled, and at 360 × 640 the
  first screen ends in App theme (NM52, NM83, NM84, NM85).
- A choice applies at once and stays: no container opens or closes, so options are compared by pressing one after
  another. A press on the one in force does nothing. Under a finger a tile is surface3; the ring moves when it lifts (NM54, NM55).
- App theme: the four swatches of 40, and under the label the name of the theme in force: a touch has no tip, so without the
  line three light swatches have no names. The page repaints where it stands and keeps its scroll (NM56). In a column of
  500 or more — the tablet — the swatches stand at the row's end, as on the desktop, and the row is 56 (TB11). Rejected: the sheet's four
  choice rows on the page (216 instead of 40, for names nobody has to read before pressing a colour); tiles of 96 (four are 420 and break into 3 + 1).
- Tiles of a picker (K43's too) are 96, 12 apart, less where three in a line need it, down to 8: at 360 the row is 304, exactly three tiles and two
  gaps of 8. In a narrower row (320, or 390 at the scale 1.25) the third goes onto a second line. Rejected: narrower tiles at 360 — at 93
  «Fast Weather» (79.3 in label-s) loses its end, and the set would become a column; tiles stretched to the row (K43).
- The built row (NM59) says «Changes the app's name and icon». For its scope see Disguise on Android. A press on another tile opens the
  neutral F13 over the page (NM60), Cancel returns to the page with nothing changed. Where
  the app in use cannot be read, the error and Refresh stand in the line's place, as they stood in the value's, and no tile has the ring.
- Interface scale alone stays a value row with a sheet: on the page the scale would rebuild the row under the finger
  (the next section). The value is the scale as the choice writes it (0.75, 1, 1.25, 1.5). NM57, NM58.
- The tablet has the same page beside its list, under Advanced settings, with Language first in the second block (TB11). It scrolls there: 844 of
  content in 688.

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
- The slider stays in NS1 and NS16 and in the specimens above on this card. TV has no scale.

## Reduce motion (B-0579)

- Proposal B-0618 (2026-12-02): the mode stops the logo and the connect button, whatever look it has, and it
  substitutes nothing (K40). The line «Still logo, power button instead of the mascot» is no longer true. In the
  K43 frames a draft stands, «Still logo and Connect button», until the copywriter.
- Approved by the person on 2026-11-30 (q32): the row and its frames NS16, NM51, TV93.
- A row with an F3 toggle turns on «Reduce motion» (K40): a still logo, and the power button instead of the
  mascot. It stands after Interface scale: on the phone last in the block of the app's look; on the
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
