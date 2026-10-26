# B-0116: The server button and the status bar

Domain: app-ui
Kind: debt
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: none
Milestone: B-0071 (M5)
Depends on: B-0105, B-0057, B-0007
Size: M

## What happens

Home has no F5 server button and no K4 status bar.

## What should happen

F5's select-server button, and K4's status bar on the simple shell and the phone, drawing B-0007's K5
and K4 forms.

## Evidence

2026-10-21, the golden pass after B-0018/B-0019: the status bar's chevron points left; the pages say no chevron points left.

2026-10-21, the review of B-0105: `connect_action_button.dart` draws its own button, not F1.

## Done

The select-server button (F5) opens the provider and server choice; K4's status bar on the simple desktop and the phone speaks for the subscription in use (several: the selected provider's, else the last used's, else any); wording shared per slot in `lib/core/l10n/subscription_text.dart`. Goldens for SS1/SM1 parts; SS2/SM2 (connected) covered by widget tests. Not walked live. Follow-ups: B-0252.

## Decision, 2026-10-26

The person: the status bar names the subscription of the selection's provider (a server's or a provider's Auto); under Auto across all providers, while connected the provider of the live node, while disconnected none. There is no «last used» fallback and no «any».
