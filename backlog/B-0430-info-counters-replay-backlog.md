# B-0430: The Info screen's time and traffic counters race through a backlog after a return

Domain: app-ui, vpn
Kind: defect
Weight: gets in the way
Found: 2026-11-14, the person
Milestone: B-0401 (M9)

## What happens

After a while away from the home (Settings open, say), switching to Info, opening the Routing Inspector and
coming back to Info makes the connection time and traffic counters change frantically, as if a queue of stats
updates were played back one after another. The person suspects updates pile up unread while the screen is not
watched — a cost in memory and work too.

## What should happen

The counters show the latest value at once on return; nothing piles up while a screen is not visible.

## Notes

Suspect, not a fact: Riverpod 3 pauses a provider's listeners off-screen (TickerMode); a paused
`StreamSubscription` buffers every event, and a resume delivers them all. Reproduce first.
