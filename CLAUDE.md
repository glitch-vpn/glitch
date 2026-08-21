# CLAUDE.md

Rules for agents working in this repository. These override default behaviour.

## 1. What this project is

Glitch VPN is being rewritten from a proprietary SaaS client into an **open-source,
local-first VPN client** in the style of Happ / v2rayNG / Hiddify.

There is **no backend, no account, no payments, no device registry**. Every server the
app knows about came from a subscription link or a config the user pasted. The only
outbound traffic the app makes on its own is: fetching user-supplied subscription URLs,
fetching a routing profile from an address one of those subscriptions named in its own
answer (`autorouting`, held to that subscription's own transport), downloading geo databases
from user-configurable URLs, and — inside the tunnel, only while connected — one echo request
per session that tells Connection Info which external IPv4 and IPv6 the traffic leaves by.

That last one belongs to the core, not to the app: `connect()` takes `resolveExternalIp`
(default on) and `ipv4EchoUrl` / `ipv6EchoUrl` (default `api.ipify.org` / `api6.ipify.org`),
and the result arrives on `onExternalIpChanged`. It is deliberately not exposed as a setting
— the plugin's defaults stand. It reveals the exit node's address to the echo host, never
the user's own, because it is dialled through the tunnel.

Flutter, package `app.glitch.vpn`, Dart SDK ^3.7.2. Target platforms for v1: **Android and
Windows**. iOS is a plausible future target — do not bake Android/Windows assumptions into
shared layers.

### Decisions already made — do not re-litigate

| Topic | Decision |
|---|---|
| Migration | Greenfield `lib/`; the proprietary app is deleted, git history is the reference |
| Backend | Removed entirely — no auth, JWT, DoH host resolution, payments, devices, obfuscated secrets |
| State / DI | **Riverpod** |
| Persistence | **Drift** (SQLite) + `flutter_secure_storage` for anything containing keys |
| Localization | **slang** (nested JSON, code-gen) |
| Design tokens | Exported from Figma Variables into Dart **once**; Figma is consulted for layout only |
| Themes | Four: `DarkTheme` + `Light Neutral` / `Light Rose` / `Light Cyan` |
| Breakpoints | 3 modes: compact `<600`, medium `600–900`, expanded `>900` |
| Language | Everything in the repo is **English** (code, comments, commits, docs, issues) |
| License | **MPL-2.0** on Dart sources, with a notice that shipped binaries are GPL-3.0 combined works |
| Distribution | Google Play (primary) + GitHub Releases (sideload). S3 removed. |

## 2. Hard rules

1. **No telemetry, analytics, crash reporting, or any phone-home.** Not behind a flag, not
   opt-in. If a dependency adds one, that dependency does not go in.
2. **No first-party endpoints in code.** No `glitch.zone` API hosts, no DNS-TXT host
   resolution, no bundled account service. A Glitch subscription is just another URL the
   user pastes. A documentation URL handed to the user's browser on an explicit tap is not
   an endpoint — the app never opens a connection to it — and `docs.glitch.zone` in the
   add-config sheet is the only host that qualifies.
3. **No hardcoded colors, radii, spacing, or font sizes in widgets.** Use design tokens
   (§7). `Color(0xFF...)` outside the token file is a review failure.
4. **`glitch_vpn_core` is a pinned git dependency**, not a submodule and not editable from
   here. If the app needs a plugin change, stop and say so; it lands in
   `glitch-vpn/glitch_vpn_core_plugin` and comes back as a new pinned ref.
5. **Never edit `lib/src/bindings_generated.dart`** in the plugin — it is ffigen output.
6. **Delete rather than deprecate.** No compatibility shims, no parallel old and new paths,
   no dead code kept "until later". If something is superseded, it goes in the same change.
7. **No secrets in the repo.** Signing keys, store credentials and tokens live in GitHub
   Secrets. `.env`, `local.properties` and similar are blocked by a PreToolUse hook.
   **No machine-specific paths either** — an absolute path naming somebody's home directory
   is not a secret but it is permanent once committed, and this repo goes public. Take a
   path from the environment or pass it in. Scratch files — probes, preview renderers,
   one-off scripts — do not live under `lib/` or `test/`: those are tracked, and a
   `git add -A` sweeps them in. Render, look, delete in the same step.
8. **Report honestly.** If tests fail, say so with output. If part of the scope was skipped,
   say which part and why. Never claim a build passed without running it.

## 3. Repository layout

```
lib/
  app/          # MaterialApp, adaptive shell, routing, theme wiring
  core/
    theme/      # tokens (light + dark), typography, ThemeExtension
    ui/         # shared widgets: GlitchCard, PingBadge, ProtocolBadge, ConnectButton…
    utils/
  data/
    db/         # Drift schema, DAOs, migrations
    sources/    # subscription fetch + parsers (base64, clash yaml, single links, deep links)
    vpn/        # wrapper over glitch_vpn_core: engine selection, routing assembly
    settings/
  features/
    home/       # connect button, provider cards, server list
    info/       # connection info, routing inspector, logs
    settings/   # routing rules, language, geo databases
  i18n/         # slang JSON
```

Feature folders hold `application/` (Riverpod notifiers + state), `data/` (feature-scoped
repositories) and `presentation/` (screens, widgets). Cross-feature widgets belong in
`core/ui/`, not in a feature. **A feature never imports another feature** — shared code moves
down into `core/` or `data/`.

The proprietary app is deleted, not parked. Git history is the only reference for behaviour
that is not obvious from the design — permission flows, battery optimisation, UAC, tray,
autostart, and the glitch SVG animator. Port from history deliberately, rewiring to tokens
and Riverpod; never restore a file wholesale.

## 4. Code conventions

### Riverpod

- Providers are **generated** — annotate with `@riverpod`, never hand-write a provider.
- Dependencies arrive through `ref.watch`. There are no global singletons and no `get_it`.
- One immutable state class per notifier, with a named case for everything the UI renders.
  **"Not loaded yet" and "loaded and empty" are different states** — the design draws them
  differently, so the model must too.
- Subscriptions to core streams live in notifiers and are cancelled via `ref.onDispose`.
  A widget never calls `GlitchVpnCore` directly.
- Nothing platform- or engine-specific in `application/`. That branching belongs behind
  `data/vpn/`; the notifier asks for a capability, not for an OS.

### Failures

- Repositories return **typed failures** — sealed classes, one variant per real cause. Raw
  exceptions do not cross the repository boundary, and `null` is never an error signal.
- A failure carries *which* entry failed. "Subscription update failed" is unusable when the
  subscription had 200 entries and one was malformed.
- One bad entry never discards a good batch.

### Data layer

- Parsers are pure functions over strings, with no I/O inside them.
- Drift owns schema, migrations and queries. Every schema change bumps `schemaVersion` and
  ships a migration plus a migration test. Existing migrations are immutable.
- Key material never lands in a plain column — secure storage or an encrypted column.
- **The database key is a literal in `PRAGMA key`, and that is not a bug to fix.** SQLite
  takes no bound parameter for a pragma, so the key has to be inlined — which means a
  `SqliteException` raised on that statement stringifies *with the key in it*, and one raised
  on a write stringifies with the bound `raw_link`. Two consequences that govern every change
  down here: the statement never escapes its closure (`setup:` converts the exception to
  `DatabaseKeyRejected`), and **no raw store error is ever logged or surfaced** — only a type
  name and sqlite's result code, because `debugPrint` survives a release build. The cipher is
  asserted on open (`PRAGMA cipher`) rather than assumed: an unrecognised pragma is silently
  ignored, so without the check a build that lost sqlite3mc would write every config to disk
  in plaintext and say nothing.
- Android backup is off (`allowBackup="false"` plus data-extraction rules). The key is
  wrapped by the AndroidKeyStore and cannot travel, so a restored database is one nothing can
  decrypt — and the app would silently re-key and orphan it.

### Naming and style

- Files `snake_case`, mirroring the primary class. Providers `<thing>Provider`, notifiers
  `<Thing>Notifier`, states `<Thing>State`.
- Spell things out. The only accepted abbreviations are domain terms already used by the
  core: `dns`, `tun`, `vpn`, `awg`, `mtu`, `udp`.
- `dart format` runs on save via a hook; `flutter_lints` is the baseline.
- **Comments: prefer silence.** One exists only to preserve a non-obvious *why*, a contract,
  or a trap the code cannot express — for example "`Uri.fragment` is not percent-decoded,
  unlike `queryParameters`". If a better name or a split would remove the need for it, that
  is the fix, not the comment. Never restate what the code says, never narrate behaviour,
  never record development history ("we used to", "after the fix", "legacy"). **Editing
  counts**: touching a function with a smelly comment includes deleting the comment. Holds
  for Dart, Go, YAML, JSON and text alike. What to keep and what to delete, with examples:
  `docs/code-style.md` §6.

### Widgets

- **Every `core/ui` widget supplies its own `Material` ancestor.** One that leans on the
  caller's `Scaffold` renders its text with a yellow debug underline the moment it appears in
  a golden, a sheet or a stack. Use `Material` for surfaces, `MaterialType.transparency` when
  only the ancestor is needed.
- Fixed heights come from Figma, but never at the cost of clipping text: Flutter needs about
  1.3em of line box where a Figma text frame needs none.
- A row that can appear in a narrow column keeps its trailing content `Expanded`, so grid and
  two-column layouts do not overflow.

## 5. Native core contract

The plugin (`GlitchVpnCore.instance`) is the only way to touch the VPN. Full details in
the plugin repo. What matters when writing app code:

### Engines are not interchangeable

`availableEngines()` reports what the loaded binary actually links — **never assume an
engine exists**. Solo builds ship mihomo only.

| Capability | xray | mihomo | awg |
|---|---|---|---|
| Routing rules (`VpnRouting`) | yes | yes | **ignored entirely** |
| DNS config (`VpnDns`) | yes | yes | first plain server only, verbatim |
| `VpnDns.hosts` / `directServers` | yes | `hosts` ignores prefixed keys | **ignored** |
| `domainStrategy` | `domainStrategiesFor(engine)` | **no equivalent** | **no equivalent** |
| `process:` matcher | desktop only (tun2socks dialer) | Windows + Android/Linux | no |
| Proxy mode (`proxyPort`) | yes | yes | **rejected** |
| Balancer strategies | `balancerStrategiesFor(engine)` | ditto | ditto |
| uTLS fingerprints | `fingerprintsFor(engine)` | ditto | empty |
| `mux` / `xudp` | yes | no | no |

Validate `balancerStrategy`, `fingerprint` and `domainStrategy` against the per-engine list
before passing them — `connect()` emits `VpnStatus.error` instead of connecting if they do not
match.

### `app` rules vs `process` rules — different execution paths

This is the most common place to get it wrong. They are **not** synonyms.

- **`app` on Android → native split tunneling**, not the routing engine. The rule is
  translated into `splitTunnelingApps` + `splitTunnelingType` and applied by
  `VpnService.Builder`. This works on **all three engines**, awg included. The list type is
  derived from the global routing mode:

  | routing mode | VpnService | rules that carry meaning |
  |---|---|---|
  | `proxy-all` (default) | blacklist → `addDisallowedApplication` | `app → direct` |
  | `direct-all` | whitelist → `addAllowedApplication` | `app → proxy` |

  The opposite rule in each mode is a no-op by definition, so mixed lists express correctly.
  **`reject` is not offered for `app`** — VpnService cannot express it.

- **`app` on Windows** resolves through `listInstalledApps()` to an exe basename and becomes
  a `process:<exe>` routing rule, where `reject` *is* available.

- **`process`** is a desktop concept (raw exe name). Do not offer this rule type on Android —
  `app` covers it there.

- **Every routing change requires a reconnect**, split tunneling included. Routing reaches the
  engine only as `connect()` options — the FFI surface is start/stop plus the env, inspector and
  verbosity setters, with no update path — so the UI applies a change on the next connect and
  says so, rather than implying it took effect.

One service layer (`RoutingRulesService`) owns this split. It decides where each rule goes
and exposes a per-rule "supported by the current engine/platform" flag so the UI can show
an unsupported rule as such instead of pretending it works. UI must not branch on platform
or engine itself.

### Routing matchers

`VpnRouting` carries an **ordered list of `VpnRoutingTier`**, each with `block` / `direct` /
`proxy`. Entries are typed by prefix: `geoip:` `geosite:` `domain:` `full:` `keyword:` `regexp:`
`process:`, or a bare IP/CIDR, or a bare host (treated as a domain suffix). `domain:` and `full:`
match on label boundaries and the dots around the zone are stripped, so `domain:.ru` ≡
`domain:ru`; `keyword:` is a substring and keeps its dots.

Priority: **kill-switches → tiers in list order (`block` → `direct` → `proxy` within each) →
local networks → mode catch-all**, first match wins across the whole sequence. Precedence between
two rule sets is therefore the caller's to choose — put the set that must win in an earlier tier
rather than reasoning about outcomes.

Two exceptions, both traps:

- **`process:` rules ignore tiers.** Wherever the desktop tun2socks dialer owns the per-process
  split — xray on desktop, and mihomo on Windows — the dialer takes one flat map, so the same
  process name resolves by the global `block > direct > proxy` regardless of which tier it sat
  in. Never promise a caller's precedence for `process:`.
- **`disableIPv6` / `disableUDP` sit above every tier** and no tier can override them.

Geo tag charset is validated per matcher: `geosite:` accepts `@` (attribute form,
`geosite:cn@ads`) and `!` inside a segment (`geosite:geolocation-!cn`) but not a leading `!`;
`geoip:` accepts a leading `!` (inverse, `geoip:!ru`) but not `@`. A code that fails validation is
**dropped silently**, taking its rule with it.

### Other things to know

- `initialize()` is idempotent and **must** be called on every UI restore — it re-registers
  FFI callbacks after process death and restores `connected` state via `ActiveEngine()`.
- `ensureAdmin()` on Windows returns `false` when UAC launched an elevated process — the
  current process is about to exit. Do not treat that as an error to surface.
- `measurePings(links)` needs no connection, no TUN and no admin. Use it for the ping badges.
- `setConnectionInspector(true)` is opt-in and off by default; it drives the Routing
  Inspector screen only. Turn it off when leaving that screen.
- `setLogsVerbosity(level)`: `-1` off (default), `0` errors, `1` info+warn, `2` all. Maps to
  the OFF / ERRORS / INFO / DEBUG control in the design.
- Connect/disconnect are serialized by an internal mutex — do not add your own queue.

### Geo databases are ours, not the core's

The plugin has no downloader and bundles nothing. `connect(geoAssetsDir:)` takes an **absolute**
path to a directory holding `geoip.dat` and `geosite.dat`; a relative one is refused before
dispatch. Everything else about those files is `data/` work — fetching, revalidating, rotating,
deduplicating, and slimming them to the tags a session actually references.

Five constraints, each of which fails silently or confusingly if missed:

- **On Android an empty `geoAssetsDir` has no fallback at all**, so geo rules there require the
  path. On desktop the engine looks beside the core binary.
- **The directory must already exist.** The Windows service deliberately refuses to create a
  caller-supplied path — doing so would hand its unauthenticated command pipe a filesystem
  primitive. Create it app-side before connecting.
- **A new directory per version.** mihomo memoises geo matchers per directory and only clears
  that cache when the path changes, so rewriting files in place and reconnecting keeps serving the
  old data until the process restarts. Old directories are ours to delete.
- **mihomo refuses a file with no `cn` entry** — it validates by loading that list. A slimmed file
  that xray accepts can fail there. An entry named `cn` with zero records is enough (verified,
  6 bytes); keep the real one when a rule references it, and never emit an empty `cn` ahead of a
  real one, because the loader returns the first match.
- **Windows: the service reads the directory as LocalSystem.** Keep the files under
  `getApplicationCacheDirectory()` — that is `LocalAppData`, which stays on the machine.
  `getApplicationSupportDirectory()` is `RoamingAppData` and can be redirected to a share the
  service cannot reach. A shared machine-wide directory writable by all users is not the fix: the
  service builds routes from those files, so any local account could steer another user's traffic.

## 6. Data model and sources

A **provider** is a source of servers. v1 supports all of:

1. **Subscription URL** returning a base64 or plain list of links, with `subscription-userinfo`
   response header → `Limit` / `Expires` on the provider card. This is the de-facto standard
   (Marzban, Remnawave, 3x-ui, v2rayNG).
2. **Clash / mihomo YAML** subscriptions.
3. **Single links**: `vless://` `ss://` `hysteria2://` `awg://`, plus raw AmneziaWG INI
   (`[Interface]`). This is the "My own" tab.
4. **Deep links**: own `glitchvpn://` scheme — that is what the installer registers
   (`installer/inno/glitch_vpn.iss`) — plus import of `happ://` and `incy://`.

Providers may ship their own routing rules and their own `geoip.dat` / `geosite.dat` URLs —
delivered with the subscription or via a separate deep link. Those appear under
"Providers rules" as a read-only, toggleable group, separate from the user's own rules.

Rules for this layer:

- Parsers are **pure functions over strings**, live in `data/sources/`, and are unit-tested
  with real-world samples. No I/O inside a parser.
- A parse failure must degrade to a readable error on the specific entry, never drop a whole
  subscription silently.
- Anything containing key material (subscription URLs, full config links, WireGuard private
  keys) goes to secure storage or an encrypted Drift column — never plain Hive/JSON.
- Drift migrations are mandatory and versioned. Never mutate an existing migration.

## 7. Design system

Source of truth: Figma file `OLD_FIGMA_FILE_KEY`, section **Redesign App** (`2451:13034`).

Figma has two variable collections. **Code uses the semantic layer only.**

- `redesign colors` — 44 raw primitives (`bg-100…500`, `blue-100…500`, `fg-100…500`,
  `green/gold/red-100…500`). Never referenced from Dart.
- `GlitchTheme` — 40 semantic tokens across **four modes**. This is what gets exported.

**Tokens are exported into Dart once** (`lib/core/theme/`), exposed via a `ThemeExtension`
and read as `context.tokens.*`. Do not re-pull tokens per task and do not hardcode values.
If a token is missing, add it to the token file first.

### Themes are an enum of four, not a dark/light boolean

`DarkTheme`, `Light Neutral`, `Light Rose`, `Light Cyan`. The three light themes differ only
in neutrals and one accent — treat them as one light structure with three palettes, but the
selector in settings must offer all four.

| token | DarkTheme | Light Neutral | Light Rose | Light Cyan |
|---|---|---|---|---|
| `bg` | `#000000` | `#ffffff` | `#fffafa` | `#f9fcfe` |
| `surface` | `#1c1c1c` | `#f7f7f7` | `#faf1f1` | `#eef4f6` |
| `surface2` | `#212121` | `#ececec` | `#f0e4e3` | `#dfe8eb` |
| `surface3` | `#2d2d2d` | `#dedede` | `#e3d3d2` | `#cddade` |
| `fg` | `#fefef1` | `#0a0a0a` | `#1c1212` | `#0b171b` |
| `strong-muted` | `#d5d5c9` | `#3d3d3d` | `#433535` | `#2e3c40` |
| `muted-fg` | `#b4b2ab` | `#6b6b6b` | `#736160` | `#56686e` |
| `border` | `#3a3a3a` | `#cfcfcf` | `#d2bfbe` | `#b7c7cc` |
| `divider` | `#818181` | `#9a9a9a` | `#9c8686` | `#7c8e94` |
| `accent-blue` | `#27c8f7` | `#1f9cea` | `#1f9cea` | `#1f9cea` |
| `accent-green` | `#54fb43` | `#36b366` | `#36b366` | `#36b366` |
| `accent-pink` | `#f941a4` | `#c81e6f` | `#cf0360` | `#cf0360` |
| `accent-yellow` | `#ffc43d` | `#edb935` | `#edb935` | `#edb935` |
| `accent-bg-blue` | `#2c3035` | `#d1f3ff` | `#d1f3ff` | `#d1f3ff` |
| `accent-bg-green` | `#2e352c` | `#dbf5db` | `#dbf5db` | `#dbf5db` |
| `accent-bg-pink` | `#352c34` | `#ffe1e9` | `#ffe1e9` | `#ffe1e9` |
| `accent-bg-yellow` | `#32322d` | `#f8f3e8` | `#f8f3e8` | `#f8f3e8` |
| `danger` | `#d12e6f` | `#b81e5a` | `#bd0052` | `#bd0052` |
| `overlay` | `#08080880` | `#ffffff59` | `#fffafa59` | `#f9fcfe59` |
| `overlay-inv` | `#3c3c3c40` | `#08080859` | `#08080859` | `#08080859` |

**`brand-*` are theme-invariant** — `brand-blue #27c8f7`, `brand-pink #f941a4`,
`brand-green #54fb43`, `brand-gold #ffc43d` are identical in all four modes. `brand-*`
carries identity; `accent-*` carries legibility, because the brand colours wash out on the
three light palettes. A single element may use both — the connect button's visor draws its
thick frame in `brand-*` and the hairline outside it in `accent-*`.

**Which one applies is the design's call, not yours.** Read the binding off the component;
the two coincide in `DarkTheme`, so a value that "looks right" there proves nothing. If the
mock binds `brand-*` somewhere legibility clearly demands `accent-*`, that is a question for
the designer — **ask, do not substitute**. Silently swapping them is the most likely token
bug, and it hides the design error instead of fixing it.

Mode-invariant scalars: `spacing-xs/sm/md/lg/xl` = 8/12/16/24/32,
`round-xs/sm/md/lg/xl` = 8/12/16/24/32, `icon-xs` 12, `icons-sm/md/xl` = 16/24/32.

Two booleans, `show-dark-mascot` / `show-light-mascot`, select the mascot artwork variant —
the mascot is a themed asset, not a recolored one.

### Typography — three families

`pubspec.yaml` currently ships Tektur + KodeMono. The design uses **Tektur, Fira Sans and
JetBrains Mono**; Fira Sans and JetBrains Mono must be added and KodeMono retired.

| Style | Font | Size / line-height / tracking |
|---|---|---|
| `header1` | Tektur SemiBold | 24 / auto |
| `header2` · `header3` · `header4` | Tektur Regular | 22 · 20 · 18 / auto |
| `header5` · `header6` | Tektur SemiBold | 16 · 14 / auto |
| `plain-large` · `plain` · `plain-small` · `plain-xs` | Fira Sans Regular | 18/22 · 16/24 · 14/18 · 12/auto |
| `tooltip` | Fira Sans Regular | 12 / 16 |
| `code-big` · `code-medium` · `code-small` | JetBrains Mono Regular | 20/22/+7% · 16/22/+3% · 14/18/+6% |
| `code-xs` | JetBrains Mono Regular | 12 / 110% / **0** |
| `link-big` · `link-medium` · `link-small` | JetBrains Mono Regular | 20/22 · 16/22 · 14/18 |

Note the letter-spacing on `code-*` — it is positive and differs per size, and it is what
makes logs and raw configs read correctly. `code-xs` is the exception: zero tracking and a
tight 110% line box, for the paste box and the connection-info values. `link-*` are the same
fonts with zero tracking.

### Icons are our own font, generated from the Figma vectors

No stock icon set is used, and none can be: Material Symbols and Fluent share one em box
across all glyphs and fill it by wildly different amounts — measured, from 1.12 for
`vpn_lock` to 3.69 for `keyboard_arrow_up` — so a single size renders visibly different
icons. The design instead normalises every icon to its **longest side** inside a 24 box,
which is a rule a font can carry.

- Sources are `assets/icons_src/*.svg`, one file per icon, exported from the `icons`
  component set (`381:1585`) as the **vector node**, not the 24×24 frame, so the SVG canvas
  equals the artwork. The filename becomes the identifier.
- `lib/core/theme/glitch_icons.g.dart` is generated — never hand-edit it, and it is excluded
  from analysis.
- **Widgets never name a glyph.** `AppIcons` maps a role (`measurePing`) to a glyph
  (`earthquake`) and is reached as `context.tokens.icons.*`.
- **Every icon size goes through `tokens.metrics.icon(design)`.** A design number is the
  drawn artwork; a font is sized by its em box, and the generator fits the longest side into
  part of it. That single ratio lives in `GlitchMetrics.iconEmScale` and is *measured*, not
  assumed — `test/core/ui/icon_ink_test.dart` rasterises every glyph and fails if any of
  them stops agreeing, which is what catches a bad new vector or a regenerated font.
- A new icon means a new vector in Figma and a font rebuild. That is deliberate: the design
  stays the source of truth for what exists.

### Chromatic aberration is the identity — implement it exactly

The signature look is three **zero-blur** drop shadows in the three brand colors at
different offsets. In Flutter these map to `BoxShadow` lists (containers) and
`TextStyle.shadows` (text). Never approximate with a blur.

| Style | Shadows (color @ offset, blur 0 unless noted) |
|---|---|
| `btn-primary` | pink `-3,0` · blue `0,-3` · green `3,3` |
| `text_aberr`, `logo` | green `-6,1` · blue `3,-5` · pink `0,4` |
| `thin_aberr` | pink `-1,0` · blue `0,-1` · green `1,1` |
| `Mascot-aberr` | green `-2,4` · blue `3,0` · pink `-2,0` |
| `aberr_stroke` | green `0,2` |
| `btn-secondary` | `fg` `0,0`, spread 1 |
| `btn-danger` | pink `0,0`, spread 1 |
| `container-is` | **inner** shadow, `divider` `0,1` |
| `ds` | `#b4b2ab` 15% `0,10` blur 14 |
| `bottom-bar-shadow` | `#3c3c3c` 25% `0,10` blur 14 |
| `floating-options-shadow` | black 25% `5,9` blur 20 spread 5 |
| `selected_icon` | `#0499ff` `0,0` blur 22 |

`lg` (glass + `LINEAR_BURN` drop shadow) has no direct Flutter equivalent — approximate with
`BackdropFilter` and flag it in review rather than inventing a lookalike silently.

### Figma node map

Consult these by node id via the Figma MCP when you need geometry. Load the
`figma-design-to-code` skill before calling `get_design_context`.

The board is organised into top-level **sections** — consult a section id for the whole group, a
component id for one piece. Node ids move when a component is reworked; the section is the stable
entry point.

| Section | Node |
|---|---|
| General (shared kit) | `2726:24851` |
| For main screen | `2726:24850` (sub: General `2726:24889`; Provider Cards `2726:24848` → Subscription `2726:24846`, My Configs `2726:24847`, General `2726:24849`) |
| For settings screen | `2726:24890` (sub: Routing `2726:24845`, DNS `2726:24891`) |
| For Connection Info screen | `2726:24892` |

**Assembled screens** (whole layouts, outside the component sections)

| Screen | Node |
|---|---|
| Main screen (mobile + desktop) | `2591:22913` |
| Connection info screen | `2591:22914` |
| Settings (mobile, assembled) | `2544:27161` |
| Add config flow | `2571:37806` |

**General — shared kit** (`2726:24851`)

| Component | Node |
|---|---|
| App bar (bottom-bar + sidebar variants) | `2476:16356` |
| Top bar with platform header · top bar | `2490:32342` · `2490:32211` |
| App input (text / checkbox / save-cancel) · cancel-confirm | `2705:26240` · `2705:28475` |
| Toast (common / action / stack …) | `2648:23416` |
| Icon button (calm/hover/pressed) | `2544:23980` |
| Search input | `2547:31933` |
| Plain-text ↔ table toggler · import/export · logo text | `2727:25447` · `2730:26110` · `2542:19777` |

**Main screen** (`2726:24850`)

| Component | Node |
|---|---|
| Connect button (4 states) | `2516:23173` |
| Selected server name (server / balancer) | `2568:25634` |
| No-servers (empty) card · square flags | `2544:27029` · `2454:13944` |
| Add-vpn-config (filled / empty / qr) | `2575:23663` |
| Provider card (rows / grid / collapsed) · options · bullets | `2468:13820` · `2468:13903` · `2468:16483` |
| Provider server (calm / selected) | `2454:14003` |
| Subscription header (opened/collapsed/limits/payment/http) · traffic | `2490:17098` · `2490:17004` |
| My-config provider · server (calm/rename/selected) · header | `2618:21563` · `2618:22264` · `2682:25421` |
| My-config options · server-options | `2682:25583` · `2618:22329` |
| Ping badge · protocol underline | `2454:14090` · `2464:13552` |
| Balancer · balancer options | `2468:18079` · `2490:16017` |
| Server layout toggle (grid / rows) | `2490:26388` |

**Settings screen** (`2726:24890`) — Routing section `2726:24845`, DNS section `2726:24891`

| Component | Node |
|---|---|
| Routing settings card (opened / collapsed) | `2724:23858` |
| Rules group (collapsed / list / text view) | `2592:25909` |
| Rule (calm / invalid / edit) | `2594:27224` |
| Rule type · rule-out · rule-entity-input | `2594:26574` · `2594:27173` · `2594:27877` |
| Rule-type dropdown · item · rule-out selector | `2594:26528` · `2594:26555` · `2703:26061` |
| Routing rule text (collapsed / opened) | `2710:22953` |
| Routing select app/process sheet · app-or-process row | `2706:28991` · `2706:29123` |
| DNS settings card (opened / collapsed) | `2591:23361` |
| DNS properties (user / provider) | `2731:26548` |
| DNS server · DNS hosts (each user / provider) | `2731:27080` · `2731:27086` |
| DNS domain-strategy setting (user / provider) · property-with-checkbox | `2731:27233` · `2730:25931` |
| Domain-strategy dropdown · item · values (asis/ifnonmatch/ondemand) | `2724:24122` · `2724:24165` · `2724:24152` |
| Language dropdown | `2595:28973` |
| HWID · IPv6 · UDP togglers | `2714:23005` · `2726:24452` · `2726:24520` |
| Connection-Settings group | `2726:24760` |

**Connection Info screen** (`2726:24892`)

| Component | Node |
|---|---|
| Connection Info panel (states) | `2490:16575` |
| Routing inspector · logs inspector | `2490:30799` · `2490:30965` |

## 8. Adaptive layout

Layout is chosen by **window width, never by platform** — a narrow Windows window must
render the compact shell.

| Mode | Width | Shell |
|---|---|---|
| compact | `< 600` | floating pill bottom bar + connect FAB, single column |
| medium | `600–900` | 76px rail, single column (connect on top, lists below) |
| expanded | `> 900` | rail 76 / drawer 140 + two columns (412 connect · 441 servers) |

Navigation is the same three destinations at every width — home, info, settings. Figma has
frames for compact (393) and expanded (971) only; medium is derived, keep it consistent with
both.

## 9. Localization

slang, nested JSON under `lib/i18n/<locale>.i18n.json`. Languages: en, ru, tr, zh, es, de.

- English is the source locale. A key added there must be added to all five others in the
  same change: `fallback_strategy: base_locale` means a missing key silently renders in
  English instead of failing. `test/i18n/translation_parity_test.dart` is what catches it.
- Never concatenate translated fragments; use slang parameters and plurals.
- Never inline a user-facing string in a widget.
- **`data/` holds no user-facing text.** Failures carry structured fields only; the mapping
  to words lives in `lib/core/l10n/failure_text.dart`. A `message` getter returning English
  from a repository or parser is the thing this rule exists to prevent.
- Regenerate with `dart run slang` after editing JSON.

## 10. Definition of Done

Before reporting a task complete:

1. `flutter analyze` — clean.
2. `flutter test` — green.
3. **New logic in `data/` ships with tests.** Link parsers, subscription parsing, routing
   rule assembly, split-tunnel derivation and Drift migrations are not "done" untested.
4. **UI work ships with golden tests**: each screen × 3 breakpoints × 2 representative
   themes (`DarkTheme` + `Light Neutral`). This is how the design is verified —
   deterministic and CI-runnable. Twelve goldens per screen is not worth it; the other two
   light palettes are covered by a token-completeness test asserting that every token
   resolves in all four modes.

A live run (`flutter run -d windows`, or Android emulator + `adb exec-out screencap -p`) is
required only for changes to connection behaviour, permissions, tray or elevation — things
goldens cannot see. It is not part of the routine gate.

## 11. Commits, PRs, releases

- Conventional commits (`feat:`, `fix:`, `refactor:`, `chore:`), English, imperative.
- Preparing a commit includes running the `style-reviewer` agent over the diff; it reviews
  against `docs/code-style.md`, which is where this repo's idioms live.
- Never commit or push unless asked. If on `main`, branch first.
- Releases are cut by tag (`v0.5.0`). Google Play is the primary channel; GitHub Releases
  carries the APK and Windows installer for sideloading. Update checks read GitHub Releases.
- Release jobs requiring secrets must skip cleanly when the secrets are absent, so forks can
  still build.

## 12. Licensing

- Dart sources: **MPL-2.0**. New files carry the MPL header.
- Shipped binaries link `libglitchcore`, which is a **GPL-3.0 combined work** whenever it
  contains xray or mihomo (via `sing`). `NOTICE.md` states this; keep it accurate.
- `assets/` (mascot, logo, brand fonts) are **not** under the code license — separate
  `assets/LICENSE`, all rights reserved.
- **No *registered* trademark exists, so do not write that one does** — and do not write the opposite
  either, because unregistered rights arise from use and a public waiver gives them away. `TRADEMARK.md`
  states what is licensed, what is not, and what forks are asked to do, and stays silent on legal
  status. Copyright in `assets/` is the part that holds without any of this.
- Any new dependency must have its license checked and be compatible. GPL-incompatible
  dependencies are rejected.

## 13. Commands

```bash
flutter pub get
flutter run -d windows                  # desktop debug
flutter analyze                         # static analysis
flutter test                            # unit + golden tests
flutter test --update-goldens           # only when the design intentionally changed
dart run build_runner build --delete-conflicting-outputs   # drift + riverpod codegen
dart run slang                          # regenerate translations

# drift migration artifacts — after any schema change, in this order.
# (`make-migrations` does not work here: it wants a build.yaml this repo does not have.)
dart run drift_dev schema dump lib/data/db/app_database.dart drift_schemas/
dart run drift_dev schema generate drift_schemas/ test/data/db/schema/
dart run drift_dev schema steps drift_schemas/ lib/data/db/schema_versions.dart

# icon font — only after adding or replacing an SVG in assets/icons_src/
dart run icon_font_generator:generator assets/icons_src/ \
  assets/fonts/glitch_icons/GlitchIcons.otf \
  --output-class-file=lib/core/theme/glitch_icons.g.dart \
  --class-name=GlitchIcons --font-name="Glitch Icons" --format

flutter build apk --release
flutter build windows --release
```

Native libs are fetched automatically by the platform builds, pinned by
`libglitchcore_version` in the plugin's `pubspec.yaml`. For unreleased core work:
`LIBGLITCHCORE_LOCAL=/path/to/libglitchcore/build_output/ffi flutter build apk`.
