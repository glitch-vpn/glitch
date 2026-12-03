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
