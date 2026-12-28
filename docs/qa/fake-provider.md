<!-- ABOUT: How to run the local fake subscription provider for Windows, Android phone and TV stick walks,
the scenarios it serves, and how to change its live state through POST /control. -->

# Fake subscription provider

`tool/fake_provider/` runs a loopback-only HTTP server (`dart:io` only) that exercises every subscription
header, body format, routing profile, refusal, and live state change on demand without a real provider.
Every server address uses RFC 5737 test ranges (`192.0.2.0/24` and `198.51.100.0/24`), every host uses
RFC 2606 reserved names (`*.example`, `*.example.invalid`), and keys are generated randomly per run.

## Running it

```sh
dart run tool/fake_provider/main.dart --port 18580
```

- **Windows:** add `http://127.0.0.1:18580/sub/<scenario>` directly in the app.
- **Android phone or TV stick:** forward the port over adb, then add the same `127.0.0.1` address in the app:

```sh
adb -s <serial> reverse tcp:18580 tcp:18580
```

With `--live`, `/sub/live` hands out a server that runs beside the provider: the pages under `glitch.test` open through it, and
nothing else does. Behind it `http://provider.glitch.test` lists a second server, Kestrel 02, reached over TLS, as does
`http://slow.glitch.test`, whose list never ends when it is asked for through Kestrel 02 itself.

The provider does not serve an arbitrary file as a subscription. To serve a list of links as a subscription body,
run `python -I -m http.server <port> --bind 127.0.0.1` from a folder holding only that file and reach it through
`adb reverse`; delete the folder after, since such a list holds live credentials.

Every request is logged on stdout in one line. Open `http://127.0.0.1:18580/` for a live index.

## Walking automatic refresh

Set `GLITCH_REFRESH_MINUTES` to a positive whole number of minutes when building. For a two-minute
interval, build the ordinary app or use the second command for a run driven through Marionette:

```sh
flutter build apk --debug --dart-define=GLITCH_REFRESH_MINUTES=2
flutter build apk --debug -t tool/qa/main_marionette.dart --dart-define=GLITCH_REFRESH_MINUTES=2
```

In debug builds this sets when a subscription is due and how often the foreground scheduler checks.
Profile and release builds ignore it.

On Android, the background job still runs on its hourly schedule. Open the app with the fake
subscription so its refresh job is registered. Press Home to background the app, wait two minutes
from the last fetch, then change the provider's answer through `POST /control`. In a debug build,
enqueue a one-time run of the same worker without changing the periodic schedule:

```powershell
$serial = Read-Host 'Android device serial'
adb -s $serial shell am broadcast -a io.github.glitchvpn.glitch.action.RUN_BACKGROUND_REFRESH -p io.github.glitchvpn.glitch.debug
```

The one-time work still needs a network and only fetches subscriptions that are due. Check the
fake provider's log for a new request.

To check the periodic job itself, look for
`io.github.glitchvpn.glitch.debug/androidx.work.impl.background.systemjob.SystemJobService` in the
registered jobs. Enter the job ID (the number after `/` on its `JOB #` line):

```powershell
$serial = Read-Host 'Android device serial'
adb -s $serial shell dumpsys jobscheduler
$jobId = Read-Host 'Background refresh job ID'
adb -s $serial shell cmd jobscheduler run -f io.github.glitchvpn.glitch.debug $jobId
```

`cmd jobscheduler run -f` wakes WorkManager's system job, but does not run the worker unless
WorkManager deems the periodic work due.

## Scenarios

| Path | Behaviour |
|---|---|
| `/sub/plain` | Plain list of 12 server links (`vless`, `vmess`, `trojan`, `ss`, `hysteria2`, `tuic`, `anytls`, `awg`, `wireguard`, `socks5`, `https`, `mierus`) |
| `/sub/live` | The servers a scenario of `integration_test/` runs beside the provider (`liveLinks`), with the routing it gives them (`giveRules`), whose file is at `/routing/rules.dat`, and the address it moves to (`movedTo`); none when started from a shell |
| `/sub/base64` | Same server list, whole body base64-encoded |
| `/sub/clash` | Clash / mihomo YAML (`proxies:`) |
| `/sub/wireguard` | Raw WireGuard / AmneziaWG INI (`[Interface]` / `[Peer]`) body |
| `/sub/hash-meta` | Metadata delivered as `#` lines in the body instead of HTTP headers |
| `/sub/traffic` | `subscription-userinfo` (30 days left) and `subscription-refill-date` (14 days ahead) in epoch seconds |
| `/sub/traffic-ms` | Same traffic and refill headers encoded in epoch milliseconds |
| `/sub/expiring-3d` | `subscription-userinfo` expiring in 71 hours (3-day threshold) |
| `/sub/expiring-1d` | `subscription-userinfo` expiring in 23 hours (1-day threshold) |
| `/sub/expired` | `subscription-userinfo` expired 2 hours ago |
| `/sub/traffic-hidden` | `subscription-userinfo: 0` (traffic hidden) |
| `/sub/announce` | Announcement with `*italic*`, `**bold**`, and a link (alias for `/sub/announce/markdown`) |
| `/sub/announce/lookalike` | Announcement carrying `https://glitch-vpn.github.io.example-login.example/renew` |
| `/sub/announce/long` | Announcement over 300 characters (exercises `announce` clamping) |
| `/sub/announce/one-word` | One-word announcement (`Maintenance`) |
| `/sub/announce/base64` | UTF-8 announcement encoded with `base64:` |
| `/sub/announce/none` | Working subscription with no `announce` header (withdraws a standing notice) |
| `/sub/links` | Valid `https` `profile-web-page-url` and `support-url` |
| `/sub/links-non-http` | Non-http `profile-web-page-url` (`ftp://portal.example.invalid/account`) and `support-url` (`custom://support.example.invalid/help`) |
| `/sub/aliases` | `subscription-name` and `homepage` header aliases |
| `/sub/disposition` | Title supplied only through `content-disposition` (`filename` and RFC 5987 `filename*` with distinct values) |
| `/sub/interval` | `profile-update-interval: 6` |
| `/sub/cached` | Sends `ETag` and `Last-Modified`; answers `304 Not Modified` on matching validators and rotates them when `/control` mutates state |
| `/sub/redirect` | `302 Found` with `Location: /sub/plain` |
| `/sub/routing`, `/sub/autorouting` | `routing: glitch://autorouting/add/.../routing/profile` (`/routing/profile` and `/routing/legacy` serve the JSON) |
| `/sub/routing-inline` | Inline base64 native routing profile in `routing` with `routing-enable: 1` |
| `/sub/routing-off` | Withdraws provider routing (`routing: off`) |
| `/sub/routing-disable` | Withdraws provider routing (`routing-enable: 0`) |
| `/sub/per-app` | `per-app-proxy-mode: bypass` and `per-app-proxy-list` |
| `/sub/move` | `new-url` pointing at `/sub/provider-b`, ignored over HTTP |
| `/sub/move-domain` | `new-domain: localhost`, ignored over HTTP |
| `/sub/fallback` | Sets `fallback-url` pointing at `/sub/provider-b` |
| `/sub/provider-a`, `provider-b`, `provider-c` | Three distinct providers (`Northwind Fake`, `Southstar Fake`, `Westgate Fake`) with separate servers, Clash/WireGuard fixtures, traffic, intervals, and links |
| `/sub/402` | `402 Payment Required` (ended), signed with expired `subscription-userinfo` and empty body |
| `/sub/403`, `/sub/404`, `/sub/410` | `403`, `404`, `410` refusals with response text |
| `/sub/408`, `/sub/429`, `/sub/429-date`, `/sub/500` | `408`, `429` (`Retry-After` in seconds or HTTP-date), and `500` transient failures |
| `/sub/slow` | Delays 15 s before answering (past the client's 10 s stall timeout) |
| `/sub/truncated` | Sends `200 OK` with a larger `Content-Length` and closes the socket mid-body |
| `/sub/empty` | `200 OK` with an empty body (unsigned by default; add `?signed=1` for signed) |
| `/sub/204`, `/sub/204-unsigned` | `204 No Content`, signed with `profile-title` or unsigned (also `?signed=0` on `/sub/204`) |

### Combinable query parameters

Working scenarios accept query parameters to combine behaviours (`hash-meta` supports `plain` and
`base64` only, because Clash YAML and WireGuard INI bodies do not carry `#` metadata lines):

- `encoding=plain|base64|clash|wireguard`
- `title=<text>`, `title_base64=1`
- `interval=<hours>`
- `expire_days=<N>`, `expire_hours=<N>`, `expire_seconds=<N>`, `expire=<epoch>` (negative values place expiry in the past)
- `epoch_unit=s|ms` (seconds or milliseconds for `expire` and `subscription-refill-date`)
- `upload=<bytes>`, `download=<bytes>`, `total=<bytes>`, `hide_traffic=1`
- `refill_days=<N>`, `refill_hours=<N>`
- `announce=markdown|lookalike|long|one-word|base64|none|<text>`
- `web_page_url=<url>`, `support_url=<url>`
- `routing=inline|autorouting|off|disable`, `per_app_mode=bypass|on|off`, `per_app_list=<packages>`
- `new_url=<url>`, `new_domain=<host>`, `fallback_url=<url>`
- `status=<code>`, `retry_after=<seconds>`, `retry_after_format=seconds|date`, `delay_ms=<ms>`, `signed=0|1`, `text=<response-text>`

Example: `http://127.0.0.1:18580/sub/plain?encoding=base64&expire_hours=23&announce=lookalike&interval=4`

## Live control (`POST /control`)

Change what the running server answers without restarting it. `GET /control` shows the active overrides.
Bodies are capped at 16 KB and validated whole before any change or reset applies. By default an update
applies to every `/sub/*` path; include `"scenario": "provider-a"` to scope it to one.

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
`retryAfterFormat`, `title`, `updateIntervalHours`, `routing`, `routingEnabled`, `delayMs`.
