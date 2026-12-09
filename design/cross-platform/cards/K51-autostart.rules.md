# K51 · Autostart — the rules under the card
Status: approved 2026-12-07 B-0672

## What the setting decides

- The person's decision, 2026-12-07 (B-0672, q126): autostart is a setting, off by default. Clarified by the person on 2026-12-07 (q127): «Start automatically» — the app starts when the system starts: when the phone, the tablet and the TV turn on (BOOT_COMPLETED), and at Windows sign-in (K49). An in-app update (MY_PACKAGE_REPLACED) is the same kind of start, but secondary: the switch helps it, and the update window says so itself. On the phone the switch also starts the app at power-on; Always-on VPN (the Kill switch row) stays the system's path beside it, not in its place.
- Phone and tablet: the app's own start is after the first unlock, not at the moment of power-on. Configs sit in an encrypted database, and Android's keystore gives up its key only after the first unlock (LOCKED_BOOT_COMPLETED would not help the app). A TV has no lock and starts at power-on.
- Android's Always-on VPN also starts the app at boot and can keep traffic closed until the tunnel is up («Block connections without VPN»). Where both are on, there is one start: whoever arrives first brings the tunnel up, and the second sees it up and does nothing — there is no second tunnel. Always-on lives on the Kill switch row (K15), under this block: its state is there, and ↗ into Android's VPN settings.
- The name (a draft for the copywriter): «Start automatically». Rejected: «Autostart» — that is what MIUI calls its own permission, and that permission's row stands under the switch, so two rows with one word would read as one setting; «Auto-reconnect» — it reads as reconnecting after the link drops, which the app already does (Reconnecting).
- One description, the same on every device — a start by the system: «Starts with the device» (a draft; the copywriter's words). Updates are not named (q127). Not «when the device turns on»: on the phone and the tablet the start waits for the first unlock, and a literal «when it turns on» would promise what is not there. Rejected: «Restores the VPN after app updates» — it made the secondary start the main one; separate descriptions for the phone and the TV — the start is now the same.
- The glyph power_settings_new — the same as «Launch at sign-in» on Windows (K49): one idea, one mark.

## Connect on launch

- The person, 2026-12-07 (through the coordinator): a second switch in the same block — connect when the app starts (B-0474), on any start. Off by default; it asks for no permission, and there are no rows under it.
- What the two switches do, by who started the app (the person, 2026-12-07; the table is on the card too): Start automatically alone — a start by the system (the device turning on; on Windows, sign-in: «Launch at sign-in» opens the app in the tray; an in-app update counts as that start) brings the tunnel back if it was up, otherwise nothing; the user opened it — nothing. Connect on launch alone — the system does not start the app; the user opened it — it connects. Both — they connect on every start, by the system and by the user, even if the VPN was off before: that is what someone who turned both on is waiting for.
- The exceptions, in every case: no server is chosen; the user disconnected themselves in this session; the tunnel is already up.
- The name (a draft for the copywriter): «Connect on launch», as in B-0474; the description «Connects whenever the app starts» — «whenever» covers starts by the system too, so beside Start automatically's description the two together read as the table's third row. The glyph play_arrow means a start. Rejected: no description — then it is not clear that, with Start automatically, it also connects on a start by the system; power_settings_new — that belongs to Start automatically; one switch with three positions — each of the two reads on its own and turns on without the other.
- Order in the block: Connect on launch first, then Start automatically and its permissions under it (GM1–GM3, GB1, TV158, TV159). Rejected: Connect on launch last — the permission rows would stand between the two switches and would read as belonging to it.
- Desktop (not drawn, a proposal): in General, directly under «Launch at sign-in» (K49), as a row with a switch. «Launch at sign-in» is Start automatically on Windows (it opens the app in the tray and brings the tunnel back if it was up); together with Connect on launch, that is a connection at every Windows sign-in.

## Where it stands

- Phone and tablet: its own F19 block in CONNECTION, 24 under the mode's block and above the connection's block (Kill switch the first row), at both depths (GM1, GB1). Its own block, not a row of the connection's block: the switch and what it needs are one object, and the rows that open under it do not mix with HWID, Engine and the rest. Rejected: the last row of CONNECTION — under the Advanced rows it would not be found, and the link from the update window leads here; in Interface — this is not a look.
- TV: a row of Connection's plain list, right after the mode (TV158); OK toggles it in place (K35, «a switch toggles in place»). The permission rows are indented 28, up to the switch's label (TV159): in a plain list with no blocks, the indent alone says whose rows they are. Rejected: an F19 block on TV — K35 refused blocks on black.
- Desktop (not drawn, a proposal): on Windows the same setting is «Launch at sign-in» in General (K49, B-0148): the app starts at sign-in and, if the tunnel was up, brings it up; Windows has no permissions, there are no rows under it, and there will not be a second Start automatically (Connect on launch stands under it, as above). The update window on Windows opens the release (VS1), and it has no reconnect line until the installer can start the app after itself.

## What it needs, and the states

- Only while the switch is on: under it, one row for each thing it needs, the state read from the system on every return to the app, as Kill switch (K15). Off — not one row: a setting that is off needs nothing, and four yellow rows under a switch that is off would alarm.
- Phone and tablet: VPN connection (VpnService.prepare: Allowed / Not allowed — another VPN app took the consent), Battery usage (an exemption from optimisation: Unrestricted / Optimized — Android 12+'s words), Notifications (On / Off). On Xiaomi (MIUI, HyperOS) also Autostart — the system's own name, which the user will see on the page the ↗ opens: On / Off, and when the hidden operation cannot be read — «Can't be checked».
- TV: VPN connection only. Rejected: Battery usage — a TV is always on mains power, Doze never turns on there, and the row would always read Unrestricted; Notifications — Android TV has no shade, and the VPN service runs with no notification in view. Open question: whether to show them on TV anyway, so the list is the same.
- Allowed is a fact in muted-fg, not a goal: no ↗, no hover. Missing, or not readable — warning-fg, and the whole row is the way to grant it, ↗ 12: VPN connection raises Android's dialog, Battery usage the system's exemption request, Notifications the app's notification page, Autostart the MIUI page (the paths in B-0151). The arrow stands exactly where there is something to do. On TV the D-pad skips an allowed row, as a row that is there to be read (TV149), and lands on the rows that lack the permission.
- «Can't be checked» is warning-fg too: the update window treats what it could not read as not granted and will say «Open the app to reconnect», so the colour in Settings says the same thing the window will say later. Rejected: muted-fg — the person would decide that everything is fine, and the window would say the opposite.
- Turning the switch on asks for nothing by itself: the rows show what is missing, and each one asks for one thing. Rejected: a chain of system screens when it is turned on — three screens in a row, the app cannot bring itself back from MIUI's page, and the person loses where they are.
- There is no summary row («2 of 4 allowed»): the rows already say that.

## The update window

- The Install step while the tunnel is up (K47, the line above the buttons). The switch is on and every permission the platform needs is granted — K47's line «The VPN pauses during the install and reconnects by itself.» (GM4, TV161). Otherwise — «The VPN stops during the install. Open the app to reconnect.» and the way to the setting (GM5, TV160).
- The Install step with no tunnel: both switches on and everything granted — «The VPN connects by itself after the install.» (GM7, the table's third row); otherwise there is no line, as in K47 — after the install the tunnel is off, as it was.
- The way on the phone and the tablet is an F1 link carrying the setting's name: it opens Settings on CONNECTION, and the switch's row is F19 found (GM6), as K50's toast leads to its own row. The setting's name, not «Settings»: the person recognises the row they arrived at. Rejected: a third button — F13 holds two ways out; the way as a line — a tap costs less than reading.
- On TV the way is a code-s strong-muted line under the row, as the path in the install permission (TV144): a third D-pad stop would stand beside Install in the middle of an update. Rejected: a Settings button on TV.
- Open question: whether to say the same thing already on the offer step, before the download, as a second line under «Downloads 31 MB…» — then the person knows before deciding to update; for now the line stands where K47 already speaks of reconnecting (approved, B-0149), and Android's installer comes up over the window.

## The words (drafts for the copywriter)

- Connect on launch; Connects whenever the app starts.
- Start automatically; Starts with the device.
- VPN connection — Allowed, Not allowed; Battery usage — Unrestricted, Optimized; Notifications — On, Off; Autostart — On, Off, Can't be checked.
- The VPN stops during the install. Open the app to reconnect.; Settings › Connection › Start automatically.
- The VPN connects by itself after the install.
- Glyphs: play_arrow, power_settings_new, vpn_lock, bolt (the font has no battery; bolt is energy, and a new glyph was rejected for the sake of one row), notifications, smartphone.
