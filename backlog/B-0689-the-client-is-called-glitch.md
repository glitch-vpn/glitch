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

## Decision, 2026-12-08 (the person, on q155 and the strings)
- **The name is one key.** Each locale holds it once, as `appName`, and every string that names the client links it
  (`@:appName`); each platform names it once outside slang, with a comment at each copy naming the others
  (`docs/map/copy.md`, *How a string is built*). Weighed: right; the first pass wrote the new name into about forty
  strings a locale, which is the magic string the rule now forbids.
- **The link scheme becomes `glitch://`.** No build of this client is installed anywhere but the test devices, and
  `glitchvpn://` is the scheme of the old proprietary app, still installed on people's phones and out of the person's
  hands, so a link would open it or ask which app to use. Weighed: right; nothing is broken by changing it now, and
  only an https link on a domain of one's own is unique, which this client does not have.
- **The identifiers** (the person, 2026-12-08): the application id becomes `io.github.glitchvpn.glitch` (debug
  `….glitch.debug`), with the Kotlin namespace and `MainActivity`'s folder moved to match; the Dart package `glitch_vpn`
  becomes `glitch`; the registry key, the service's display name and the installer say Glitch. The plugin
  `glitch_vpn_core`, the service name `GlitchVpnCore` and the method channels named `io.github.glitchvpn/…` stay, as the
  organization's public library and namespace.
  Weighed: right; `io.github.<organization>.<app>` is the usual id for a project on GitHub, names the product inside the
  organization's namespace and leaves room for another app of it, and with no build of this client installed but the
  test devices the change costs nothing but their configs, re-added there.
- **«Open Glitch» was weighed and not taken**: «Open» before the name reads as an open edition of Glitch, the provider
  link again; beside VPN it suggests OpenVPN, which the client does not speak; and the approved wordmark says GLITCH.
- **The renamed strings are approved** (q156, settled in the conversation on the one key): fifteen strings a locale
  link `@:appName`, «Glitch» in each; Turkish takes its suffix after an apostrophe, German writes «Glitch-Link».
- **The User-Agent becomes `Glitch/<version> (<OS>)`** (the person, 2026-12-08), on subscription and geo requests.
  Weighed: right; clients of this kind name themselves in it (`v2rayNG/…`, `Happ/…`, `Hiddify/…`) and panels key their
  templates to it. A provider whose panel keys a rule to `GlitchVPN` renames it, or the client gets the default format.
