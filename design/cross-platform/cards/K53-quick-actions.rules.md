# K53 · Quick actions on Android — the rules under the card
Status: approved 2026-12-17 #35

## What both do

- The tile and the shortcut connect and disconnect the VPN, and nothing else (the person, 2026-11-16, #35). Both work without opening the app: they start the tunnel with the server chosen on Home, and the shade or the home screen stays where it was.
- Not connected: a tap connects. Connecting, Reconnecting or connected: a tap disconnects, as Home's button does; while connecting it cancels.
- A connect that needs Android's VPN consent opens the app on the VPN disclosure (K45, OM6), then Android's own dialog: the first connect, and after another VPN app took the consent. Android shows that dialog only from a screen of the app's.
- A locked phone: the tile asks for the unlock where Android does, then acts. It asks for a disconnect as for a connect, so a stranger holding the phone cannot drop the tunnel. The shortcut is on the home screen, behind the lock already.
- On the TV there is neither: no shade, and its launcher shows no shortcuts. A tablet has both, as the phone.
- While the app is disguised (Mimic to app, K14) there is neither: both carry Glitch's name and mask. The notices already stay silent then.

## The tile's words and tint

- The label is the app's name, «Glitch» (`appName`). The second line is the state; connected, the server's name alone, as Home shows it, since the tint already says connected. Rejected: «Connected to Frankfurt…» (the tray's line, K49) — the line holds about 12 letters, and the name is what would be cut.
- Not connected: «Not connected», `home.status.notConnected`. Connecting and Reconnecting: «Connecting…», `notification.connecting`; «Reconnecting…» would be cut in Russian. Disconnecting: «Disconnecting…», `notification.disconnecting`.
- No server chosen: «No server», a draft — the one word missing. The app's «Server not selected» (`connectionInfo.notSelected`) is 102 wide at the line's 12, and the line is 89 on a phone 390 wide. «No servers» (`home.empty.title`) is untrue when there are servers and none is chosen.
- After a connect that failed: «Not connected», the tile unlit. The reason is Home's to say: the line has no room for it.
- Android tints the tile, its icon and its words; the app gives a state and a one-colour icon, never a colour. Connected is active (lit), no server chosen is unavailable (dim), and everything else is inactive. Rejected: lit while connecting, as Android's Hotspot is — a lit tile would say the traffic is in the tunnel before it is.
- Unavailable does not answer a tap: that is Android's rule. A long press on the tile in any state opens the app on Home, where a server is chosen. Rejected: an inactive tile that opens the app on a tap — it looks ready to connect, and is not.
- A long server name is Android's to cut: Android 16 scrolls it once, then fades it at the edge; Android 12 to 15 end it in an ellipsis. The app sends the whole name and shortens nothing. Android 7 to 9 have no second line, so there the icon and the tint are all the tile says.

## The tile's icon

- One colour, on a canvas of 24 with a margin of 2, from the three outlines of glitch_icon.svg: the head, the visor, the nose. Android draws it at 20 (Android 12 to 15), at 28 in a large tile and at 32 in a small one (Android 16), where it stands alone with no words.
- 1 The notification's icon in every state: the filled mask. Its form holds at 20. Its file does not: ic_notification fills all 24, so in a tile it would stand a fifth larger than Android's own icons, and it is a bitmap; it is drawn again as a vector with the margin.
- 2 An outline in every state, the line 1.75, the visor and the nose filled. Lighter beside Android's filled icons, and on the lit tile it is the thinnest mark in the row.
- 3 The form follows the state: the outline when not connected and with no server, the outline with three dots for the visor while connecting, the filled mask when connected. Chosen (the person, 2026-12-17): the state reads without the tint, in a small tile with no words and on Android 7 to 9; it is how the tray's icon tells its states (K49), and how Android's own icons do, an outline off and filled on. While it disconnects the tile keeps the filled mask, as the tray does.
- Android's tile editor shows one icon before the tile is added: the filled mask in 1 and 3, the outline in 2.
- Rejected: the wordmark, which does not read at 24; the visor alone, which is a pill with no face.
- The proposals are played in `design/explorations/35-quick-tile.html`.

## The shortcut, and the chrome

- One entry: «Connect» when not connected (`tray.connect`), «Disconnect» while connecting or connected (`tray.disconnect`). It is one shortcut whose word changes, so a copy the person dragged to the home screen changes with it.
- Before a server is chosen there is no entry: the menu holds Android's own rows alone, App info here. A copy already on the home screen opens the app. Rejected: an entry Add configuration — the card is connecting and disconnecting; a dim Connect — launchers draw none.
- The icon is the power sign, power_settings_new in the app's font, for both words, in fg's cream on #212121 in both themes: the plate of the app's own icon. Drawn at 32 on the adaptive canvas of 108, of which a launcher shows 72. Rejected: play and stop, which belong to one Home style (K42); the mask, which repeats the app's icon beside it; the plate in brand-blue, which outshines the app's icon.
- The shade and the launcher are Android's own, drawn on the theme's tokens, as K45 and K46 do: a lit tile is accent-blue-fg with its icon in bg, where Android takes a colour from the wallpaper. Other makers draw their own: Xiaomi's tiles are round, with the words under them or none.
- Android 16's geometry: a tile 72 high, gaps 8, a large one two columns of four, its icon's plate 56 at radius 16, its radius 24 lit and a pill unlit, the lines 14 and 12. Android 12 to 15: 80 high, radius 28, two columns, both lines 14. The launcher's menu: 216 wide, rows of 52, icons of 35.
