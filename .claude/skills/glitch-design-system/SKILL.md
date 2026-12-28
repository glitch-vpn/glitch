---
name: glitch-design-system
description: The Glitch design system as built in design/ — tokens, geometry, typography, icons, components F1–F20, containers, motion, the app's K-cards (phone, desktop, Android TV, tablet) and their exports, copy and layout rules. Load before designing, building or reviewing any Glitch UI.
---

# Glitch design system

The app's one system (Android phone, tablet and TV, Windows). The app's screens are in
`design/cross-platform/` and use the UI-kit as is; both are drawn in the design's views (`design/index.html`). The
browser extension's screens live in its own repository, on a snapshot of the UI-kit. Figma is no longer updated.

## Sources

In order of authority:

1. `design/tokens.css` and `design/ui-kit/` — the system: token blocks and keyframes in `design/tokens.css`,
   `ui-kit/registry.json` (the sections' and F cards' ids and labels), S1 palette (`palette.jsx`), S2
   typography / geometry / icons (`type.jsx` with `types`, `typeNotes` and `iconSet`, `geometry.jsx`,
   `geometry-platforms.jsx`), S3 one screen in four themes (`themes.jsx`); each F card is drawn by its file in
   `design/ui-kit/` (listed under «Components F1–F20»).
2. `design/cross-platform/system/F*.jsx` — replicas of the UI-kit components the app frames use (F1
   buttons (with the stop face), link and loader, F2 fields with `breakAtTokens` and the config editor, F3 toggler, checkbox and
   radio, F4 connect-btn (with its focus ring), F5 bottom navigation (`size`, `focus`, `labelFollowsFocus`), select-server-btn and the content warning, F6 sheet, F8
   toast, F12 drawer (`touch`), F13 dialog (`focus`), F18 menu, F19 settings group, F20 camera view with `QrScanner` and `QrScanSheet`, and the K8 ping).
   Where a replica and its card disagree, the card wins.
   The file and line of every replica, card, frame and flow step: `docs/map/design-index.md`.
3. `design/cross-platform/` — the app-only components (K-cards, listed in its `registry.json`) and the flows.
4. `design/README.md` — project overview and the one-system rules.
   `design/logo-stills.html` is the still wordmark's picker (K40), linked from the start page.

Every path in this file is relative to the repository root.

**The pages win over this digest.** If this file and a page disagree, follow the page and re-sync.

## Colour tokens

`GlitchTheme` names, four themes. Roles and layout are the same in every theme; only values change.
The page writes colours as `rgb()`; the hex below is the same value. All three pages carry identical
colour token blocks.

| token | dark | light-neutral | light-rose | light-cyan | use |
|---|---|---|---|---|---|
| `bg` | `#000000` | `#ffffff` | `#fffafa` | `#f9fcfe` | popup background, primary button, text on accent |
| `surface` | `#1c1c1c` | `#f7f7f7` | `#faf1f1` | `#eef4f6` | top-bar, cards, sheets, toasts |
| `surface2` | `#212121` | `#ececec` | `#f0e4e3` | `#dfe8eb` | icon-btn, search, hover |
| `surface3` | `#2d2d2d` | `#dedede` | `#e3d3d2` | `#cddade` | card rings, dividers |
| `border` | `#3a3a3a` | `#cfcfcf` | `#d2bfbe` | `#b7c7cc` | rings, toggler off, dog outline |
| `divider` | `#818181` | `#9a9a9a` | `#9c8686` | `#7c8e94` | handle, scroll thumb, timer bar — never text |
| `fg` | `#fefef1` | `#1c1c1c` | `#1c1212` | `#0b171b` | main text, icons |
| `strong-muted` | `#d5d5c9` | `#3d3d3d` | `#433535` | `#2e3c40` | location, secondary text, mascot label |
| `muted-fg` | `#b4b2ab` | `#616161` | `#685857` | `#4f5f65` | captions, statuses, disabled text |
| `accent-blue` | `#27c8f7` | `#1f9cea` | `#1f9cea` | `#1f9cea` | active tab, links, aberration |
| `focus` | `#d5d5c9` | `#3d3d3d` | `#433535` | `#2e3c40` | the keyboard and D-pad ring: F1's, the visor's (F4), the sheet's, drawer's, field's and menu's, the TV's; in every theme the value of `strong-muted` (`--focus: var(--strong-muted)`), a tone lighter than `fg` (the person, 2026-11-17); at the visor the `bg` band holds it (F4). Rejected `accent-blue-fg`: it merged with the idle visor's blue frame and with the blue fills |
| `accent-green` | `#54fb43` | `#36b366` | `#36b366` | `#36b366` | connected, selected card, success, aberration |
| `accent-yellow` | `#ffc43d` | `#edb935` | `#edb935` | `#c98300` | warning — ring, icon, toast edge, scale; connecting; the words of a warning are `warning-fg` |
| `warning-fg` | `#ffc43d` | `#77580b` | `#77580b` | `#825400` | warning text: a field's message, the unencrypted word, urgent subscription meta, the content warning's words; in dark `accent-yellow`'s value, in the light themes a darker shade of the same hue, 4.5:1 or more on `bg`, `surface`, `surface2`, `surface3` and `accent-bg-yellow` |
| `accent-blue-fg` | `#27c8f7` | `#0e6093` | `#0e6093` | `#0e6093` | blue text, and a blue glyph or ring that must show (link, TLS protocol, log level info, outcome direct, the nav pill's fill); dark: `accent-blue`'s value; light: 4.5:1 or more on `bg`, `surface`, `surface2`, `surface3` and every `accent-bg-*` |
| `accent-green-fg` | `#54fb43` | `#20693c` | `#20693c` | `#20693c` | green text, glyph and ring (the picked control, check, radio, ping up to 150, connected, outcome proxy); same floor as `accent-blue-fg` |
| `accent-pink-fg` | `#fa5bb0` | `#b60354` | `#b60354` | `#b60354` | pink text (outcome reject, the danger button's label); same floor |
| `warning-mark` | `#ffc43d` | `#97700d` | `#97700d` | `#97700d` | a warning's ring and lone glyph where `accent-yellow` falls under 3:1: the K8 mark, a field's warning ring, the content warning, a toast's warning edge, the power button's contour and sign while connecting (K40); light: 3:1 or more on `bg`, `surface`, `surface2`, `surface3` and `accent-bg-yellow` |
| `accent-pink` | `#f941a4` | `#c81e6f` | `#cf0360` | `#cf0360` | error, sign-out, aberration |
| `danger` | `#d12e6f` | `#b81e5a` | `#bd0052` | `#bd0052` | danger fill, ring and bar, hover, visor frame on error; the words are `danger-fg` |
| `danger-fg` | `#ff5699` | `#b81e5a` | `#b80050` | `#b80050` | danger text and glyphs: error message, high ping and n/a, log level error, urgent deadline, destructive menu item; 4.5:1 or more on `bg`, the surfaces and every `accent-bg-*` (`danger` itself is 3.5:1 on dark `surface` and under 4.5 on rose and cyan `surface3`) |
| `accent-bg-blue` | `#2c3035` | `#d1f3ff` | `#d1f3ff` | `#d1f3ff` | info fill, idle mascot |
| `accent-bg-green` | `#2e352c` | `#dbf5db` | `#dbf5db` | `#dbf5db` | success and selected-card fill, connected lens |
| `accent-bg-yellow` | `#32322d` | `#f8f3e8` | `#f8f3e8` | `#f8f3e8` | connecting mascot |
| `accent-bg-pink` | `#352c34` | `#ffe1e9` | `#ffe1e9` | `#ffe1e9` | error fill, error mascot |
| `mascot-active` | `#fefef1` | `#f7f7f7` | `#faf1f1` | `#eef4f6` | mascot active — not used in F4 |
| `mascot-inactive` | `#2d2d2d` | `#cfcfcf` | `#d2bfbe` | `#b7c7cc` | mascot inactive — not used in F4 |
| `overlay` | `rgba(8,8,8,0.5)` | `rgba(8,8,8,0.35)` | `rgba(8,8,8,0.35)` | `rgba(8,8,8,0.35)` | scrim of sheets, drawers and dialogs: darkens in every theme |
| `overlay-inv` | `rgba(60,60,60,0.25)` | `rgba(8,8,8,0.35)` | `rgba(8,8,8,0.35)` | `rgba(8,8,8,0.35)` | shadows: bottom navigation, toasts |

Theme-invariant (`:root`):

- `brand-blue` `#27c8f7`, `brand-green` `#54fb43`, `brand-pink` `#f941a4`, `brand-gold` `#ffc43d` —
  logo, visor frame, mascot loader. The toggler no longer uses them (F3: no hue); the S intro and the S1
  `brand ×4` row still list it — a page contradiction.
- The theme picker's swatches, constants: `main-dark-theme` `#2d2d2d`, `main-light-theme` `#dedede`,
  `main-rose-theme` `#e3d3d2` (Light Rose), `main-cyan-theme` `#cddade` (Light Cyan). K14's four theme
  swatches use them.

Derived variables are declared per `[data-theme]` beside the tokens, on the UI-kit, Cross-platform and
Extension New pages. They derive from tokens and are not tokens themselves. The connected mascot (F4)
takes its dog from two of them and K43's Connect button thumbnail its dog from a third; the danger button's text and the share QR code have one pair each; the
config editor's syntax colours have six (F2):

| variable | dark | light-neutral, light-rose, light-cyan | use |
|---|---|---|---|
| `--mascot-connected-fill` | `transparent` | `accent-bg-green` | F4 connected lens |
| `--mascot-connected-art` | `fg` | `accent-bg-green` | F4 connected dog |
| `--mascot-thumbnail-dog` | `divider` | `brand-blue` | the dog in K43's Connect button thumbnail: a pixel-wide stripe of the dog vanishes at 40 px, so the dark theme takes a grey `divider` (about 5:1 on `bg`) and the light themes `brand-blue`; the thumbnail's visor frame stays `accent-blue-fg` |
| `--on-danger` | `fg` | `bg` | text on a `danger` fill (F1 danger hover and pressed): light in every theme — black on red does not read in any |
| `--qr-paper` | `fg` | `bg` | the K29 QR code's backing |
| `--qr-ink` | `bg` | `fg` | the K29 QR code's modules: dark on light in every theme |
| `--syntax-section` | `accent-blue` | `#0069a5` (`rgb(0,105,165)`) | F2 editor: `[Interface]`, `[Peer]`; a YAML top-level key with no value (`proxies:`) |
| `--syntax-key` | `fg` | `fg` | F2 editor: keys |
| `--syntax-punctuation` | `muted-fg` | `muted-fg` | F2 editor: `=` `:` `,` and brackets |
| `--syntax-string` | `accent-green` | `#167930` (`rgb(22,121,48)`) | F2 editor: strings and values |
| `--syntax-number` | `accent-yellow` | `#965a00` (`rgb(150,90,0)`) | F2 editor: numbers, `true`, `false`, `null` |
| `--syntax-comment` | `muted-fg` | `muted-fg` | F2 editor: comments |

**Accent text and glyphs.** A word, glyph or ring in a blue, green or pink accent is drawn in that accent's `-fg` shade (`accent-green-fg`…), never the accent itself, which is 2.7–3.0:1 on `bg` in the light themes; yellow words, including a colour code's (ping 151–500, wg and awg, the log level warn, Connecting, «4/6» checks), are `warning-fg`, and a warning's ring and lone glyph `warning-mark`. Danger words and glyphs are `danger-fg`. `muted-fg` is held to 4.5:1 on every surface, so a caption on `surface3` reads; disabled controls (0.4) are exempt. Fills, aberration, scales and the loader stay in the accent. In dark each shade is its accent's value. K4's subscription info has no opacity: it holds 4.5:1 at full strength.

In the light themes no accent reaches 4.5:1 on `bg` (Light Neutral: `accent-blue` 3.0, `accent-green` 2.7,
`accent-yellow` 1.8), so the editor uses darker shades of the same hues, each above 5:1 on every light
`bg` and `surface`; `muted-fg` for punctuation and comments is 5.3:1. The light themes share these
values.

**Warning text** is `warning-fg`, a token of its own, never `accent-yellow`: words that warn (a field's
warning message, the unencrypted mark's word, the K10 meta and the K4 and K11 refill or expiry in the
warning tone, a nearly spent allowance's figures, a setting's warning line, the content warning's words).
In dark it is `accent-yellow`'s own value; in the light themes a darker shade of the same hue, at least
4.5:1 on `bg`, `surface`, `surface2`, `surface3` and `accent-bg-yellow` (S1; the pages give no ratios
beyond that floor). `accent-yellow` stays on the warning's ring, icon, toast edge and scale, and where
yellow is one hue of a colour code — ping, protocol, log level, connection state, checks passed. K4's
rules: the refill date is `warning-fg` at 70–100 % of the traffic used and `muted-fg` below; the expiry is
`muted-fg` from two weeks to a week out, `warning-fg` from a week to 4 days, `danger` under 4 days; the
scale of a nearly spent allowance is `accent-yellow` and its figures `warning-fg`: the fill stays an
accent, the text takes the warning's text shade.

The S1 `use` column still says «selected card» for `accent-green` and `accent-bg-green` («fill for success and a selected control (segment, chip), ✓ in rename, lens when connected»); a selected row is neutral now (Colour semantics) — a page contradiction.

**Overlay.** In the three light themes `overlay` is `rgba(8,8,8,0.35)`, deliberately not Figma's white
veil (`#ffffff59` and its neighbours): that lightens the page, and a scrim must darken, as in dark.
The system's value is canonical; Figma is no longer updated. `overlay` darkens in every theme.
`overlay-inv` is a shadow colour, not a scrim.

## Colour semantics

- **A selected row** (a list row, a table row) is neutral: a `surface3` fill — one step above its
  container's hover (`surface2` in a list on `surface`; in a table on `bg` the hover is `surface` and
  `surface2` sits too close to it in dark, so the table takes `surface3` too) — with no ring and no hue,
  and the pointer leaves it as it is (F5, `SELECTED_ROW` in `design/cross-platform/system/servers-shared.jsx`).
  The row's own checkbox, radio or trailing `check` in `accent-green` stay as they are. A row that is
  one choice of a set (`ChoiceRow`, K10 `choice`) takes no fill at all: the F3 radio alone says which is
  picked. The in-use group of the advanced table is told by its selected Automatic chip alone, with no
  panel.
- **Where green stays** — only on a control that is picked, never on a row: a segment, a filter chip, the
  Automatic chip and the chosen rule type (K16, K21 `RuleTypeChoices`) (`PICKED`: `accent-bg-green` fill, 1px `accent-green` ring, label `accent-green`;
  the unselected ones `strong-muted`), the ring of the theme swatch and of the Mimic tile in use, the
  scale's selected point, the check and radio marks, the rail's active icon, the
  Add-rule step indicator's reached bars. The selected tab — the desktop's settings and Info tabs and the
  Inspector's outcome tabs — is the segment's picked look (K13, K14, K24). The settings tab strip never cuts a label: when the labels do not fit whole (a drawer open on the simple desktop) the tabs show their icons alone, 32 square, the label as tooltip and aria-label (K13). Standard's routing toolbar wraps its mode segments under «Add rule» when both do not fit whole (K16). The chosen rule type stays the F1
  secondary's box (40, on the phone and in the desktop's rule drawer) with the picked look inside it: the ring inset, nothing outside the box, the same under the
  pointer. A selected segment of a choice that is not an outbound (mode,
  engine, domain strategy) is `accent-bg-green` with its label in `accent-green` (K14); an outbound
  choice takes its outbound's colour (K16).
- **Active navigation** — `accent-blue` pill, icon and label in `bg` (F5, F17).
- **Focus** — 2px `focus` outline (`strong-muted` in every theme), offset 2 (flush on the TV, K32), keyboard and D-pad only. A field adds the `fg` ring to it. One colour for every ring: neutral, so it stands off every accent fill and every visor state, and a tone lighter than the text it rings (the person, 2026-11-17). The visor's ring alone stands in a `bg` halo, 2 inside and 2 outside it, because the dark theme's connected dog is drawn in `fg`, a tone beside the ring, and stays `fg` (F4). On the TV the mascot's focus also plays F4's hover (K32).
- **Field tones** (F2) — a ring carries a hue only for a warning (`accent-yellow`) or an error
  (`danger`); the message under the field takes the tone's text colour (`warning-fg`, `danger`). A coloured ring for focus or a valid
  value is loud and does not read for a colour-blind eye. Default `strong-muted`, hover `fg`, focused `fg`
  plus the `focus` outline, filled — valid or not, every type — `strong-muted` (no green when
  filled). A message with no tone (the rename counter, help) is `muted-fg`. Search is a fill, never a
  resting ring: `surface2`, `surface3` under the pointer, focused adds the `fg` ring. Search has no
  warning and no error. In the replica: `FIELD_RING`, `SEARCH_LOOK`, `FOCUS_OUTLINE`; the select's box
  (K14, `SELECT_RING`) is the F2 field box with the same rings: `strong-muted` at rest and disabled, `fg`
  under the pointer and while open.
- **No hue on a toggler** (F3) — off is a `muted-fg` ring and knob on no fill, on an `fg` track with a
  `bg` knob; hover lifts it to `strong-muted`. Togglers stand stacked in the settings, so a low, mono
  one does not pull the eye off the rows.
- **Messages** (F5, F8) — a warning in the content is `accent-bg-yellow` with its ring and icon in
  `accent-yellow` and its words in `warning-fg`. A note in the content is plain body text in `muted-fg`, with no fill, ring or icon.
  A copy is confirmed by the button itself (F1 «copied», `check` in `accent-green`),
  with no toast. Every other message is an F8 toast of one of four kinds: info `accent-blue-fg` (news
  that asks for nothing), success `accent-green`, warning `accent-yellow`, error `danger-fg`.
- **Ping** (F5, K8) — `code-s`, the number in its level colour, `ms` in `muted-fg`: up to 150
  `accent-green`, up to 500 `accent-yellow`, above and `n/a` `danger`.
- **Protocol** (K8) — `code-s`, protocol in its colour, one space, transport in `muted-fg`, the colour
  by transport family: TLS-based (vless, vmess, trojan, anytls and an https proxy) `accent-blue-fg`,
  QUIC-based (hysteria, hysteria2, tuic) `accent-green-fg`, WireGuard-based (wg, awg) `warning-fg`,
  ss, ssr, mieru and the proxies without TLS (socks, http) `strong-muted`. Hysteria shows the declared
  protocol or `udp`, mieru the first binding's `tcp` or `udp`. Hysteria2 has no transport word.
  A proxy over https:// reads «https», not «http»: it is
  a proxy over TLS, takes the TLS colour and has no mark; a proxy over http:// reads «http».
- **Unencrypted server** (K8) — a socks:// or http:// proxy sends its login and every destination in the
  clear. Such a server is marked wherever its protocol is shown: the K11 list row, the K12 table row, the connection details (K5, K22), the server row in F19
  (the link confirmation, «Share» K29). https:// is not marked. The mark is a slot of its own 8 after the
  protocol line, with no separator: `warning` 12 in `accent-yellow` and 4 after it the word in body-s in
  `warning-fg` — the colours of every insecure-transport warning (the http link of F2, the http
  subscription of K11). It
  does not shrink; the server's name gives way. In the Protocol column of the advanced table (120) the
  word does not fit in every language: there stands the `warning` 12 alone, the word in its tooltip; the
  connected server shows the whole mark in the K5 details beside the table. It is not an error and not a
  block: the server is picked and connected like any other. The word «unencrypted» is a draft until the
  copywriter.
- **Provider meta** (K10) — with servers, the provider's «Payment required» or «Expired» comes first.
  Then a past end, spent traffic and an end under 4 days, all in `danger-fg`. See `areas/servers.md` for the full order.
- **Outbounds** (K16 `OUTBOUND`) — proxy `accent-green` / `accent-bg-green`, direct `accent-blue` /
  `accent-bg-blue`, reject `accent-pink` / `accent-bg-pink`. Selected segment: accent fill, text `bg`;
  unselected: accent-bg tint, text `fg`; a table writes the outcome in the accent. A named outcome — a
  server, a group or a chain — is not written in an outbound's accent: its target's name is `fg` with its
  glyph (K16, K24); the «server» segment of the selector alone takes proxy's colours.
- **Brand versus accent.** `brand-*` does not depend on the theme: logo, mascot visor frame, mascot
  loader. `accent-*` adapts to the theme: button aberration, statuses. The visor's lens is
  `accent-bg-*` (F4).
- **Shadow policy.** Only the navigation pill (`0 10px 14px 0 overlay-inv` plus its ring) and toasts
  (`0 8px 20px overlay-inv`) cast a shadow. Sheet, drawer, dialog, banner and menu have none — the ring
  is enough. The primary button's aberration and the secondary hover outline are zero-blur shadows, not
  depth. No blur anywhere — not in scrims, not in containers (blur is CPU-expensive).

## Geometry

Every padding, gap, margin, radius, control height, icon size and fixed width comes only from these
scales. Identical elements take identical values on all three pages.

**Spacing** (padding, gap, margin, offsets)

| px | token | use |
|---|---|---|
| 4 | `--spacing-2xs` | gap in a chip and a chip row, badge |
| 8 | `--spacing-xs` | icon ↔ text in a button and row, between list rows |
| 12 | `--spacing-sm` | row padding; card padding — popup and phone; gap in a card and inside a container |
| 16 | `--spacing-md` | card padding — desktop; sheet and popup padding, screen edges, dialog gap |
| 24 | `--spacing-lg` | dialog and banner padding, between groups and sections |
| 32 | `--spacing-xl` | between large blocks |
| 48 | `--spacing-2xl` | large empty states |

Off-scale values go to the nearest step: 6 → 4 or 8, 10 → 8 or 12, 14 → 12 or 16, 18 and 20 → 16 or
24, 22 → 24. Choose by context; identical elements always on one step.

**Radius** by element class

| px | class | elements |
|---|---|---|
| 4 | xs | badges, chips, checkbox, small tags |
| 8 | control | buttons, fields, search (every size), icon-btn, segment and mode items, tabs and rail items, theme switch; on the desktop also cards and F19 groups |
| 12 | card | cards and F19 groups on the phone and in the popup (8 on the desktop: `--round-card`), list rows, menus, panels inside a container |
| 16 | dialog | dialog card, desktop window frame |
| 24 | sheet | sheet top corners |
| full | pill | bottom-nav pill and its active item, toggler track and knob, dots |

The Cross-platform page's `:root` names the scale by class: `--round-xs` 4, `--round-control` 8,
`--round-card` 12, `--round-dialog` 16, `--round-sheet` 24, `--round-pill` 999px. The UI-kit and
Extension New pages declare the same `--round-*` and `--spacing-*`, and the per-platform metrics below.

**Control heights.** The phone and the popup keep 40 controls and 48 touch targets; the desktop stands
on a 32 grid.

| px | class | elements |
|---|---|---|
| 24 | inline | text buttons in a row, chips; desktop F1 compact; icon-btn inside a table row or a field |
| 32 | compact | desktop: F1 buttons, search, select, tab; phone: icon-btn, F1 compact, compact search, segments; single-line F2 fields everywhere |
| 40 | control | phone and popup: every F1 button including secondary-icon, search, select; desktop: window header, tab strip, rail item |
| 48 | header | drawer header, popup top-bar; the phone icon-btn's hit area |
| 56 | bar | navigation pill, cards with a caption, the rail's width |

**Per platform** — tokens in the pages' token block: `:root` holds the phone's and the popup's value,
and `[data-platform="desktop"]` overrides it. A desktop frame (`XpScreen` from its id: the second letter
S or P), `WinHeader`, `Rail`, `RightDrawer`, the desktop `Dialog` and `Stage platform="desktop"` open
the desktop scope, so a replica sized by a token takes the right value wherever it is drawn.

| token | phone, popup | desktop | use |
|---|---|---|---|
| `--control` | 40 | 32 | F1 primary, secondary, danger, secondary-icon; select |
| `--control-compact` | 32 | 24 | F1 compact: the CTA of a toast and of the inbox |
| `--control-pad`, `--control-pad-compact` | 16, 12 | 12, 8 | F1 side padding |
| `--icon-btn` | 32 | 28 | ghost icon-btn; `--icon-btn-hit` 48 on the phone |
| `--icon-btn-dense` | 24 | 24 | icon-btn inside a table row or a field |
| `--icon-btn-tonal` | 32 | 32 | tonal icon-btn |
| `--search`, `--search-compact` | 40, 32 | 32, 32 | F2 search |
| `--segment` | 32 | 28 | K14 segmented |
| `--round-card` | 12 | 8 | card, F19 group, select-server-btn |
| `--win-header` | — | 40 | window header |
| `--tab-strip`, `--tab` | — | 40, 32 | desktop tab strip and tab |
| `--rail`, `--rail-item` | — | 56, 40 | rail and its item |

**Rows and list items** are read off `--control`, so one replica is right on both platforms
(`LIST_ROW`, `LIST_ROW_TALL`, `LIST_GAP` in `design/cross-platform/system/settings-shared.jsx`):

| element | phone | desktop |
|---|---|---|
| list row (one line) | 48 (`--control` + 8) | 40 |
| list row with a second line | 56 (`--control` + 16) | 48 |
| gap between list rows | 8 (`--control` − 32) | 0 — a row's own padding divides them |
| F18 menu item | 48 | 32 (`2 × --control` − 32; replica only, the F18 card says 48) |
| F8 app toast | at least 48 (`--control` + 8), grows with its text | 40 |
| advanced servers table (K12) | — | server line 32, Auto line 48, group head 40 |

Flags are the app's rectangular 3:2 artwork with radius 4: 24 × 16 in the select-server-btn and a country
mark, 16 × 12 in rows. A server without a country holds the slot with the neutral `public` glyph in
`muted-fg` — 16 in the 24 slot, 12 in the 16 one.

**Icons** — 12 meta (inline beside body-s and code-s), 16 default (inside controls and rows), 24 nav
(rail, bottom navigation, phone top-bar), 32 state (empty, error). Nothing at 8, 14, 18 or 20. Power Comet's sign, 72 and 48, is the one exception (K40).

**Widths and lines**

- Fixed widths are multiples of 4: popup 360, phone 390 (device), sheet panel at most 500, desktop
  dialog 400, drawer 536.
- Frames: desktop simple 744×730, desktop advanced 1180×730 (mode chosen in Settings, «Standard /
  Advanced»), mobile 390×844, extension popup 360×600. Desktop window header 40, rail 56.
- Stroke: 1px for every ring, frame and divider. Focus: 2px `focus` ring, offset 2. Type sizes
  are not set from these scales — they are in Typography.

## Typography

Three families: Tektur, Fira Sans, JetBrains Mono. One scale for both products.

| role | font | weight | size / line | tracking, case | use |
|---|---|---|---|---|---|
| `display` | Tektur | 500 | 20/28 | — | screen title |
| `headline` | Tektur | 400 | 20/28 | — | empty-state title, large section title |
| `title` | Tektur | 400 | 16/24 | — | container title (sheet, drawer, dialog), card and top-bar title; location under the mascot |
| `label` | Tektur | 500 | 14/20 | — | buttons, tabs, a section card's title |
| `row-title` | Fira Sans | 500 | 14/20 | — | the title of a row: F19 group rows, list rows, setting rows (`T.rowTitle`) |
| `label-s` | Tektur | 500 | 12/16 | — | statuses, small segment, compact Tektur chips, active-tab label |
| `overline` | Tektur | 500 | 12/16 | +8 %, caps | section captions, table headers, chip-group captions |
| `body` | Fira Sans | 400 | 14/20 | — | default text, text in fields |
| `body-s` | Fira Sans | 400 | 12/16 | — | captions, meta, hints, help and error under a field |
| `code` | JetBrains Mono | 400 | 14/20 | +3 % | configs, links, codes, code and config fields |
| `code-s` | JetBrains Mono | 400 | 12/16 | — | ping, chips, inline values, timers |
| `micro` | Fira Sans | 500 | 10/12 | — | badges only |
| logo | `glitch-art` | — | own face | — | the logo only: popup top-bar, window header |
| mascot | JetBrains Mono | 500 | 24·D/217, line 24 | −2 %, caps | the visor label; D is the dog's width: 18.6 at 168, 24 at 217, 16.8 at 151.9 (F4) |

Rules:

- **Old sizes map to roles.** 24 → display (20/28). 22 and 20 → headline. 18 → title, or headline if it is a
  real heading. Tektur: 16 and 15 → title; 14 → label, 14 in caps → overline; 12 → label-s; 11 and
  10.5 in caps → overline. Fira Sans: 13 and 14 → body; 12 → body-s; 11 and 10 → body-s, in badges →
  micro. JetBrains Mono: 14 → code; 12, 11 and 10 → code-s.
- **Line heights only from the table.** An
  own face outside the scale belongs only to the logo and the mascot label.
- **One style per field** — placeholder and value in one style: a field never has two sizes.
  app-input, search, rename — body 14/20, Fira Sans; search is no longer in Tektur 12. config
  — code 14/20, JetBrains Mono, placeholder included: «Paste config or subscription link» is
  monospace. The message under a field is body-s, one line in the reserved 16 line; no status is
  written inside the field. A multiline config grows by 20px lines with its value; the config editor scrolls
  inside only once its container is at its maximum height. Details in F2.
- **Weights.** 400 — all default text: headline, title, body, code. 500 — interactive, status and
  the screen title: display, label, label-s, overline, row-title, micro.
  The scale has no 600.
- **Families.** Tektur stays on buttons, tabs and titles; a row's title is Fira Sans (row-title).
- **Caps** only in overline and the mascot label; emphasis by colour, not weight.
- **Minimum** 12px; 10 only for micro in badges. Text contrast 4.5:1 (WCAG 2.2); click target from
  24×24 — on the phone 48 (icon-btn 32 with a 48 hit area, buttons 40), on the desktop 28 and 32.
- **Wrapping.** Sheet, drawer and dialog titles wrap to at most 2 lines and are never truncated (budgets
  in F6, F12, F13). Server, country, device and model names — one line, ellipsis (F7). The location
  under the mascot — up to 2 lines. Message and sheet texts wrap freely. Numbers and codes are
  monospace and do not wrap. A value the user types or checks by eye (URL, link, address, rule, key)
  wraps at a token's edge and is never cut or ellipsised (F2, «Width and wrap»).
- **Separators** (S2 “Separators”). No separator glyphs in product UI: no «•», «·», «|» or « — »
  between data. Different data take different slots: ping in its own column or slot, traffic as a bar
  and its value, status as a colour or one phrase. Parts of one value differ by colour or weight, with
  a plain space or gap: «vless xhttp». A phrase is written in words: «Search by name, protocol or
  country», «Search in Favourites».

## Icons

- **GlitchIcons**, the app's own font built from the icon vectors, 122 glyphs. The pages load their
  copy, `design/assets/fonts/glitch-icons/GlitchIcons.otf`; the app ships
  `assets/fonts/glitch_icons/GlitchIcons.otf`, built from `assets/icons_src/` (`icons-sync`). Every
  icon on a page is `<glitch-icon name size>` from `design/glitch-icons.js`; in the app jsx,
  `Icon({ name, size, color })` from `design/cross-platform/base.jsx`. The name is the vector file's
  name in snake_case.
- **Sizing.** `size` is the length of the artwork's longest side, as the design measures it: a 16 icon
  is exactly 16 on its longest side. The font fits that side into part of its em box, so the glyph is
  set at `size × 240/169` — the app's `GlitchMetrics.iconEmScale`. The element's box is size × size,
  glyph centred. Icons are therefore larger than they were with Material Symbols — intended. Sizes
  only 12 / 16 / 24 / 32; the one exception is Power Comet's sign, 72 and 48 (K40: the main element of Home, as the mascot has its own size).
- **Fallback.** A name the set lacks is drawn by Material Symbols Rounded (FILL 1, at `size`) and the
  element gets `data-missing`: the gap shows on the page without breaking it. Such a name is a vector
  still to draw.
- **The set** is `GLYPHS` in `design/glitch-icons.js` (122 names, which `iconSet` in `design/ui-kit/type.jsx`, the S2
  grid, lists too); check a name in
  `GLYPHS` before using it. `star_outline` is the outline star for a server that is not a
  favourite, beside the filled `star` (K33, K36). `wifi_tethering` is the Wi-Fi hotspot's glyph: the rail's item, the
  switch row in Settings › Connection and the hotspot's block (K37). `wifi_off` is the glyph of a TV
  with no address to listen on, in the no-network card of the device link (K34: TV69, TV70).
  `power_settings_new` is the bare power sign of Power Comet, the power button look of Connect (K40), 72 on the large button and 48 on the
  medium; it took the font from 120 to 121 glyphs at 0xe056 and shifted the codepoints of the names after it by one.
  `stop` is the newest: the stop square of Home with Play's Play/Stop button (K42; Material Symbols Rounded, fill 1, cropped to 24 × 24, drawn
  at 16). It took the font from 121 to 122 glyphs at 0xe06c and shifted the names after it by one again (`support_agent` 0xe06d,
  `wifi_tethering` 0xe077, `workspace_premium` 0xe078, `zoom_out` 0xe079). The app takes it through `icons-sync` with the button.
- **Missing from the set:** nothing today. Every icon name the UI-kit, Extension New and
  Cross-platform use is in the set, and S2 no longer has a missing-icon list.


## Area files

This file is the core. Each area below is its own file in `areas/`; read the core, then only the files the task touches. Start with `areas/k-cards.md` to find which area holds a K-card or flow.

| File | Read when |
|---|---|
| `areas/components.md` | Building or reviewing a button, field, toggler, mascot, card, navigation, toast, menu, settings group or camera view |
| `areas/containers-motion.md` | Choosing or building a sheet, drawer or dialog; anything that animates |
| `areas/k-cards.md` | Finding which card, file or flow holds a component; before opening any other app area |
| `areas/add-config.md` | The add-config stepper, the empty home, scanning, links and subscription moves |
| `areas/device-link.md` | Sending a config to a TV or receiving a report, logs or connections from one |
| `areas/shell.md` | The rail, the home's status line, the phone's home layout, Reduce motion (the still wordmark and the still mascot) and Power Comet, Connect's own look (K40) |
| `areas/servers.md` | Choosing a server or a provider, the servers table, favourites, ping, Share your own server; Home with Play (K42, flow L: the Play/Stop button, the bottom bar, the server list on the page) |
| `areas/info-inspector.md` | Connection info, Logs, the Routing Inspector, sharing logs and connections |
| `areas/diagnostics.md` | Diagnostics, the support report, Settings › About › Support |
| `areas/settings.md` | Any Settings screen, a routing group, a rule, DNS, split tunnelling, the engine, About; the kill switch, first run (K44), permission screens (K45), Start automatically (K51), the window and tray (K49), the app's own traffic (K50) |
| `areas/notifications.md` | A provider's announcement, the bell, the notification centre |
| `areas/hotspot.md` | The Wi-Fi hotspot screen |
| `areas/tv.md` | Anything on the TV: focus, D-pad, the shelf, the typing overlay, the TV link, TV settings |
| `areas/tablet.md` | Anything on the tablet or an expanded window class (K36; the Routing Inspector's recording line, TB24, TB25) |

## Review rules

Rules settled in design reviews that the pages do not state as rules yet. They apply to every page
and every frame.

### Copy

- Write UI text like a settings interface, never like a chat. Do not ask the user questions in
  labels or titles; a confirmation's title is the one exception, a question with a verb (F13).
- Use the standard term for every button, label and description: «Routing mode», «Bypass VPN»,
  «Not set by provider».
- Never restate what the label, the content or the behaviour already shows. This holds for hints,
  tags, status lines, tooltips and secondary text.
- A description is at most one short line, and appears only when the control is not
  self-explanatory. A warning is a few words.
- Product copy drawn in the app's frames is English, quoted from `lib/i18n/en.i18n.json`; the
  extension's frames draw its Russian copy, as the extension's design does. The Russian rule text on
  the pages is documentation, not product copy.

### Layout

- **Nesting:** at most one container level inside a page. A section is an overline title plus
  rows. A card groups only what forms one object.
- **Collapsing:** primary sections never collapse. Only secondary detail may.
- **A setting's own controls:** a settings row holds inline only a switch, or a segmented control whose
  choice needs nothing more, while both fit the row. A setting that needs a field, a list or several
  values opens from its row into a sheet on the phone or a drawer on the desktop, as Geo files does
  (K17); its row shows the value in force. No field stands inline in a settings list (the person,
  2026-11-16, after asking more than once). A short choice whose control takes height — tiles, swatches,
  a slider (Home style, Connect button, App theme, Interface scale, Mimic to app) — opens in a sheet on a
  touch shell (the phone, the tablet), where a finger would scroll it and the list reads as an endless
  sheet — except on Settings › Interface, a page of its own with room for them, where Home style, Connect button,
  App theme and Mimic to app stand in place on every touch shell and only Interface scale keeps its sheet, since it would
  rebuild the page under the finger (the person, 2026-12-27) — and stands inline on the desktop, where one click beats opening a drawer and a mouse scrolls
  cheaply, while its tiles fit one row; a list that outgrows the row (the Connect button's looks as they
  grow) opens in a drawer there too. The input decides, not the width. A choice among many options
  (Language, a balancer's strategy) opens in a sheet on a touch shell and a drawer on the desktop alike
  (the person, 2026-12-02). A screen of a feature's own holds no inline field
  either: its values are rows, and a row opens the drawer or sheet that changes them, on the same screen
  (the Wi-Fi hotspot, K37; the person, 2026-11-16).
- **Advanced words:** advanced mode does not explain what an advanced user knows. A label names the
  thing in the field's own term, and a description is left out where the term says it.
- **Rows:** every control in one row has the same height, and everything in the row sits on one
  centre line. Phone and popup: 40 (buttons, search, selects), 32 (segmented controls, icon buttons,
  compact buttons) or 24 (chips). Desktop, on its 32 grid: 32 (buttons, search, selects, and a segmented
  control standing at the toolbar's control height: K14's settings tab strip, K24's tabs), 28 (a segmented control inside a row,
  icon buttons) or 24 (compact buttons, chips, an icon button in a table row).
- **One cue per container:** a card or group is a fill or a ring, never both — fill-only, radius 12 on
  the phone and 8 on the desktop. A list row has no ring: a hover fill, and the selected row the neutral
  `surface3` fill, unchanged under the pointer; green belongs to controls, never to a row. A desktop rail item is a fill, never a ringed card; the tab strip is K14's segmented control (32, in its one ring), the ring belonging to the strip, not to a tab.
- **Icon buttons:** ghost — no fill until hover or press, no ring, the focus ring only; every header
  action is ghost. Tonal (a plate, no ring, 32) only over content or imagery or as a single standalone
  action. A ring belongs to text buttons.
- **Type:** row titles are Fira Sans 500 14 (row-title); Tektur stays on buttons, tabs and titles. A
  section card's title is label 14; the phone's screen title is display 20/28.
- **Spacing:** use the scale only. Sections 24, a section title to its rows 12, rows 8, card
  padding 12 in the popup and on the phone and 16 on desktop, page side padding 16 on the phone and on
  desktop, where the content stands 16 from its panel's top and left on every screen (K2, `areas/shell.md`).
- **Columns:** one content column per page. Controls align to the column's edge, and nothing
  floats outside it.
- **Scroll position:** a frame shows its initial scroll position unless the step is a scrolled
  state. A scrolled frame is cut between rows, never through a control.

### Verification

- **Visual review:** review frames at 2× against the layout rules one at a time. A clean overflow
  probe says nothing about alignment.
- **Alignment probe:** in every flex row, the interactive children must have equal heights and be
  centred within ±1 px.
- **Text probe:** no clipped text in frames, and no separator glyphs in product text.
