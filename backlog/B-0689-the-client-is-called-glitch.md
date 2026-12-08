# B-0689: The client is called Glitch, not Glitch VPN

Domain: copy, app-ui, platform, release, design, repo
Kind: decision
Weight: blocks a release
Found: 2026-12-08, the person («мы не называем наш клиент Glitch VPN, мы его называем Glitch… Glitch VPN это мой провайдер»)
Related: B-0684, B-0685, B-0687

## What happens
The client calls itself «Glitch VPN» everywhere a user meets it: the Android label and its VPN service's name, the
Windows window, tray and installer (its name, its folder under Program Files, its service's display name), About, about
46 strings in each of the six locales, the Play listings. The tests, goldens and design frames name their sample
provider «Glitch VPN» too. Glitch VPN is the person's own provider, so the client reads as that provider's app — the
opposite of a client with no bundled service. The docs, the skills, the agents' roles and the README name it so as well.

## What should happen
The client is Glitch wherever it is named: on screen, in the installer and the system, in the stores, in the docs and
in the README («Glitch is a VPN client»). A sample provider is «Example VPN», as the README's screenshots already use.
The GitHub organization stays `glitch-vpn`. The copyright lines say «The Glitch Authors» (B-0684, q146).

## Decision, 2026-12-08 (the person)
Weighed: right; a client and a provider under one name read as one product, which breaks this client's promise of no
bundled service, and clients of this kind carry names of their own. The cost: «Glitch» is a common word, harder to
search and used by other products before; a store listing carries «VPN client» as a subtitle, apart from the name.
Identifiers that carry the organization's name and no user reads — the package id `io.github.glitchvpn`, the Dart
package `glitch_vpn`, the plugin `glitch_vpn_core`, the link scheme `glitchvpn://`, the Windows service `GlitchVpnCore`
and its registry key — are q155.
