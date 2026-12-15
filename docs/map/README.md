<!-- ABOUT: The domains Glitch's code is split into, where each lives and starts, and what crosses between them.
Each domain's own file beside this one holds its rules and traps, and its map. -->

# The domains

An agent reads the file of each domain its work touches, and this one for what crosses between
them. A rule lives in exactly one of these files, or in AGENTS.md when every session needs it.

| Domain | Paths | What it is | Start at |
|---|---|---|---|
| [vpn](vpn.md) | `lib/data/vpn/`, `lib/data/geo/`, `test/data/vpn/`, `test/data/geo/`; the `glitch_vpn_core` ref in `pubspec.yaml` | The wrapper over the core plugin: connect, engines, routing assembly, split tunnelling, the geo databases | `VpnService.connect` in `vpn_service.dart`; `routing_plan.dart`; `RoutingRulesService.assemble`; `engine_support.dart`; `GeoPipeline.buildAssets`; the plugin's `AGENTS.md` in the pub cache |
| [data](data.md) | `lib/data/{db,sources,net,repositories}/`, `lib/data/data_providers.dart`, `lib/core/utils/untrusted_input.dart`, `drift_schemas/`, `test/data/`, `test/conformance/`, `test/fixtures/` | The encrypted database, the parsers, the subscription transport, the repositories, held to the published contract | `app_database.dart` and `database_key.dart`; `store_failure.dart`; `parseConfigBlob` in `link_parser.dart`; `subscription_refresher.dart`; `address_policy.dart`; `config_repository.dart` |
| [app-ui](app-ui.md) | `lib/main.dart`, `lib/app/` (but the window), `lib/features/`, `lib/core/{ui,theme,layout,format}/`, `lib/gallery/`, `assets/icons_src/`, `assets/fonts/`, `test/app/`, `test/core/`, `test/features/`, `test/golden/` | The screens, the shells, the shared kit, the theme and the icon font | `glitch_app.dart`; `shell/glitch_shell.dart`; `home_shell.dart`; `core/theme/glitch_theme.dart`; `features/home/application/home_notifier.dart`; `test/support/pump_screen.dart` |
| [copy](copy.md) | `lib/i18n/`, `slang.yaml`, `lib/core/l10n/`, `test/i18n/`, `test/core/l10n/` | Every string the product shows, in six locales, and the words failures are given | `lib/i18n/en.i18n.json`; `failure_text.dart`; `translation_parity_test.dart` |
| [platform](platform.md) | `android/`, `windows/`, `ios/`, `web/`, `lib/app/desktop_window.dart` | What the app has of its machine: the manifest, the runner, the window, elevation, the pickers | `AndroidManifest.xml`; `MainActivity.kt`; `windows/runner/main.cpp`; `desktop_window.dart` |
| [release](release.md) | `.github/`, `installer/`, `playstore/`, `tools/`, `NOTICE.md`, `TRADEMARK.md`, `LICENSE`, `ReleaseNotes.md` | The release workflow, the installer, the store listing, the licences | `release.yml`; `installer/inno/glitch_vpn.iss`; `NOTICE.md` |
| [design](design.md) | `design/` (gitignored), `tool/design/`, the `glitch-design-system` skill | The Claude Design project the screens are held against; the coordinator's alone | `design/README.md`; the skill |

`docs/map/areas/<domain>.yaml` places every tracked file in an area of its domain, with the tests and
the flow sections that show it (`docs/map/areas/README.md`).

What the proprietary app this replaced is still good for: `docs/map/platform.md`, *Ported from
history*.

## Contracts between domains

Each names the domains on either side and the file that is the truth; the detail is in the domain
files named.

### The core and the app

**The plugin** — vpn ↔ the `glitch_vpn_core` plugin. Only `lib/data/vpn/` imports `GlitchVpnCore`
(`docs/map/vpn.md`, *The plugin is the only way in*); what each engine honours, and the lists to
validate against: `docs/map/vpn.md`, *Engines are not interchangeable*.

**Routing reaches the engine** — app-ui ↔ vpn ↔ data. `home_notifier.dart` loads the preferences
and the rule groups, builds the `ServerScope` of the selection and asks `groupsInForce` which
groups are in, builds the geo folder through
`GeoPipeline.buildAssets`, and calls `VpnService.connect` with routing, DNS, split tunnelling and
`geoAssetsDir`. `VpnService.connect` keeps that signature: the caller builds geo and passes the
folder, so `VpnService` needs no repository. When routing reaches the engine: `docs/map/vpn.md`,
*Routing reaches the engine only on connect*.

**Rule support** — vpn → app-ui. A screen shows the per-rule support `RoutingRulesService` reports
(`docs/map/vpn.md`, *`app` rules and `process` rules take different paths*).

**A capability, not an OS** — app-ui ↔ vpn, platform. A notifier asks `lib/data/vpn/` for a
capability (`availableEngines`, the split-tunnel kind) and a widget is handed platform actions as
callbacks (`docs/map/app-ui.md`, *Where code lives*; `docs/map/platform.md`, *Pickers and plugins*).

### The data and its readers

**The database and secure storage** — data ↔ platform, vpn. `openEncryptedDatabase`
(`lib/data/db/app_database.dart`) opens the SQLite3MultipleCiphers database with the key from
`flutter_secure_storage` (`database_key.dart`). A portable copy's database has no key, so anyone
with the drive can read it. Other key material of an installed copy lives in secure storage or in
an encrypted column.
A store failure crosses the repository boundary only as a typed failure with a type name and a
result code (`store_failure.dart`). Android backup is off for this (`platform.md`, *Android*).

**Failures and their words** — data ↔ copy. Repositories and parsers return sealed failures with
structured fields; `lib/core/l10n/failure_text.dart` gives them words (`copy.md`, *How a string is
built*).

**The provider contract** — data ↔ the `glitch-vpn/docs` repository, whose `docs/providers/` is the
specification the app and `test/conformance/` are held to (`docs/map/data.md`, *The published pages
are the spec*).

**The device link** — data → app-ui. `lib/data/net/device_link/` opens a listener (`LinkListener.receive`,
`LinkListener.send`) or a connection (`openLinkToSend`, `openLinkToReceive`) between two of the user's devices
and ends in a payload or a typed `LinkFailure`; the QR's text and the typed address are read and written in
`link_invitation.dart`. The screens build on it and give the failures their words (`docs/map/data.md`, *The
device link*). It needs the LAN outside the tunnel (`docs/map/vpn.md`, *The device link depends on
`localNetworksDirect`*).

**The deep-link scheme** — platform, release ↔ data. `glitch://` is registered by
`android/app/src/main/AndroidManifest.xml` and by `installer/inno/glitch_vpn.iss`, and read by
`lib/data/sources/deep_link_schemes.dart` and `import_link.dart`.

### Words, numbers and art

**Strings** — copy ↔ app-ui. A screen reads `t.<section>.<key>` from `lib/i18n/translations.g.dart`,
which `dart run slang` writes from the six JSON files (`docs/map/copy.md`, *Six locales, one
change*).

**The design and the app** — design → app-ui, copy. The pages are upstream of the tokens, the icon
font and the frame ids, and quote the app's English (AGENTS.md, *The design is upstream of the
screens*, and *One number lives in one place*; `docs/map/design.md`, *Where the design lives*).
