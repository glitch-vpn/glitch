# B-0486: Windows shares the VPN over a Wi-Fi hotspot

Domain: platform, vpn, app-ui, copy, design
Kind: idea
Weight: gets in the way
Found: 2026-11-16, the person (on the roadmap, never filed)
Related: B-0030, B-0469

## What happens

There is no way to let a device that has no VPN client, such as a TV or a console, go through Glitch VPN by
joining the laptop's Wi-Fi.

## What should happen

On Windows, the app starts a Wi-Fi hotspot whose clients' traffic goes through the tunnel and through the
user's routing. The user sees the network's name and password, can change them, and sees who is
connected. It needs administrator rights, as the tunnel does.

## Notes

The plugin has an unmerged branch, `origin/claude/windows-hotspot-vpn-tunnel-langmq` (named in B-0078), with
an earlier attempt: read it first and take what still holds. The person, 2026-11-16: in v1, in M11.

## Design direction, 2026-11-16 (the person)

A switch in the settings turns the hotspot on. With it on, a Wi-Fi screen appears, where the user sets
the network's name and password and manages the connected clients. The designer draws it after the
proxy modes' redraw (B-0030), since both touch Settings › Connection. The screen is a navigation item
beside Home, Info and Settings, shown while the hotspot is on (the person, 2026-11-16).
