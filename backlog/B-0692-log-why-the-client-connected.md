# B-0692: The log says why the client connected by itself

Domain: app-ui, vpn
Kind: idea
Weight: gets in the way
Found: 2026-12-08, the person, after the VPN came up on the Pixel 9 with nobody pressing Connect
Related: B-0688, B-0682, B-0672

## What happens
On 8 Dec the person's Pixel connected by itself around 21:36, with «Start automatically» and «Connect on launch» on and
the VPN off. Neither Info › Logs nor logcat could say why: the app logs no line for an automatic connect, and logcat had
rolled past it within the hour, flooded by the tunnel notification's update every second. Android's service record
showed the service created from the foreground (`createdFromFg=true`) with no restart, and the process alive since
the morning, so it was a UI launch, not a sticky restart; whether «disconnected by hand» had been set was unknowable.

## What should happen
Every automatic connect writes one Info line to the log with its reason — «connect on launch», or a system start:
boot, update, restart, always-on — and every automatic start that declines writes one with why: disconnected by hand,
no server, a tunnel already up, «Connect on launch» off.

## Notes
The person chose to watch for a repeat rather than dig further (2026-12-08). The same day they asked for the network
change and each reset in the log at Info (B-0682); this is the app's half of the same need.
