# B-0615: The core does not say when the link drops and comes back

Domain: vpn
Kind: change
Weight: gets in the way
Found: 2026-12-01, the data part of B-0605
Related: B-0605, B-0487

## What happens

Home with Play reads «Reconnecting» while a connected tunnel has lost its link and the core is bringing
it back (K42 LM24). The pinned plugin (v0.2.37, core v0.2.34) reports five statuses (disconnected,
connecting, connected, disconnecting, error) and no event for a lost link or its return, though the core
knows both: its liveness probe says when internet through the tunnel is up, and the exit echo asks again
«when the link comes back» (`docs/map/vpn.md`).

## What should happen

The core reports a lost link and its return as events the plugin carries to the app, without changing
the five statuses' meaning; the app shows «Reconnecting» from them.

## How to see it

Connect, then cut the network under the tunnel (Wi-Fi off and on) and read the events the plugin
delivers.

## Notes

Release it with B-0487 in one core release (task skill, §8a). The app's side lands with B-0605.

## Found, 2026-12-01

The core already reports the link's level: its 1 Hz stats event (300) carries `linkUp` and `probeMs`, and
the plugin exposes `VpnStats.linkUp`; the app reads it nowhere. «Reconnecting» is a connected session
whose link was up and reads down, so the app derives it from the stats it already holds, and the core
needs no new event. Edge events (link lost, link restored) were built on a branch and dropped: a level
the app already receives every second says the same, and it holds over a reattach where an edge would
need a replay. The core detects a lost link after two failed probes, about 10–20 s after a cut. The
app's side lands with B-0605.

## Done

No core change. Home with Play reads «Reconnecting» from `VpnStats.linkUp`, which the core already
sends every second (`linkLostProvider`, B-0605); walked on the phone. How long the core takes to call a
link lost is B-0616.

## Cost

One investigation and the edge events, built and dropped.
