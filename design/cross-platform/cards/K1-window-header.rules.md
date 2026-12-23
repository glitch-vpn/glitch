# K1 · Window and header — rules under the card
Status: approved 2026-12-23 #1023

## Window header — desktop

- win-header 40, the same in simple and advanced: surface fill, no line along the bottom (K2, «The shell and the content's panel»), top corners 16 — the window frame.
  The desktop sits on a 32 grid: header 40, controls 32. The whole bar but its four buttons moves the window, the wordmark too.
- At its end, from the corner: close and minimise, 24, notifications and add, 8 apart. The person, 2026-12-23, #1023: four equal
  glyphs, none where or how Windows has its own, read as unfinished.
- Logo Text stands over the middle of the page: of the content's panel, half of the rail's 56 off the window's middle; of the
  window on the first run, which has no rail (K44). It is never nearer than 24 to add, which moves it off the middle only in
  a narrow window at a large interface scale: at 1.5 in 744. A drawer does not move it.
- The wordmark always moves (the person, twice), and stands on one frame in Reduce motion alone (K40). Its strongest jerk reaches 21 past
  the word, so nothing stands nearer than 24.
- notifications opens the notification centre (K30). An unread notice puts an F8 dot on the bell: 8,
  accent-pink, a 2 stroke in the header colour (surface), at the glyph's top-right. An app update is such a notice (K47). No F11 sway
  in the app: the window stays open for hours.

## Its buttons

- add and notifications — F1 icon-btn · window header, 28 with an icon of 16: strong-muted at rest; under the pointer fg on
  surface3, pressed fg on border. The kit's ghost takes surface2 under the pointer, which cannot be told from this surface.
- minimise and close — Windows' own in form: 46 wide, as tall as the header, no radius, flush with the window's corner, which
  cuts them. The glyph is 10, its line 1 rounded to whole physical pixels, fg. They are the system's signs and not the app's
  icons, so they stand outside the icon scale and the icon font.
- Under the pointer minimise is surface3 and close is danger with its glyph on-danger; pressed, border and danger at 80 % over
  surface. Close hides the window to the tray (K49); it is red because every Windows program's is.
- Focus: the kit's ring, 2 in focus — 2 outside add and notifications, inside the edge of minimise and close.
- A window that is not in front draws the header's content at 0.5, as Windows does: the wordmark, which goes on moving, the glyphs and the dot. A button
  under the pointer is whole.
- Windows only as drawn. On Linux and macOS the system draws the window's buttons, and the wordmark keeps the middle.

## Rejected (#1023)

- Played on design/explorations/1023-window-header.html. The wordmark in the corner: the rail ends under the middle of the word, the panel's rounded corner stands
  under its letters, and the window's edge cuts its jerk. The wordmark from the page's left edge: shifted on Home with the
  mascot, with an empty corner beside it. A header of 48: the word sat no better.
- add and notifications at the left, over the rail (the person); in the rail, among the destinations; the settings' tabs in the
  header, whose Russian labels do not fit 744; a wordmark that stands and plays now and then (the person).

## Under a dialog

- The header is window chrome and stays outside the F13 dialog scrim: add and notifications draw disabled (0.4) and do not press;
  minimise and close still work, with their pointer and press; the header still moves the window, and the wordmark still moves.
- The rail, the body and an open drawer go under the scrim. A drawer alone leaves the header as it is.

## Header — mobile

- The iOS status bar, 44 (surface), follows the device, not the app's scale.
- Under it, top-bar 56: Logo Text on the left, padding 4 / 16; on the right three ghost icon-btn F1 (UI-kit) — add, qr_scan (opens
  the «Scan QR code» sheet, F20, AM8), notifications — 32 with a 16 icon and a 48 hit target, so 16 apart: the targets
  meet and do not overlap. Icons of 24 are for navigation only.
- No window buttons on mobile.

## Mode and Logo Text

- No mode switch in the header: it lives in Settings — the Mode row, «Standard» and «Advanced» (K14).
- The person picks the mode, not the window's width: simple is 744 × 730, advanced is 1180 × 730.
- The logo is glitch-art, preset logo (logo_static.svg, colour fg), the same as on Extension New: height 16.4, from
  the GLITCH wordmark in Figma, box 40. On these pages it is paused until the «Glitch: pause / live» switch runs it.
