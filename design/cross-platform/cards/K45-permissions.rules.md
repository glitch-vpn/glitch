# K45 · The permission screens — the rules under the card
Status: approved 2026-12-03 B-0611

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
- The row Status notification stays, first in Settings › Connection (OM13): the value is what Android holds (On or Off), ↗ opens the app's notification settings in Android — the permission belongs to the system, and after the second refusal there is no other way. Rejected: a switch on the row (the app cannot turn it on itself); the row only when Off (a setting that is there and then not); a reminder on Home (Home is for connecting).

## The system's dialogs

- Android's dialogs are the system's chrome, like the iOS status bar: their geometry (radius 28, padding 24) and words, drawn on the theme's tokens so the frame reads in each theme. The words are Android 10–15 (Connection request) and 13+ (Allow Glitch to send you notifications?).
- The words on the app's screens are drafts in English; the copywriter writes the locales.
