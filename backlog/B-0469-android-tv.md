# B-0469: The app on Android TV

Domain: app-ui, platform, design
Kind: idea
Weight: gets in the way
Found: 2026-11-16, the person (a Xiaomi TV stick)
Related: B-0468

## What happens

The manifest declares no `LEANBACK_LAUNCHER` category and no TV banner, and it does not mark the touch
screen as optional, so Android TV's launcher does not list the app and Play does not offer it to a TV.
The screens are built for touch and pointer: nothing is laid out for D-pad focus, and no frame on the
pages draws a TV screen.

## What should happen

To be decided with the person and the design:
- whether TV is a target;
- which shell a TV gets (likely the phone shell at TV density, or a dedicated one);
- how focus moves through each screen with a D-pad.

Then the manifest entries, the banner, and focus order and visible focus on every screen.

## Notes

Many TV sticks run a 32-bit Android even on a 64-bit CPU, so TV depends on B-0468 too. The person's
Xiaomi TV stick can serve B-0468 as a 32-bit test device before any TV interface exists: the debug
build is installed and started over adb, and Marionette drives it by widget, not by D-pad.

## Decided, 2026-11-16

The person: TV is a target, without doubt. In their own VPN service about ten of sixty users asked for
Android TV support. It is in v1, as the milestone right after M10, ahead of B-0460 and M11 (the person). Left to decide
with the design: the shell and the focus model.

2026-11-16, the test device: a Xiaomi Mi TV Stick, Android TV 10, `leanback_only`, no touchscreen,
1280x720 at 213 dpi, 32-bit only, 1 GB of RAM.

## Card (design)
Goal: The Cross-platform pages draw the app on Android TV, built for a remote: every v1 screen a TV
user reaches, with the focus visible and moving predictably, and server and provider selection made
easy with a D-pad. The person reviews it on the pages before any code.
Out of scope: code; the manifest; anything the TV cannot do (split tunnelling by process, the Windows
service, the tray). Out too: a TV-only feature the phone lacks, unless a remote needs it.
Domains: design — `design/Cross-platform app.dc.html` and `design/cross-platform/`: a TV flow
(`flow-T.js`), TV frames (`screens-tv-*.jsx`), and new K cards for what is TV's own (the shell and
focus, server and provider selection, settings, adding a config without a keyboard). Kit components
are reused (`docs/map/design-index.md`); a variant the kit lacks goes into its kit card.
Contract: none.
Design:
- Frames at 960×540 dp, the Android TV logical size: 1920×1080 at xhdpi, and the person's stick at
  1280×720 / 213 dpi.
- A title-safe inset of 48 dp at the sides and 27 dp at top and bottom.
- Text and targets read from three metres.
- Each focusable element has a focused and an unfocused state; focus never disappears. D-pad order is
  written on each frame. Back always goes one level up, and from home it asks or leaves.
- Server and provider selection get the most attention. The design covers:
  - two panes, providers and their servers, with left and right between them;
  - Auto first;
  - long lists, a subscription of hundreds of servers, kept navigable without typing (grouping by
    country, a jump list, favourites or recent: the designer proposes);
  - ping, and pinging all;
  - refreshing a subscription;
  - the selected server and the connected one, told apart.
- Adding a config on a box with no keyboard: the designer proposes a way that keeps to CLAUDE.md's
  hard rules (no first-party endpoint, nothing phoning home). The options and their costs are written on
  the frame, since a LAN listener on the TV would be a security decision.
- The pages win where they disagree with this card; the `glitch-design-system` skill's «Review rules»
  apply.
Copy: Russian annotations on the pages. Product strings are English, drafted on the frames; the
copywriter writes the six locales when the code is built.
Flows: none yet. The person reviews the pages.
Done when:
- `python -I tool/design/design_index.py` is rerun and committed;
- each new frame renders from disk with the `tool/design/` screenshot tool and has been looked at;
- the `design-system-sync` agent's digest is not touched yet; it runs once the person approves.
Base: oss at the commit the design agent starts from.

## Design drawn, 2026-11-16

Flow T on the Cross-platform page holds:
- cards K32 (the shell and the focus language), K33 (server and provider choice), K34 (adding a config) and
  K35 (Settings and Info);
- frames TV1–TV27, among them Home in every state, the two-pane choice with a country jump rail, Ping
  all, refresh and its failure, an empty provider and the row menu.

Commits cb865cab..b9362232, by domain-dev (Sonnet), with one round of fixes from the coordinator's read.
The kit gained optional props only.

Waiting on the person's review:
- whether to ship «Receive from phone» (K34 C2): a two-minute listener on the TV with a one-time key in a
  QR, which needs a security review first;
- the TV density, ×1.25 of the desktop scope: 60 dp rows, about seven in view;
- whether the Kill switch row stays, since a TV may have no VPN settings screen to open.

Known nit: with the server's name now only in its row, TV13's status block keeps an empty line between
the timer and the traffic.

2026-11-16, checked on the stick: Android TV 10 there resolves no `android.settings.VPN_SETTINGS`
activity, so the Kill switch row cannot open the system's always-on setting. By the K35 rule, the row
is left out on TV.

Decided, 2026-11-16 (the person): «Receive from phone» (K34 C2) ships in v1. The TV milestone takes it
with its security review. It is a two-minute LAN listener with a one-time key in a QR, and a «Send to TV»
action on the phone. The TV density waits until the person has seen the pages.

## The person's review of the first draft, 2026-11-16

It looks bad: it has to be pleasant as well as usable.
1. The focus on the mascot for connect and disconnect outlines the visor, in the visor's shape, not a
   rectangle.
2. A rail that expands into labels is overkill.
3. Logs and the Inspector: the TV needs a way to get them off the box, by serving a page on the Wi-Fi or
   something like it.
4. The focus on a server or provider row hugs the text with no padding, which looks odd.
5. Home: a Change-server button is a wasted click on TV, and half the screen stands empty. Consider a
   bento of providers, or rows like a film or channel app, whose provider and group tiles open on focus.
   That is more TV-like than extra screens.
6. TV4: the provider's subscription line breaks onto two lines with room to spare.
7. TV4: the ISO country-code switcher reads as nothing.
8. Favourites: good, but the phone and desktop have none yet; add them there too. On TV, adding a
   favourite must be easy, not buried in a menu.
9. Pinging one server: good, and the phone and desktop get it in a server's options. On TV, it and the
   favourite are two icon buttons (`icon-btn`) in the server row.
10. Diagnostics, with the logs and the Inspector, can be sent to the phone or the desktop app (About's
    diagnostics included).

## Redrawn after the review, 2026-11-16

Flow T now holds K32 (the shell and the focus), K33 (Home with the provider tiles and their servers), K34 (the
device link and adding a config) and K35 (Settings, the diagnostics and Info), and frames TV1–TV33. The kit gained
F4's focus in the visor's shape and F5's focus on a navigation item; the props only the first draft used are
removed. What each review point became:
1. The mascot's focus is F1's ring following the visor's outline (F4 `focus`).
2. No rail: the F5 pill stands at the top of the main column on every page and scrolls away with a list.
3. and 10. One device link sends the diagnostics report, the logs and the connections to a phone or a desktop
   app, and brings a config from them (TV18–TV22, TV28–TV33).
4. Focus is always outside the element, two clear, with the row's or tile's own 12 of padding inside it.
5. Home is one page: the hero with the mascot at the left, the provider tiles and the open tile's servers at the
   right; a tile opens its servers on focus, and there is no Change button or separate choice screen.
6. The subscription's facts are one line of slots under the open tile's name.
7. The ISO codes are replaced by a column of flags and country names beside the servers.
8. and 9. A server row carries two icon buttons, favourite and ping; Favourites is a tile on the shelf.

### The device link: security notes, for the review before code

- The TV listens only while the link screen is open and only after the user opened it: a random port, bound to
  the TV's Wi-Fi or Ethernet address (not 0.0.0.0, not the tunnel's interface), for two minutes, one
  connection, one transfer, then closed. Nothing listens in the background.
- No first-party endpoint, no relay, no cloud queue. No mDNS announcement: it would tell the whole network that
  the TV runs a VPN client. A computer types the address shown on the TV instead.
- The QR carries the address, the port and a one-time 256-bit key; the channel is encrypted and authenticated
  with it (an AEAD channel such as Noise NNpsk0), so a peer without the key gets nothing and can send nothing.
  A computer, which cannot read the QR, types an 8-character code (about 40 bits) that goes through a PAKE
  (CPace or SPAKE2): it cannot be guessed offline, and three wrong tries close the listener. The key and the
  code live in memory only.
- The protocol has two messages, a config and a report, and no commands. An incoming config is capped (1 MB),
  goes through the same parsers as a paste, and is shown at step 2.2 before anything is stored. What leaves is
  already sanitised: the K28 report (no keys, UUIDs, subscription address or HWID), and logs and connections
  after RecordRedactor and Hide app names (K31). The receiving app stores or shares it only on Save or Share.
- Open risk: with a tunnel up on the phone or the TV, LAN traffic may be routed into the tunnel and the link
  would not connect. The private ranges have to stay out of the tunnel, at least while a link is open; that is
  core behaviour and belongs with B-0473.

### What the phone and the desktop will need (not drawn yet)

- A favourite mark on a server row and a Favourites group in server selection (B-0471); Ping in a server's
  options (B-0472).
- Send to TV in the add-config flow and Receive from TV: on the phone the F20 camera reads the TV's code; on the
  desktop two fields, the address and the code. A received report opens in K28's Save and Share, received logs
  in K31's preview (B-0473).

## The person's second review, 2026-11-16

The redesign is approved: «в остальном — супер круто вышло». Two points went to the designer:
1. TV32 (Logs): it is not clear how to leave the screen. Every sub-screen needs a visible way out that a
   remote reaches.
2. Home with five or more subscriptions: draw how the tile shelf looks and behaves.
Still open: the density (×1.25 drawn), an outline star for a server that is not a favourite, and the
drafted strings.

2026-11-16, the second review's two points are drawn (designer):
- every screen below a page has a back button in its top bar, named for the page it returns to (K32);
- Home with ten subscriptions is one sliding shelf of full-size tiles, with a peek at the edge and a
  scroll bar, ordered by last use, and a long name written whole in the head (TV34, TV35, K33).
New frames TV34–TV39: the Inspector, the diagnostics steps 1 and 2, and the DNS server choice.

Decided, 2026-11-16 (the person):
- the TV density is ×1.25;
- an outline star goes into the icon font for a server that is not a favourite;
- the person read the drafted strings and found them fine, and they are checked against the copy rules
  next.

2026-11-16, the copywriter checked flows T and B against the copy rules. The fixes went to the designer:
descriptions that restated their labels were cut, the instructions shortened, the TV placeholder no longer
says Paste, «Code expired», the TV28 button reads «Send», the refresh failure uses `subscription.updateFailed`,
and the section is «Announcements», as the person approved in M9. Terms the copywriter proposes for
`docs/map/copy.md`, to settle when the strings are written:
- Receive from phone or computer / Получить с телефона или компьютера
- Send to phone or computer / Отправить на телефон или компьютер
- Send to TV / Отправить на ТВ, and Receive from TV / Получить с ТВ
- Code / Код, Address / Адрес, New code / Новый код
- Closes in … / Закроется через …, Code expired / Код истёк, Sent to … / Отправлено на …
- Favourites / Избранное, Add to favourites / Добавить в избранное, Remove from favourites / Убрать из избранного
- the back label «Добавление»
The button's error state reading RETRY on the pages but ERROR in the app is B-0479.

2026-11-16, the third round (designer, 5a4f5081..6c692d24):
- the copywriter's wording is on the frames, and «Announcements» is used throughout;
- the logo is centred and the navigation pill stands under it on the mascot's axis, with one label at a
  time (F5 `labelFollowsFocus`). The lead is 244 and the mascot D 128, which gains one server row on Home
  at rest;
- the outline star marks a server that is not a favourite;
- each Home state's caption says how it is entered and left;
- in the list, the shelf folds into a strip of tile names, and Back or ↑ unfolds it. The Back chain is
  written on K32.
The tablet keeps its pill in the band, beside Add, QR and the bell (K36).

The person's review, 2026-11-16, server choice on TV, queued for a fresh designer after the pill round:
1. Auto across the whole provider is gone. The list offers Auto only within the chosen country.
   Provider-wide Auto comes back, beside the per-country one if that stays.
2. While focus is on the servers, the countries column collapses to its flags, giving the server rows
   the width.

2026-11-16, the two server-choice points are drawn (designer, a small round of 7 min):
- the provider's Auto is pinned under the head across the full width, captioned «Least ping across
  <provider>»; the per-country Auto is not kept;
- with the D-pad in the servers, the countries column folds to flags (148 → 40), the country in view keeps
  its fill, and ← unfolds it.
The tablet takes the pinned Auto, and its column never folds (K33, TB3).

## Card (code, slice 1: platform)
Goal: The app knows it runs on Android TV, and Android TV lists and launches it.
Out of scope: the TV shell's UI (the next slice) and the tablet (B-0478).
Domains: platform.
- The manifest declares `android.intent.category.LEANBACK_LAUNCHER` on the launcher activity and a TV
  banner (320×180, from the design's art). It marks `android.hardware.touchscreen` and
  `android.software.leanback` as not required, so phones and TVs install the same APK. The launcher
  disguise's aliases keep working.
- The app learns it is on a TV from `UiModeManager` (`UI_MODE_TYPE_TELEVISION`) or the leanback feature,
  over `MainActivity`'s channel, and exposes it to Dart as a provider the shell reads.
Contract: a provider saying the device is a TV, named for the domain.
Design: K32 (the TV stage). The banner is drawn from `design/glitch-art.js` and the mascot.
Copy: none.
Flows: AF-02 on the TV stick: the app appears in the TV launcher's row and opens from it.
Done when:
- `flutter analyze` is clean, and the platform tests that `tool/areas.dart` names pass;
- a debug build installed on the stick (`26919800005961273`) shows in the launcher and starts from it;
- `pm dump` shows the leanback category, and the provider reads true on the stick and false on the phone.
Base: oss at e147678a.

## Card (code, slice 2: the TV shell and Home)
Goal: On Android TV the app opens in a TV shell built for a remote, and Home chooses a server and connects,
as flow T draws it (TV1–TV17, TV34, TV35).
Out of scope: TV Settings, Info, Logs, adding a config and the device link (later slices); the tablet
(B-0478); phone and desktop favourites (B-0471's UI on them).
Domains: app-ui.
- A `ShellMode` for TV, chosen when `isTelevisionProvider` is true.
- The lead column: the centred logo, the compact pill (F5 `compact`, one label at a time) and the mascot
  with its visor-shaped focus (F4 `focus`).
- The main column: the provider shelf (tiles, peek, scroll bar, last-use order), the open tile's head
  (Update, Ping all, the facts on one line), the provider's Auto pinned across the width, the countries
  column that folds to flags while focus is on the servers, and the server list whose rows carry ★
  (`toggleServerFavourite`) and ping as icon-buttons. The shelf folds into a strip while focus is in the
  list.
- D-pad focus throughout, as K32 and K33 write it, with the Back chain: list → shelf → mascot → the exit
  dialog (TV7). The status states TV1–TV6.
Contract: `isTelevisionProvider` (7d9f4f86); `favouriteServersProvider`, `isFavouriteServerProvider(id)`
and `ConfigRepository.toggleServerFavourite(id)` (1a1dc183).
Design: K32, K33 and the frames above, at 960×540 dp with the TV insets; the `glitch-design-system`
skill's flow T section (e147678a). The pages win.
Copy: in, 53e8294f (`home.exit.*`, `serverSelection.favourites`, `serverSelection.update`, and the rest).
Flows: on the TV stick, the new shell opens, connects through a server and walks the Back chain.
Done when:
- goldens of the TV shell at 960×540 in the four themes for TV1, TV4, TV8, TV9, TV12 and TV35;
- widget tests of the D-pad focus order and the Back chain;
- `flutter analyze` is clean and the tests `tool/areas.dart` names pass;
- a walk on the stick through scrcpy.
Base: oss at the commit the agent starts from.

## Slice 2 built, 2026-11-16

A domain-dev built it in six commits: the television shell mode at ×1.25, remote focus on the kit's
controls with the visor ring on the mascot, the TV Home with the navigation pill, the shelf, the head,
the list and the countries column, one-server ping, and the mascot holding focus while the tunnel comes
up or down. Goldens of TV1, TV4, TV8, TV9, TV12 and TV35 in four themes; widget tests of the focus order
and the Back chain. Walked on the stick by D-pad (`adb shell input keyevent`) and looked at through
Marionette's screenshots, which show the focus rings: the shell, adding a server by an import link, the
moves, ★ on and off, one-server ping, connect, disconnect, and Back to the exit dialog. Not walked on the
stick: the countries column, Update, Ping all and many providers. In review before the merge.

What the next slices need, found on the stick:
- Arrow keys move focus only on the TV Home: Flutter's Android shortcuts have no arrow traversal, so the
  add-config drawer, Settings and Info move by Tab alone. The TV shell needs one `Shortcuts` layer that
  maps the arrows to `DirectionalFocusIntent` for every screen under it, before the Settings, Info and
  add-config slices.
- Info, Settings and add-config show their desktop bodies on TV until their slices land.
- Text typed through `adb shell input text` loses the field's input connection after the first newline,
  so a multi-line config cannot be typed on the stick; the add-config slice takes configs by an import
  link, the clipboard or the device link (B-0473).

## Cost

- Slice 2, domain-dev (Sonnet, its usual effort): about 699k tokens of context at its close, 413 tool
  calls, 71 minutes; one run for the shell, Home, server choice, goldens and the walk, which the task
  skill now splits by screen.

## Review of slice 2, 2026-11-16

A domain-reviewer (Opus) probed each finding with a test against the branch.

Blocking:
1. A focused row is not scrolled into view: rows the lazy list built below the viewport take the focus
   off screen, Favourites cannot scroll at all, and the countries column never scrolls.
2. ↓ or OK within 300 ms of reaching a tile enters the previous tile's list (`_listEntry` reads the
   settled list, not the tile the D-pad is on).
3. With one server, Home opens on an empty Favourites tile: the Auto tile is built only for more than
   one server, while B-0483 selects Auto as soon as one exists.

Should fix:
- the list re-sorts by ping on every build, so the focused row moves;
- the Auto tile's «N servers left out» line cannot be reached;
- an empty Favourites draws nothing (`serverSelection.noFavourites` is now on oss);
- Ping all on Favourites pings whole providers;
- choosing Settings or Info from the pill leaves no focus;
- the ring's static helpers still assume a 2-wide ring on TV;
- the visor ring is rebuilt on every focus arrival;
- bare numbers in build;
- `TvFocusRing` duplicates `GlitchFocusRing`;
- the shell test repeats the harness's helpers;
- the tests miss findings 1–4.

Nits:
- the semantics label is read twice;
- six copies of one `Focus` wrapper;
- an import cycle between the TV shell and the TV Home;
- the TV goldens render as Windows;
- names: `sub`, `ink`, `g`, `c`, `_desktop`;
- ⏩ and ⏪ are not mapped.

## The person's review on the stick, 2026-11-16

- The focus on the visor while the VPN is off does not read as focus; a user turning the TV app on for
  the first time will not see where they are. The likely cause is in the drawing: in the idle state the
  visor frame is `brand-blue` and the focus ring is `accent-blue-fg`, blue on blue, while the connected
  state's green frame sets the same ring off. Goes to a designer round on K32's mascot focus, every state.

Decided with the person, 2026-11-16: the focus ring takes `fg` everywhere, not `accent-blue-fg`, on every
platform: one rule that sets the ring off from every accent fill and from all four visor states, as
Windows draws its own focus in black and white. On TV the mascot's focus also takes the hover's
behaviour (the frame's colour cycle, the label's glitch), since a remote has no hover. The design system
carries the change (a `focus` token in the kit), then `tokens-sync`, then the code in slice 2's ring run.

## Slice 2, first fix run, 2026-11-16

A fresh domain-dev fixed the three blocking findings and the behaviour ones on the branch, each with a test
that failed first:
- the focused row stays on screen in the list, Favourites and the countries;
- ↓ and OK enter the tile the D-pad is on at any speed;
- Home opens on Auto from the first server, and the Auto tile shows for one server;
- the list keeps its order under the focus;
- the left-out line is reachable;
- «No favourites» and the plural balancing line;
- Ping all on Favourites pings the favourites;
- the pill hands the focus to the page it opens;
- a tile is read once;
- ⏩ and ⏪ step the countries.

The second run takes the rings (on the `focus` token once the design has it), the visor, bare numbers,
the test helpers and the nits.

- Cost: domain-dev (Sonnet), about 219k tokens, 92 tool calls, 20 minutes.

## Slice 2 merged, 2026-11-17

Merged into oss through ae6ac9f3 with the focus token, one focus ring for every surface, the visor's
hover on the TV's focus and under a pointer, named sizes, shared test helpers and the review's nits; the
whole suite passed after the merge (the goldens the merges overlapped redrawn and measured). Next: qa on
the stick for slice 2, then the next slices, one screen per run.

- Cost of the second fix run: domain-dev (Sonnet), about 259k tokens, 144 tool calls, 27 minutes, then
  about 298k, 40 calls, 18 minutes for the lead gap, the style points and the desktop hover.

## Card (code, slice 3: arrows on every screen)
Goal: on the TV the D-pad's arrows move the focus on every screen under the TV shell (Settings, Info,
the add-config drawer, dialogs, sheets), in the direction pressed, and OK and Back act as on Home.
Out of scope: the TV layouts of Settings, Info, Logs and add-config (their own slices); Home, whose
own key handling stays.
Domains: app-ui (one `Shortcuts`/`Actions` layer in the TV shell mapping the arrows to
`DirectionalFocusIntent`, OK to activate, under which every route the shell pushes lives).
Contract: none.
Design: K32's focus rules; the focus ring on the `focus` token.
Copy: none.
Flows: on the stick, from Home to Settings, Info and the add-config drawer and back, by arrows alone.
Done when: widget tests that arrows reach every control of the desktop Settings, Info and add-config
bodies shown on TV, and that Home's own handling is unchanged; `flutter analyze` clean; the tests
`tool/areas.dart` names pass.
Base: oss at 3df5125d.

## Slice 3 merged, 2026-11-17

4f9adb8b: `TvKeyMap` above the navigator maps the arrows to directional focus and OK to activate on the
TV, so every route, drawer, sheet and dialog takes the remote; a text field gives up ↑ and ↓ and keeps ←
and → for its caret. On Flutter 3.44 the platform already maps the arrows on Android, so Settings and Info
traversed without it in tests; the layer is what lets the D-pad leave a text field, which is where the
stick stuck. Found for the Info slice: `info_toolbar.dart`'s row overflows by 183 px in the TV main
column. A multi-line field on TV gives ↑ and ↓ to the focus, not the caret.

- Cost: fullstack (Sonnet), about 240k tokens, 99 tool calls, 24 minutes.

## Card (code, slice 4: Settings on the TV)
Goal: Settings on the TV as K35 draws it: the sections in the lead under the navigation, each section's
rows in the main column for the remote; Interface with Language (its own screen) and App theme;
Routing; Announcements; About with the licences; the DNS server screen.
Out of scope: diagnostics (TV28, TV37, TV38, with the device link B-0473), Info, Logs and the Inspector
(TV31, TV32, TV36, their own slice), the proxy modes (TV42, TV43, with B-0030).
Domains: app-ui (a TV Settings page in the TV shell's main column, sections in the lead, the sub-screens
under Settings with Back to their row; the existing settings controllers and providers, unchanged).
Contract: none; the settings providers as they are.
Design: K35 and TV23, TV24, TV25, TV26, TV27, TV39, TV40, TV41 at 960×540 with the TV insets; the
`glitch-design-system` skill's flow T step 5; the pages win.
Copy: in (53e8294f and the licences' keys); a string the frames draw and the locales lack is named in
the report, not invented.
Flows: on the stick, the pill to Settings, every section and sub-screen by arrows, Back to the pill.
Done when: goldens of the eight frames in the four themes; widget tests of the D-pad order and the Back
chain per K35; `flutter analyze` clean; the tests `tool/areas.dart` names pass; the style-reviewer run.
Base: oss at c3022097.

## Slice 2 walked on the stick, 2026-11-17

qa, build 4acc85fc, debug, armeabi-v7a. Passed:
- the first screen with the focus on the mascot: the `fg` ring reads with the VPN off, the frame cycles
  and the label glitches once;
- the pill, the shelf, the head and the list moves, fast keys included;
- ★ on and off, and «Нет избранного»;
- one-server ping and Ping all;
- connect and disconnect with the focus on the mascot;
- the Back chain to the exit dialog;
- IPv6 through the awg exit (refused in 0.04 s; TV Bro loads wikipedia and example.com).

Not walked, with one server on the stick: a long list, the countries, and ⏩/⏪.

Found:
- OK on Settings or Info in the pill left the focus on the pill against K32's «OK or ↓ — to the page»;
- ★ off on the last favourite sent the focus to the mascot;
- one cold-start frame drew an empty Favourites before the selection; these three went to slice 4.
- **Connected, the dark theme's white mascot swallows the `fg` ring**: only the frame's cycle shows the
  focus. A design round on the visor ring.
- Memory, debug build (JIT): 279 MB PSS in the foreground, 193 MB of 1 GB left. A release build is
  measured before the TV milestone closes.

## Slice 4 built, 2026-11-17

c61c927b..2ba025dd (unmerged): Settings on the TV as sections in the lead and rows for the remote (TV23,
TV25–TV27), Language and the DNS server as screens under it (TV24, TV39), the licences in About (TV40,
TV41), 32 goldens; OK/↓ in the pill enters the page; the last favourite unmarked keeps the focus on the
Favourites tile; Home draws no tile until the groups arrive. Connection is left out until the proxy modes
(B-0030); Collect diagnostics opens the desktop wizard until the diagnostics slice. In review; three
strings with the copywriter.

- Cost: domain-dev (Sonnet), about 609k tokens, 201 tool calls, 106 minutes: eight frames and three
  extra fixes in one run, still too much for one run.

## Review of slice 4, 2026-11-17

A domain-reviewer (Opus) measured the branch by probes and mutations.

Blocking:
- two OKs on the DNS screen pop twice and remove the root route.

Should fix:
- a screen's ↑/↓ walk by geometry and skip rows in the lazy licences list;
- no test presses ←/→ on the theme and routing-mode rows;
- the focus fill fades from transparent and flashes grey in the light themes;
- the kit's settings group, sliver, divided row and block fill are copied for the TV;
- the theme-to-palette mapping exists three times;
- TV25 lacks its label and the apps count (strings now on oss, 1fcaa32a), and TV40 lacks the bottom fade.

Nits:
- the main column stays empty if the groups stream fails at a cold start;
- theme steps are not serialised;
- the band swallows →;
- `shelfFade` is named for a shelf.

Decided by the coordinator, 2026-11-17: on the TV a focus fill changes at once, as Home's tiles, rows
and the pill already do; a remote steps faster than a 200 ms fade, so the fill would lag behind the
focus.

For the design: a change of routing mode, the ads switch or the DNS server while connected shows K16's
toast with «Reconnect», which a remote cannot reach (K33 already says a toast is unreachable on a TV,
and K35 draws nothing for this).

## Slice 4 merged, 2026-11-17

Merged into oss through c7710702 after two fix runs:
- the DNS double pop;
- a screen's ↑/↓ in tree order;
- ←/→ tested and serialised;
- TV focus fills change at once;
- the strings, the bottom fade and the failure state;
- the kit's settings group and sliver unclipped for the TV instead of copies, and one theme-to-palette
  mapping on `ThemeVariant`;
- `GlitchSurface` fades a transparent calm from the target's hue;
- Retry on Home's failure card is a stop.

The whole suite passed after the merge (5314). For the next stick walk: whether a remote reaches Retry on
the Routing section's failure card (`tv_routing_section.dart:41`).

- Cost: fix run A, domain-dev (Sonnet), about 233k tokens, 124 tool calls, 32 minutes; fix run B,
  about 139k, 50 calls, 12 minutes; review (Opus, high) about 409k, 99 calls, 22 minutes.

## Seen on the stick during B-0246's walk, 2026-11-17

- The Info page overflows at 1280x720: the status row by 84 px (14 disconnected) and the Logs toolbar by
  224 px, more than the 183 px slice 3 measured. For the Info slice.
- Marionette's tap on the pill's «Инфо» does nothing, while a tap on a `GlitchSurface` lands: check a
  mouse click on the pill (an air mouse is a TV's pointer) in the Info slice's walk.

## Card (code, slice 5: Info and Logs on the TV)
Goal: Info on the TV as K35 draws it: TV31, the Logs and Routing Inspector rows in the lead under the
navigation and K22's connection card in the main column; TV32, the Logs screen with the level above K23's
rows, read with the remote.
Out of scope: the Routing Inspector screen (TV36, the next run; its lead row is drawn now and opens it
then); «Send» on Logs and the Inspector (the device link, B-0473): no Send until it has somewhere to go;
search, which a TV does not show.
Domains: app-ui. The TV shell's Info page in place of the shared Info page, which overflows on the TV
(`info_toolbar.dart`, 183–224 px at 1280x720); a Logs screen under Info through `pushTvScreen`.
Contract: none; the connection-info and logs providers as they are.
Design: TV31 and TV32 (`design/cross-platform/screens-tv-settings.jsx`; `TvInfoLinks` in `kit-tv.jsx`),
K35 and K32's back band. TV31: `TvPage` with the two F19 link rows («Logs» `receipt_long`, «Routing
Inspector» `route`) in the lead as Settings keeps its sections (`tv_settings_sections.dart`,
`tv_settings_rows.dart`), `ConnectionSummaryCard` in main. TV32: `TvScreen` back «Info», title «Logs»;
«Log level» (label, `muted-fg`) and the level segment in a row, gap 12; the table head and K23's rows at
32 high in code-s ×1.25 (15 dp); `TvMoreBelow` at the foot. The page opens with the focus on «Logs»; on
TV32 the focus starts on the level, ↑ from it goes to the band's «Info». The pages win where they disagree.
Copy: none expected; the strings exist. A builder that needs one stops and says so.
Flows: on the stick, the pill to Info, «Logs» by OK, the level by ←/→, the rows by ↓, Back to Info and to
the pill.
Done when: goldens of TV31 and TV32 in the four themes; widget tests of the D-pad order and the Back
chain; `flutter analyze` clean; the tests `tool/areas.dart` names pass; the style-reviewer run.
Base: oss at 9d4a1c51.

## Decided, 2026-11-17

- The person: the focus ring is `strong-muted`, lighter than `fg`, in every theme and on every shell; the
  `--focus` token changes, and the mascot's ring keeps its `bg` band.
- The person: on the TV, K16's toast takes the focus on «Reconnect» when it appears and stays until OK or
  Back; Back returns the focus to the row that raised it.
- The coordinator, from slice 5's build: the TV's Info rows use the phone's glyphs for Logs and the
  Routing Inspector (one role, one glyph), and TV32's log table drops the Component column, which left
  about 9 px for the message at 960x540.

## Card (code: the focus ring in strong-muted)
Goal: Every focus ring, on every shell, draws in `strong-muted` as the pages now say (e2451495); the
mascot's ring keeps its `bg` band and its connected art stays `fg`.
Out of scope: anything else in the theme.
Domains: app-ui (the theme's `focus` token, `VisorFocusRing`'s art colour, the goldens with a ring).
Contract: none.
Design: `--focus: var(--strong-muted)` in all four themes; F4 and K32 in the digest (e4109438).
Copy: none.
Flows: none; goldens.
Done when: `GlitchColors.focus` reads the design's token as the `tokens-sync` skill carries it, with its
comment saying what it is; the visor's connected art is `fg`; `docs/code-style.md`'s line on the
mascot's ring says the art stays `fg`; every golden the change moves is redrawn and read (the `goldens`
skill), in the themes its file draws; `flutter analyze` clean; the whole suite passes.
Base: oss at e4109438.

## Slice 5 merged, 2026-11-17

1f0e3f19: Info on the TV is TV31 (the Logs and Routing Inspector rows in the lead, K22's card in main) and
TV32 (Logs under Info, the level as one focus stop, K23's rows at 32); `logs_view.dart`'s pieces are
shared rather than copied. The arrows test that walked the shared page's tabs on the TV encoded the old
page and was rewritten at the merge (97bcb5a8): the merge ran the slice's areas, not the whole suite,
which then caught it. The whole suite passed after the next merge (5364, 1 skipped).

Left for the next run, from the pages since (a32c7dda): TV32's table across the safe area with no
Component column; the Routing Inspector row opens TV36; TV44's toast.

- Cost: fullstack (Sonnet), about 328k tokens, 80 tool calls, 20 minutes; the TV design round after it,
  designer (Opus), about 319k, 105 calls, 12 minutes; the focus round, about 286k, 80 calls, 11 minutes.

## Card (code, slice 6: Logs across the screen and the Routing Inspector on the TV)
Goal: TV32 as the pages now draw it, and TV36: the Routing Inspector under Info, read with the remote.
Out of scope: «Send» (B-0473); TV44's toast (its own run); search, which a TV does not show.
Domains: app-ui. `tv_logs_screen.dart` takes TV32's table across the safe area with no Component column;
a `tv_inspector_screen.dart` beside it, opened from TV31's Routing Inspector row.
Contract: none; the inspector's providers as they are (`inspector_view.dart`, `inspector_rows.dart`).
Design: TV32 and TV36 (`design/cross-platform/screens-tv-settings.jsx`), K35, K24, digest e4109438 (K35
Info and Logs). TV32: the table spans the safe area as the band does; Time 88, Level 56, Message the
rest; no Component column. TV36: `TvScreen` back «Info», title «Routing Inspector»; K24's outcome tabs
(All | direct | proxy | reject) in the level's place, the screen opening with the focus on the tab in
force; K24's rows of an Xray-Core session with no Rule column; the inspector works while the screen is
open and stops when it is left, as on the other shells; `TvMoreBelow` at the foot. The pages win.
Copy: none expected; a builder that needs a string stops.
Flows: on the stick, Info › Routing Inspector by OK, the tabs by ←/→, the rows by ↓, Back to Info; Logs
read across the screen.
Done when: goldens of TV32 and TV36 in the four themes; widget tests of the D-pad order, the tabs and the
Back chain, and that leaving TV36 stops the inspector; `flutter analyze` clean; the tests
`tool/areas.dart` names pass; the style-reviewer run.
Base: oss at d2bcbc8b.

## Slice 6 merged, 2026-11-17

5593cf9f: TV32's table across the safe area without the Component column; TV36, the Routing Inspector
under Info, its outcome tabs one focus stop stepped by ←/→, the inspector on while the screen is open
and off when it is left or the app goes to the background; one `InspectorTable` body shared by the
shells. 872 tests over the slice's areas, the goldens and the TV arrows passed.

- Cost: fullstack (Sonnet), about 294k tokens, 64 tool calls, 10 minutes over two rounds.

## Card (code, slice 7: the Reconnect toast on the TV)
Goal: On the TV, K16's toast «Applies on next connection» takes the focus on «Reconnect» at once and
stays until OK reconnects or Back dismisses it; the focus then returns to the row that raised it (TV44).
Out of scope: the toast on the phone and the desktop, which stay as they are.
Domains: app-ui (F8's `remote` toast and a TV toast layer; the routing-mode, ads and DNS rows that raise
it, `lib/features/settings/presentation/routing_changes.dart`).
Contract: none.
Design: TV44 (`design/cross-platform/screens-tv-settings.jsx`), F8 `remote` (`design/ui-kit/
notification-components.jsx`, `system.jsx` `Toast({ remote })`), K35's toast rule and `TvToastLayer` /
`TV_TOAST_BOX` in `kit-tv.jsx`; the digest e4109438 (F8 «TV toast», K35 «toast with an action»). The
desktop's one-line toast with its action in focus (the F1 ring), no × and no timer bar, padding 0 12;
at the foot of the safe area on the main column's left edge, under the section's rows; no scrim; the
arrows do not leave it. The pages win.
Copy: none; the strings exist.
Flows: on the stick, connected: Settings › Routing, change the routing mode, the ads switch and the DNS
server; each raises the toast with the focus on «Reconnect»; OK reconnects, Back dismisses; the focus is
back on the row each time.
Done when: goldens of TV44 in the four themes; widget tests: the focus lands on «Reconnect», the arrows
stay, OK reconnects, Back dismisses without reconnecting, the focus returns to the raising row, no timer
ends it; `flutter analyze` clean; the tests `tool/areas.dart` names pass, `tv_arrows_test.dart` too; the
style-reviewer run.
Base: oss at 5593cf9f.

## Slice 7 merged, 2026-11-17

8f0dabe0: on the TV a toast with an action is F8's `remote` toast (`GlitchToast.remote`): the focus on its
action at once, the arrows held, no × and no timer, at the foot of the safe area on the main column's
edge; OK runs the action, Back closes it without popping the route under it (`GlitchToastHost`, above
`MaterialApp`, answers Back first), and the focus returns to the row that raised it. Undo on the TV is a
remote toast too, by the same rule. 1992 tests over the areas, the goldens and the TV arrows passed.
Real Back on the stick is walked next; the binding's `handlePopRoute` is what the tests drive.

For `docs/code-style.md`, when the next TV overlay comes: the Back observer above `MaterialApp` and the
non-focusable `Focus` that holds the arrows.

- Cost: fullstack (Sonnet), about 206k tokens, 64 tool calls, 14 minutes.

## Slices 5–7 walked on the stick, 2026-11-17

qa, build 8f0dabe0 (debug, armeabi-v7a), remote keys only. Passed: Info with the focus on «Логи», Logs
(the level by ←/→, the rows by ↓, across the screen with no Component column, no overflow), the Routing
Inspector (the tabs by ←/→ filter the rows; reopened empty after it was closed), the Back chain; the
Reconnect toast from the routing mode, the ads switch and the DNS server: the ring on «Переподключить»,
the arrows held, OK reconnects (the VPN network id moves on), Back closes it without reconnecting or
leaving the screen, the focus back on the row each time, still up after a minute. The pill takes OK to
change page; → alone moves the ring.

Found:
1. The ring of a focused log or inspector row is painted over by the next row, so it looks open at its
   foot, and on Logs it stands about 67 px tall round a 26 px fill. The same overpaint cuts the split
   tunnelling row's ring on Settings › Routing.
2. OK on Settings › Routing › Split tunnelling does nothing with «Мои серверы» as the only group:
   `TvRoutingSection._openSplitTunneling` opens nothing when `groupById(projection.defaultGroupId)` is
   null.
3. In Russian the toast's message is cut («Применится при следующем подкл…») beside «Переподключить» at
   1280x720: for the design.
4. On a mihomo session the Inspector's head gains the Rule column when the first rows arrive, moving its
   columns.

- Cost: qa (Opus, medium), about 199k tokens, 146 tool calls, 24 minutes.

## Card (code, slice 8: the TV's row rings and split tunnelling)
Goal: A focused row's ring on the TV is whole and hugs its row, on Logs, the Inspector and the settings
blocks; OK on Split tunnelling opens it whatever group the session uses.
Out of scope: the toast's width (waits on the design), the Inspector's Rule column timing.
Domains: app-ui.
Contract: none.
Design: K32's ring (2 clear, 3 wide on the TV, outside the row, never cut by a neighbour), K23 and K24
rows at 32, F19 on the TV (the digest e4109438).
Copy: none.
Flows: on the stick, ↓ through Logs and Inspector rows and Settings › Routing's rows: every ring whole;
OK on Split tunnelling with «Мои серверы» opens it.
Done when: goldens of a focused row mid-list on Logs, the Inspector and a settings block, read; a widget
test that OK on Split tunnelling with own servers only opens it; `flutter analyze` clean; the tests
`tool/areas.dart` names pass, `tv_arrows_test.dart` too; the style-reviewer run.
Base: oss at 35fa2579.

## Slice 8 merged, 2026-11-17

4631397c: `TvFocusFrame` draws its ring in the overlay (`GlitchFocusRing.above`), so no later row paints
over it and the row keeps its tight slot: every TV list's ring is whole and hugs its row. 8ff9bfd4: OK on
Split tunnelling opens it on the TV whatever groups the session has (the autoDispose routing controller
had no listener there, so a one-off read found nothing); `showSplitTunneling` takes the group's id.
Not yet walked on the stick.

- Cost: fullstack (Sonnet), about 206k tokens, 164 tool calls, 27 minutes.

## Slice 8 walked, 2026-11-17

qa, 2180c394 on the stick. Passed: Settings › Routing's rings whole, Split tunnelling opens with «Мои
серверы». Failed: on Logs the ring's left and right sides are cut at the table's edges (the overlay ring
is clipped to the scroll view's rect, `_ViewportClipper` in `keyboard_focus.dart`, from 4631397c; the
committed `tv_info_tv32_row` and `tv36_row` goldens show it); the focused last visible row sits under the
bottom fade. Both go to a fix run. Seen in passing: an awg session read connected with rx barely moving
(ICMP is dropped by design; not looked into).

## Card (code, slice 9: the diagnostics on the TV)
Goal: Settings › About › Collect diagnostics on the TV opens the TV's own diagnostics, read with the
remote: TV37 (the providers as choice rows, the check addresses, Run), TV38 (the progress and the list
following the server being checked, Stop at the band's right), TV28 (the summary and the list).
Out of scope: Send on TV28 and what it opens (TV29, TV30: the device link, B-0473), so the band's right
on TV28 stays empty until then; the phone's and the desktop's diagnostics, unchanged.
Domains: app-ui (diagnostics presentation, the TV shell's Settings).
Contract: none. One mechanism: the TV's three steps are the phone's three steps
(`diagnostics_provider_step.dart`, `diagnostics_run_step.dart`, `diagnostics_result.dart`, driven by
`diagnostics_controller.dart`) laid in a `TvScreen` under Settings through `pushTvScreen`, the way
`tv_logs_screen.dart` lays K23. No second wizard and no second controller; where a step's body needs a
TV variant, it takes a parameter.
Design: TV37, TV38 and TV28 in `design/cross-platform/screens-tv-settings.jsx` (about lines 100–150),
K35, K32's band (`TvScreen`: back «Settings», title «Diagnostics», actions at the band's right). TV37:
the D-pad starts on the picked provider and ends on Run, under the check addresses. TV38: Stop holds the
D-pad; Stop or the way up ends the run and leads to the result. TV28: the summary, the list,
`TvMoreBelow`; Back returns to About's row. The pages win where they disagree.
Copy: none expected; the phone's strings exist. A builder that needs one stops and says so.
Flows: on the stick, Settings › About › Collect diagnostics, a provider by ↑/↓, Run, Stop, the result,
Back to About and to the pill.
Done when: goldens of TV37, TV38 and TV28 in the four themes; widget tests of the D-pad order and the
Back chain (the way up from the run stops it and shows the result); `flutter analyze` clean; the tests
`tool/areas.dart` names pass, `tv_arrows_test.dart` too; the style-reviewer run.
Base: oss at 1bb217d1.

## Slice 9 merged, 2026-11-18

a87aa191..1480df4f: Settings › About › Collect diagnostics on the TV opens TV37, TV38 and TV28 on the
phone's controller and steps; the steps take a `RemoteFocusTarget` and a `rowBuilder` from the TV
screen instead of branching on the shell, which `docs/code-style.md` now says for every shared widget.
`TvScreen` lets a band action hold the focus on opening (Stop). The run list keeps the server being
checked in view from its first frame, on every shell (the phone's mixed-run goldens moved by two rows).
TV28's band stays empty until Send exists (B-0473); Back from the result leaves without asking, which
B-0473 revisits with TV29. Not yet walked on the stick, nor is 22b880ed.

- Cost: fullstack (Sonnet), about 270k tokens, about 300 tool calls over three rounds, about 26 minutes;
  domain-reviewer (Opus, high), about 120k tokens, 38 tool calls, 5 minutes, no blocking findings and
  seven to fix.

## Card (code, slice 10: adding a config on the TV)
Goal: The shelf's add tile and the empty Home's button open TV18, the TV's ways to add, read with the
remote. Type a link (TV20) takes a config or subscription link from the system keyboard, Import from
file opens the system's file picker, and either leads to TV21, K7's step 2.2 on the TV: Add holds the
ring, nothing is stored before it, and the way up asks «Stop adding?».
Out of scope: Receive from phone or computer (TV19, TV22: the device link, B-0473), so TV18 lists the
two other ways until then; the phone's and the desktop's add flow, unchanged.
Domains: app-ui (the TV shell's add flow; `lib/app/home_shell.dart` wires the TV's `onAddConfig`).
Contract: none. One mechanism: the TV's steps are K7's (`add_config_panel.dart`,
`add_config_stepper.dart`, their controller unchanged) laid in `TvScreen`s through `pushTvScreen`; a
shared widget takes parameters and the TV screen wraps it for the D-pad (`docs/code-style.md`).
Design: TV18, TV20 and TV21 in `design/cross-platform/screens-tv-add.jsx` (lines 5–37); `TvAddWays`,
`TV_ADD_WAYS` and `TvSystemKeyboard` in `design/cross-platform/kit-tv.jsx` (about 1000–1030); K34 and
K7. TV18: back «Home», title «Add configuration», the ways as F19 link rows, the D-pad on the first.
TV20: back «Add configuration», title «Type a link», the field holding the focus with the system
keyboard over the lower half. TV21: back «Home», K7's step 2.2 without QR or paste, Add holding the
ring. The pages win where they disagree.
Copy: in (fc4e8a1c): `addConfig.tvTypeLink` «Type a link» / «Ввести ссылку» and
`addConfig.tvFieldPlaceholder` «Config or subscription link» / «Конфиг или ссылка подписки», approved
by the person. The other strings exist (`Add configuration`, `Import from file`, `Stop adding?`).
Flows: on the stick, the add tile, Type a link, a link typed through the keyboard, Add, the server on
Home; the add tile, Back through «Stop adding?»; Import from file to the picker and back.
Done when: goldens of TV18, TV20 and TV21 in the four themes; widget tests of the D-pad order and the
Back chain, «Stop adding?» included; `flutter analyze` clean; the tests `tool/areas.dart` names pass,
`tv_arrows_test.dart` too; the style-reviewer run.
Base: oss at fc4e8a1c or later.

## Slice 9 walked, 2026-11-18

qa, 9efe2d58 on the stick, remote keys only. Passed: TV37 opens on the picked provider, ↓ to Check
addresses and Run; Run to TV38 with Stop holding the ring; Stop and Back during the run lead to TV28;
Back to About on «Собрать диагностику» and on to the pill. 22b880ed passed: on Logs and the Inspector
every ring is whole at the table's sides and the focused row stays clear of the fade. Not walked: OK on
another provider and the list following a checked server, the stick having one provider and one server.

Found:
1. In Check addresses a field raises the system keyboard as soon as the D-pad lands on it, and the
   keyboard takes the remote; each row has a stop with no ring before its field; Back with the keyboard
   up closes it and leaves Diagnostics in the same press.
2. «Добавить адрес» takes the focus with ↓ without scrolling into view, and its ring is square, not
   K32's.
3. The first row's ring on Logs and the Inspector loses its top stroke at the list's top edge.
4. `logs_controller.g.dart` holds a stale hash that build_runner rewrites (a17244e9; no behaviour).
5. B-0515 and B-0516, filed.

- Cost: qa (Opus, medium), about 230k tokens, 158 tool calls, 40 minutes.

## Card (code, slice 9a: fields and rings under the remote)
Goal: On the TV, Check addresses reads with the remote like any list, and every first row's ring is
whole.
Out of scope: B-0515, B-0516; the phone's and the desktop's Check addresses, unchanged.
Domains: app-ui.
Contract: none. A field in a TV list is a row the D-pad passes without raising the keyboard: OK on it
starts typing, and Back or Done ends typing and leaves the focus on that row, without leaving the screen.
Where the TV wraps a shared widget, the TV screen does it (`docs/code-style.md`, television).
Design: TV37 and K32's ring (2 clear, 3 wide, outside the element, rounded as the element is); a
field's own frame on the TV is TV20, where the field is the screen's only content and holds the keyboard
at once; the `glitch-design-system` skill's K32 and K34. The pages win.
Copy: none.
Flows: on the stick, Diagnostics › Check addresses: ↓ through every row without the keyboard and with a
ring on each stop; OK on a field types, Back ends typing and stays; «Добавить адрес» scrolls into view
with the K32 ring; on Logs and the Inspector the first row's ring is whole.
Done when: widget tests of the D-pad passing a field without a text input connection, OK opening one,
Back closing it and keeping the screen; goldens of a focused field row, «Добавить адрес» and a first
Logs row, read; `logs_controller.g.dart` regenerated in its own commit; `flutter analyze` clean; the
tests `tool/areas.dart` names pass, `tv_arrows_test.dart` too; the style-reviewer run.
Base: oss at the commit this run starts from.

## Slice 9a merged, 2026-11-18

001eb7af..f496b6dc: on the TV a check address is a stop the D-pad passes without the keyboard; OK
starts typing, ← and → move the caret, Done or Back ends it on the same row, a row just added starts
typing, and a row the save drops hands the focus to the next one or to «Add address», which scrolls
into view with K32's ring. The first row's ring is whole at the top of Logs, the Inspector and TV28.
The rule is in `docs/map/app-ui.md`. The whole suite passed (5794), the analyzer is clean. Not yet
walked on the stick, where the IME may take the first Back itself.

- Cost: fullstack (Sonnet), about 190k tokens, about 140 tool calls over four rounds, about 40
  minutes; domain-reviewer (Opus, high), about 135k tokens, 45 tool calls, 7 minutes, one blocking
  finding (the focus lost on a dropped row) and four to fix.

## Slice 10 merged, 2026-11-19

abb2c72a..82e24847: the shelf's add tile and the empty Home's button open TV18 (Import from file,
Type a link); TV20 takes a typed link; a file or a typed link that reads opens TV21, K7's step 2.2
with Add at its foot, and Back asks «Stop adding?»; a routing link goes to the routing import; a file
that does not read, or is over the ceiling, opens TV20 with the paste's message. The flow, the
reader and «Stop adding?» are the phone's, shared (`newAddConfigFlow`, `AddConfigActions`,
`confirmAddConfigExit`); a file is read whole as a paste whatever was typed before it. On Android
the picker's copy of a file is deleted from the app's cache once read, and the picker offers every
file, since a MIME filter would hide `.conf`. The whole suite passed (5839), analyze and the areas
check are clean. Walk on the stick running.

- Cost: fullstack (Sonnet), about 293k tokens, about 170 tool calls over two rounds, about 40
  minutes; fullstack (Sonnet, the third round), about 146k tokens, 60 tool calls, 15 minutes;
  domain-reviewer (Opus, xhigh), about 304k tokens, about 120 tool calls over two passes, about 32
  minutes, one blocking finding (the picker's cache copy) and fourteen to fix.

## Decided, 2026-11-19 (the person)

Typing in a field inside a list on the TV, with the system keyboard over half the screen, is not
something the interface invites: the person wants an overlay instead. OK on any text field on the TV
dims the screen and stands the field, with its label, in the middle above the keyboard; Done or Back
closes it and the focus is back on the row. It serves every TV input: Check addresses (TV37), and
Routing's own DNS address, which TV39 leaves out today for want of a keyboard. A local web page with a
QR to edit from a phone was weighed and not taken: a second listener on the LAN beside the device link,
in the clear (K34 already rejects an http page), with its own authorisation and pages; and the Google
TV app on a phone already types into whichever field holds the TV's focus. The design draws the overlay
first; a code slice then replaces slice 9a's typing in the row.

## Card (design: the TV's typing overlay)
Goal: The pages draw how a text field is edited on the TV: an overlay over the dimmed screen with the
field and its label in the middle, standing above the system keyboard, read with the remote.
Out of scope: code; the phone and the desktop; the device link's own fields (TV20 stays as drawn, a
screen whose only content is the field, unless the overlay is better there too: say so).
Domains: design — `design/cross-platform/kit-tv.jsx` (K32 or K34, a kit piece of its own) and the TV
frames that type: TV37 with a check address being edited, and TV39 regaining an own DNS address.
Contract: none.
Design: 960×540 with the TV insets, ×1.25; the keyboard is the system's, drawn as the placeholder
`TvSystemKeyboard` already draws (lower half); the focus ring and dim follow the kit's tokens; what the
D-pad does while typing (← → move the caret), Done, Back, an empty or invalid entry, and where the
focus returns. The pages win; the `glitch-design-system` skill's «Review rules» apply.
Copy: English drafted on the frames; a label the field already has is reused.
Flows: none; the person reviews the pages.
Done when: `python -I tool/design/design_index.py` rerun and committed; each new or changed frame
rendered from disk and looked at; the digest not touched.
Base: oss at the commit the designer starts from.

## The typing overlay drawn, 2026-11-19

designer, bd0c7c71: `TvTypingPanel` and `TvTypingOverlay` on K34 (an F13 card, 560 wide, over a scrim,
centred in the upper half above the system keyboard, which is now drawn as the lower half); TV45 (a
check address being typed over TV37), TV39 with «Custom» back, TV46 (Custom, empty), TV47 (Done on an
address that does not read). For the person's review, as drawn: the panel is a card, not the bare
field on the scrim; Back keeps what was typed (for a check address that writes it; Custom is chosen
only by Done); no Done button in the panel, the keyboard's Done does it; Done on an empty check address
removes the row, on an empty Custom acts as Back, on an invalid entry is refused with the field's
message; the panel covers part of the band. The designer recommends the overlay on TV20 too (Type a
link opens it over TV18), which would need another place for «file does not read»; not drawn.

- Cost: designer (Opus), about 316k tokens, 67 tool calls, 10 minutes.

## The person's review of the overlay, 2026-11-19

Approved: the panel as a card (1), no Done button (3), the empty and invalid entries (4), the panel
over part of the band (5), and the overlay on TV20 too (6), where the field is multiline: a long link
or a config wraps, and the panel grows upward to the safe area's top, never past it. TV20 was not
updated with the keyboard's new height; it is redrawn as the overlay over TV18.
Asked: with Back keeping what was typed, how does one cancel? Proposed by the coordinator, for the
drawing: the first Back hides the keyboard only (Android TV's IME takes it), leaving the panel with what
was typed and two buttons under the field, «Cancel» and «Save», which the remote reaches; a second Back
cancels and the stored value stays. The habitual Back that hides a keyboard loses nothing, and cancel
is explicit.
Found by the person: servers cannot be deleted on the TV. The design draws how an own server and a
subscription are deleted with the remote.

## Slices 9a and 10 walked, 2026-11-19

qa, 82e24847 on the stick (Gboard for TV). Passed: the D-pad passes every check address without the
keyboard, with a ring on each stop; OK opens it; ← and → move the caret; Back (the IME takes the first)
ends typing on the row; «Добавить адрес» scrolls into view with K32's ring and adds a row that starts
typing; TV28's first ring whole; TV18 and TV20 open; a typed link reaches TV21 with Add at its foot;
«Stop adding?» for a subscription link; Add puts the server on Home. Not run: Logs and the Inspector's
first row (no rows on the stick).
Failed:
1. While the system keyboard is up, the remote's arrows and OK go to the app and never to the
   keyboard's keys: nobody can type or press Done with a remote (a hardware ENTER stood in for Done
   on TV20; Check addresses' multiline field has no Done at all).
2. Import from file does nothing: Android TV has no document picker on the stick (`OPEN_DOCUMENT`
   goes to a stub, «Действие не поддерживается ни в одном приложении»).
3. On a lower row the keyboard covers the field being typed (Gboard floats and reports no inset): the
   typing overlay takes this.
4. No way on the TV to delete or manage a server (the made-up one was deleted through the VM service):
   the design takes this.
Seen in passing: another agent's probe app took the stick's foreground mid-walk; one agent drives a
device at a time now (`android-device`).

- Cost: qa (Opus, medium), about 277k tokens, about 170 tool calls, about 60 minutes over a restart.

## Card (code, slice 9b: the remote reaches the keyboard)
Goal: While the system keyboard is up on the TV, the remote types: its arrows move over the
keyboard's keys, OK presses one, and the keyboard's Done ends typing as Done does; Import from file is
offered only where the system can open a document.
Out of scope: the typing overlay's look (its own slice after the design); deleting servers.
Domains: app-ui, platform.
Contract: none. While a TV text field types, the app's D-pad handling stands aside for the keyboard.
Design: K34's typing rules; TV18's ways.
Copy: none.
Flows: on the stick with Gboard for TV: Check addresses, OK on a field, arrows over the keyboard, a
letter typed with OK, Done ends typing on the row; TV20 the same, Done reaching TV21; TV18 without
Import from file on the stick.
Done when: the cause found and written in the report (where the arrows and OK stop before the IME:
the app's handlers, the default shortcuts, or the embedding); widget tests that a typing field's
arrows and select are not handled by the app; a platform check that hides Import from file when no
activity resolves a document request, with its test; the walk above on the stick; `flutter analyze`
clean; the tests `tool/areas.dart` names pass, `tv_arrows_test.dart` too; the style-reviewer run.
Base: oss at the commit this run starts from.

## The overlay's second round drawn, 2026-11-19

designer, 086ed127: TV48 (the first Back hides the keyboard; Cancel and Save under the field, the
focus on Save; a second Back or Cancel closes without writing), TV20 as the overlay over TV18 with a
long link wrapping (the panel the safe area's width, growing upward to its top, the field scrolling
inside to its end), TV49 (a file that does not read: the Import from file row's own message line in
`danger-fg`); TV45–TV47 now stand on the keyboard. For the person: the focus on Save when the
keyboard goes; the panel standing on the keyboard instead of centred in the upper half (a centred panel
had no room to grow); TV20 wider than the other overlays; a Save on an invalid entry bringing the
keyboard back by itself; the file failure on its row; the new draft string «This file could not be
read». Left: the scrolled field cuts its top line partway; TV20's unreadable state is described, not
drawn.

- Cost: designer (Opus), about 322k tokens, 45 tool calls, 5 minutes after a restart.

## The person's review of the second round, 2026-11-19

Approved: the focus on Save when the keyboard goes; the panel standing on the keyboard and growing
upward until it fills the safe area, after which the field scrolls inside; TV20 the safe area's width;
Save on an invalid entry bringing the keyboard back; the file failure as its row's message line; the
string «This file could not be read» / «Не удалось прочитать файл». The scrolled field's top line stays
cut through its glyphs, so the scroll shows.

## Deleting on the TV drawn, 2026-11-19

designer, 00e2e13d and 4787734f: a visible ⋮ (F1 ghost icon button) after ★ and ping on an own server's
row, and in the open tile's head after Update and Ping all, opens an F18 menu at it; a long OK and the
Menu key open the same menu as a shortcut. Own server: Rename (K34's overlay), Share (TV58, a QR and
the link), Delete; provider: Details, Rename, Delete. TV50–TV58: the ⋮, its menu, «Delete server?»
with Cancel in focus, the server gone with an Undo toast holding the focus, the last configuration
gone, a provider's menu, «Delete provider?», the provider gone without Undo, Share. Rejected on K33: a
delete icon in the row, long OK without a visible ⋮, an Edit mode, a side panel, a ⋮ on every row.
The phone's own-server options on the pages gain Delete, which the code already offers (SM23, F18).
For the person: Undo on the TV takes the focus, one more Back after each deleted server (or no toast,
F13 having confirmed); TV58's line «In Glitch VPN on your phone, choose QR in Add configuration»; Account
and Support as a QR for the phone. The `glitch-design-system` digest lags (own-server options, frames up
to TV47) and runs once the person approves.

- Cost: designer (Opus), about 326k tokens, about 110 tool calls over two rounds and a restart, about 25 minutes.

## The person's review of deleting on the TV, 2026-11-19

- The way in is a long OK on the row or the tile (and the Menu key where the remote has one), not a
  visible ⋮: the ⋮ goes from the rows and from the open tile's head. The brief had left the way in to
  the designer, though the coordinator had told the person it would most likely be a long OK.
- A subscription is not renamed (B-0204: its name is the provider's): a provider's menu is Account,
  Support, Details and Delete, and on the TV, which has no browser, Details and Delete. Rename stays on
  an own server only.
- A long name: the focused row's name scrolls (a marquee) after about a second, to its end, a pause,
  back, and again while the focus stays; the others are cut with an ellipsis; the same for a tile's
  name and the open tile's head; none when the system's animations are off.
- The person, the same day: no «Server deleted» toast with Undo on the TV (the confirmation, with Cancel
  in focus, is enough; a toast would take the focus and cost a Back after each delete); TV58 keeps its
  line «In Glitch VPN on your phone, choose QR in Add configuration».

## Options on a long OK drawn, 2026-11-19

designer, 3042d4a6: a long OK (or the Menu key) on an own server's row opens F18 at the row, and on a
provider's tile under the tile; no ⋮ anywhere on the TV (the tablet keeps its own). A provider's menu
is Details and Delete. No long OK on Auto, Favourites, My own servers, «+» or a provider's server. No
toast after a delete: the ring lands on the row that took the deleted one's place (TV53), or on Add
configuration when the last goes (TV54). K32 gains «Длинное имя»: the focused name runs after 1 s at
30 dp/s, pauses 1.5 s at its end, slides back in 300 ms, waits 1 s and repeats; the hidden side fades
over 12 dp; one name at a time; the open tile's head runs its second line only while the D-pad is on
it; none with the system's animations off. TV59 shows a name running.

- Cost: designer (Opus), about 330k tokens over the round, 12 minutes.

## Slice 9b reviewed, 2026-11-19

The cause: Gboard for TV takes the remote's arrows and OK only from a keyboard shown forced
(`SHOW_FORCED`), as Android's own fields show it; Flutter shows it unforced. `TvTypingField` forces it
on every focus gain and on OK, and stands the app's D-pad aside while a field types; Import from file
is hidden where no activity opens a document. Walked on the stick: TV18 without Import from file; TV20's
keyboard driven by the remote to ✓ and on to TV21. Check addresses not walked: «Collect diagnostics»
needs a subscription, which the stick lacks.
Two reviews (Opus, xhigh): the second found Done on an empty or duplicate check address throwing on the
phone and the desktop (the row committed twice, on Done and on losing the focus), and `onPause` hiding
the keyboard on every Android device.
Decided by the coordinator: on the TV, a config text (TV21, and the drawer a link from outside opens) is
read-only until the typing overlay's slice, which makes it a stop whose OK opens the overlay, as every
TV field does.

## Slice 9b merged, 2026-11-19

c178ce02..d69ec06e: `TvTypingField` forces the keyboard on every focus gain and on OK
(`keyboardForcerProvider`, the `television` channel); the app stands its D-pad aside while a TV field
types; a check address is a single-line url field with Done on every shell, committed once whatever
reaches it; Import from file is hidden where nothing opens a document (`canOpenDocument` on the
`documents` channel); on the TV a config text is read-only until the overlay's slice; the keyboard is
hidden on pause only after a forced show. The debug APK builds, the whole suite passed (5956), analyze
and the areas check are clean. Not walked: Check addresses on the stick, and the phone's own fields
across a consent or share dialog.

- Cost: fullstack (Sonnet), about 327k tokens, about 240 tool calls over two rounds, about 62 minutes;
  fullstack (Sonnet, high, the third round), about 106k tokens, 36 tool calls, 7 minutes;
  domain-reviewer (Opus, xhigh), about 243k tokens, about 85 tool calls over two passes, about 20
  minutes, two blocking findings in the first and one in the second.

## Card (code, slice 11: the typing overlay)
Goal: Every text field on the TV types through K34's overlay: OK on a field dims the screen and stands
the field with its label on the keyboard; the remote types; Done or Save writes; the first Back hides
the keyboard and leaves Cancel and Save under the field with the focus on Save; a second Back or Cancel
closes without writing; the focus returns to the row.
Out of scope: the options on a long OK and deleting (their own slice, after the person's review); the
device link's screens (B-0473).
Domains: app-ui (the TV's text fields; Routing's DNS server on the TV regains Custom).
Contract: none. One mechanism: one overlay widget wraps `TvTypingField` (slice 9b) for every TV field;
each field keeps its own controller, validation and commit; the overlay owns only how it is typed.
Design: K34 (`TvTypingPanel`, `TvTypingOverlay` and their rules), TV20 (over TV18, multiline, the panel
the safe area's width, growing upward to its top, then the field scrolls to its end, the top line cut
through its glyphs), TV39 (Custom back), TV45–TV48 (a check address typing, Custom empty, an invalid
entry, the keyboard hidden with Cancel and Save), TV49 (a file that does not read on the Import from file
row). The empty and invalid rules as K34 writes them. On the TV a config text (TV21, and the drawer a
link from outside opens) is a stop whose OK opens the overlay (slice 9b left it read-only). The pages
win.
Copy: existing — Cancel, Save, each field's label and messages, DNS Custom's strings;
`addConfig.tvFileUnreadable` (678cfeb0).
Flows: on the stick, each field: OK opens the overlay on the keyboard, the remote types, Done writes;
Back hides the keyboard, Save writes, Cancel or a second Back keeps the stored value; TV20 with a long
link; TV39 Custom; TV21's config text.
Done when: goldens of TV20, TV39 and TV45–TV49 in the four themes, read; widget tests of the open,
Done, Back, Save, Cancel, empty and invalid paths and where the focus returns; `flutter analyze` clean;
the tests `tool/areas.dart` names pass, `tv_arrows_test.dart` too; the style-reviewer run.
Base: oss at 8e31a0b4.

## Slice 11 reviewed, 2026-11-19

fullstack built the overlay over two rounds (0296229b..ccf13b70) and walked it on the stick: the host
takes the first Back before Gboard for TV (which floats, reports no inset and consumes Back), hides
the keyboard and tells Dart, so Cancel and Save appear; TV20 scrolls a long link to its end; TV39's
Custom works. The review (Opus, xhigh) found one blocking defect — on TV21, opening the config text and
closing it unchanged leaves Add storing nothing — and to fix: the panel 40 dp low (`keyboardHeight - gap`
where K34 has `+`), the host's `keyboardUp` surviving a hide that is not a Back, one handler for the
shared `television` channel that every overlay's stop clears, no test that closing stops the watch, the
scroll listener reacting to the field's own scrollable, docs made untrue, and `_apply`'s `String?`.
The builder's context had reached 480k, so the round goes to a fresh agent.

- Cost so far: fullstack (Sonnet), about 481k tokens, about 300 tool calls over two rounds, about 63
  minutes; domain-reviewer (Opus, xhigh), one pass, one blocking finding.

## The person's review, 2026-11-19

Approved: the options on a long OK and the running names (TV50–TV59, K32, K33). Asked: split tunnelling
needs thinking through for the TV — today Settings › Routing › Split tunnelling opens the phone's list
(slice 8). It goes to the design with the subscription's Details on the TV, which the provider's menu
offers and no frame draws yet.

## Slice 11 merged, 2026-11-23

The overlay, its first review round (finished by another agent while the limit was out, reviewed with
every finding fixed and mutation-checked) and a second round (fullstack, Sonnet): with the keyboard
hidden the arrows walk between the field and Cancel and Save and only OK brings the keyboard back; a
new check address keeps its row's focus; a long link scrolls inside a whole ring under F2's thumb with
the top line cut; the message line is reserved; TV39's Custom is stored and chosen; one arrow table
(`tv_focus.dart`). Walked on the stick: TV20 with a long link, TV21 opened and cancelled, TV39 Custom
saved and set back, Home while typing. The whole suite passed (6049), analyze and the areas check are
clean. Left: B-0525 (an own DNS address cannot be cleared on the TV), B-0527 (one remote contract for
shared widgets, in progress).

## Card (code, slice 12: an own server's options on a long OK)
Goal: On the TV, a long OK (or the remote's Menu key) on an own server's row opens its menu at the row.
Rename types the name through the overlay. Share opens TV58: a code a phone's camera opens and the link
whole. Delete asks «Delete server?» with Cancel in focus, then the row goes with no toast and the ring
lands on the row that took its place, or on Add configuration when it was the last configuration.
Out of scope: a provider tile's menu (slice 14); running names (slice 13). A provider's server, Auto,
Favourites, My own servers and «+» take no long OK.
Domains: app-ui (the TV's server list and Home; TV58 under Home).
Contract: none. One mechanism for each part:
- The long OK is read in one place of the TV's key layer, beside the arrow table (`tv_focus.dart`), so
  the provider's tile takes the same in slice 14. A long OK fires once OK is held past the long-press
  timeout, and its release does not also choose the server.
- The menu is F18 (`GlitchOptionsMenu`) with `serverMenu`'s Rename, Share and Delete. On the TV the row
  already carries ★ and ping, so `serverMenu` gains a way to leave those two items out; the TV does not
  keep a second list.
- The dialog is `confirmDelete`, as TV7. The delete is `deleteServer` in `server_actions.dart`, with
  the toast left out on the TV: the toast is that function's parameter, not a copy of the function.
- Rename is the overlay, through `RemoteControls.type`, writing through `renameServer`.
- Share puts `serverShareLink` of the link the phone's `ShareServerBody` shares into `GlitchQrCode`,
  under `deviceLink.scanWithCamera`, with that link whole below and no Copy or Share. A link that does
  not fit a code (`GlitchQrCode` draws nothing for it) shows the link alone, without the code or its
  line. The screen sits under Home the way TV18 does (the strip's «Home»).
Design: TV50–TV54 and TV58 (`design/cross-platform/flow-T.js`, `screens-tv-select.jsx`), F18, F13,
K29, K33. In TV51 the menu stands at the row, its right edge on the row's buttons, above the row when
below would cross the safe area's bottom; the row is raised without a ring, and the ring is in the menu.
↑↓ walk the menu and Back closes it onto the row. In TV53 the ring goes to the row that took the
deleted one's place; after the list's last row, to the row above; after a country's last, to the next
country's first row. In TV54, after the last configuration, Home is empty (K3) and the ring is on Add
configuration. The `glitch-design-system` digest lags these frames: read the pages, and the pages win.
Copy: existing — `home.rename`, `serverSelection.share`, `home.delete`,
`home.confirmDelete.serverTitle`, `common.cancel`, `deviceLink.scanWithCamera`.
Flows: on the stick, with a made-up own server added for the walk (never one of the person's):
- a long OK opens the menu and a short OK still chooses;
- Rename through the overlay;
- Share opens TV58, and Back returns to the row;
- in the dialog Cancel keeps the server and Delete removes it, with the ring on the next row.
Done when:
- goldens of TV50–TV54 and TV58 in the four themes, all read;
- widget tests:
  - a long OK and the Menu key open the menu; a short OK chooses;
  - nothing opens on a provider's server, Auto, Favourites, My own servers or «+»;
  - Back closes the menu onto the row;
  - Cancel and Back in the dialog keep the server;
  - Delete leaves no toast and puts the ring where TV53 and TV54 say;
  - Rename writes;
  - Share's code reads back through `incomingLinkFrom` as that server, for each kind of own server,
    a WireGuard file included; a kind the reader refuses shows no code;
  - a link too long for a code shows the link alone;
- `flutter analyze` clean; the tests `tool/areas.dart` names pass, `tv_arrows_test.dart` too; `--check`
  passes; the style-reviewer run.
Base: oss at the commit that adds this card (the brief names it).

## Card (code, slice 13: running names on the TV)
Goal: On the TV, the focused row's name that does not fit runs, as K32's «Длинное имя» draws it:
- after 1 s it slides to its end at 30 dp/s, pauses 1.5 s, slides back in 300 ms, waits 1 s, and
  repeats while the focus stays;
- the hidden side fades over 12 dp, one name runs at a time, and names out of focus end in an ellipsis;
- nothing runs with the system's animations off.

The same goes for a tile's name, and for the open tile's head's second line while the D-pad is on it.
Out of scope: the options (slices 12 and 14); the phone and the desktop.
Domains: app-ui (one running-text widget in `lib/core/ui/`, used by the TV's server row, the shelf's
tile and the open tile's head).
Contract: none. One mechanism: one widget, and its five numbers in one place with a comment naming K32.
It reads animations off from `MediaQuery.disableAnimationsOf`, as the tree does. A name that fits, a
row out of focus or animations off runs no ticker: on the stick, an idle Home costs CPU (B-0536).
Design: TV59 and K32 (`design/cross-platform/kit-tv.jsx`, `flow-T.js`); the pages win.
Copy: none.
Flows: on the stick: a long own server's name runs when focused, and stops and resets when the focus
leaves; a tile's long name does the same. With animations off (`settings put global
animator_duration_scale 0`, restored after) nothing runs.
Done when:
- goldens of TV59 at the run's middle in the four themes, read. A repeating animation never settles: the
  golden pumps to a fixed time (the `goldens` skill's traps);
- widget tests:
  - nothing runs before 1 s;
  - the run reaches the end, pauses, returns and repeats;
  - it stops when the focus leaves;
  - a name that fits never runs, and with animations off nothing runs;
  - only the focused name runs;
- `flutter analyze` clean; the area's tests pass, `tv_arrows_test.dart` too; `--check` passes; the
  style-reviewer run.
Base: oss at the commit that adds this card (the brief names it).

## Card (design: split tunnelling and a subscription's Details on the TV)
Goal: The pages draw split tunnelling on the TV, and a subscription's Details as a screen under Home that
a provider tile's menu opens (TV55's Details).
Context: today OK on Settings › Routing › Split tunnelling opens the phone's app list on the TV (slice
8), and the person asked for it to be thought through for the TV (2026-11-19). A TV has no touch, the
D-pad walks one row at a time, typing goes through K34's overlay, and a TV has fewer apps than a phone,
many of them system packages. No frame draws a subscription's Details on the TV.
Out of scope: code; the phone's and the desktop's frames.
Domains: design.
Contract: none.
Design: the next free TV ids after TV59. What the screens hold comes from the phone's split
tunnelling and subscription Details frames. The TV's rules are in K32 (rows, rings), K33 (Home, the
strip's «Home») and K34 (typing), and TV18 and TV58 show a screen under Home.
Copy: the phone's strings where they fit; a new string is listed in the report, for the copywriter.
Flows: none.
Done when: the frames are on the pages, each with its entry in `flow-T.js` saying how it is entered
and where Back and the arrows lead. The report lists the decisions taken, and the questions for the
person, each with its options and a recommendation.
Base: oss at the commit that adds this card (the brief names it).

## Split tunnelling and a subscription's Details drawn, 2026-11-23

designer, 0114fb59: TV60–TV65.
- Split tunnelling (TV60–TV62) is a screen under Settings with two columns: «Hide system apps» (a
  checkbox, on, not remembered) in the lead, and the apps in one block under the routing mode's list
  title. Ticked apps come first, then by name, in an order fixed when the screen opens. OK ticks a row
  and the row stays put. There is no rule type, since the TV is Standard only. The Reconnect toast
  appears once, on leaving the screen.
- Details (TV63–TV65) is a screen under Home titled with the provider's name.
  - The lead holds the masked address and the server count, not focusable; the address has no show and
    no copy.
  - The main column starts with Update and Interval, then Routing profile and DNS, each one reading stop.
  - There is no TLS fingerprint, as K35 leaves it off the TV.
  - TV65 shows an update failure as TV16's line under Updates.
- No new strings. TV16's and TV65's «Couldn't update — it will retry» breaks the rule against separator
  glyphs.
- The questions went to the person: search, the list's order, the address, the fingerprint, reading
  stops.

- Cost: designer (Opus), about 379k tokens, 71 tool calls, 15 minutes.

## Slice 13 merged, 2026-11-23

c568613c..90cfd77f: `TvRunningText` (`lib/core/ui/tv_running_text.dart`) runs a focused name that does not
fit, with K32's numbers in `TvRunningTextMotion`:
- after 1 s at 30 design px/s, scaled with the TV;
- 1.5 s at the end, back in 300 ms on the shared curve;
- a 12 design px fade on both hidden sides.

Only the focused name holds a ticker: none for a name that fits, a row out of focus, or animations
off. It runs in the server row while the D-pad is on the row, in a tile while the tile has focus, and in
the open tile's head on Update or Ping all, where a name past two lines keeps its first line and runs
the rest. `lineHeightOf` in `measure_line_width.dart` is the one line-height helper. TV59's goldens
stand at the run's middle, connected, with five own servers. Home-level tests cover the three
wiring points, and hard-coding any of the three to true or false fails them. The area's tests passed
(1117) and so did analyze. Not walked on the stick yet: it goes with slice 12's walk.
- Cost: fullstack (Sonnet), about 192k tokens, about 106 tool calls over three rounds, about 20
  minutes; domain-reviewer (Opus, high), about 120k tokens, 47 tool calls, 8 minutes, no blocking
  findings; style-reviewer, about 74k tokens, 16 tool calls, 2 minutes, two blocking (the scale, a
  duplicated test helper).

## Slice 12 merged, 2026-11-23

b0a46c0f..90f48f1b: a long OK (or the Menu key) on an own server's row opens F18 at the row with Rename,
Share and Delete (`ownServerMenu`, which shares its items with `serverMenu`).
- **OK.** `TvLongPress` (`tv_focus.dart`) reads a held OK as one press. Every row of the server list
  chooses on the release, as Android's views do. A press is cancelled when the focus moves. `TvKeyMap`
  swallows OK's key repeats on every TV screen; before, a held OK fired a focused button every 50 ms.
- **The menu.** It stands on the row's buttons, above the row when below would cross the safe area. The
  row stays lifted behind the menu and the dialog. The list keeps its order while a menu or the delete
  dialog is open, so a ping landing does not close the menu. A row leaving under an open menu reports
  the close.
- **Delete.** `deleteServer(undoable: false)` deletes with no toast, and the ring lands where TV53 and
  TV54 say.
- **Rename.** It goes through the overlay.
- **Share (TV58).** A screen under Home shows `serverShareLink` of the shared link in a code under
  `deviceLink.scanWithCamera`, and the phone's rows (`ShareServerRows`, now shared) without Copy and
  Share. The link block is a reading stop when it overflows. A link that is not one server or does not
  fit a code shows the link alone.

The share's code reads back as that server for all thirteen kinds of own server. `TvLayout.safeArea`
and `tvScrollOnArrows` are shared. The whole suite passed (6138), analyze and the areas check are clean.
The pages' TV58 still draws the line «In Glitch VPN on your phone, choose QR in Add configuration»; the
person approved `deviceLink.scanWithCamera` for it later (B-0473), so the page goes back to the design.
Not walked on the stick yet.
- Cost:
  - fullstack (Sonnet), about 321k tokens, 144 tool calls, 31 minutes;
  - domain-reviewer (Opus, high), about 195k, 80 calls, 12 minutes, one blocking finding (a held OK's
    repeats chose Rename);
  - style-reviewer, about 124k, 22 calls, 3 minutes, four blocking;
  - fullstack (Sonnet), the fix round in a fresh agent, about 323k, 143 calls, 33 minutes;
  - domain-reviewer (Opus, high), the verify pass, about 164k, 58 calls, 9 minutes, nothing blocking;
  - fullstack (Sonnet), the last finding (the menu closing on a ping), about 94k, 20 calls, 3 minutes.

## Slices 12 and 13 walked, 2026-11-23

qa, oss bc8e7fd2 on the stick, with a made-up own server (deleted after). Passed:
- a long OK opens the menu at the row on Rename; OK held 3 s through a virtual remote (about 50 repeats)
  opens nothing more;
- a short OK chooses; the Menu key opens the menu; Back closes it onto the row;
- Rename through the overlay, Save writes and Back keeps;
- TV58 with the code, the link and the line, Back to the row;
- Delete: Cancel and Back keep it; Delete removes it with no toast, the ring to the row above (the row
  was last);
- a long own name runs, reaches its end, returns and repeats, and stops on leaving;
- with `transition_animation_scale 0` nothing runs.

Not walked: a tile's or the open head's long name (no subscription with a long name on the stick).
Found: an open menu or delete dialog keeps the lifted row's name running, though the D-pad is in the
menu; K32 runs a name only while the D-pad stands on it, so it goes into slice 14. The card's
`animator_duration_scale` does not stop a Flutter animation; the `android-device` skill now says which
setting does, and how to hold a remote key.
- Cost: qa (Opus, medium), about 221k tokens, 136 tool calls, 26 minutes.

## The digest synced, 2026-11-23

design-system-sync, 8b71e27a: the `glitch-design-system` digest runs to TV65. It covers K32's running
name, K33's options, delete and Details, K34's typing overlay, K35's split tunnelling, and Delete in an
own server's menu on the phone (SM23).

Stale on the pages, to change in the next design round, where the code follows what the person approved:
- TV58 draws «In Glitch VPN on your phone, choose QR in Add configuration»; the code shows
  `deviceLink.scanWithCamera`.
- TV19, TV22 and TV29 and K34's ways to add draw «In Glitch VPN on your phone or computer, choose Send
  to TV» (`TV_SEND_TO_TV`). The approved lines are `deviceLink.scanWithCamera` under the code and
  `deviceLink.chooseSendToTv` for the computer.
- K34 and K38 say the QR carries the address, the port and the code. It carries the `glitchvpn://link/…`
  link that holds them (B-0473, part 2a).
- Flow T's step 5 lists Settings' sections without Connection, which K35 includes (TV42, TV43).
- Cost: design-system-sync (Sonnet), about 200k tokens, 71 tool calls, 7 minutes.

## The person's answers on TV60–TV65, 2026-11-23

1. No search in split tunnelling: a TV has few apps.
2. The ticked apps are not lifted: the list runs by name. The rule type comes back: the choice of
   direct or proxy, in the lead under «Hide system apps».
3. The subscription's address stays masked on the TV, to revisit if users ask.
4. The TLS fingerprint stays a general setting, with no choice per provider: Details on the TV has none.
   Read by the coordinator as the TV's Connection gaining the general TLS fingerprint (today it has
   none), a row that opens a choice screen as Language does (TV24); told to the person with that reading.
5. One D-pad stop per read-only block.
6. «Couldn't update — it will retry» breaks the rule against separator glyphs: the copywriter rewords it
   (TV16, TV65 and the phone).

## Card (design: split tunnelling's rule type, the TV's TLS fingerprint, and the stale lines)
Goal: The pages draw the person's answers and stop drawing lines the code no longer ships.
Out of scope: code; Details (TV63–TV65) beyond the fingerprint's absence, which the person approved.
Domains: design.
Contract: none.
Design:
- TV60–TV62: the apps by name only, with none lifted; the lead under «Hide system apps» gains the rule
  type, direct or proxy, as the phone's Standard lists name them. Draw how the D-pad changes it without
  changing it by passing through it.
- The TV's Connection (TV42) gains TLS fingerprint, a row that opens a choice screen as Language does
  (TV24), with K15's values.
- The stale lines:
  - TV58's line is «Scan with your phone's camera»;
  - TV19, TV22 and TV29 and K34's ways to add take «Scan with your phone's camera» under the code and
    «In Glitch VPN on a computer, choose Send to TV and enter the address and code» for the computer;
  - K34 and K38 say the QR carries a `glitchvpn://link/…` link holding the address, the port and the
    code;
  - flow T's step 5 lists Connection among Settings' sections.
Copy: the shipped strings (`lib/i18n/en.i18n.json`), quoted; a new one is listed for the copywriter.
Flows: none.
Done when: the frames are on the pages, with their `flow-T.js` entries, and the report lists the
decisions and any question for the person with options and a recommendation.
Base: oss at the commit that adds this card (the brief names it).

## The rule type, the TV's TLS fingerprint and the link's lines drawn, 2026-11-23

designer, 4aa18a83 and 4af56e0a.
- **Split tunnelling (TV60, TV61, TV67, TV68).** The apps run by name, with none lifted, under «Choose
  apps». The lead holds «Hide system apps» and, under it, «Rule type» as two choice rows («Bypass VPN»,
  «Through VPN»). ↑↓ walk them without changing anything, and OK picks. The screen opens on the list
  the routing mode makes useful: Bypass VPN in All through VPN, Through VPN in Selected only.
- **TLS fingerprint.** TV42 gains a TLS fingerprint block, which opens TV66, a choice screen like TV24.
  `TvLanguageChoices` and `TvFingerprintChoices` share `TvMenuChoices`.
- **The link screens' lines.**
  - TV19 and TV22 show `chooseSendToTv` at the left over «Same network on both devices», and TV19 shows
    `scanWithCamera` under the code.
  - TV29 and TV33 show `chooseReceiveFromTv`, the approved line where the TV sends, at the left.
  - TV58 shows `scanWithCamera`.
  - K34 and K38 say the QR carries the `glitchvpn://link/…` link.
- **Flow T.** Step 5 lists Connection.
- **Outside the card.** «In Through VPN, moves here» became the shipped «Moves from Through VPN / Bypass
  VPN» in `kit-settings-shared.jsx`, which moves NS3–NS5, NP5, NP25, NP26, NM4 and NM5 (not rendered).

No new strings. Asked of the person: whether split tunnelling opens on the list the mode makes useful
(drawn) or always on Bypass VPN as the phone does. The digest is stale again for K33, K34, K35 and
«moves here».
- Cost: designer (Opus), about 389k tokens, 117 tool calls, 13 minutes.

From the review of B-0473 part 2b-i, for the design: TV19's «Receiving from <name>» line (approved copy)
is not drawn on the frame, and a TV with no LAN address to listen on has no frame.

## The person's answers, 2026-11-23 (later)

- Split tunnelling on the TV opens on the list the routing mode makes useful, as drawn (TV60).
- The strip's back label to Add configuration is `addConfig.titleShort`: RU «Добавление», EN «Add
  configuration» unchanged.
- TV19's and TV22's title, cut in Russian at 1280×720: «С телефона или компьютера» was rejected, since it
  does not say what the screen is. The copywriter drafts others.

## Card (code, slice 14: a provider tile's options and a subscription's Details)
Goal: On the TV, a long OK (or the Menu key) on a provider's tile opens its menu under the tile. Details
opens the subscription's Details as a screen under Home (TV63–TV65). Delete asks «Delete provider?»,
then the tile goes and the ring lands on the tile that took its place (TV55–TV57).
Out of scope: split tunnelling and the TLS fingerprint (slices 15 and 16); the phone's Details.
Domains: app-ui (the TV's shelf and Home; Details under Home).
Contract: none. One mechanism:
- The long OK is `TvLongPress` (slice 12), on the tile as on the row.
- The menu is F18 with `providerMenu`'s Details and Delete. The TV has no browser, so no Account or
  Support, and a subscription takes no Rename (B-0204). `providerMenu` leaves them out by the same means
  `ownServerMenu` uses, not by a second list.
- Delete is `confirmDelete(provider: true)` and `deleteProvider`.
- Details reads the phone's `subscription_details.dart`. Update is `refreshProvider`, and Interval is the
  phone's refresh interval through the TV's segments.
- The screen sits under Home as TV58 does. Routing profile and DNS are each one reading stop (the
  person, 2026-11-23), as TV58's link block is. The address stays masked with no show or copy.
Design: TV55–TV57 and TV63–TV65 (`design/cross-platform/flow-T.js`, `screens-tv-*.jsx`, K33). The menu
stands under the tile, its left edge on it, over the head, with the tile raised and no ring. A deleted
tile's ring goes to the tile that took its place, and to the one before when the last before «+» goes.
In TV65 an update that failed shows TV16's warning under Updates, and the D-pad stays on Update. The
pages win.
Copy: existing — Details, Delete, «Delete provider?» with its body, Update, Interval and its values,
Routing profile, DNS, the masked address, the server count, and the update-failed line.
Flows: on the stick, with a made-up subscription only if one can be added without the person's (else
the menu and Details on a provider already there, with no delete): long OK opens the menu; Details,
Update, Interval, the reading stops, Back.
Done when:
- goldens of TV55–TV57 and TV63–TV65 in the four themes, read;
- widget tests:
  - a long OK and the Menu key open the tile's menu; a short OK still opens the tile;
  - Back closes the menu onto the tile;
  - Delete's Cancel keeps the provider, and Delete removes it with the ring as TV57 says;
  - Details opens with the D-pad on Update, ↓ walks Interval and the reading stops, and Back returns to
    the tile;
  - a failed update shows the warning with the focus kept;
- `flutter analyze` clean; the tests `tool/areas.dart` names pass, `tv_arrows_test.dart` too; `--check`
  passes; the style-reviewer run.
Base: oss at the commit that adds this card (the brief names it).

## Card (code, slice 15: split tunnelling on the TV)
Goal: On the TV, Settings › Routing › Split tunneling opens a screen of its own (TV60, TV61, TV67, TV68,
TV62) in place of the phone's list:
- the lead holds «Hide system apps» and the rule type, «Bypass VPN» or «Through VPN»;
- the main column lists the apps by name, and OK ticks a row in place;
- it opens on the list the routing mode makes useful;
- leaving after a change with the tunnel up raises the Reconnect toast once.
Out of scope: the TLS fingerprint (slice 16); search (the person: none on the TV).
Domains: app-ui (the TV's settings).
Contract: none. One mechanism:
- the phone's `split_tunneling_controller.dart` and `app_picker_controller.dart`;
- the rule-type rows are `RadioChoiceRow` (`core/ui/choice_rows.dart`);
- an app row is K18's;
- the toast is the routing reconnect toast slice 7 put on the TV (`routingReconnectProvider`);
- the screen sits under Settings as Language's does (`tv_language_screen.dart`).
Design: TV60, TV61, TV67, TV68 and TV62 (`flow-T.js`, `screens-tv-settings.jsx`, K35).
- ↑↓ on the rule type walk without changing it, and OK picks.
- The list keeps its rows and order when the type changes; «Moves from …» marks an app the other list
  holds.
- «Hide system apps» is on by default and not remembered.
- The screen opens on Bypass VPN in All through VPN and on Through VPN in Selected only (the person,
  2026-11-23).
- The toast comes once, on leaving, not on each tick.

The pages win.
Copy: existing — «Split tunneling», «Hide system apps», «Rule type», «Bypass VPN», «Through VPN»,
«Choose apps», `routing.wizard.movesHere.*`, «Applies on next connection», «Reconnect».
Flows: on the stick: open it from Routing; tick an app and untick it; switch the type with OK, not by
passing; turn off «Hide system apps» and back; leave with the tunnel down (no toast). Never connect a
real server on the stick.
Done when:
- goldens of TV60, TV61, TV67, TV68 and TV62 in the four themes, read;
- widget tests:
  - it opens on the list the mode makes useful;
  - passing the rule type changes nothing and OK changes it;
  - a tick stays in place and is stored through the controller;
  - «Hide system apps» filters and is not remembered;
  - leaving after a change with the tunnel up raises one toast with the focus on Reconnect, and with
    the tunnel down none;
- `flutter analyze` clean; the tests `tool/areas.dart` names pass, `tv_arrows_test.dart` too; `--check`
  passes; the style-reviewer run.
Base: oss at the commit that adds this card (the brief names it).

## Slice 15 merged, 2026-11-24

fd5ab73a..422a3a06: Settings › Routing › Split tunneling opens its own screen on the TV
(`tv_split_tunneling_screen.dart`) in place of the phone's list.
- **The lead** holds «Hide system apps» (on, not remembered) and the rule type as `TvChoiceRow`s: the
  DNS screen's row, moved out, as K16's one-line TV row is. ↑↓ walk the rule type without changing it,
  and OK picks.
- **The list** runs by name, with a tick in place through `SplitTunnelingController`, and «Moves from …»
  for an app the other list holds.
- **Opening.** It opens on the list the routing mode makes useful, with the D-pad on the first app once
  the apps load, unless a key, OK included, came first.
- **Moves.** ↑ from the first app goes to the way back, and a reached row stays above the fade.
- **Leaving.** One Reconnect toast after a change with the tunnel up.
- **Icons.** `AppIcon` decodes at its drawn size (phone included).

Tests: a live routing state for the ticks; a held listing for OK during loading. The whole suite passed
(6281). The list is a plain column: the walk with «Hide system apps» off on the stick decides whether it
needs to be lazy.
- Review: domain-reviewer (Opus, high), one blocking finding (a file in no area) and four should-fix.
- Cost: fullstack (Sonnet), about 256k tokens, about 90 tool calls over two rounds, about 19 minutes;
  domain-reviewer (Opus, high), about 151k, 65 calls, 9 minutes.

## Card (code, slice 16: the TV's TLS fingerprint)
Goal: The TV's Settings gain Connection with a TLS fingerprint row (TV42). Its OK opens TV66, a choice
screen like Language's (TV24): «From the server», then the fingerprint names the engine offers, with the
current one marked.
Out of scope: the connection mode and Proxy (TV42's other rows, TV43), which wait for B-0030; a
fingerprint per provider (the person: none on the TV).
Domains: app-ui (the TV's settings).
Contract: none. One mechanism:
- the value is the general `tlsFingerprint` preference the phone's and desktop's `TlsFingerprintSelect`
  writes (`settings_controls.dart`: `tlsFingerprintInForce`, `tlsFingerprintOptions`);
- the section joins `TvSettingsSection` in the place flow T's step 5 and K35 give it;
- the choice screen is Language's (`tv_language_screen.dart`), made the one choice-list screen both use,
  as the pages' `TvMenuChoices` is.
Design: TV42 (the TLS fingerprint block under where the mode's block will stand; for now the section
holds this block alone), TV66, K35, flow T step 5 (`design/cross-platform/flow-T.js`,
`screens-tv-settings.jsx`, `kit-tv.jsx`). The list runs past the column's foot into the fade, and a
reached row stays above it. The pages win.
Copy: existing — «Connection», «TLS fingerprint», «From the server» (`tlsFingerprint.*`); the engine's
names are identifiers, not translated.
Flows: on the stick: Settings › Connection › TLS fingerprint, pick a name, Back shows it on the row;
pick «From the server» again.
Done when:
- goldens of TV42 (this section) and TV66 in the four themes, read, and TV24 unchanged;
- widget tests:
  - the row shows the value in force;
  - OK opens the list with the current one focused;
  - OK on a name writes the preference and returns to the row;
  - Back leaves without writing;
- `flutter analyze` clean; the tests `tool/areas.dart` names pass, `tv_arrows_test.dart` too; `--check`
  passes; the style-reviewer run.
Base: oss at the commit that adds this card (the brief names it).

## Slice 14 merged, 2026-11-24

019a1447..f2ab51c6.
- **The menu.** A long OK (or the Menu key) on a subscription's tile opens F18 under it, with Details and
  Delete (`providerMenu` leaves out an item with no callback). The row and the tile open their menus
  through one widget, `TvLongOkMenu`.
- **Delete.** `confirmDelete(provider: true)` and `deleteProvider`; the ring lands as TV57 says.
- **Details** is a screen under Home (`tv_subscription_details.dart`):
  - the masked address and the server count in the lead;
  - Update and Interval first, with the D-pad on Update even when the data arrives late;
  - Routing profile and DNS as one reading stop each;
  - TV16's warning under Updates after a failed update.
- **The harness.** The television now pumps Android, as the stick runs it, so the goldens no longer draw
  desktop scrollbars it never shows (TV20, TV32, TV37, TV38, TV64 redrawn). TV golden files preload
  their flags.

The phone's and desktop's provider menus were measured unchanged. The whole suite passed (6322).
- Review: domain-reviewer (Opus, high), nothing blocking, a scrollbar only the harness drew, stale
  comments.
- Cost: fullstack (Sonnet), about 315k tokens, 120 tool calls, 25 minutes; fullstack (Sonnet, the fix
  round in a fresh agent), about 170k, 86 calls, 14 minutes; domain-reviewer (Opus, high), about 177k,
  93 calls, 11 minutes.

## Slice 16 merged, 2026-11-24

c72c6afd..d3be1248: the TV's Settings gain Connection, after Interface, holding one TLS fingerprint row
(the mode and Proxy rows wait for B-0030).
- **The choice screen.** Its OK opens `TvTlsFingerprintScreen`. That screen and Language share one
  choice-list screen, `TvChoiceListScreen<T>`, as the pages' `TvMenuChoices` is.
- **The list** is «From the server», then `tlsFingerprintOptions` for the engine mode, written through
  `setTlsFingerprint`. A long list fades at the foot, and a reached row stays above it.
- **Goldens.** TV24 is byte-unchanged. The other TV settings goldens moved only by the lead's new row.

The whole suite passed (6337).
- Review: the builder ran the style-reviewer; its note on the arrow runs went to B-0544.
- Cost: fullstack (Sonnet), about 170k tokens, 71 tool calls, about 15 minutes.

## Slices 13–16 walked on the stick, 2026-11-24

qa, oss adee2b8f, with a made-up subscription served from this machine through `adb reverse` (three
servers in a documentation range, long names).
- **Passed:**
  - slice 14:
    - a held OK and the Menu key open the tile's menu, and a short OK opens the tile;
    - Details opens on Update, and Update refetches;
    - Interval and the reading stops work;
    - a failed update shows TV16's line with the focus kept;
    - Back returns to the tile;
    - Delete's Cancel keeps it;
  - slice 13: the tile's name, a long row and the head's second line run;
  - slice 15:
    - it opens on the useful list in both modes, and the rule type changes only on OK;
    - a tick stays in place;
    - no toast with the tunnel down;
  - slice 16: the fingerprint list opens on the value in force, a pick shows on the row, and Back does
    not write.
- **Failed, sent to a fix run:**
  - after scrolling to DNS and back, Update takes the focus under the title, out of view;
  - the app list is in the package manager's order, not by name;
  - «Hide system apps» off (76 rows) froze the UI about 6 s and tripled each step's cost, so the list
    goes lazy;
  - a stale hash in `tv_settings_section.g.dart`.
- **By eye:** the Updates card's top corners look square beside the rounded lead card, and a light band
  shows under the foot's fade.
- Cost: qa (Opus, medium), about 267k tokens, 193 tool calls, 37 minutes.

## The walk's fixes walked again, 2026-11-24

qa, oss 71f4b493, on the stick.
- **Passed:**
  - Update comes back into view after scrolling, with its ring whole;
  - the app list is in name order (80 names, Latin before Cyrillic);
  - «Hide system apps» off now costs 1.7–2.2 s of main-thread CPU and 3.3–4 s busy, against 5.2 s and
    about 6 s, and a step costs about a third of what it did;
  - no light band under the foot's fade on Details and split tunnelling;
  - the made-up subscription was deleted, and nothing else changed.
- **Found, sent to a fix run:**
  - a held ↑ midway in the lazy list throws the focus to the way back, and → no longer enters the list
    until the screen is reopened;
  - «Android TV Home»'s no-break space breaks the name order;
  - returning to Update reveals the button but not its section title.
- Cost: qa (Opus, medium), about 213k tokens, 138 tool calls, 34 minutes.
