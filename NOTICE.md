# Notices

## The Dart sources

Licensed under the Mozilla Public License 2.0. See [LICENSE](LICENSE).

## Shipped binaries are a GPL-3.0 combined work

A release of this app links `libglitchcore`, which embeds the Xray and mihomo engines; mihomo carries AmneziaWG
through `amneziawg-go`. Xray is
MPL-2.0, with copyleft on its own files only. mihomo, `sing` and `sing-tun` are GPL-3.0, and
`libglitchcore` imports `sing-tun` itself as well as through mihomo, so **any binary containing mihomo
is a combined work distributed under the GNU General Public License, version 3**.

That applies to the APK, the Windows build and anything else shipped with the engines in it. It does
not change the licence of the sources in this repository, which stay MPL-2.0 and can be reused under
those terms; it governs the distribution of the built artefact.

If you distribute a build, you carry the GPL-3.0 obligations for it — including making the
corresponding sources of the combined work available.

## What a build carries

Each text below ships inside the app (`assets/licenses/`) and is shown in Settings › About ›
Open-source licences, with the licences of the Dart packages from Flutter's registry. The versions are
those `libglitchcore`'s `go.mod` names at the release the plugin pins.

| What | Licence |
|---|---|
| libglitchcore | MIT |
| Xray-core | MPL-2.0 |
| mihomo | GPL-3.0 |
| sing | GPL-3.0-or-later |
| sing-tun (the `glitch-vpn` fork) | GPL-3.0-or-later |
| AmneziaWG | MIT |
| wireguard-go | MIT |
| gVisor | Apache-2.0 |
| Wintun, Windows only: the prebuilt `wintun.dll`, unmodified | WireGuard LLC's Prebuilt Binaries License |
| SQLite3 Multiple Ciphers, the native database library (`libsqlite3mc.so`, `sqlite3mc.dll`), built from its 2.7.1 amalgamation (SQLite 3.54.1, public domain) | MIT, with the notices of the code it carries (MIT, ISC, BSD-3-Clause, public domain, CC0) |

The other Go modules the core links carry their own licences, each named with its full text in the same
list under *Go modules*, from the core's `THIRD_PARTY_GO_MODULES.txt` at the release the plugin pins.

## Assets are not covered by the code licence

Everything under `assets/` — the mascot, the logo, the brand fonts — is excluded. See
[assets/LICENSE](assets/LICENSE).

Third-party works bundled there keep their own terms, each with its licence beside it:

| What | Licence |
|---|---|
| Tektur | SIL OFL 1.1 — `assets/fonts/tektur/OFL.txt` |
| Fira Sans | SIL OFL 1.1 — `assets/fonts/fira_sans/OFL.txt` |
| JetBrains Mono | SIL OFL 1.1 — `assets/fonts/jetbrains_mono/OFL.txt` |
| `assets/geo/geoip.dat.packed`: [v2fly/geoip](https://github.com/v2fly/geoip), made with [IP Geolocation data by DB-IP](https://db-ip.com), CC-BY-4.0 | CC-BY-SA-4.0 — `assets/licenses/v2fly-geoip.txt` |
| `assets/geo/geosite.dat.packed`: [v2fly/domain-list-community](https://github.com/v2fly/domain-list-community) | MIT — `assets/licenses/v2fly-domain-list-community.txt` |
| The icon set, and the font generated from it | Substantially derived from Google's Material Symbols, Apache-2.0 — `assets/icons_src/LICENSE`, with the required statement of changes in `assets/icons_src/NOTICE` |

## Name, logo and mascot

Neither the code licence nor the asset licence grants any right to the project's name, logo or mascot.
See [TRADEMARK.md](TRADEMARK.md).
