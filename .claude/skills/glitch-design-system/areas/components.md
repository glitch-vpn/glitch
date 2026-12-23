# Components F1–F20

Part of the `glitch-design-system` skill; read `../SKILL.md` first. The pages win over this digest.

## Components F1–F20

Every component shows all types and states (calm, hover, pressed, loading, disabled) plus focus for the
keyboard. Replicas live in `design/cross-platform/system/`, one file per kit card (`F1-buttons.jsx`, `F2-fields.jsx`…).

Each card is `UIKIT.cards.F<n>` in a file of its own in `design/ui-kit/`; F1–F5 and F7 are cells that
`grid.jsx` draws. `docs/map/design-index.md`, «UI-kit cards», gives each card's file and line and the
generator in `tool/design/cards/` that writes F6 and F12–F20.

### F1 — Buttons (7 types × 6 states, «copied», compact, the desktop's sizes; icon-btn ghost and tonal; the stop face with its arc's moments)

Replicas: `BtnPrimary`, `BtnDanger` (each `{ label, icon, state, block, size }`, size `regular` or
`compact`), `BtnSecondary({ label, icon, state, block, size, copied, stop, run })`,
`BtnSecondaryIcon({ icon, state, copied })`, `IconBtn({ icon, state, copied, stop, run, tonal, dense, glyph })`
(`stop`: the gauge in the icon's place, `run` `{ measured, total }`, default `PING_RUN` 1,800 of 4,241; `PingGauge`, `stopPingName`)
(`glyph`, default 16, is the icon's size: 12 for the toast's × and the Edit mode's ×),
`IconBtnToggle({ on, glyph, state, lit, dense })` (`glyph` `star`: `star_outline` off, `star` on),
`BtnLink({ label, icon, external, code, state })`, `Loader`. `copied` draws the calm look with `check` in
`accent-green` in place of the icon; a label stays.

The card's columns: calm, hover, pressed, focus, loading, disabled, “copied”; the copied
cell is drawn only for the icon-btns, secondary-icon and secondary · compact. Under the phone's rows the
card draws the desktop's: primary, secondary and danger 32, secondary-icon 32, compact 24, icon-btn 28
and 24.

| type | size | calm | hover | pressed |
|---|---|---|---|---|
| primary | 40 × content (desktop 32) | `bg`, aberration 3 | `surface2`, aberration 5 | `bg`, aberration 1 |
| secondary | 40 × content (desktop 32) | transparent, 1px `border` ring | `surface`, 4-colour 1px outline | `surface2`, text `muted-fg` |
| secondary-icon | 40 × 40 (desktop 32 × 32) | as secondary, icon only | as secondary | as secondary |
| danger | 40 × content (desktop 32) | `surface`, 1px `accent-pink` outer ring, text `accent-pink` | `danger` fill and ring, text `on-danger` | `danger` fill, inset 2px ring in `bg`, text `on-danger` |
| icon-btn (ghost) | 32 × 32, hit area 48 (desktop 28; in a table row or a field 24) | transparent, no ring | `surface2` | `surface3` |
| icon-btn · tonal | 32 × 32 | `surface2`, no ring | `surface3` | `border` |
| icon-btn · toggle (off / on) | as icon-btn (ghost): 32, desktop 28, dense 24 | off: `star_outline` in `muted-fg`; on: `star` in `fg` | glyph in `fg` | as icon-btn |
| link | 24 tall | body-s underlined 1px (offset 3), `accent-blue`; external: `arrow_outward` 12, gap 4 | `fg` | `muted-fg` |
| link · icon | 24 tall | as link, a 12 icon before the text, gap 4, no arrow | `fg` | `muted-fg` |
| link · code | 24 tall | as link, the text in code-s (JetBrains Mono 12/16), no arrow | `fg` | `muted-fg` |
| primary, secondary, danger · compact | 32 × content (desktop 24) | as the type, padding 0 12 (desktop 0 8), text label-s | as the type | as the type |

- Text on a `danger` fill is `--on-danger` (see Colour tokens), never `fg` or `strong-muted` by hand.
- Aberration N: `N N 0 0 accent-green, 0 −N 0 0 accent-blue, −N 0 0 0 accent-pink`, zero blur.
  Secondary hover outline: `1px 0 accent-pink, −1px 0 accent-green, 0 1px accent-blue, 0 −1px
  accent-yellow`.
- **When:** primary — the one main action on a screen: connect, activate the trial, accept the terms;
  aberration shadow 3px in accent-green / accent-blue / accent-pink. secondary — the lesser ones: «I
  saved the code», «Copy all», «Cancel». secondary-icon (40, on the desktop 32) — an icon button next to a button of the
  same height (QR next to Paste in the app). In the app's sheets (F6) and drawers (F12) the action is a
  full-width secondary (Add, Done); there is no «large» variant. danger — the irreversible: sign out,
  remove a device; only inside a confirmation dialog (F13). icon-btn — copy, show code, menu, close.
- **icon-btn is ghost by default:** no fill until hover or press, never a ring; the focus ring only.
  Every header action — WinHeader, MobileHeader, ScreenHeader, the ← and × of F6 and F12 — is ghost.
  **tonal** (a `surface2` plate, no ring, 32) only for a control floating over content or imagery (the
  banner ×) or a single standalone action. A ring belongs to text buttons only.
- **icon-btn · toggle** (B-0471) — an action with two positions: a server's favourite (K11, K12, K33, K36).
  The position is the glyph itself: the outline `star_outline` is off, the filled `star` is on; colour does
  not carry it, so it reads without colour and from three metres. On is `fg`. Off is `muted-fg`, so a column
  of buttons in a list stands quieter than the names, and `fg` when the row is lit (under the pointer, in
  keyboard and D-pad focus), under the pointer on the button itself and in its focus. A press switches at
  once, with no toast. Rejected: one star coloured `accent-yellow` for on (colour as the only sign; yellow
  already means a warning and a ping of 151–500); a fill of the button for on (a plate is pressed and tonal,
  not a position).
- **icon-btn sizes:** phone 32 visual with a 48 hit area — icon-btns side by side stand 16 apart so the
  hit areas meet and never overlap; desktop 28; `dense` 24 inside a table row or a field, and with a 12
  glyph in `muted-fg` where it only dismisses or removes (the toast's ×, the × of a phone list's Edit
  mode), centred in the phone icon-btn's 32 slot so its 48 hit area stays; tonal 32 everywhere.
- **link** — height 24, two forms. External — `arrow_outward` 12 after a gap of 4, opens the browser
  (pricing). An action inside the app (for example «Browse…») — no arrow. The replica's `external` picks
  the form. The underline is 1px at offset 3, so the line passes under the trailing elements, not
  through them. A link goes somewhere; what switches a mode in place («Edit» / «Done») is a button, not a
  link — an F1 secondary compact (`ListEditButton`, `design/cross-platform/system/settings-shared.jsx`).
- **link · icon** — a 12 icon before the text, sized to the body-s text and on its optical centre, gap
  4, no arrow; the icon takes the text's colour and changes with the state. The replica's `icon` draws
  it («Add record», «Add address»).
- **link · code** — a link whose text is a value: an address, a number, a code. code-s (JetBrains Mono
  12/16); everything else as link: 24, `accent-blue`, 1px underline at offset 3, no arrow — an action inside
  the app. The replica's `code` draws it. For example the proxy's address in Home's status (K9) opens the
  drawer or the sheet with the address and the credentials (K22).
- **compact** — the same primary, secondary and danger at height 32 with label-s text; for the CTAs in
  toasts and the inbox (F8), and for the Edit / Done button of a phone list's header.
- **focus** (Tab): 2px `focus` ring (a token valued `strong-muted` in every theme), offset 2. The mouse shows no ring. Rejected `accent-blue-fg`: the blue ring got lost against blue fills (primary's aberration, the active tab, the direct segment) and the visor's blue frame; the neutral ring is set apart from any accent fill. `strong-muted`, not `fg`: the ring is a tone lighter than the button's text and does not argue with it (the person, 2026-11-17), and on `bg` and the surfaces up to `surface3` it is at least 8:1 in every theme. The ring's width is
  `--focus-width` (`FOCUS_OUTLINE`, and the F19 row's inset ring): 2px on every shell; the Android TV
  the Android TV draws it at 2.5 dp (its scale), flush on the element; a shelf tile, the Add tile included, grows to 1.04 (K32). A tablet with a keyboard rings as the desktop does (K36).
- **loading:** the loader replaces the text, the width does not change, clicks are blocked. Loader:
  bars 4 wide, gap 4, in a 14 box — `accent-yellow` 5, `accent-pink` 14, `accent-blue` 10,
  `accent-green` 7. Square icon-btn and secondary-icon use 3 bars (pink / blue / green): four run into
  the edges. A loading link shows «—». «Check ping» on one server puts the 3-bar loader in the ping slot of its row (K11, K12) until the number comes. Primary loading keeps aberration 1.
- **stop** (a proposal, #725; approved 2026-12-15 for the frames): a run the button started is going and a press stops it — Ping all on every shell
  (`PingGauge`, `stop` and `run` on `BtnSecondary`, `IconBtn`; `gl-turn` in `tokens.css`). In the icon's 16 slot stands the gauge: a ring 16 across,
  stroke 2, its track in `border`, with the stop square 6 inside, both in the button's text colour — so it follows hover, pressed and focus as the
  icon does and carries no hue. The arc is the share of the run done, links measured of the run's total, from the top, clockwise; it eases forward
  300 ms as results land and turns a lap in 2 s, so the waits between the dead servers' timeout waves never read as stuck; before the first result a
  short arc of 8 % stands so the turn shows. Reduce motion: the arc stands from the top, grows in steps and does not turn. A labelled button reads
  «Stop» and holds the width of the wider of its two faces, so its neighbours do not move. The tooltip and the accessibility name carry the count,
  «Stop ping, 1,800 of 4,241» (the locale's digit grouping; no live region). The button keeps every state of its resting self, since unlike loading
  it takes a press; it is never loading, disabled or copied. A run that cannot be stopped (Update) keeps loading. Faces swap in the 200 ms state
  change. Chosen on the live page `design/explorations/725-ping-stop.html` over a flowing four-colour border (the loudest thing on screen for a
  minute and more) and a filling plate (it reads as the pressed state); round 1's still stop square 12 said neither that the run goes nor how far.
  The whole behaviour — what the arc counts, the rows, the TV — is K8 «Ping all runs» (`areas/servers.md`).
- **loading in Reduce motion** (K40, B-0579): the loader is the same, smooth; the mode moves less, it does not move in steps.
  The stepped loader (q31) was replaced on 2026-11-30. Where the loader is gone altogether, the Home's connect button: K40
  (`areas/shell.md`).
- **disabled:** opacity 0.4, text `muted-fg`, cursor not-allowed, no hover.
- **copied** (“copied”) — icon-btn and secondary-icon with `copy`: after a copy the icon turns
  into `check` in `accent-green` for 1s, then returns. On a labelled secondary compact with `copy`
  («Copy JSON») only the icon changes the same way; the label stays. No toast.
- Phone and popup: height 40, padding 0 16; compact 32, padding 0 12. Desktop, on its 32 grid: height
  32, padding 0 12; compact 24, padding 0 8 (`--control`, `--control-compact`, `--control-pad`). Radius
  8, icon 16, gap 8 everywhere. Text in label (Tektur 500 14/20), compact in label-s (Tektur 500
  12/16); link in body-s, underlined. No caps, no trailing period.
- A full-width popup button: the popup width minus 16 + 4 px (room for the 3px shadow).
- State transitions 200ms ease.

### F2 — Fields (5 types × 7 states, search desktop and compact; config wraps at its tokens and grows with its value, the config editor numbers lines and colours INI, YAML and JSON, one line only for a short value that fits whole)

Replica: `Field({ type, state, size, value, message, placeholder, messageLine, singleLine, editor, folded,
style, touch })` with types `config`, `search`, `rename`, `app-input`; `size` `regular` or `compact` (search
only); `touch` draws the phone's rename. `breakAtTokens(text)` and `TOKEN_WRAP` (`white-space: pre-wrap`, `overflow-wrap: break-word`) are
published beside it, and every screen that wraps a value uses them; `FIELD_RING`, `SEARCH_LOOK` and
`FOCUS_OUTLINE` carry the rings. The card's config rows are drawn by this replica, so the card and the
screens wrap, number, colour and fit a value one way. The card draws every type at its real width, in
bands of three states.

The card's rows: app-input, search, search · desktop · compact, rename, rename · phone (the sheet's row, 334
wide: × and ✓ outside the field), code, config (the editor),
config · INI, config · YAML, config · JSON, config · at the limit (a container at its maximum height: the
field scrolls), config · link (one line: no numbers, no colours), config · one line · short value (every
state but warning).

- **Types:** app-input — a one-line value: a site for the lists, a group's name; Enter or «+» adds. search —
  filters servers as you type; «×» clears; a fill and no ring, radius 8: 40 on the phone, 32 on the
  desktop. search · compact — 32 on both, in a phone toolbar where every control of the row has one
  height. rename — the name of a device, a server or a provider: ✓ saves, × or Esc cancels, blur saves; the
  keyboard's Done saves, «back» cancels. rename · phone — × and ✓ leave the field: F1 icon-btns 32 with a 16
  glyph and a 48 hit area — × ghost, ✓ `accent-green` on `accent-bg-green` — 16 apart and 16 from the field, so
  the areas meet and none covers the field. The field takes the rest of the row; in a list row the rename
  takes the whole row: the ⋮, the ping and the chevron step aside and a server's flag stays (K10, K11) — the
  field is 238 of 334, a server's 210. A 56 row holds the 48 area; with the keyboard open the sheet scrolls
  the row above it. code — the 2FA recovery code: one
  field, not cells. config — paste a config or subscription link (app, add-config-stepper): multiline,
  grows by 20px lines as much as the value needs and does not collapse in height. In the stepper (K7) it
  is the config editor (below). Wrapping is after `/ . : ,` and a space; `://` is not broken, and neither
  is a hyphenated piece up to 20 characters or an IP address (v4, v6, CIDR: «10.8.0.2/32» breaks only
  after the `/`). A value that was read keeps the ordinary `strong-muted` ring; an http link warns
  «insecure http link» and Add stays available; an unreadable link errors «This link could not be
  read». config · one line — only for a short value that fits the field's width whole in all six
  locales, for example a DNS address «tls://1.1.1.1»; it never gets an ellipsis (see Width and wrap).
  Codes of 16 and 6 digits are F15, not F2.
- **States:** default — 1px `strong-muted` ring, placeholder `muted-fg`. hover — ring `fg`. focused — 1px
  `fg` ring plus the 2px `focus` (`strong-muted`) ring, offset 2: a double neutral ring with a gap, not to be taken for hover (a single `fg` ring) or for a warning or error tone. filled — `strong-muted` for every type,
  config and code once verified too; no text under the field. warning — `accent-yellow` ring, `warning-fg` message:
  the http link in config, the character limit in rename, a site already in the other list in app-input
  («Already in another list»); a warning, not a block — the action stays available. error — `danger` ring
  and message; it disappears on typing. disabled — 0.4, no input. A ring carries a hue only for a warning
  or an error: a coloured ring for focus or a valid value is loud and does not read for a colour-blind
  eye.
- **Search has no warning and no error** (the card leaves both cells empty; finding nothing is the
  list's empty state). Its fill is `surface2`, hover `surface3`, focused the `fg` ring and the focus ring.
  code has no warning. The short-value config row has no warning cell either.
- **Width and wrap** (the card's “Width and wrap” column):
  - A field never scrolls sideways and never cuts its value. A multiline field grows; only the config
    editor (K7) may scroll, vertically, and only when its container (sheet, drawer, dialog) has reached its
    maximum height. A URL, link, DNS address, rule, key — everything the user types or has to check by
    eye — is seen whole: such a field is multiline and grows by lines of 20. It wraps at a token's edge
    (`/ . : ,` and a space), not inside a word. A token longer than the line — a 44-character key — breaks
    at the character (`overflow-wrap: break-word`), so nothing is cut.
  - An IP address is one token: IPv4, IPv6 and CIDR («10.8.0.2/32», «2606:4700::1111/128») break only
    after the `/` of the prefix. A domain breaks after a dot even with digits around it (`cdn2.3cx.com`).
  - An ellipsis only in search and in a name in a list row; a value input does not get one.
  - Text width not less than, by what the field holds rather than its type: URL, address, rule, a site
    in app-input — 400 on desktop, the whole column on the phone (334); code — the popup card's inside,
    304 (F15); a name (rename, a group's name in app-input) — 200; search — 200. If it does not fit, the
    field takes its own line and the buttons and selects go under it rather than squeeze it.
  - Beside a field in a row, at most one icon-btn 32. The rest go on the next line or into the screen's
    header. The one exception is the advanced servers table's toolbar, which carries two icon-btns 28 after
    its search (K5 — «Update all», «Ping all»; while the ping runs its icon-btn is F1's stop).
  - A phone list of field rows (K26's check addresses, K19's DNS records) has no delete control on its
    rows: each row is its field alone, at the whole column (334 in a card or tall row, 358 in a sheet
    section), with its message line. The list's header carries the F1 secondary compact «Edit» (a draft
    string; `ListEditButton`), which opens an Edit mode: each row shows an F1 `dense` ghost icon-btn ×
    (`close`) 24 with a 12 glyph in `muted-fg` on the field's first line, 8 from it, centred in a 32 slot,
    and the field narrows by the 40 it takes — 294, or 318 in a 358 column — for as long as the mode
    lasts; the button reads «Done» and leaves the mode. × removes the row at once, with no dialog: the F8
    success toast with Undo, as K16 removes a rule (`UndoToast`, titled «Address removed», «Record
    removed», draft strings). The desktop keeps the icon-btn `delete_forever` on every row.
  - One line (config · one line) — only for a value that fits the field's width whole in all six
    locales.
  - Every field whose value is checked has its own message line; a field with no room for an error is
    not drawn. A placeholder fits the field's width in Cyrillic. The exception is a placeholder that is an
    address itself: the built-in address of a geo file in K17, while none of one's own is set, stands in the
    empty config field in `muted-fg`, in the same code 14/20, and wraps at its tokens like a value — the
    field grows by lines of 20 and cuts nothing.
- **No status inside the field:** no badge, label or status icon. The ring carries the tone, the words
  go on the line under the field.
- **Message line** — always reserved (exception: the K7 stepper, where the line appears only with a
  message and moves Paste down): gap 4 and one body-s 12/16 line (Fira Sans 400); empty when
  there is nothing to say, so a message appearing moves nothing below. For app-input, rename, code,
  config and the F15 code field; search has none. One line, never wraps. The budget is counted by the
  field's own width, not the container's: Fira Sans 12 — Cyrillic 6.087 px a character (Latin 5.269),
  down to a multiple of 4; for example a field of 328 — 52 characters, 358 — 56, 504 — 80. Localized
  messages are written to it; an error is never cut.
- Height 32 (search: phone 40, desktop and compact 32), radius 8 for every field, search included,
  icons 16, field fill `bg`. config — padding 6 12: one line 32, each further line +20 — 52, 72 and on.
  rename — padding 0 4 0 12; × (`muted-fg`) and ✓ (`accent-green` on `accent-bg-green`) are 24 buttons
  with a 12 icon, gap 4. Search clear × — a 12 icon in a 24 zone. Caret 1 × 16 `accent-blue`, blinking
  1s.
- Show an error after blur or submit, not on every keystroke. Character limit — a counter bottom-right
  from 80 % of the limit; at the limit — warning: ring `accent-yellow`, counter `warning-fg`, input refused.
- One style per field (Typography): app-input, search, rename — body 14/20; code and config — code
  14/20, placeholder included.
- Replica: `singleLine` draws config · one line; `size` compact draws search · compact; `touch` the phone's
  rename (`RenameTouchActions`); `editor` draws the
  config editor, `folded` its folded lines. Replica only: `messageLine` false drops the line where the
  field replaces a row's text in place, or where a caption under the field stands in for it (K19's
  formats line).
- **Config editor** (K7, the card's “Config editor”; replica `ConfigEditor`, `ConfigLines`):
  - It grows with its value until its container — the phone's sheet, the desktop's drawer or dialog —
    reaches its maximum height; past that it scrolls inside, vertically only, with a thin thumb: 4 wide,
    `divider`, radius full, 4 from the ring (a drawn thumb, so every renderer shows it). It never
    collapses in height or opens under the cursor, and below three lines it stops giving way: the
    container's body scrolls instead. With the phone's keyboard up the sheet is lower and the field
    reaches its cap sooner.
  - **Line numbers** when the value has more than one line: a column at the left, code-s `muted-fg`,
    right-aligned, as wide as the largest number, 12 from the text. A line wrapped by width gets no new
    number; its continuation stands under the text, not under the column. A single link has no column.
  - **Highlighting** for WireGuard / AmneziaWG INI, mihomo YAML and xray JSON; a link and unknown text are
    plain. A kind's colour is a `--syntax-*` variable (Colour tokens): sections `--syntax-section`, keys
    `--syntax-key`, `= : ,` and brackets `--syntax-punctuation`, strings and values `--syntax-string`,
    numbers and `true` / `false` / `null` `--syntax-number`, comments `--syntax-comment`. No italics:
    JetBrains Mono has only its upright face on the pages. Above 2000 lines or 64 KB there is no
    highlighting: the whole value is plain text, with no message about it; the numbers stay.
  - **Folding** only for highlighted JSON and YAML (INI and plain text do not fold). A line that opens a
    block — in JSON `{` or `[` whose closing bracket stands lower; in YAML a key with an indented block
    or list under it, and a list item with its indented fields under it («- name: spellbox-ams» over
    «type:», «server:») — gets in the number column a chevron 12 `muted-fg`, 4 from the number:
    `keyboard_arrow_down` open, `arrow_forward_ios` folded. Every other line leaves the slot empty, so
    the numbers stand even. A folded line ends in a `muted-fg` «…», in JSON followed by the closing
    bracket on the same line («"outbounds": [ … ]»); there are no hidden lines, and the numbers skip
    them: the next visible line carries its real number.

### F3 — Toggler, checkbox and radio

Replicas: `Toggle({ on, state })`, `Checkbox({ on, state })`, `Radio({ on, state })`. States calm, hover,
focus, disabled. The card draws the toggler and the checkbox, off and on; the radio is in the replica
only.

- Toggler 36×20, radius full, knob 16 with an inset of 2, no hue. Off — no fill, a 1px `muted-fg` ring,
  a `muted-fg` knob at the left. On — an `fg` track, a `bg` knob at the right. Togglers stand stacked in
  the settings and the routing, so a low, mono one does not pull the eye off the rows. No stripes, no
  `brand-*`.
- hover — the off ring and knob, or the on track, one step to `strong-muted`. focus — 2px `focus` (`strong-muted`)
  ring, offset 2: on a toggler that is on the track is `fg`, the ring a tone lighter, with a 2 gap of the background colour between. disabled — 0.4.
- Checkbox 16, radius 4, no fill: off — 1px `fg` ring; on — ring and `check` 12 in `accent-green`.
- Radio 16, the checkbox's sibling for one choice of a set: a circle with no fill; off — 1px `fg` ring, on
  — the ring and a dot 8 in `accent-green`. It leads every choice row, so a choice nobody has picked
  still reads as one to tap, and it alone marks the picked one (K10 `choice`, K16 `ChoiceRow`).
- A click anywhere on the setting row toggles it, not only on the toggler.
- Press and switch motion — F16.
- Extension: the allow list and the block list are mutually exclusive — enabling one disables the
  other; 2FA on opens the setup tab, off opens a sheet with the code field (F15).

### F4 — connect-btn (the mascot)

Replica: `ConnectBtn({ state: disconnected | connecting | connected | error, width, dimmed, focus,
focusWidth, focusHover, hover, still })`; the card's states are idle, connecting, connected, error, offline, two rows of focus cells (`focus`, `focus · TV`, each in a state; connected included) and a row of the still variant (`still`: idle, connecting, connected, error; a `still · hover`; a `still · focus · TV` connected), the specimens drawn on `bg`.

| state | dog | visor frame | lens | label |
|---|---|---|---|---|
| idle | `accent-bg-blue` | `brand-blue` | `accent-bg-blue` | CONNECT |
| connecting / disconnecting | `accent-bg-yellow` | `brand-gold` | `accent-bg-yellow` | loader; connecting takes a press that stops it (the app, K9), disconnecting one that connects once the stop is done |
| connected, light themes | `accent-bg-green`, live glitch-art layer in `accent-bg-green` over it | `brand-green` | `accent-bg-green` | DISCONNECT |
| connected, dark | only the live glitch-art layer in `fg` | `brand-green` | `accent-bg-green` | DISCONNECT |
| error / offline | `accent-bg-pink` | `danger` | `accent-bg-pink` | RETRY |

- **Assets** (in `design/assets/images/`). `dog.svg` 168px as a mask filled with the state token; connected —
  a live layer: the same `dog.svg` 168px with the glitch animation on canvas (`<glitch-art
  art="dog">`, GlitchAnimator preset mascot); in the light themes a dog mask in `accent-bg-green` sits
  under it, in dark there is no mask. The 168×84
  button sits over the mascot, 35 % of the content width from the top (64px). Frame — mask
  `vr_headset_outline.svg`; lens — mask `vr_headset_inner.svg` (90 % of the height).
- **No stroke outside the silhouettes** — neither round the dog nor round the visor's frame, in any state or
  theme (the person, 2026-11-26, on the stick and the phone, B-0588). Rejected: the 1px `border` contour round the
  dog (`accent-green` round the connected dog of the light themes) and the 1px `accent-*` hairline outside the
  frame — on the stick's 1.33 pixel ratio and a small TV's scaling both read as stepped edges, and the mascot
  reads cleaner without them on every screen.
- **The theme sets the connected dog's colour:** `--mascot-connected-fill` / `-art` are
  declared per `[data-theme]` beside the tokens (Colour tokens), so one frame is right in all four
  themes. They derive from tokens; they are not new tokens.
- **Scale.** The app scales the same mascot by the dog's width D: 217 on simple and mobile, 151.9 on
  advanced (the extension popup: 168). Label size = 24 × D / 217: 18.6 at 168, 24 at 217, 16.8 at
  151.9. The visor is scaled 1.2, so its CSS says 15.5 on a 24 line on every page.
- **Label** — own face (S2): JetBrains Mono 500, caps, tracking −2 %, `strong-muted` in every state and
  theme; its place in the visor is fixed. The labels are CONNECT / DISCONNECT
  / RETRY.
- **Loader** in the visor: four bars 4×12, gap 8, `brand-gold` / `brand-pink` / `brand-blue` /
  `brand-green`, 0.5s. **hover** — the frame cycles `brand-blue` → gold → pink → green over 3s; the
  text gets a glitch shadow 0.3s.
- **focus** (keyboard, D-pad): the F1 ring in the visor's own shape, not a box round the dog —
  the `focus` token (valued `strong-muted`), 2px (K32), 3 clear of the frame; in any state, over it. A filter
  dilates the visor's silhouette (frame and lens) twice and keeps the band between, so the ring's
  thickness is even at every D (`VisorFocusRing`; the replica's `focusWidth` is the thickness). A neutral colour, not
  `accent-blue-fg`: a blue ring beside the idle visor's `brand-blue` frame merged with it, and focus on a VPN that is off
  did not read on the TV (the person's review, 2026-11-16); the neutral ring stands off all four frames (`brand-blue`,
  `brand-gold`, `brand-green`, `danger`) in the dark and the light themes. `strong-muted`, not `fg` — the person, 2026-11-17: the ring is a tone lighter than the text it rings, and at the visor the `bg` band (below) holds it.
- **focus, the `bg` band:** the ring stands in two tones, as Windows draws its focus: the 3 gap between the frame and the ring and a 2 band outside the ring are painted `bg` over the dog, in any state and theme, on the TV (ring and band the same 2, 2.5 dp) and with a keyboard on the desktop. The band stops at the visor's silhouette; the frame paints over it (`VisorFocusRing({ halo = 2 })`, drawn by the ring itself). Why: in the dark theme the connected dog is the live glitch-art layer in `fg`, and `strong-muted` is a tone beside it (1.5:1), so without the band the light ring merges with the light stripes around the visor (it was `fg` when the band was decided, 2026-11-17, and merged the same); on the stick only the frame's colour cycle gave the focus away (B-0469, 2026-11-17). Rejected: a mask of the art under the ring (the live layer would have to know of the focus and cut the ring's silhouette on every frame); a band outside only (white stripes stay in the gap, the ring's inner edge merges the same); a band only on the connected dog in the dark theme (two looks of one ring, a branch on theme and state for one case); dimming the art under focus (changes the look of «connected», and the art is the sign of it); a thicker ring or another colour on the connected dog (focus is one colour, decided 2026-11-16, and light on light still merges); the connected art in the ring's colour (`strong-muted`: it changes the look of «connected» on every frame, not only under focus). The art stays `fg` and does not follow the ring: it is the sign of «connected» and is always seen. Only the mascot has the band: F1's ring elsewhere stands on a container's surface, never on art in `fg`.
- **focus · TV:** a remote has no hover, so the mascot's focus on the TV takes the hover's behaviour with the
  ring: the frame cycles `brand-blue` → gold → pink → green over 3s while the focus stands on the mascot, and the label
  gives a glitch shadow, 0.3s, once, as the focus arrives. The card's cell is a frame of that motion (replica
  `focusHover`; connecting keeps its loader and its gold, the frame cycling). Rejected: the label's glitch on
  a loop while the focus stands (a twitching word on a screen watched for long pulls the eye, as the rejected bell
  sway did, K1); a still glitch shadow for the whole focus (no longer a hover, a new kind of label). On the desktop
  and on a tablet with a keyboard the focus is the ring alone: there the real hover exists under a mouse.
- **Connecting under the pointer, a press and the focus** (approved 2026-12-03, q80, B-0610; K9's rules): a press while connecting or reconnecting stops the attempt. The mascot keeps its loader and takes its ordinary hover and focus — the frame cycles, on the TV the focus plays it; `still`: the frame in its gold, only the focus ring shows the aim. No word in the visor (CANCEL there was rejected, q80). Disconnecting takes a press that connects once the stop is done, and its look does not change but for the focus ring. The kit's bottom row of cells; the replica's `ConnectBtn` takes `reconnecting` as connecting's look. The extension takes it when its connect can be cancelled.
- Replica only: padding 24 at D 217, 16 below; `dimmed` (no-servers home) is 60 %.
- **`still` — the still mascot** (the app's Reduce motion, K40, B-0618; approved 2026-12-02, q66; `areas/shell.md`): the same mascot, the same size and place, the same colours, and nothing moves in any state. The extension has no such mode; the variant lives in the card so the app takes it from here, and Reduce motion only stops the mascot — it swaps nothing.
  - Idle and error as always (nothing moved in them): CONNECT and RETRY in the visor. Connecting: the loader's four bars stand at full height 12, its first frame, before the bars began to shrink; a press stops the attempt (K9).
  - Connected: one frame of the dog's own glitch, `MASCOT_STILL` in the replica (seed 3, step 595, 9.92 s), caught between bursts of slices: the channels a halo of about 3 px apart (aberration −1.37, −0.5; dance 1.05, −1.67; glitch 0.39, 0.14), no slices and no split — the dog stays whole and stays Glitch. Dark theme: the art in `fg`; light themes: the `accent-bg-green` mask under the art, as the running one. The app draws the frame from these numbers with the running dog's painter and no ticker; the offsets are in logical px, the same at any D.
  - Hover and the TV's focus: the frame stays in the state's colour (no cycle), and the label gets the glitch shadow held on its first frame (pink, blue, green at 1 px). Rejected: a cursor with no answer; a frame frozen on another brand colour. With a keyboard on the desktop only the ring, as without the mode.
  - The state reads without movement and without colour: CONNECT, four bars, DISCONNECT or RETRY in the visor, and K9 under the mascot.
  - Rejected for the connected frame: a frame of a slice burst (14 slices and more, shifts from ±54 px: the silhouette turns to noise, and this frame stands on Home for good); a halo of 1.5 or less (a slightly blurred clean dog); 5 or more (the dog sprawls into three colours); a clean dog (in the dark theme the connected dog is the art, and without a glitch it loses the sign of «connected» and the character); the word CONNECTING in the visor (it repeats K9); bars frozen as steps or a wave (they read as a signal level); a power button in place of the mascot (the mode's old behaviour: it swapped the look, and it must only stop).
- The replica also publishes `maskOf` and `VisorFocusRing` on `window`; `HomeConnect` (K40) draws `ConnectBtn` with `still` under `ReduceMotionOn`, or Power Comet, Connect's own look, under `ConnectLookOn`.

### F5 — Cards, navigation, messages

Replicas: `SelectServerBtn`, `BottomNav({ active, focus, labelFollowsFocus, size })` (`NAV_SIZE`; the
card holds the same numbers in `NAV_PILL`), `Ping`, `ContentWarning({ text })` (the warning in the
content). The card draws the navigation in four cells: calm, `focus` on Settings, `labelFollowsFocus`,
and `compact` 40.

- **One cue per container.** A card or group is a fill or a ring, never both. A card: fill `surface`,
  no ring, radius 12 on the phone and 8 on the desktop (`--round-card`). A list row: no ring and no
  fill at rest; hover `surface2`, pressed `surface3`; selected — a neutral fill one step above the hover:
  `surface3` in a list on `surface` and in a table on `bg` (there hover is `surface`; `surface2` is too
  close to it in dark), no ring and no colour, unchanged under the pointer. The row's checkbox, radio
  and selection `check` (`accent-green`) stay as they are. Premium without access — 0.5 + `lock`. The
  card draws its specimens on `bg` (`GridCard` `stage`), where a fill shows.
- **Cards and rows:** min-height 40 (56 with a caption), padding 8 4 8 12, gap 12, flag 24×16 (radius
  4); on the app's own lists a row is 48 on the phone and 40 on the desktop, 56 and 48 with a second
  line (Geometry, «Rows and list items»). The title in row-title (Fira Sans 500 14/20); caption body-s `muted-fg`; leading icon 16 in a 24
  slot; trailing icon in a 32 slot.
- **select-server-btn** (app) — a card: `surface` fill, no ring, radius 12 on the phone and 8 on the
  desktop; 56, padding 8 12, gap 12: flag 24×16, the server in title 16/24
  Tektur, under it only the provider in body-s `muted-fg`; if Auto chose the server, `vpn_lock` 12
  `muted-fg` before the provider, gap 4. Ping in its own slot right of the text, before «Change» or the
  chevron: code-s in the K8 colour (up to 150 green, up to 500 yellow, above and n/a danger), «ms»
  muted, as in list rows. desktop — F1 secondary «Change» 32 at the right; mobile — chevron
  (`arrow_forward_ios`) 12 in 32. Otherwise identical.
- **The flag slot of select-server-btn** (replica `SelectServerBtn({ variant, title, flag, auto,
  balancing, provider, ping })`, the K10–K12 rows through `Flag`): a server without a country — a
  config of the user's own, a name with no flag — holds the slot with the neutral glyph `public` in
  `muted-fg`: 16 in the 24 × 16 slot here, 12 in the 16 × 12 slot of the rows (K10–K12). The slot keeps
  its width. `balancing` is a balancer before the core names a node: `vpn_lock` 16 in `fg` holds the
  flag's slot here, as on the Auto rows of K10 and K11. `balancing` is drawn in the replica only: the
  UI-kit F5 card and the frames do not show it.
- **Navigation:** a floating pill at the bottom, 16 from the edge: fill `bg`, 1px `border` ring,
  shadow `0 10px 14px overlay-inv`; 56 tall, padding 8, gap 12; items 40 tall, min-width 40, padding
  0 12, icon 24, gap 8. The active tab is an `accent-blue` pill with icon and label (label-s) in `bg`;
  the rest show only the icon in `fg`. Tab-switch motion — F17. The app's tabs: Home (`home`), Info
  (`mobiledata_arrows`), Settings (`settings`).
- **Navigation, focus** (keyboard, D-pad): the F1 ring round the item; the item in focus shows its own
  label, so a place is named before it is chosen, and, if it is not the active one, takes a `surface2`
  fill.
- **Navigation, `labelFollowsFocus`:** one item is named at a time — while there is focus, the focused
  one, else the active one; the active item without focus keeps its `accent-blue` fill and glyph. The
  pill is then no wider than one label (the two pages give its width differently: the F5 card «176 + the
  label», K32 «164 + the label»). On Android TV the pill stands in the lead column under the logo, centred, and names its
  items this way (K32).
- **Navigation, `compact`** — the TV's pill: 40, padding 4, gap 8, item 32, icon 20, label the same
  (`NAV_SIZE.compact`). It stands over the mascot and has to be lower than its visor, so as not to
  outweigh the main action (K32).
- **Extension top-bar:** 48, `surface`, padding 0 16, logo left, status dot 24 (8 dot) right.
- **Messages:** a warning in the content — `accent-bg-yellow` + ring and icon `accent-yellow`, words `warning-fg`, padding
  12, icon 16 (sheet D5); the specimen draws it at radius 12, gap 8, body-s. A note in the content —
  plain text, body `muted-fg`, with no fill, ring or icon. A copy is confirmed by the
  button itself: the F1 «copied» state, no toast. Every other message is an F8 toast of three kinds:
  success `accent-green`, warning `accent-yellow`, error `danger`.

### F6 — Sheet

Replica: `Sheet({ title, icon, iconColor, back, close, maxHeight, footer, actions })`. Anatomy, constraints and
platforms in Containers.

### F7 — Long names (device and server)

- Device: name at most 13 characters (a backend limit), a counter while editing; model and platform —
  one line with ellipsis, the full text in `title` on hover; the “Primary” / “Current” tags never
  shrink, the ⋮ menu is always visible.
- Server: country and server name — one line with ellipsis; ping and arrow never shrink (flex-shrink
  0). The location under the mascot — at most 2 lines, then ellipsis. Search matches the full name, not
  the visible part.

### F8 — Notifications: components

Replica: `Toast({ title, action, tone: success | warning | error, progress, width, remote })` — the app toast;
`TOAST_TONE` holds those three kinds and no other.

- **Push toast** (extension): `surface`, 1px `accent-yellow` ring, 8px `accent-yellow` left edge,
  radius 8, padding 12, gap 8, shadow `0 8px 20px overlay-inv`. Title label 14/20, body body-s
  `strong-muted`, cta an F1 secondary compact (32, label-s); × 12 `muted-fg` in a 24 zone. A 2px `divider` timer bar at
  the bottom shrinks over 5s; on hover the timer and the bar are paused. body and cta are nullable —
  their blocks are not rendered.
- **App toast:** the same toast in the app, three kinds by the colour of the ring and the 8 left edge,
  and no others: success `accent-green`, needs attention (warning) `accent-yellow`, error `danger`.
  Surface, 1px ring, radius 8, a 2px `divider` timer bar along the bottom; the title in label 14/20, the
  ×, a `dense` ghost icon-btn 24 with a 12 glyph in `muted-fg`; the action — an F1 secondary compact
  («Undo», «Reconnect») — is what the toast offers and the × only dismisses it, so the × stays the
  smaller. **Phone** (`width` 358, the column): padding 12 8 12 12; the title wraps in full, with the ×
  on the first line at the right, and the action stands under the text, 8 below it, at the left; at
  least 48 (`--control` + 8), so a one-line toast with no action stays 48. The limit is 6 lines of
  text — 146 with no action, 186 with one, under a quarter of the phone's height (791 dp, 23.5 %); a
  longer text ends its sixth line in «…» (`TOAST_LINES`). The message budget is 200 characters:
  Tektur 500 14 in a 297 line is 7.08 px a Latin character and 6.68 a Cyrillic one, so 200 Latin (220
  Cyrillic) characters word-wrapped take 6 lines; Chinese is about 14 px a character, 126 characters
  in 6 lines. **Desktop** (no `width`): the title, at the right the action, then the ×, gap 8; the
  toast hugs its text from 328 up to 512 (`TOAST_MAX_WIDTH`), and past that the title wraps by words up
  to 6 lines, as the phone's, never cut on one line. One line is 40 (`--control` + 8), padding 0 8 0 12 with
  the title 8 clear of the ring above and below, each further line +20 (58, 78); the action and the × stay
  on the text block's centre line and add nothing to the height (B-0608, approved
  2026-12-01; flow U step 5, US3–US7). Without an action it hides after 3s, with an action after 5s; on
  the desktop and the TV 2s more for every line after the first, while the phone keeps 3s and 5s
  whatever its lines. The timer bar runs over that time. A copy shows no toast — F1
  «copied». On the phone it stands above every sheet and dialog, 16 under the status bar, 16 from each
  edge: 358 wide (`MOBILE_TOAST_BOX`, `MOBILE_TOAST_WIDTH`; DM5). The time counts only while the window is in front: a toast raised while the window is behind
  another one, minimised or in the tray waits, its timer still, until the person comes back (q175, 2026-12-10). Desktop: no toast lies on the window's header — it stands
  16 under it, centred, hugging its text (`DESKTOP_TOAST_BOX`), even where that covers a screen's tabs; a click on the toast is the toast's and a click beside its card is not:
  what it covers comes back with its × or its time (B-0717, 2026-12-14).
- **Phone toast stack:** up to three. The newest stands in front at its own height; the two older ones
  behind it are cut to the front one's height, with their content hidden, and peek 8 and 16 under its
  bottom edge at scale .95 and .9. The stack hangs from the front toast's bottom edge, whatever its
  height; when the front one leaves, the next takes its own height over 200ms (`ToastStack({ toasts,
  width })`, the newest first).
- **TV toast (`remote`, K35):** the desktop's toast up to 420, the main column, at the foot of the safe area on that column's left edge (`TvToastLayer`), with no ×: nothing on a remote reaches it. A toast with an action takes the D-pad on the action at once (the F1 ring) and stays until OK presses the action or Back dismisses it, with no timer bar, since it does not leave by itself. A toast with no action runs the desktop's timer and leaves by itself (TV109–TV113). Padding 0 12, so the ring (flush, 2 wide on the TV) keeps air inside the toast's edge. The arrows do not take focus out of the toast. Replica: `Toast({ …, remote })`; the card draws it as a third specimen of the app toast: action in focus, no × and no timer.
- **App toast specimens:** success — «Rule removed» with Undo, «Profile imported»; warning — «Applies
  on next connection» with Reconnect, «Subscription not updated»; error — «Could not connect» with
  Retry, «Network error».
- **Inbox card:** radius 12, padding 12, a `surface3` line above the footer (time code-s `muted-fg`,
  cta right, an F1 secondary compact). Unread — `surface2` + `border`, an 8 dot in a 12 ring
  (`accent-pink` 50 %), pulsing twice when its container opens (F11; with reduced motion, not at all). Read — `surface` + `surface3`; the 16 dot slot stays, so the row does
  not jump. The app's replica, `InboxCard({ title, body, time, action, unread, width })`, draws it across
  its container's column (the phone's sheet 358, the desktop's drawer 504) as the notification centre's
  card (K30): the title in label 14/20 on one line with an ellipsis, then the 16 dot slot and the ×, a
  `dense` ghost icon-btn 24 with a 12 glyph in `muted-fg` as the app toast's, 8 apart on one centre line;
  the body in body 14/20 `strong-muted` wraps in full and is never cut or scrolled inside, a `surface3`
  line under it; the footer's compact button line stays with or without an action. `body` is a string or
  a list of parts, each a string or `{ link, live }`: a live link is the body's own size in `accent-blue`,
  underlined 1px at offset 3 (the F1 link's look) and opens the browser; one that is not live is plain
  text.
- **Bell:** `notifications` 24 in a round 32 button before the status dot; hover `surface2`, focus the F1 ring, 2px
  `focus` (`strong-muted`); unread — an 8 `accent-pink` dot ringed in the top-bar colour, and a sway (the app's bell
  keeps the dot and does not sway, K1). **Badge** on
  the toolbar icon = unread_count while the popup is closed, `accent-pink`, above 9 → «9+». **System
  notification** — rendered by the OS.
- **Banner:** modal 312, radius 16, no shadow, × tonal icon-btn 32 in the corner (over the image), `image_url` 16:9 on top;
  without cta it closes by ×, Esc or the scrim; the title never runs under ×.
- API: inbox → bell + panel; push → toast, or a system notification when the popup is closed; banner →
  modal on popup open; telegram and in-app overlay are not shown.

### F9 — Notifications: position and stack (extension)

- **Toast** — 16 under the 48 top-bar (top 64), margins 16, width 328; above content, sheet and panel
  (z 25), below the banner (toasts queue while it is open). At most 2 visible (`PUSH_VISIBLE_MOBILE`);
  the new one on top, the rest queue and come out as others close.
- **Stack:** collapsed — the front toast whole, the back one peeking 8px below at scale .95, content
  hidden. Hover expands it into a column, gap 12, all timers paused; the pointer leaves — it collapses
  and the timers run on.
- **Panel** covers the whole popup including navigation — 360 has no room for two levels. **Banner** —
  centred like a dialog (F13): flat `overlay` scrim, 312 card, no shadow.

### F10 — Notifications: interactions (extension)

- Toast: auto-hide after 5s. Hover pauses every toast in the stack, its bar included. × dismisses on the server, everywhere. Auto-hide and a
  drag up over 45px are not dismiss: the item stays unread in the panel. cta opens a new tab and the
  popup closes (`glitch://`, `tg://`, `mailto:` also through a new tab, with no empty tab left). A
  click on the toast body does nothing.
- Panel: dots pulse twice on open; read on the server after 10s but shown unread until the panel
  closes; done_all reads all; × on a card removes it at once and restores it on error. Loading — 3
  skeletons; error — `accent-pink` text at the left edge and retry as an F1 secondary-icon 40 (`reset`);
  empty — one line of text. Time relative up to 7 days, then a date. The API has no pagination: when
  the total is larger, the bottom reads «N more notifications not shown».
- One banner at a time; a dismissed id stays hidden until the browser restarts. Popup open: `/poll` at
  once and every 45s, `/list` and `/banners` on open. Popup closed: the service worker every 5 min;
  a click on the system notification or its button opens `cta_url` in a new tab.

### F11 — Notifications: motion → Motion

### F12 — Drawer

Replica: `RightDrawer({ title, back, footer, actions, touch })`, which fills the content's panel (`DesktopBody`, `design/cross-platform/system/shell-layout.jsx`). `touch` keeps the
phone's scope of the tokens instead of the desktop's (a tablet in landscape, K36). Anatomy, constraints and platforms in
Containers.

### F13 — Dialog

Replica: `Dialog({ icon, title, body, scope, cancel, verb, tone, desktop, focus, head })`, `tone` `destructive`
(default) or `neutral`; `focus` `cancel` or `verb` rings the button a D-pad holds (the TV's Back from Home, K32). Destructive — an irreversible action or the loss of done work: the icon
`accent-pink` on `accent-bg-pink`, the verb the danger button. Neutral — a confirmation of a step that
destroys nothing but has a consequence to accept first (switching the app's disguise closes the app;
Cross-platform NM35): the icon with no hue, `fg` on `surface2`, the verb an F1 primary. The rest is the
same. `head` stands over the icon: the step indicator of a confirmation that takes two steps (F13 «steps», approved 2026-12-10, B-0701, K15 NS25 and NS28) — the first
run's (K44), one 4-high bar per step, gap 8, sharing the width, the steps reached in `accent-green`, the rest `surface3`. The second step replaces the first in the same card,
never a dialog over a dialog: the bars fill, the title, body and buttons change, the card stays centred. A keep (a change that undoes itself unless kept, as Windows asks after
a display change): the title asks to keep it, the body counts the seconds down in words, the number in `fg` with tabular figures, once a second with no motion (so Reduce motion
draws it as it is); Cancel's place holds the undo («Turn off»), the verb is «Keep»; Esc and the focus's Enter undo, and the time running out undoes too. Anatomy and
constraints in Containers.

### F14 — Containers: motion → Motion

### F15 — Code field (sign-in and 2FA)

- **Type:** its own field type, not F2: one cell per digit. Sign-in code 16 digits (Extension New A3),
  2FA code 6 digits (A4, D5) — the same field, shorter. The recovery code is one F2 code field.
- **Anatomy:** cell 16 × 28, a box only; digit in code-l centred; underline 12 × 2 at the cell's
  bottom, radius full. Gap 0 inside a group, 12 between groups. 16 digits: 4 × 4 → 16 × 16 + 3 × 12 =
  292 (of the popup card's 304). 6 digits: 2 × 3 → 6 × 16 + 12 = 108. Caret 2 × 20 `accent-blue`,
  blinking 1s.
- **States:** empty — placeholder «0» and underline in `border`. focus — current underline
  `accent-blue`, caret. partial — entered digits `fg` over `strong-muted` underlines, then the focused
  cell, then empty ones. filled — all `fg`. error — all underlines `danger`, body-s `danger` “Wrong code” under the field. disabled — 0.4.
- **Input:** digits only; typing advances, Backspace in an empty cell steps back; paste fills every
  cell, dropping spaces and hyphens. 6 digits submit on the last digit; 16 by the screen's button.
- **Error** after submit, gone on the next input. The line under the field is reserved in every state —
  gap 4 and one body-s 16 line, as in F2, empty outside an error; one line, no wrap.
- **Container:** on a screen (A3, A4) — a `surface` card, radius 12, 1px `border` ring, padding 12,
  gap 12 (S2: a card in the popup), a body `muted-fg` hint above the field. In the popup the card has
  304 inside — 16 digits take 292, the field centred. In a sheet (D5) no card: hint, then the field
  centred, the sheet's gap 12. The recovery-code link under the card or the field, centred: an F1 link (body-s
  `accent-blue`, underlined), no arrow — an action inside the app.

### F16 — Toggler: motion → Motion

### F17 — Bottom navigation: motion → Motion

### F18 — Menu ⋮

Replicas: `Menu({ items, anchor: { up, end }, open })`, `MenuPanel`, `MenuItem({ icon, label, danger,
checked, state })`.

- **when:** actions on the row the ⋮ belongs to: a provider, my own configs, a server, an
  extension device. Auto rows (K10–K12) have no ⋮ and no menu (K10, K12 cards): the balancer strategies
  are set in Settings, one per engine (K14, K15). On the phone no row has a ⋮: any server's menu opens by a long press on its row (phone, tablet), and by a right click on the desktop, where the ⋮ is in the row: the panel then stands under the row, right edge on its buttons. On the TV there is no visible ⋮ either: a long OK (and the remote's Menu key) on a server of the user's own, or on a provider's tile, opens the menu at it (K33, «Options and delete»).
- **anchor:** `more_vert` 16 in a 32 box; `muted-fg` while the menu is open.
- **place:** under the anchor, 4 from it, left edge on the anchor. No room below — upward, 4 above the
  anchor. Would cross the container's right edge — right edge on the anchor.
- **panel:** `surface2`, 1px `border` ring, radius 12, padding 4. No shadow: only the nav pill and
  toasts cast one. Width hugs the content, 160 to 280.
- **item:** 48, padding 0 12, radius 8; icon 16, gap 12, label 14/20. hover `surface3`, pressed
  `border`, focus the F1 ring (2px `focus` = `strong-muted`, offset 2). The card draws 48 only; the replica
  (`MENU_ITEM_HEIGHT`) sets `2 × --control` − 32, so 48 on the phone and 32 on the desktop's grid.
- **destructive:** always last; icon and label `danger`. It opens dialog F13: nothing is deleted from
  the menu itself.
- **choice:** the panel of an open select (K14: TLS fingerprint) — the
  current item has a trailing `check` 16 `accent-green`.
- **close:** choosing an item, a click outside, Esc. **keys:** arrows move focus, Enter chooses.
- **motion:** appear — opacity and scale .96 → 1 from the anchor's corner, 150ms ease-out; hide —
  opacity, 100ms ease-in.
- **Kinds:** provider — Account, Support, Details, Delete (K10, K12; Account and Support only when the
  subscription gave a link; Details always, opens the subscription details AS12, AP10, AM14); my own configs — Rename, Share (K10; Share opens K29); server — «Add to favourites» or «Remove from favourites», «Check ping», and for a server of the user's own also Rename, Share and Delete (last, `danger-fg`: F13 «Delete server?», then the toast «Server deleted» with Undo; SM23) (K11, K12, K36; the card «Server options · app»; B-0471, B-0472); extension device — Delete → E3b. The replica's `MenuPanel` also
  sits under a field (suggestions) or a chip (its menu).

### F19 — Settings group

Replicas: `SettingsGroup({ children })`, `SettingsGroupRow({ icon, label, description, tone, value,
control, trail, state, danger, density, children })` — `density` `phone` (default), `popup` or
`desktop`; `children` is the tall row's control — and `SettingsGroupFactsRow({ facts, label, trail, state })`.

- **when:** the items of one section, titled on every platform — popup, phone and desktop: an overline
  above one block, 12 to the block; blocks sit 24 apart. The desktop settings tabs (simple and
  advanced) draw each section as one block in the tab's column (NS, NP), rows 40 (`density` `desktop`);
  the blocks stand in the desktop drawer too, see Kinds.
- **block:** a `surface` fill and no ring — one cue per container — radius 12 on the phone and in the
  popup, 8 on the desktop (`--round-card`), no shadow. Between rows a 1px `border` line, inset 12 from
  the left (the row's padding), to the right edge: rows are divided by that line, not by a gap.
- **row:** at least 48, or 56 with a second line, on the phone; at least 40, or 48, in the extension popup
  and on the desktop; padding 8 12 (4 12 in the popup and on the desktop), gap 12; icon 16, the label in row-title (Fira Sans 500 14/20); 4 under
  it a second line in body-s: the chosen value in `muted-fg`, or the description in `muted-fg` (`danger`
  for a danger note). At the right one of: a control (F3 toggler or checkbox, a segmented row — 32, 28 on
  the desktop — an F1 compact) or the trailing glyph 12 `muted-fg` ending on the row's padding, on the
  row's centre line — › a screen of its own, ⌄ expands in place, ⌃ expanded, ↗ leaves the app: the
  browser, or the system's settings (Kill switch, NM2, NM33); no chevron points left. A value does not
  stand at the right: it is the second line, and the label keeps the whole width.
- **wrap:** the label, the value and the description wrap at a word's edge and are never cut with «…»:
  each further line of the label grows the row by 20, each further line of the second one by 16, the
  padding above and below stays 8. An ellipsis belongs only to the name of a server, a provider, a device
  or an app in a list row (F7), never to settings text.
- **tall row:** a large control (theme swatches, the scale, Mimic's tiles, an expanded list of languages)
  is a taller row of the same block: padding 12, the label line 24, the control 12 under it across the
  row. Never a card of its own.
- **states:** hover `surface2`, pressed `surface3` — only on a row that navigates or acts (a toggle row
  toggles on the whole row); focus the F1 ring (`strong-muted`) inside the row (offset −2); disabled 0.4, no hover.
- **destructive:** icon and label `danger` (“Exit”), the block's last row; it opens F13.
- **stand-alone card:** only for a thing with its own content and state, never for a single setting —
  the authorisation code (E1), the subscription summary (K11), Geo files with its download (K17), a
  rule group (K16), the connection card (K22).
- **value row** (`SettingsGroupValueRow({ label, actions, control, children })`): a fact read off a
  thing (an address, a resolver), or a setting whose control takes the row's whole width. Padding 12;
  the label in label-s `muted-fg` on a 16 line, wrapping; 4 under it the value in its own role — an address
  in code-s `fg`, wrapping where it must, never cut — or 8 under it the control, 32, across the row.
  `actions` (F1 ghost icon-btns, 8 apart: show, copy, share; 32 on the phone, 28 on the desktop) stand at
  the right end of the label line, over the value: that line takes their height with the label centred
  on it, the row's top padding is 8, and the 48 hit area reaches the row's edge. The value under it takes
  the row's whole width. The
  subscription details use the same F19 blocks on the phone and in the desktop drawer: one content,
  only the container changes (Cross-platform AS10, AS12, AP10, AM12, AM14).
- **facts row** (`SettingsGroupFactsRow({ facts, label, trail, state })`): several facts of one thing that change
  together in one panel, under one entry (the hotspot's network, K37: name, password, band). Padding 12; a line per
  fact — the label in label-s `muted-fg` in a column as wide as the longest label, 16 to the value in body 14/20
  `fg` (`code` sets it in code 14/20), lines 4 apart; a value wraps in its own column and is never cut. At the
  right one › 12 `muted-fg` on the row's centre line; the whole row is one target: hover `surface2`, pressed
  `surface3`, focus the inset ring. It has no title of its own: the facts' labels name it, and `label` (the
  panel's name) is for a screen reader. A fact that is absent has no line. The card draws three facts, hover, one
  band with a long name, and the Russian row.
- **Kinds:** phone settings (Cross-platform NM1, NM2, the Routing screen NM3, NM6–NM8, Info
  IM1); the desktop settings tabs, one block per section in the tab's column (NS, NP; K13); popup
  profile and settings (Extension New E1, E4, D2, D3, D4); the desktop drawer — the
  subscription details, the link confirmation and Share (Cross-platform AS12, AP10, AS14, SS5): the
  same blocks as on the phone, one content, only the container changes. Not a block: a stand-alone
  card (E1, K11, K17, K16, K22).

### F20 — Camera view: the «Scan QR code» sheet

Replicas in `design/cross-platform/system/F20-camera.jsx`: `CameraView({ state, width, style, children })` (`state`
`scanning`, `denied` or `unavailable`; `children` is what a read led to, in the camera's place — a link
connecting, or one that failed with «Scan again» (K38) — laid out as `denied`; the square keeps its size, so the
sheet does not move), `QrScanner({ camera, message, children })` (the camera and, 8 under it, the message line),
`QrScanSheet({ back, ...scanner })` (the F6 sheet around it) and `SCAN_TITLE` («Scan QR code»). The card,
`design/ui-kit/camera.jsx`, is generated by `tool/design/cards/f20.py`.

- **when:** the phone only. One scanner for everything the phone reads (the person, 2026-11-24): a QR says what
  it is itself, so the camera is one and leads where the code leads, as a phone's system camera leads by a link.
  The top bar's QR (K1) opens the F6 sheet without × titled «Scan QR code», with `qr_scan` over the home (AM8).
  K7's QR beside Paste and the «Scan QR code» link of Send to TV and Receive from TV open it a step deeper in the
  same container, with ← and the title «Scan QR code» in the icon's place, back to where it was opened (AM34).
  No scanner on the desktop or in the extension. Rejected: the top bar only (the sheet would have to be closed
  and the glyph in the header known); a camera in each flow (three cameras for one code, and a code of the other
  flow refused).
- **view:** a square across the sheet's column (358), radius 12, a 1px `border` ring, `bg`; the camera
  image fills it. Nothing else is drawn over the image.
- **framing:** in `scanning`, the framing square, 240, centred, a 1px `accent-blue` ring, radius 12.
- **message:** 8 under the camera one body-s line, centred, always reserved (16): empty while the camera reads.
  A code that is none of the app's reads «Not a Glitch code» in `danger-fg` and the camera keeps reading (AM32);
  the line goes when an app's code is read and when the sheet closes. Reserved because the camera sees other QR
  codes in a row, and a sheet growing by 24 with each would jump under the hand. Rejected: `muted-fg` (it reads
  as a hint, not as the answer to what the camera is pointed at); an F8 toast (it leaves while the person looks
  for what is wrong); the failure in the camera's place (the camera is needed to point it at the right code).
- **read:** what is read goes through the same parsing as a link from outside, and the destination container
  replaces the sheet (one sheet at a time, F6; on the phone it is the same sheet with its title, icon and content
  changed, and the height moves, F14). The scanner is not in the ← stack. A config or a subscription — K7's
  confirmation (AM10 a subscription, AM16 one server; a raw config or several servers — step 2.1 or 2.2); a
  TV's code — Send to TV or Receive from TV with the link opened at once (AM25, DM7); a routing profile — its
  import (AM11). The scan is the person's action, so there is nothing to confirm; a link from outside still waits
  for Connect. No footer and no buttons: the scanner stores and sends nothing, each destination has its own
  button (Add, Send, Save). Rejected: «Enter manually» and Paste under the camera (a scanner opened from the top
  bar does not know what to enter).
- **in place:** what the read caused stands in the camera's place, laid out as `denied`: the TV's link
  connecting — the F1 loader, 12, «Connecting» (body `strong-muted`) and 4 under it the host from the code
  (AM33) — and its failure: the glyph 32 `muted-fg`, what happened in title, what to do in body `muted-fg` and
  24 under them the F1 secondary «Scan again», which brings the camera back — a code expired (`timer_off`,
  AM27), the TV not reached (`lan`, AM28). The sheet stays a scanner (K38).
- **states:** `denied` — no image: `qr_scan` 32 `muted-fg`, 12 under it «Camera access is off» (body,
  `strong-muted`), 24 under that the F1 secondary «Allow access», laid out as the K3 empty state.
  «Allow access» asks again; a permission refused for good opens the app's system settings from the
  same button (AM9). Opened from a form, the sheet leads ← back to the fields (AM34).
  `unavailable` — no camera, or another app holds it: the same as `denied` without the button, `qr_scan`
  32 `muted-fg` and 12 under it «Camera is unavailable» (body, `strong-muted`) (AM19). The way out is swipe,
  back and the scrim, and from a form ←.
