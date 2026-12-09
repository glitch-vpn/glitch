# B-0117: The provider choice

Domain: app-ui, data
Kind: debt
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: none
Milestone: B-0071 (M5)
Depends on: B-0107, B-0115, B-0004, B-0007
Size: M

## What happens

Home lists every provider's card with its servers inline (`_Groups`).

## What should happen

K10 in a drawer or sheet: a search across servers, Auto, providers by last use (B-0004), each with the
one fact K10 picks (B-0007) (SS3, SM3).

## Evidence

2026-10-21, the review of B-0105: `provider_card.dart:396` `_Actions` and `:526` `_LayoutToggle` still draw their own buttons, not F1.

2026-10-21, the review of B-0108: `home_screen.dart` `_serverMenu` and `_groupMenu` delete straight from the menu; F18 says a danger item opens an F13 dialog and nothing is deleted from the menu itself.

2026-10-21: `provider_card_renaming.png` draws the rename field unfocused (strong-muted ring, no caret) where K10/K11 `RowRename` draws it focused and `InlineNameField` asks for autofocus; check live whether the focus lands.

## Card
Goal: A user picks a provider and then a server the way flow S draws it: K10's provider list and K11's
server list with the subscription summary, in an F12 drawer on the desktop and an F6 sheet on the phone
(B-0117 with B-0118, B-0004, B-0007, B-0239, B-0247).
Out of scope: the select-server button and the status bar (B-0116, next); the advanced table and
details column (B-0119, B-0120); the provider menu's Details (B-0201, waiting on the person's answers).
Domains: app-ui — the provider list and the server list (find today's picker from `home_screen.dart`);
data — land `parked/B-0004-last-use` (f74e7e1: the stamp after the reconnect, never before, and the
order from the picker's state) and `parked/B-0007-slot-formats` (a5a62db: dates, traffic and ping
resolved per slot K5/K10/K11) onto oss, rebased, with their tests; B-0239: every size the app draws
takes its units from `notification.units.*` through one formatter (`lib/core/format/units.dart` loses
its hard-coded list); B-0247: a limit of 0 means none (the summary leaves the fact out, the card shows
the used traffic without a limit).
Contract: none beyond the landed branches.
Design: the pages win. design/cross-platform/kit-servers.jsx K10 (provider list: search across
servers, Auto with its caption, providers by last use, each with the one most urgent fact, the row
menu Account · Support · Details · Delete with Delete opening F13) and K11 (server rows, the summary:
usage bar, limit, expiry and refill forms of B-0007, Account, Support, refresh, ping, «Updated at»,
the payment-required and rejected lines); frames SS3, SS4, SM3, SM4 in design/cross-platform/
screens-server-selection.jsx. Containers: lib/core/ui/glitch_drawer.dart, glitch_sheet.dart,
glitch_dialog.dart.
Copy: merged in 2df8653 (`serverSelection.*`, `ping.*`, `subscription.*`, `duration.*`); reuse, write
none.
Flows: `dart run tool/areas.dart --files <changed files>` names them.
Done when: `flutter analyze` clean; the area tests green; widget tests for picking a provider, then a
server, search, Auto, the Delete dialog; goldens for SS3, SS4, SM3, SM4 drawn and read against the
frames in both themes; the parked branches deleted after landing; `dart run tool/areas.dart --check`.
Base: oss at 9bf503b

## Done

6ca9b01..583056e (flow S provider and server choice, B-0117): see the commits named on the board. Goldens server_selection_* in every shell, read against SS3/SS4/SM3/SM4. Not walked live.
