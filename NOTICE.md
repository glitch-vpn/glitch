# Notices

## The Dart sources

Licensed under the Mozilla Public License 2.0. See [LICENSE](LICENSE).

## Shipped binaries are a GPL-3.0 combined work

A release of this app links `libglitchcore`, which embeds Xray and mihomo. Both carry copyleft
obligations, and mihomo reaches them through `sing`, so **any binary containing those engines is a
combined work distributed under the GNU General Public License, version 3 or later**.

That applies to the APK, the Windows build and anything else shipped with the engines in it. It does
not change the licence of the sources in this repository, which stay MPL-2.0 and can be reused under
those terms; it governs the distribution of the built artefact.

If you distribute a build, you carry the GPL-3.0 obligations for it — including making the
corresponding sources of the combined work available.

## Assets are not covered by the code licence

Everything under `assets/` — the mascot, the logo, the brand fonts — is excluded. See
[assets/LICENSE](assets/LICENSE).

Third-party works bundled there keep their own terms, each with its licence beside it:

| What | Licence |
|---|---|
| Tektur | SIL OFL 1.1 — `assets/fonts/tektur/OFL.txt` |
| Fira Sans | SIL OFL 1.1 — `assets/fonts/fira_sans/OFL.txt` |
| JetBrains Mono | SIL OFL 1.1 — `assets/fonts/jetbrains_mono/OFL.txt` |
| The icon set, and the font generated from it | Substantially derived from Google's Material Symbols, Apache-2.0 — `assets/icons_src/LICENSE`, with the required statement of changes in `assets/icons_src/NOTICE` |

## Name, logo and mascot

Neither the code licence nor the asset licence grants any right to the project's name, logo or mascot.
See [TRADEMARK.md](TRADEMARK.md).
