# B-0577: The Routing Inspector records on demand, in the background too, on every platform

Domain: app-ui, vpn, design, copy
Kind: idea
Weight: gets in the way
Found: 2026-11-25, the person, answering B-0568
Related: B-0568, B-0473

## What happens

The Inspector captures connections only while its screen is open in the foreground
(`InspectorController` turns the core's inspector off on `onHide`). On the TV, one app at a time, it
can never show traffic made in another app (B-0568). On the phone it is as awkward: traffic for a
diagnosis cannot be collected while the person uses the app that misbehaves, and the desktop has the
same limit.

## What should happen

Decided by the person, 2026-11-25, for the phone, the desktop and the TV:
- the Inspector is driven by a recording the person starts;
- a recording runs in the background too, for 5 minutes, into a buffer of the last 2000 connections;
- after 5 minutes the recording stops and what it captured stays, to read, share or send to another
  device;
- starting a new recording writes into the same buffer: the oldest entries drop out as new ones come
  in;
- nothing leaves the device unless the person shares or sends it, as today.

Design first (the Inspector's frames on each shell: start and stop, the time left, the stopped state
with its entries), then copy, then code. `docs/map/app-ui.md`'s «cannot be left running in the
background» rule is replaced by the recording's rule.

## How to see it

Info › Routing Inspector on any shell, then leave the app and use another for a minute.
