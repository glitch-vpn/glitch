# K49 · The window and the tray on Windows — the rules under the card
Status: approved 2026-12-05 B-0147

## The window and the switches

- The person's decision (2026-11-16, B-0147): Settings › General on the desktop — «Minimize to tray on close», on by default, and «Launch at sign-in», off (B-0148). With the first on, × hides the window and the VPN keeps running; with it off, × leaves the app. Android has no such rows (there, B-0474).
- Both are F19 rows with an F3 toggle, a block of their own after the app's look (Language, App theme, Interface scale, Reduce motion), before Announcements; the same in simple and advanced (NS22). The glyphs are download (the window goes to the tray) and power_settings_new (it starts when the machine starts); both are in the font.
- No descriptions: the label names the behaviour. Rejected: «The VPN keeps running» under the first — it restates what «minimize to tray» means, and the tray itself shows the VPN's state; «Starts in the tray» under the second — see below, that is the default behaviour, not a choice.
- Launch with the system: the app starts when Windows signs in, in the tray, with no window, and does not connect on its own. Rejected: opening the window at every sign-in — a window that pops up at sign-in is why people turn autostart off.
- Leaving (Quit in the menu, × with the switch off) always stops the tunnel: on Windows it does not run without the app (B-0147). The tray icon is there the whole time the app is running, at either position of the switch.
- The first close with the switch on shows one Windows notification (WS4): «Still running in the tray» and «Quit from the tray icon's menu.». Once per install. Why: the switch is on by default, the person did not choose it and expects × to leave, and Windows 11 hides a new icon in the overflow behind ^, and the app cannot pin it itself. Rejected: silence — the app vanishes with the VPN still running; a dialog on every close — it gets in the way every time, for one lesson. Approved by the person with the rest (q113, 2026-12-05).

## The tray icon

- The app's head (glitch_icon) at 16 — the same shape in every state. Not connected — one colour, the taskbar's (white on a dark bar, black on a light one: Windows does not recolour tray icons, so the app picks the pair from SystemUsesLightTheme and changes it when Windows changes mode). Connected — the logo's four quarters: the bar's colour, blue, green, pink — as the former tray_active.ico. Connecting — a warning-mark ring at the bottom right. Error — a danger-fg dot in the same place. The ring and the dot are cut out of the head in the bar's colour (1 px).
- The four states read apart without colour: a one-colour head, a head with a ring, a head with a dot, a head in quarters.
- The colours are tokens: the quarters in -fg shades (in the dark theme, the brand's values; on a light bar they hold 3:1), the ring warning-mark, the dot danger-fg.
- Rejected: motion while connecting (the icon changing frames) — blinking in the taskbar distracts, and the ring and the tooltip already say connecting; the whole head in the state's colour (green, yellow, pink) — on a light bar a yellow head and a green one disappear (accent-yellow 1.8:1), and the difference is only the hue; the wordmark — it does not read at 16.
- In the frames the head is the glitch_icon.svg vector as a mask (the copy is cross-platform/art/tray-head.svg): the glitch_icon font glyph in Chrome on Windows at 16 draws hollow and the contours break; at 64 it is whole. The font's defect goes to the backlog.
- No new font vectors. The tray needs .ico files, from glitch_icon.svg and the icon's geometry, at 16, 20, 24, 32 (scale 100, 125, 150, 200%): tray_disconnected_dark, tray_disconnected_light, tray_connecting_dark, tray_connecting_light, tray_connected_dark, tray_connected_light, tray_error_dark, tray_error_light — in place of tray_active.ico and tray_inactive.ico in assets/images and windows/runner/resources.

## The menu and the tooltip

- A left click opens the window (and brings it forward when it is behind others). A right click opens the menu: the status in grey, a divider, Connect or Disconnect, Show window, a divider, «Quit Glitch». The order is the person's.
- The status is one line, the same wording in the menu and as the tooltip's second line: «Not connected», «Connecting to <server>…», «Connected to <server>», «Connection failed»; the server is the one chosen on Home. Disconnect while connecting cancels the attempt; after an error — Connect. With no servers, Connect is grey. Drafts until the copywriter.
- The menu is Windows' own (TrackPopupMenu), not F18: Windows draws it at the pointer, with keys, a screen reader and the system's dark mode (the app turns Windows' dark menus on, so the menu is not light on a dark system). Drawn to Windows 11's geometry — radius 8, padding 4, items of 28 with a check column of 32, Segoe UI 12 — on the theme's tokens, so a frame reads in each theme (as K45's system dialogs). No glyphs on the items: that is a Windows tray menu.
- Rejected: an F18 menu in a Flutter window of its own — a second frameless window opens late, loses focus and the dismiss-on-click-away, and it has to be taught keys and the screen reader again, and it differs from every neighbour in the tray; a bold default item (Show window, the left click's action) — an old Windows habit, and Windows 11 does not do it.
- The tooltip under the pointer is «Glitch» and the status line (WS3).
