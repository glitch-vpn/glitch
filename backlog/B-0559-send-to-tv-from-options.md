# B-0559: Send to TV from a server's or a subscription's options

Domain: app-ui, design, copy
Kind: idea
Weight: gets in the way
Found: 2026-11-24, the person, asking why a provider's or own server's options have no Send to TV
Related: B-0473, B-0550

## What happens

Send to TV is offered in one place only: the link in Add configuration's step 1, after which the
person connects to the TV and picks what to send. An own server's options offer Share (a QR code and the
link, which a TV cannot scan), a subscription's offer Details and Rename. Neither offers Send to TV.

## What should happen

Decided by the person, 2026-11-24:
- an own server's options offer «Send to TV» beside Share, and a subscription's options offer it too
  (its address is what goes), on the phone and the desktop;
- it opens Send to TV with that config already chosen; the person still enters the address and code
  or scans the TV's QR, sees «To <TV>» with the host under it, and taps Send. The last tap stays: it is
  where the person sees which TV the config goes to;
- the TV itself is unchanged.

## How to see it

Phone: Home › the server list › an own server's options, or a subscription's.

## Notes

Builds on B-0473's Send to TV step (AM24, AM25) and the one QR scanner. Design first, then code.

## Design drawn and approved, 2026-11-24

731c757b..8cdd905d (designer, Opus, about 385k tokens, 123 calls, 14 minutes), approved by the person:
- **Where:** an own server's menu reads Rename, Share, Send to TV, Delete (SM23, SS16, SP13); a
  subscription's reads Account, Support, Details, Send to TV, Delete (AM13, AS11, AP9). F18's provider
  and server kinds carry it, and the tablet's shared menu picks it up.
- **What it opens:** Send to TV a step deeper with ← to the list (in advanced, a drawer without ←, as
  SP3). The chosen config stands at the top as its list row reads (name, then protocol or server count),
  with no radio; under it the address and code with «Scan QR code» (SM24, SM26, SS17). After Connect or
  a scan: the config, «To <TV>» with the host, Send enabled (SM25, SS18). No list to choose from.
- **Copy:** none new.

## Done

Phone, simple and advanced desktop. An own server's menu reads Rename, Share, Send to TV, Delete; a
subscription's Account, Support, Details, Send to TV, Delete (`serverMenu`, `providerMenu`). The item
opens `SendToTvFlow` with a `presetChoice`: the config at the top, the form, then «To <TV>» with Send
enabled, no list. The phone and the simple desktop hold it in the picker's own container with ← to the
list (`_OpenSendToTv`); the advanced table opens a drawer without ← (`showSendToTv`).
`SendToTvFromOptions` is published in `OpenAddConfig.sendToTvFromOptions`, so the one router sees it: a link
from outside fills an untouched step and keeps its config, leaves a typed or linked one as it is, and a TV's
code the scanner reads there leads to a new step for the same config in the same container. Closing the
picker ends the link at once. Goldens: the menus are `server_favourites_options_*` (SM23, SS16),
`server_favourites_providers_menu_*` (AM13, AS11), `advanced_home_options_own_*` (SP13) and
`advanced_home_options_group_*` (AP9); the step is `send_to_tv_from_options_*` (SM24 to SM26, SS17 and SS18). The
television's menus are unchanged; the tablet's take `onSendToTv` when B-0478 builds them
(`backlog/B-0478-tablet-layout-code.md`, Notes).

## Merged, 2026-11-24

c75628c3..e4daf369. The whole suite passed (6812); every commit passes analyze and the areas check.
- **Reviews:**
  - domain-reviewer (Opus, high): one blocking (the options' step was invisible to the one router, because the
    scan wrapper was a second mechanism; a camera link from outside lost the chosen config), with
    goldens, an exit-helper repeated four times and untrue tablet text, all fixed;
  - security-reviewer (Opus), three probe rounds: a link from outside could end a live options link
    (fixed for device links in the router, then for every link kind: an import, several servers or a
    routing profile is ignored while any device-link step is touched; Receive from TV had the same
    hole). `adopt` replacing typed fields is reached only from the form's own scanner, accepted.
- **Cost:** designer (Opus) 385k tokens, 123 calls, 14 minutes; domain-dev (Sonnet) 469k, 118, 24, its fix
  round by a fresh domain-dev (high) 507k, 142, 31, and the router fix 116k, 28, 7; domain-reviewer
  330k, 63, 10; security-reviewer rounds 252k, 13, 4 and 279k, 11, 3.

