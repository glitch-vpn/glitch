# B-0651: Notifications: their settings, a centre with history, and a push when one arrives

Domain: data, app-ui, design, copy
Kind: idea
Weight: gets in the way
Found: 2026-12-03, the person and the M13 audit
Related: B-0649, B-0085, B-0134, B-0109

## What happens

A provider holds one announcement. A new text overwrites the old one and a missing `announce` clears it: the
old text is gone (`applySuccess`, `lib/data/repositories/subscription_repository.dart:183-234`). Tests and goldens
are snapshots; nothing changes an announcement while the app runs, and no walk checks the bell's dot coming
back after a change.

## What should happen

The notification centre keeps the provider's past announcements as history; a changed text arrives as a new
item, unread, with the bell's dot. What the history keeps (how many, how long, per provider or in all, what a
cleared `announce` does) is decided in the design round.

## Card (design)
Goal: draw the notification centre with history: the newest announcement per provider and the earlier ones,
read and unread, and what a dismissal and a cleared announce do to it.
Out of scope: the code (after the design is approved).
Domains: design — the notification centre's frames (the inbox and its rules), phone, desktop, TV.
Contract: none.
Design: the existing centre (B-0109, B-0134); propose the history's limits with a recommendation.
Copy: drafted on the frames.
Flows: none yet.
Done when: frames with rules, marked proposals; the options for the limits drawn where they differ; the
design index regenerated; renders for the questions page.
Base: oss at the commit this card lands on

## Scope, 2026-12-03 (the person)
Not only history. Design: the notification settings, covering the provider's announcements and the app's own
notices (a new version, B-0149; the tunnel's status; and, proposed, a subscription about to end or ended, from
the provider's `expire`); the notification centre with its history; the corner cases drawn — an overflowing, a
very short, a very long text, and whether an item carries a call to action (a link a provider gives, «Update»
on a version notice, «Renew» on an expiry). Architecture: how notifications are stored with their history,
dismissals and read marks with their times, and a push from the background when an announcement arrives in a
subscription's refresh (which needs B-0652's background refresh on Android). Android's notification channels
(status, providers' announcements, the app's notices) as the system-side switches the Settings mirror.
Knock-on: the notifications' rationale approved in B-0611 (q88, q90) says the app notifies only of the
tunnel's status; it changes once these notices exist.

The person, 2026-12-03: the expiry notices are wanted — a subscription about to end and one that has ended.

## Architecture (plan, 2026-12-03; with B-0652)
Checked against oss and the plugin at v0.2.40. Decisions wait on the open questions below.

Storage — one table `notices` for every kind (one order in the centre, one path for read, dismiss and push):
`id`; `kind` textEnum `NoticeKind {announcement, subscriptionEnding, subscriptionEnded, newVersion}`;
`provider_id` → providers ON DELETE CASCADE (null only for `newVersion`); `text` (≤ `announceLimit`); `ends_at`;
`version`, `security`; `dedupe_key` NOT NULL (the text; `3d@ends_at`/`1d@ends_at`; `@ends_at`; the version);
`arrived_at` NOT NULL, `withdrawn_at`, `read_at`, `dismissed_at`, `pushed_at`; a unique index on
(kind, IFNULL(provider_id,0), dedupe_key) WHERE withdrawn_at IS NULL, inserts as insertOrIgnore, so a background
run and the interface cannot add one item twice. `subscriptions` gains `expires_at_seen_at`; `announce`,
`announce_received_at`, `announce_reading` and the `AnnouncementReading` enum go (delete rather than deprecate);
`announce_enabled` stays. No call-to-action column: Renew opens the provider's current `profile-web-page-url`,
else `support-url`; Update follows B-0149's install-source rule; an announcement's links stay inline.
Announcements: a 200 with the standing text changes nothing; a different text withdraws the standing item and
adds a new unread one; a missing `announce` withdraws it (history kept, push cancelled); 304 or a failure
changes nothing; a text that returns after a withdrawal is a new item. Retention: the 20 newest announcements
per provider, pruned in the inserting transaction, no age limit; ending/ended notices exist only for the
current `expires_at`; one `newVersion` notice, replaced by a newer one, deleted once installed. A dismissed
notice is hidden but kept (the same text is not new again); a provider switched off still records, hidden and
never pushed. The migration (raw SQL before the drops) carries one announcement per subscription with its read
state, sets `pushed_at = arrived_at` and `expires_at_seen_at = now` so the upgrade pushes nothing.

When a notice is made: an announcement inside `applySuccess`'s transaction (`NoticeRepository.recordAnnouncement`);
ending at 3 days and 1 day before `expires_at` and at the end, firing when `now ≥ expires_at − d` and
`expires_at − d > expires_at_seen_at` (a daily-renewing plan, an add near the end and the upgrade fire nothing;
several missed thresholds insert only the most severe), checked on every scheduler tick, every background run
and after `applySuccess`, no network needed; a new version from B-0149's daily `release.json` check
(`recordNewVersion`).

Channels: Android's status channel (the plugin's `glitch_vpn_core`, LOW), `announcements` and `app_notices`
(DEFAULT), created at launch and on a language change with names from slang; a notice posts with tag `notice`
and id = `notices.id` (the plugin's foreground notification is id 1 untagged). Settings › Notifications mirrors
the channels: one row each, its value the system's verdict, re-read on resume, a tap opens
`ACTION_CHANNEL_NOTIFICATION_SETTINGS`; no stored push switch. Notices are `VISIBILITY_PRIVATE` with a neutral
public version. Windows v1: the centre and the bell, no toasts until the tray (B-0042) and an AUMID.

Background (B-0652): an own Kotlin worker on androidx.work (Apache-2.0), a periodic job every 1 h with 15 min
flex needing a network, enqueued while a subscription exists. With MainActivity's engine attached it calls
`runDue` on a channel `io.github.glitchvpn/background` in that engine (one database connection); otherwise it
starts a headless FlutterEngine at `package:glitch_vpn/app/background_refresh.dart` `onBackgroundRefresh`,
waits for `done` (≤ 9 min) and destroys it. Rejected: the `workmanager` plugin (always a second engine and
database connection; broken on Flutter upgrades), the VPN service's process, exact alarms. The headless engine
opens the database as the plugin's system-start engine does; `PRAGMA busy_timeout = 5000`; at the end it sends
`refreshed` to an attached interface so its streams update. The headless container never touches the core
(`initialize()` would reset the inspector, re-register the status port, clear the connected record): a
read-only `CarriedServers` instead of `ActiveConnection`, direct fetches only — «Through a server» waits for the
foreground, a no-answer is not written, geo files wait. The app's package is outside its tunnel, so a fetch
uses the device's network; no new traffic. The push: after every sweep `NoticePusher` posts each unpushed
notice and sets `pushed_at` (with the app on screen or the provider off it sets it without posting); texts in
the stored locale; reading, dismissing or withdrawing cancels the push; a tap opens the centre. Posting is
Kotlin (`Notices.kt`, androidx.core); rejected `flutter_local_notifications` (large for four calls).

Tests: `NoticeRepository` on the in-memory database with a fake clock (texts, retention, cascade, thresholds,
versions); the migration; `RefreshScheduler` start/stop/timer with `fake_async` on `clockProvider`; the
background run with a fake transport and pusher and a throwing `vpnServiceProvider`. Walk over hours on the
phone: a changed `announce` with the app swiped away pushes within about 1 h (`cmd jobscheduler run -f`), a
cleared one keeps history, an `expire` 3 days + 1 h out pushes, connected all day with the UI gone, the UI
opened mid-run, a channel switched off, after a reboot, Doze, MIUI's autostart, the stick.

Build order: the design round and the contract in parallel (schema with migration, `NoticeRepository`,
`NoticeKind`, `CarriedServers`, `NoticePusher`, `noticesProvider`, `hasUnreadNoticeProvider`, the channels in
`platform.md`, `data.md`'s announce limit corrected to 300); then data (a), platform with the plugin's public
status-channel id through the core chain (b), copy including B-0611's rationale (c), app-ui after the design (d);
then integration and the walk. The schema number follows B-0611's contract, which bumps it first.

Open questions (the architect's recommendation; the coordinator's view where it differs):
1. History: 20 newest per provider, no age limit.
2. A text that returns after replacement or withdrawal: a new unread item.
3. Expiry: 3 days, 1 day, the end; on renewal the ending notices go.
4. 410 (ended by the provider) and 402 (payment required): card states only — the coordinator: notices too
   («subscription ended»), since a provider that hides its traffic sends no `expire` and the status is the only
   signal.
5. «Through a server» and the server fallback: left to the foreground in v1.
6. Windows: no toasts until the tray.
7. B-0149's daily check also in the Android background job, under its once-a-day rule and switch.
8. A disguised launcher: pushes post, private on the lock screen — the coordinator: no announcement or app
   notice pushes while disguised, since a notification carries the app's real name; the centre works as usual.

## Decisions, 2026-12-03 (q91–q101)
- q91: the 20 newest announcements per provider, no age limit; a deleted provider takes its announcements.
- q92: a text that returns after being cleared or replaced is a new unread item.
- q93: a notice is final: an ending notice stays in the history after a renewal (no tracking of renewals; the
  designer's «app notices are a state» is not taken). Thresholds 3 days, 1 day, the end.
- q94: 402 (payment required) is «the subscription has ended». 410 is not read as ended: it and the other
  definitive refusals are «couldn't update the subscription», with the status code and the response's text, if
  any, muted at the bottom — the text as plain text, cut to a length. One such notice per subscription while it
  keeps failing (4xx but 408 and 429); network errors and temporary codes notify nothing; a success clears the
  run, so a later failure is a new notice.
- q95: «Through a server» and the server fallback stay in the foreground in v1 (the core is one native
  instance per process, shared with a running tunnel; a headless engine starting it would reset its state).
- q96: no Windows toasts until the tray, which v1 builds (B-0042, M11); then on Windows only the app's update
  notice is on by default, announcements off — Windows notifications annoy.
- q97: the daily release check also runs in the Android background job.
- q98: no announcement or app notice pushes while the launcher is disguised; masked notifications are B-0653.
- q99: the design's package, with: on the phone the centre's sheet does not cover the top bar; an update
  carrying a security fix stands out; a notice arriving while the user is in the app shows as a toast, not a push.
- q100: the per-provider announcement switches move to a screen or sheet of their own (10–20 providers make a
  long list on Settings); otherwise as drawn.
- q101: four Android channels (VPN status, announcements, subscription ending, app updates); the shade groups
  them (a group summary). Sound: Android lets only the user change a channel's sound after it is made, so no
  in-app sound switch; the announcement and ending channels are made silent, the security update with sound,
  and the Settings row opens the system's channel settings.

## Review of the second round, 2026-12-03 (q102)
The person: the security update's primary button does not fit the card (and the primary button sits poorly in
the design system at large — B-0654); the announcements have no «turn all off»; the centre has no «Read all»,
and «Clear all» should be less prominent (irreversible though it asks nothing); nothing shows how 400 and more
items are paged (20 per provider × 20 providers, plus the app's notices). The coordinator's view on the last: a
lazy list, no «Load more» and no pages; sticky date headers (Today, This week, Earlier) and a filter by provider
(All or one) to find one's way; lowering the history to 10 per provider is the second lever if that is not enough.

## Simple markdown and links, 2026-12-04 (the person, with the coordinator's additions)
A notice's text supports a small markdown: italic, bold and links. A long press on a link shows its full
address; opening one shows a warning — the link is not the app's, open it at your own risk — with the address:
on the phone and the TV a one-line block that scrolls sideways (left and right on the TV); on the desktop a
block that scrolls down, one line if it fits, two if two, and 2.5 lines with a scroll if more.
Added by the coordinator (to confirm with the design round):
- only `https` (perhaps `http`) becomes a link; any other scheme (`intent:`, `javascript:`, `tel:`, `file:`) shows
  as plain text — the provider writes this text;
- the warning shows the host on a line of its own, emphasised, above the full address, so a long host cannot
  hide the real domain past the visible part of a sideways scroll (`glitch-vpn.github.io.example-login.net`);
- on the desktop the full address shows on hover, not on a long press;
- on the TV, where a browser may not exist, opening a link shows a QR code and the address to open on the phone;
- in Android's shade the text is plain (links as their text; bold and italic may stay as spans);
- the 300-character limit counts the raw text, markup included.
No HTML, no images, no autolinks beyond the markdown link syntax. Links in the app's own notices are actions
(Update, Renew), not links in text, and carry no warning.

## Design approved, 2026-12-04
The person approved the third round (q103): K46 and its frames on branch `worktree-agent-a572b2af3a26877ff`. The simple markdown and guarded links (above) are drawn in the next round.

## Cards (code), 2026-12-04
The contract is merged (d9de5f0c8: `notices`, `NoticeRepository`, schema 44, `NoticePusher` and `CarriedServers`
interfaces). The design is approved (K46, flow U). Build order:
- (a) data — the ending check on every scheduler tick and after `applySuccess` (`recordEnding` with its
  `Result`); `applyFailure` carries the status code and the response's text so a definitive refusal records
  `updateRefused` (4xx but 408 and 429; one per subscription while it fails; cleared by a success); the
  scheduler's `start`/`stop`/timer tested with `fake_async` on `clockProvider`.
- (b) platform — Android: `Notices.kt` (the four channels of q101 — VPN status is the plugin's, announcements,
  subscription ending, app updates — created at launch and on a language change; posting with tag `notice` and
  id = `notices.id`; the group summary; `VISIBILITY_PRIVATE` with a neutral public version; no posting while the
  launcher is disguised, q98), `BackgroundRefreshWorker.kt` on androidx.work (B-0652), the `NoticePusher`
  implementation (marks without posting while the app is on screen — the in-app toast is (d)'s), MainActivity's
  `notices` and `background` channels, the headless entry point `background_refresh.dart` with its container
  (direct fetches only, the core untouched). The status channel's id is the plugin's: name it once, with a
  comment at the copy, until the plugin exports it.
- (c) copy — the channel names, the push texts, every K46 string (the centre, the menu, the filter, the date
  headers, the kinds' texts with the end date, the refusal with its code, the settings, the providers' sheet,
  «All providers»), the markdown link warning (its title, «not the app's link», the host line), the toast, and
  the notifications' rationale of B-0611 (now status, announcements, endings, updates); together with B-0149's
  strings.
- (d) app-ui, after (c) — split by screen: the centre on phone, tablet and desktop (lazy list, date headers by
  month, filter, ⋮ menu with Clear all and Undo, Read all, the kinds' items, the security update); the TV's
  centre (TV130–TV135); Settings › Notifications with the channel rows and the providers' sheet; the in-app toast,
  the simple markdown and the link warning (host emphasised, the address in its scroll; QR on the TV).
Walk over hours on the phone (the plan's list) once (a), (b) and (d) are in.

## Copy approved, 2026-12-04 (q106)
The person asked the coordinator to review the strings (table: session scratchpad `B-0651-copy/table.md`);
approved with two changes: the app's own notice texts in the centre carry no closing full stop, like short
status lines (a provider's text stays as sent), so «This subscription has ended» and the others read alike in
one list; RU `appUpdate.disconnects` is «VPN отключится на время установки и снова подключится сам». To check on
the devices: the TV's settings path and Android's «Allow from this source» label in each locale (MIUI's differ).
The link warning's five strings stand as drafts until its frames are approved.

## Links design approved, 2026-12-04 (q107)
The person approved K48 (markdown, the long-press bubble, the warning, the TV's QR screen, the shade without
links, the rationale's new miniature) with one change: the warning's address on every shell as on the desktop —
one line, two, or 2.5 lines with a vertical scroll (the sideways scroll is dropped; on the TV the block scrolls
with up and down). «The rest approved» is taken as the page's recommended option: both warning buttons ordinary,
not the primary, and the title a question («Open this link?»).
K48 is drawn on branch `b0651-links` (ee58d4896): the rationale's miniature already shows the app's notices
without the closing full stop (q106); K46's frames still show it, and the code follows q106 — a later design
pass brings K46 in line.
Part (a) merged at 7fae86a8b with the refined threshold rule (a threshold fires only if it falls later than
when the expiry was first seen plus the subscription's refresh interval).

## Decisions in the build, 2026-12-04 (the coordinator)
- The foreground's push runs on every platform. A desktop pusher never posts to the system (no system toasts
  until the tray, q-decision above); while the window is on screen it hands what arrived to the in-app toast and
  marks it pushed, as Android does.
- The shade keeps a provider's bold and italic, as UM24 draws it: the text goes to Android as plain text with style
  ranges and becomes a `SpannableString`, never HTML, since the text is the provider's.
- Clear all dismisses at once and Undo restores exactly the ids it cleared (`NoticeRepository.restore`), so a notice
  arriving inside the Undo window is never dismissed unseen and a clear survives the app being closed.
- An ending notice counts the whole days left when it arrived, rounded up, and names its date as the design writes
  it (`formatDayAndMonthName`), in the shade and in the centre alike.

## State, 2026-12-04 evening
Merged on oss: (a) the ending and refusal notices, (b) the Android shade and the background refresh, (c) the copy,
K48, and (d) the centre on phone, tablet and desktop, Settings › Notifications on every shell, the simple markdown
with guarded links and the in-app toast, and the TV centre (TV130–TV135; built by Codex, finished by Antigravity,
reviewed by Gemini). Left:
- The walk over hours on the phone and the stick (the plan's list): a provider's announcement arriving in the
  background and in the foreground, the ending thresholds, a 402, the channels' sound in Android's settings,
  Clear all and Undo, links through the warning and the TV's QR screen.
- The TV review's three nits: the toast is held back in the TV centre's sub-levels too, where the history is off
  screen (`home_shell.dart`, `centreShown`); ↑ onto an announcement built from outside the cache lands on the card,
  not its last link (`tv_lazy_list.dart` `_measure`); `TvChoiceLevel` is now shared by two features and belongs in
  `lib/core/ui/`.
- K46's frames still show the closing full stop on the app's own notices (above).
Walk 1 (the foreground) passed on the phone and the stick on 4 Dec 2026, through Cursor's Grok with the fake
provider (`tool/fake_provider/`): the centre, the filter, Mark all as read, Clear all and Undo, markdown, the link
warning and the TV's QR screen, the in-app toast, Settings › Notifications. Notes and screenshots: the session
scratchpad's `agy-qa/walk1/`. Left for walk 2: a notice arriving in the background, the 402 path, a channel's sound
changed in Android's settings.
Walk 2 (the background) on 4 Dec 2026, same way: on the phone a notice refreshed in the background reaches the centre
with its marks and no link and is not toasted again on opening; 402 and 404 (code and text) make their notices; with
announcements off nothing posts and the centre hides them, and on again the stored text shows unread without a late
push. Not checked: the shade post on the phone, which posts nothing while the launcher is disguised (q98; the phone is
disguised as Fast Weather, so a walk turns that off first), and the stick's background refresh, whose subscription was
not yet due. Seen: with the announcements channel at low importance, Android's page names a sound (Капли) while the
app's row reads Silent, which is true (a low-importance channel plays none) but may read as a contradiction.
Walk 4 (5 Dec 2026): the stick's background refresh fetched and posted (announcements channel, private with a public
version, the group summary) and the centre showed it; auto-ping runs right after a subscription is added on both
devices; the phone's background post did not come, because MIUI froze the process before the engine ran (B-0659).

## Done, 2026-12-05
Walk 5, with the debug trigger, saw a provider's announcement posted to the phone's shade in the background and with
the VPN connected, and to the stick: the background path is walked on both devices, as the foreground was in walks
1–4. B-0652's background refresh is walked with it.
