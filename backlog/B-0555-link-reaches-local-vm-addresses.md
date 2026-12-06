# B-0555: The device link's client can reach a local VM's address that is not one of this machine's interfaces

Domain: data
Kind: defect (security)
Weight: cosmetic
Found: 2026-11-24, the security review of B-0473 part 3a-ii (run B, 24aab8ff..49e2d7dc)
Related: B-0540, B-0473

## What happens

B-0540 makes `openLinkToSend`/`openLinkToReceive` refuse this device's own interface addresses
(`listOwnAddresses()`, `link_address.dart`). On Windows, a WSL2 or Docker VM sits behind a Hyper-V
vSwitch: the host's own side (on the review machine 172.30.192.1) is in the interface list and is
refused, but the VM's address on that switch (172.30.x.y) is not, though it is on the same machine. A
scanned code or a `glitchvpn://link/…` link naming it dials a service inside the VM.

## What should happen

Decide whether a private address on a host-only virtual switch is refused like the device's own (for
example every address inside the subnet of an interface whose adapter is virtual and host-only), or
accepted as another device on a network, and write the decision into `docs/map/data.md`.

## How to see it

On a Windows machine with WSL2: `wsl hostname -I` gives the VM's address. A link to it on a port the
VM listens on connects.

## Notes

Low impact: only a CPace share leaves before a proven tag, so a local service gets one connection and
one handshake message. The same class as B-0540 (a link reaching this machine's own services).

## Done
Closed without a change, 2026-12-06 (the person, q119 asked again in plain words): a virtual machine on this device is
another host on the network, and the device link reaches LAN hosts by design, so reaching its address is no worse than
reaching any device on the same Wi-Fi; a wrong code ends the link after one handshake message. The coordinator had
weighed the finding too heavily when it was first asked. The decision is in `docs/map/data.md`, next to the rule that
refuses this device's own addresses.
