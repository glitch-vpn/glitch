# B-0598: The TV stick reads «Подключено» with no network under it

Domain: vpn
Kind: defect
Weight: gets in the way
Found: 2026-11-30, the final walk of B-0579 on the Mi TV Stick, the debug build at b025d24d
Related: B-0487, B-0469

## What happens

On the stick with no underlying network — Wi-Fi not associated, `dumpsys connectivity` reading «Active
default network: none» — OK on Connect reaches «Подключено» about 0.5 s later on its AmneziaWG server,
with the session timer running and 0 B moved. Nothing says the tunnel cannot carry anything.

## What should happen

To settle with the person: whether «connected» waits for the first sign of traffic or a handshake, or
says the link is up while the device has no network. B-0487 measures the opposite case on the phone,
where awg reads as up eleven seconds late.

## How to see it

The stick with its Wi-Fi not associated (its 5 GHz trouble in CLAUDE.local.md), `io.github.glitchvpn.debug`,
OK on Connect on Home. `stick_05_home_connected.png` from the walk shows it.

## Done

Not a defect (the person, 2026-11-30): «Подключено» says the core is up and traffic goes through it;
whether the config carries it is the provider's, not the client's. `docs/map/vpn.md`, *What «connected»
means*, holds the rule.

## Cost

None beyond the walk that saw it.
