# B-0475: Android's quick actions connect and disconnect without opening the app

Domain: platform, vpn, app-ui, copy, design
Kind: idea
Weight: gets in the way
Found: 2026-11-16, the person
Related: B-0102, B-0474

## What happens

Connecting or disconnecting on Android means opening the app.

## What should happen

- A Quick Settings tile (`TileService`) shows the tunnel's state and toggles it from the shade. It shows
  the server's name when connected.
- Launcher shortcuts on the app icon's long press, «Connect» or «Disconnect», use the same path.

Both connect through the plugin's headless start with the last selection (the system-start handler,
B-0102), so neither opens the UI. A first connect still needs the system's VPN consent, which opens the
app.

## Notes

To confirm with the person: whether «quick actions» meant the tile, the shortcuts, or both. The proposal
is both.
