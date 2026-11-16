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
