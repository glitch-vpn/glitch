# K45 · The permission screens — the rules under the card
Status: approved 2026-12-09 B-0151

## The VPN disclosure

- Google Play's rule on VpnService (the person, 2026-12-03): a prominent disclosure inside the app — a screen of its own, not together with other disclosures; why the app needs the VPN service and how it uses it; consent by an explicit action (Back and Home are not consent); for review, a video of up to 90 s where it is shown.
- When (q87, 2026-12-03): on the first press of Connect, before the system's VpnService.prepare dialog (OM9) — phone, tablet, TV. The desktop has no such consent. Not a step of the first run (K44): it is asked where it is needed.
- What it says is only for the app (q87): Glitch is a client, not a provider. Providers have accounts, and their servers see the traffic they carry, so neither «nothing is collected» nor «no account». The line: the app connects through Android's VPN service. Two facts: traffic goes through the server the user chose, as the routing rules say; the app reports nothing about the user — there is no telemetry, and what the server sees is the provider's to decide. Under the facts, what comes next: «Android asks you to allow the connection next.»
- The look is a settings screen, not a conversation: the vpn_lock glyph at 32 on a 56 plate of accent-bg-blue (Connect's idle blue), a display title, one line, two facts as F19 rows with the glyphs route and shield_lock, a «what next» line in body-s muted-fg; Continue and Not now at the bottom, full width.
- Continue is the only consent, and it leads to the system's dialog. After OK the disclosure is not shown again; Cancel in Android's dialog is Home with no connection, and the next Connect shows the disclosure again. If the VPN is revoked in Android's settings (another VPN took the place), the disclosure stands again before the next dialog.

## The choice, and what was rejected

- A screen of its own with the facts as rows (OM6, OB3, TV129) — q87: that is the «screen of its own», and a reader takes a row per fact.
- Rejected: an F6 sheet over Home — a Google reviewer may not count a sheet over Home as a separate screen, a risk of a store refusal for the sake of one gesture; one paragraph — a paragraph is skipped, rows are read. The sheet live: design/explorations/B-0611-first-run.html.
- The way out is Not now (secondary, full width, under Continue): back to Home, nothing asked; the system's Back and Home are the same. Rejected: Cancel (it reads as cancelling a connection that has not started); Back alone, with no button (Google requires a prominent way out, not only a gesture); × in the corner (the screen is not a container).
- TV: a screen opened from Home (K32's band, Back to Home), the content in the main column, the focus on Continue.
- Appearing: the screen fades in over 200 ms ease-out, as a step of K44.

## Notifications

- What the app notifies about (approved 2026-12-04, B-0651) — the tunnel's status and K46's notices: providers' announcements, a subscription about to end and one that has ended, an app update. The copywriter's words: the title Notifications, the line «Connection status, announcements, subscription endings and app updates.» (OM10, OM12, OB4).
- When there is something to say (q88) — at the first Connected, when a notification would have appeared: the status is the first thing the app would show in the shade. Rejected: together with the VPN disclosure (Google requires the disclosure on its own), before connecting (there is nothing to notify about yet), as a step of the first run (q55).
- A screen of the same look as the VPN disclosure (q88) — one shape for both permission screens: the notifications glyph on the plate, the title, the line, the shade in miniature — it explains better than a sentence — the «what next» line, Continue and Not now at the bottom. Continue is the Android 13+ request (OM11); Not now closes. The tablet is the same screen in a 480 column (OB4). Rejected: an F6 sheet over Home and a drawer on the tablet (two shapes for two permission screens). It is not asked on TV: there is no notification shade. On Android before 13 there is no permission, and no explanation.
- The miniature is the status (the glyph, Connected, traffic down and up in their own slots, Disconnect) and under it the app's group of notices collapsed, as in K46's shade (UM10): the count 3 and a line per kind — a provider's announcement, a subscription ending, a new version. Two samples show the four kinds the line names. Rejected: four notifications one by one — the screen grows so the buttons leave the bottom of a small phone; the status only — the sample would say one thing and the line another; one notification cycling the kinds — motion on a permission screen, where the person decides, and a frame cannot check it; the former title Connection status — the notices are no longer only about the status.

## After a refusal

- Once more — once (q88): at the first Connected of the next session, the same screen, the way out Don't ask again (OM12). Android allows one more ask after the first refusal, and a second refusal closes the request for good; Don't ask again names that honestly. After that the app does not ask on its own.
- The row VPN status stays, first in Settings › Connection (OM13), named as the app's channel in Android's notification settings (q164): the value is what Android holds (On or Off), ↗ opens the app's notification settings in Android — the permission belongs to the system, and after the second refusal there is no other way. Rejected: a switch on the row (the app cannot turn it on itself); the row only when Off (a setting that is there and then not); a reminder on Home (Home is for connecting).

## The system's dialogs

- Android's dialogs are the system's chrome, like the iOS status bar: their geometry (radius 28, padding 24) and words, drawn on the theme's tokens so the frame reads in each theme. The words are Android 10–15 (Connection request) and 13+ (Allow Glitch to send you notifications?).
- The words on the app's screens are drafts in English; the copywriter writes the locales.

## The VPN refused or taken (approved 2026-12-09 B-0151)

- The card's status is B-0151's proposal for the sections from here on; everything above was approved on 2026-12-03 (B-0611) and 2026-12-04 (B-0651) and is unchanged.
- Cancel in Android's dialog (OM9) shows nothing: Home stays Disconnected, which is what the user chose, and the next Connect shows the disclosure again. Rejected: a toast «VPN permission denied» — it restates the choice the user just made.
- Android refusing with no dialog: while another app holds Always-on VPN, the system closes the consent before it is drawn (seen on MIUI, `AGENTS.local.md`), and Connect seems to do nothing. The plugin tells it from a real Cancel: Android's consent closing within a second of being asked is reported as its own answer, and the app shows a warning toast «Another app is set as always-on VPN» with VPN settings (OM14), Android's page (ACTION_VPN_SETTINGS) where Always-on is changed. Rejected: the disclosure's screen again (it would loop: Continue, nothing, Continue); a dialog of the app's (F13 is for destructive actions and confirmations that leave the app, and this one asks nothing).
- Another VPN app connecting takes the tunnel (onRevoke): Home falls to Disconnected and a warning toast «Another VPN app took over the connection» says why, once, with no action (OM15, TV166). If the app is in the background then, the toast waits for the next open. Rejected: Reconnect as the action — the user started the other app on purpose, and reconnecting takes the VPN back from it, behind a second consent; a notice in the centre (K46) — it is not news to keep.
- The next Connect after a revoke needs Android's consent again, so the disclosure stands before it, as above.

## Battery usage (approved 2026-12-09 B-0151)

- Why a VPN client needs it: on stock Android the tunnel's foreground service keeps running, and the exemption mostly matters to a start by the system (K51) and to vendor ROMs that freeze or kill a background process (MIUI does, even with the tunnel up: the android-device skill, MIUI). So it is not asked by default.
- When: never at the first run, never at the first Connect. Asked where there is a reason — Start automatically's rows (K51), and on the next open after the system stopped a tunnel that was up with no Disconnect, no revoke and no error (the process was killed in the background): a warning toast «The system stopped the VPN in the background» with Battery usage (OM16). Rejected: a third screen after the VPN disclosure and the notifications at the first Connect (three permission screens in a row, for a need most stock phones never meet); a K45 screen of its own like the disclosure (Google asks for a disclosure for VpnService, not for this; the system's own dialog says what it does).
- What the action opens, by the state Android holds: Optimized — Android's exemption request (OM17: «Let app always run in background?», Deny and Allow); Restricted — the app's battery page, since the request cannot lift a restriction the user set; a Xiaomi already Unrestricted — MIUI's App info, for its Battery row; the system's page, with no frame of its own. Stock Android already Unrestricted and still stopped — nothing is left to offer, and no toast is shown.
- After Deny nothing changes and nothing is said; the toast comes again only after the next stop by the system, so it is never shown for nothing and never twice for one stop.
- The fix later: at the head of Settings › Connection, under the status notification (OM13's row, kept), Battery usage with the value Android holds — Unrestricted, Optimized or Restricted — and ↗ to where it is changed (OM18, OB5). The value is muted-fg: Optimized is Android's default, not a fault. It reads warning-fg only while something the user turned on needs it (Start automatically), as K51's rows do. Rejected: a switch on the row (the app cannot set it; Android does, behind its dialog); the row only while Optimized (a setting that comes and goes); a banner on Home (Home is for connecting).
- Google Play: REQUEST_IGNORE_BATTERY_OPTIMIZATIONS is a restricted permission whose use Play reviews; the request dialog needs it, the app's battery page does not. Open question for the person, with the proposal: the request dialog in both flavours, and if Play refuses it, the play flavour opens the app's battery page instead, as self-update already differs by flavour.

## Xiaomi: MIUI and HyperOS (approved 2026-12-09 B-0151)

- MIUI keeps its own Autostart (app op 10008: an app off it is not started for BOOT_COMPLETED) and its own Battery saver, beside Android's exemption. Autostart joins the head of Connection on a Xiaomi (OM19), with K51's states On, Off and Can't be checked.
- Autostart's ↗ opens the Security app's list «Background autostart» (com.miui.permcenter.autostart.AutoStartManagementActivity), where the switch is: the apps allowed to start, then the ones that are not, with Search (OM20). The app's App info (ACTION_APPLICATION_DETAILS_SETTINGS) opens only where the list does not. Decided by the person, 2026-12-22 (#855). Rejected: App info first, the choice of 2026-12-09 — read to its end on the Redmi (MIUI V140), it has no Autostart switch. The cost: the list is a private activity that can move between MIUI and HyperOS, which App info covers, and the user finds the app in a long list, which has Search.
- MIUI's Battery saver has no row of its own: the app cannot read it, and a row that always says «Can't be checked» asks nothing. The Battery usage row covers it, and the Battery row of App info, where the toast leads.
- OM20 follows the Redmi's page (MIUI V140, in Russian) in its layout; its English words are a translation, and the apps beside Glitch are made up.

## The overlap with K51 (approved 2026-12-09 B-0151)

- The head of Connection now holds the status notification, Battery usage and on a Xiaomi Autostart, which K51 also lists under Start automatically. Decided by the person, 2026-12-09 (q160): under the switch only VPN access stays (it has no row elsewhere), and the head's rows turn warning-fg while the switch needs them (OM19; K51's GM2, GM3, GB1). Rejected: both lists (one page saying Optimized twice); the head's rows only while the switch is off (rows that jump). The update window's check (K51) reads the same states.

## Android TV (approved 2026-12-09 B-0151)

- The TV asks for the VPN consent alone: TV129, then Android's dialog. Measured on the Mi TV Stick (Android TV 10, 2026-12-09): REQUEST_IGNORE_BATTERY_OPTIMIZATIONS and IGNORE_BATTERY_OPTIMIZATION_SETTINGS resolve to com.android.tv.settings/.EmptyStubActivity, a stub — there is no battery dialog; a TV on mains never enters deep Doze anyway. ACTION_VPN_SETTINGS and APP_NOTIFICATION_SETTINGS resolve to nothing: there is no VPN page to send the user to, so the always-on refusal (set there only by adb or a device policy) has no way to show, and the revoke's toast takes no action (TV166).

## When each is asked (approved 2026-12-09 B-0151)

- The first run (K44): nothing. The first Connect: the VPN disclosure, then Android's consent (phone, tablet, TV). The first Connected: the notifications' rationale, then Android 13+'s prompt (phone, tablet). The next open after a stop by the system: Battery usage (phone, tablet). Start automatically on: what it needs, row by row (K51). Settings › Connection: the state of each, always, with ↗.
