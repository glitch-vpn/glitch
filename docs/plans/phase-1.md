# Phase 1 — Foundation and Main Screen

Three milestones: storage, layout system, main screen. Milestones are sequential; M3 depends
on both M1 and M2.

## Definition of Done

- Working main screen
- All menu variants on all layouts
- Adding configs from links (single user configs; **no subscriptions in this phase**)
- Animated elements on the main screen
- Theme switching, with colour handling independent of layout code
- Configs are pinged
- Connect / disconnect works
- Config deletion

## Decisions taken for this phase

| Topic | Decision |
|---|---|
| Sizing | Figma values are taken **literally** as logical pixels. No automatic zoom from window size. |
| Adaptation | Reflow by breakpoint — column count, shell, list density. Never type scale. |
| User scale | `MediaQuery.textScaler` respected (clamped ≈0.85–1.3) + one explicit "Interface scale" setting, default 1.0. `context.tokens.spacingMd == 16 * userScale`. |
| Token access | A single `context.tokens` for both colours and metrics. |
| Icons | Material Symbols Rounded on Android, `fluentui_system_icons` on Windows, Cupertino later. All access through `AppIcons.*`. |
| Theme | Sidebar toggle switches dark ↔ the light palette selected in settings (default `Light Neutral`). Settings offers all four. |
| Balancer | Working, using the core balancer with smart engine selection (below). |
| Engine override | Model and compatibility logic ship now; the value is always `auto` and the settings UI lands in a later phase. |

### Smart engine selection

Default mode is `auto`; a user override lands in a later phase. The rule is **pick the engine
that accepts every link in the group** — no link is ever dropped.

Scheme support, taken from the core's own matchers (`internal/pinger/xray.go:22`,
`internal/pinger/pinger.go:59`, `internal/mihomoconfig/mihomoconfig.go:343`):

| Engine | Accepts |
|---|---|
| `xray` | `vless://`, `ss://`, `trojan://` |
| `awg` | `awg://`, raw `[Interface]` |
| `mihomo` | `vless://`, `ss://`, `trojan://`, `hysteria2://`, `hy2://`, `awg://`, `[Interface]` — everything |

Xray has **no** hysteria2 and **no** awg. Mihomo handles AmneziaWG through its WireGuard
outbound, so a mixed vless + awg group fits mihomo whole.

**`auto` never selects `awg`**, because awg ignores routing and DNS entirely —
`_connectAwgCore` passes neither `routing` nor `dnsConfig`, and it rejects proxy mode. The
same awg links run under mihomo's WireGuard outbound with routing and DNS intact, so that is
the default. `awg` is reachable only through an explicit manual override.

| Group contains | Engine | Balancer strategy |
|---|---|---|
| only vless / ss / trojan | `xray` | `leastping` |
| anything else (hysteria2 or awg present, in any mix) | `mihomo` | `url-test` |

Then **intersect with `availableEngines()`** — solo builds ship mihomo only, so a vless-only
group must fall back to mihomo rather than error. Mihomo is the universal fallback.

`mihomo` has no `leastping`; `url-test` is its least-ping equivalent. Always validate the
chosen strategy against `balancerStrategiesFor(engine)` before calling `connect()` — a
mismatch makes the core emit `VpnStatus.error` instead of connecting. The core accepts
multiple links newline-separated (`splitEngineLinks`), including awg multilink, so the
balancer passes the whole group in one `connect()`.

### Manual engine override — model in phase 1, UI later

Phase 1 builds the model and the compatibility logic; the value is always `auto` and no
override UI ships yet.

- `app_settings.engineMode`: `auto` | `xray` | `mihomo` | `awg`.
- A `supportsLink(engine, link)` function backed by the scheme table above, unit-tested
  against the same fixtures as the parsers.
- `ServerRow` gains a **disabled** state, unreachable in phase 1. No Figma variant exists for
  it, so derive it from tokens rather than inventing a new visual language: label and ping in
  `muted-fg`, flag and protocol badge dimmed by opacity, row not tappable, reason surfaced on
  hover / long-press ("AmneziaWG does not support vless"). Ask for a Figma variant before
  this becomes user-visible.
- When the override UI lands, switching to `awg` must warn about the concrete loss, not a
  vague "may not work": **all routing rules stop applying** (proxy/direct/block, geoip,
  geosite, per-app, per-process) and **all DNS configuration stops applying** (fake-ip,
  DoH/DoT/QUIC resolvers, `fakeIpFilter`) — awg picks up only the first plain resolver from
  `VpnDns`. Proxy mode is rejected outright.

---

## M1 — Storage

**Goal:** every config the user adds survives a restart, is pingable, and is grouped.

### Schema (Drift, v1)

`providers`
: `id`, `name`, `kind` (`manual` | `subscription`), `pinned`, `sortIndex`, `updatedAt`,
  `deletable`

`servers`
: `id`, `providerId`, `rawLink`, `engine`, `protocolLabel`, `name`, `countryCode`, `host`,
  `port`, `favorite`, `sortIndex`, `addedAt`, `lastPingMs`, `lastPingAt`, `alive`

`app_settings`
: theme, selected light palette, interface scale, locale, selected server / provider,
  balancer enabled per provider

`drift` is pinned to the exact version of `drift_dev`, not a caret range: the 2.34.3 runtime
moved `GeneratedDatabase` into `drift3_preview`, which drops `allSchemaEntities` and breaks
the schema tooling in drift_dev 2.34.0. Raising drift_dev instead is not available —
`riverpod_generator 4.0.4-dev.1` requires `analyzer ^12` and `drift_dev ≥ 2.34.1+1` requires
`analyzer ^13`. Move both together once riverpod_generator ships a stable 4.x.

- **"My configs"** is a seeded `providers` row with `kind: manual`, `deletable: false`,
  renameable. Deleting the last config inside it must not delete the group.
- The database is encrypted; the key lives in `flutter_secure_storage`. `rawLink` carries
  UUIDs and private keys, so no plaintext column holds it.
- Ping results are persisted so a cold start shows the last known latency instead of an
  empty column.

### Parsers

Pure functions, `String → ParsedServer`, no I/O. Formats: `vless://`, `ss://`,
`hysteria2://`, `awg://`, raw AmneziaWG INI (`[Interface]`). Each yields engine, protocol
label for the badge (`vless • tcp`, `vless • xhttp`, `hysteria2`, `awg`, `wg`), display name
and country when derivable.

Failures are typed and name the offending entry. Pasting five links where one is malformed
saves four and reports the fifth.

### Tests

Parser fixtures (real payloads, redacted), DAO against in-memory SQLite, migration v1
snapshot, engine-selection table above.

---

## M2 — Layout system

**Goal:** a screen can be built without inventing a colour, a number, or a breakpoint.

- `lib/core/theme/`: four theme modes, typography, effects, exposed as a `ThemeExtension`
  and reached via `context.tokens`.
- `pubspec.yaml`: add **Fira Sans** and **JetBrains Mono**, retire **KodeMono**. Keep the
  per-size letter-spacing on `code-*`.
- Aberration helpers — `BoxShadow` lists and `TextStyle.shadows` built from brand tokens,
  matching the offsets in `CLAUDE.md` exactly.
- `AppIcons` abstraction resolving per platform.
- Breakpoints **by width only**: compact `<600`, medium `600–900`, expanded `>900`.
  `UiScale._detectBreakpoint` currently branches on `defaultTargetPlatform` — that goes.
- `AdaptiveShell` covering all five `app-bar` variants: `bottom-bar`,
  `bottom-bar-server-selected`, `bottom-bar-server-selected-and-connected`,
  `sidebar-collapsed`, `sidebar-opened`.
- Port `GlitchAnimator` / `GlitchEffectState` / `ConnectButton` off `AppColors` and
  `UiScale.tokensOf` onto the new tokens. Behaviour is preserved: the mascot glitch runs
  **only while connected**; state colours stay green / red / gold / blue.
- **Deterministic mode for the glitch engine.** `GlitchEffectState` already takes a `seed`,
  but `GlitchAnimator` never passes one and drives a free-running `Ticker`. Without a seeded,
  frozen-frame mode every golden containing the mascot or the logo flakes. Add both.
- `test/support/pumpScreen` harness (fonts loaded, fixed size, fixed theme) and the
  token-completeness test across all four modes.
- Theme switching, persisted.

---

## M3 — Main screen

**Goal:** the DoD list, end to end.

### Components

- `ProviderCard` — `collapsed` / `opened-rows` / `opened-grid`, header with name, kebab menu,
  pin, refresh and ping actions, layout toggle. Subscription-only affordances (traffic bar,
  expiry) stay hidden for `kind: manual`.
- `ServerRow` — `calm` / `selected` / `with-like`. The third state is a layout change, not
  extra chrome: the favourite button occupies the first row and `protocol-underline`
  stretches across the second.
- `PingBadge` (`low` / `medium` / `high` / `n-a`), `ProtocolBadge`, square flags.
- `BalancerRow` — `calm` / `selected`.
- `AddConfigSheet` — `empty` / `filled` / `qr-scan`, with paste, clipboard and QR entry, the
  docs link, clear, and the aberration-bordered submit.
- `ConnectButton` — ported unchanged visually.

### Behaviour

- Add config: paste or QR → parse → save to "My configs" → row appears.
- Delete config; rename the group; the group itself cannot be deleted.
- Ping via `measurePings(links)` — no connection, no TUN, no admin required. Results
  persisted.
- Connect / disconnect through the `data/vpn/` wrapper: engine selected by the table above,
  strategy validated, `initialize()` called on UI restore so a running tunnel is picked up
  after process death.
- Animations: glitch mascot on connect, provider expand/collapse, row selection, ping badge
  updates, connect-state transitions.

### Out of scope for phase 1

Subscriptions and their fetch/refresh, provider rules and geo databases, the Servers tab,
Connection Info / Routing Inspector / Logs screens, notifications (the header bell),
split tunnel and routing rules UI.

### Exit check

`flutter analyze` clean, `flutter test` green, goldens for the main screen and the add-config
sheet across 3 breakpoints × `DarkTheme` + `Light Neutral`, and a manual run on Windows and
an Android device covering connect, disconnect, ping and delete.
