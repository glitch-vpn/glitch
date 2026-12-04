<!-- ABOUT: How to run the local fake subscription provider for Windows, Android phone and TV stick walks,
the scenarios it serves, and how to change its live state through POST /control. -->

# Fake subscription provider

`tool/fake_provider/` runs a local HTTP server (`dart:io` only) that exercises every subscription header,
body format, routing profile, refusal, and live state change on demand without a real provider. Every
server address uses RFC 5737 test ranges (`192.0.2.0/24` and `198.51.100.0/24`), and keys are generated
randomly per run.

## Running it

```sh
dart run tool/fake_provider/main.dart --port 18580
```

- **Windows:** add `http://127.0.0.1:18580/sub/<scenario>` directly in the app.
- **Android phone or TV stick:** forward the port over adb, then add the same `127.0.0.1` address in the app:

```sh
adb -s <serial> reverse tcp:18580 tcp:18580
```

Every request is logged on stdout in one line. Open `http://127.0.0.1:18580/` for a live index.

## Scenarios

| Path | Behaviour |
|---|---|
| `/sub/plain` | Plain link list covering every format the app parses (`vless`, `vmess`, `trojan`, `ss`, `hysteria2`, `tuic`, `anytls`, `awg`, `wireguard`, `socks5`, `https`) |
| `/sub/base64` | Same server list, whole body base64-encoded |
| `/sub/clash` | Clash / mihomo YAML (`proxies:`) |
| `/sub/hash-meta` | Metadata delivered as `#` lines in the body instead of HTTP headers |
| `/sub/traffic` | `subscription-userinfo` (30 days left) and `subscription-refill-date` (14 days ahead) |
| `/sub/expiring-3d` | `subscription-userinfo` expiring in 71 hours (3-day threshold) |
| `/sub/expiring-1d` | `subscription-userinfo` expiring in 23 hours (1-day threshold) |
| `/sub/expired` | `subscription-userinfo` expired 2 hours ago |
| `/sub/traffic-hidden` | `subscription-userinfo: 0` (traffic hidden) |
| `/sub/announce` | Announcement with `*italic*`, `**bold**`, and a link (alias for `/sub/announce/markdown`) |
| `/sub/announce/lookalike` | Announcement carrying `https://glitch-vpn.github.io.example-login.net/renew` |
| `/sub/announce/long` | Announcement over 300 characters (exercises `announce` clamping) |
| `/sub/announce/one-word` | One-word announcement (`Maintenance`) |
| `/sub/announce/base64` | UTF-8 announcement encoded with `base64:` |
| `/sub/announce/none` | Working subscription with no `announce` header (withdraws a standing notice) |
| `/sub/links` | Valid `https` `profile-web-page-url` and `support-url` |
| `/sub/links-non-http` | Non-http `profile-web-page-url` (`javascript:`) and `support-url` (`tg://`) |
| `/sub/aliases` | `subscription-name` and `homepage` header aliases |
| `/sub/disposition` | Title supplied only through `content-disposition` (`filename` and `filename*`) |
| `/sub/interval` | `profile-update-interval: 6` |
| `/sub/cached` | Sends `ETag` and `Last-Modified`; answers `304 Not Modified` on matching validators |
| `/sub/redirect` | `302 Found` with `Location: /sub/plain` |
| `/sub/routing` | `routing: glitchvpn://autorouting/add/.../routing/profile` (also served at `/sub/autorouting`; `/routing/profile` and `/routing/legacy` serve the JSON) |
| `/sub/routing-inline` | Inline base64 native routing profile in `routing` with `routing-enable: 1` |
| `/sub/routing-off` | Withdraws provider routing (`routing: off`) |
| `/sub/routing-disable` | Withdraws provider routing (`routing-enable: 0`) |
| `/sub/per-app` | `per-app-proxy-mode: bypass` and `per-app-proxy-list` |
| `/sub/move` | Offers relocation via `new-url` pointing at `/sub/provider-b` |
| `/sub/move-domain` | Offers relocation via `new-domain: localhost` |
| `/sub/fallback` | Sets `fallback-url` pointing at `/sub/provider-b` |
| `/sub/provider-a`, `provider-b`, `provider-c` | Three distinct providers (`Northwind Fake`, `Southstar Fake`, `Westgate Fake`) with separate servers for filtering |
| `/sub/402` | `402 Payment Required` (ended), signed with expired `subscription-userinfo` and empty body |
| `/sub/403`, `/sub/404`, `/sub/410` | `403`, `404`, `410` refusals with response text |
| `/sub/408`, `/sub/429`, `/sub/500` | `408`, `429` (with `Retry-After: 3`), and `500` transient failures |
| `/sub/slow` | Delays 15 s before answering (past the client's 10 s stall timeout) |
| `/sub/truncated` | Sends `200 OK` with a larger `Content-Length` and closes the socket mid-body |
| `/sub/empty` | `200 OK` with an empty body (unsigned by default; add `?signed=1` for signed) |
| `/sub/204` | `204 No Content` with `profile-title` |

### Combinable query parameters

Any working scenario accepts query parameters to combine behaviours:

- `encoding=plain|base64|clash`
- `title=<text>`, `title_base64=1`
- `interval=<hours>`
- `expire_days=<N>`, `expire_hours=<N>`, `expire_seconds=<N>`, `expire=<epoch>` (negative values place expiry in the past)
- `upload=<bytes>`, `download=<bytes>`, `total=<bytes>`, `hide_traffic=1`
- `refill_days=<N>`, `refill_hours=<N>`
- `announce=markdown|lookalike|long|one-word|base64|none|<text>`
- `web_page_url=<url>`, `support_url=<url>`
- `routing=inline|autorouting|off|disable`, `per_app_mode=bypass|on|off`, `per_app_list=<packages>`
- `new_url=<url>`, `new_domain=<host>`, `fallback_url=<url>`
- `status=<code>`, `retry_after=<seconds>`, `delay_ms=<ms>`, `signed=1`, `text=<response-text>`

Example: `http://127.0.0.1:18580/sub/plain?encoding=base64&expire_hours=23&announce=lookalike&interval=4`

## Live control (`POST /control`)

Change what the running server answers without restarting it. `GET /control` shows the active overrides.
By default an update applies to every `/sub/*` path; include `"scenario": "provider-a"` to scope it to one.

```sh
# Make an announcement arrive on the next refresh
curl -X POST http://127.0.0.1:18580/control -d '{"announce":"Live *notice* with **bold** text."}'

# Switch to a preset, set expiry 1 hour from now, or simulate a 402
curl -X POST http://127.0.0.1:18580/control -d '{"announcePreset":"lookalike","expireHours":1}'
curl -X POST http://127.0.0.1:18580/control -d '{"status":402}'

# Clear individual overrides (null) or reset everything
curl -X POST http://127.0.0.1:18580/control -d '{"announce":null,"status":null}'
curl -X POST http://127.0.0.1:18580/control -d '{"reset":true}'
```

Supported JSON keys: `scenario`, `reset`, `announce`, `announceBase64`, `announcePreset`, `expire`,
`expireEpoch`, `expireDays`, `expireHours`, `expireSeconds`, `status`, `responseText`, `retryAfter`,
`title`, `updateIntervalHours`, `routing`, `routingEnabled`, `delayMs`.
