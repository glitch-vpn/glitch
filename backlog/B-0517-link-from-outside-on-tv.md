# B-0517: A config link from outside opens the phone's panel on the TV

Domain: app-ui
Kind: defect
Weight: gets in the way
Found: 2026-11-18, the builder of B-0469 slice 10, `lib/app/home_shell.dart` (`showAddConfig` with
`incoming` or `incomingServers`)
Related: B-0469

## What happens

On the TV shell, a config or subscription link handed to the app from outside (another app's share, a
deep link) still opens the phone's add panel, which the remote does not drive, where the shelf's add
tile now opens the TV's own flow (TV18–TV21).

## What should happen

A link from outside on the TV opens TV21, K7's step 2.2 on the TV, with Add holding the ring, the way a
typed link or an imported file reaches it.

## How to see it

On the stick: `adb shell am start -a android.intent.action.VIEW -d <a made-up config link>` into the
debug build.

## Evidence

`docs/map/app-ui.md` records the gap since slice 10 (B-0469).

## Notes

`pushTvAddConfig` (`lib/features/home/presentation/tv/tv_add_config.dart`) is the TV's entry; the
incoming path needs one that starts at TV21 with the text already read.

2026-11-18, the review of B-0469 slice 10: while TV18–TV21 are open, `pushTvAddConfig` registers its
flow in `openAddConfigProvider`, so `showAddConfig` takes the existing-flow branch
(`add_config_panel.dart:61-67`) and silently feeds the outside link into the TV's flow
(`confirmIncoming` or `fillIncomingServers`): no panel opens, and the next TV21 shows the outside
link's confirmation instead of what the user typed.

## Card

Goal: On the TV, a config or subscription link from outside opens the TV's own add flow at TV21 (K7's
step 2.2), with Add holding the ring, as a typed link or an imported file reaches it; never the
phone's panel.
Out of scope: the phone's and the desktop's outside links (B-0556 settled them); a device link
(`glitchvpn://link/…`, which `routeDeviceLink` routes); the system camera opening the browser (B-0571).
Domains: app-ui — `lib/app/incoming_link_router.dart` (`openIncomingLink`) and `lib/app/home_shell.dart`
send an outside link on the TV shell to the TV flow; `lib/features/home/presentation/tv/tv_add_config.dart`
gains the entry that starts at TV21 with the text already read.
Contract: the existing one router, `openIncomingLink`, and the TV's flow registered in
`openAddConfigProvider` while it is open — an outside link is the same `incoming` / `incomingServers`
the phone's flow takes, read into TV21 instead of a panel. The hold and its guard (`ExternalInputHold`)
and `AddConfigFlow.isInUse` apply as on the phone: a flow in use asks before replacing what is typed.
Design: TV18–TV21 (flow T, step 4), K34's rules; the TV's add flow's frames in `screens/T-tv-link.jsx`.
Copy: none.
Flows: AF-01/shells; walked on the stick with `adb shell am start -a android.intent.action.VIEW -d
<made-up config link>` with the TV flow closed, and again with TV21 open on typed text.
Done when: `flutter analyze` clean; `dart run tool/areas.dart --check`; the tests the areas tool lists;
a test for each: an outside link with no flow open lands on TV21 with Add focused; one arriving while
TV18–TV21 are open with typed text does not silently replace it; a security review (deep-link input).
Base: oss at 639b1c85.

## Walked, 2026-11-26: an early OK still adds

Merged at 5d54c3cc (security-reviewed twice, domain-reviewed, the whole suite green at 7016). The walk on
the stick (debug build): TV21 opens on the link's confirmation, a subscription shows show and copy, an
untouched TV18 goes on to TV21, a link during typing leaves the typed text, a link over TV21 changes
nothing. One failure: `am start … glitchvpn://import/<made-up>` then `input keyevent DPAD_CENTER` 0.15–
0.4 s later added the server, 2 of 2 at 0.4 s, though TV21 appears only 1.6–2.2 s after the intent on
this build. Suspected: the OK, pressed while Home still shows, waits in the queue while the UI thread
builds TV21, and is handled after `ExternalInputHold`'s 500 ms guard (a `Timer`, which fires late when
the thread is busy) has let Add take the ring. A key pressed before the screen was seen must never act
on it.

## Done

Merged: 109f519a..5d54c3cc (the TV opens an outside link at TV21; an open TV flow takes it only from
TV18 and only when not in use; a field holding text is never replaced by an outside link, on the phone
too; a scan the person started replaces), be2cc86e (the input hold ends only after a round trip to the
platform, so an input delivered before the screen showed is dispatched while still held, with a 2 s
bound). Security-reviewed three times, domain-reviewed once; a rejected attempt (timestamps) is
recorded above in the reviews' terms: Android stamps keys in milliseconds read as microseconds. The
whole suite passed at be2cc86e's parent run (7018).

Walked on the stick and the phone: TV21 on a server and a subscription, an untouched TV18, typing,
receiving and TV21 itself left alone, a normal OK adding, the D-pad and Back alive, early taps on the
phone adding nothing. The first walk's «early OK adds» was the stick's `input` taking about 1.2 s to
start: every key that truly arrived before TV21 or within 0.4 s of it was held (7 of 7), on the old
build as well. Found on that walk and fixed: B-0589.

## Cost

| Agent | Model, effort | Tokens | Tool calls | Minutes | Blocking findings |
|---|---|---|---|---|---|
| fullstack, the build and two rounds | Sonnet, own | 211k | 97 | 32 | 2 (security) |
| security-reviewer, three passes | Opus, own | 171k | 68 | 18 | — |
| fullstack, the scan regression and the review's points | Sonnet, own | 196k | 82 | 25 | 1 (security) |
| domain-reviewer | Opus, xhigh | 248k | 87 | 17 | — |
| qa, two walks | Opus, medium | 444k | 316 | 66 | — |
| domain-dev, the rejected timestamp attempt | Sonnet, own | 138k | 46 | 18 | 2 (security) |
| domain-dev, the barrier | Sonnet, own | 130k | 60 | 26 | — |
