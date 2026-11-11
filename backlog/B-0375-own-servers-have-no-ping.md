# B-0375: «My own servers» show no ping, and nothing measures one

Domain: design, app-ui, vpn
Kind: defect
Weight: gets in the way
Found: 2026-11-06, the person's walk of the phone build
Related: none

## What happens

Servers the user pasted show «н/д» (n/a) where the ping goes: on the home's server button, in the
provider row, and in each server row.

## What should happen

An own server has a ping as a subscription's server does, and Auto over them picks by it.

## How to see it

Phone, home with a pasted server and no subscription: the button reads «Мои серверы» and a red «н/д».
Seen in the release build `app.glitch.vpn` and in the debug build on d3c7fce1 on 2026-11-06.

## Evidence

- The only caller of `HomeController.measurePings` is `_measure` in `server_selection_panel.dart`, fed
  to `SubscriptionSummary.onMeasurePings`, and the summary is drawn only for `!mine && subscription !=
  null`. A group of pasted servers has no summary, so no control reaches the measurement.
- Nothing else calls it: the desktop's `ServersTable` only reads `lastPingMs`, so the desktop has no
  way to measure either.
- When a ping was last measured for an own server was not traced; the person says it used to be there.

## Notes

Where it is measured is a product and design question: a control in the group's header, a measure when
the group opens, or after the server is added. Related defects with ping, both about a pinned engine or
the route of the probe, are B-0269 and a private card.

Design first: where the measurement is started, and what an own group's header looks like, is drawn on the pages and approved before any screen changes.

## Decided, 2026-11-11

By the coordinator: My own servers are measured as a subscription's servers are — on the pulse, right after a server is added, and whenever the app measures a subscription's servers today.
