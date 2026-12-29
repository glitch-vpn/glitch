<p align="center">
  <picture>
    <source media="(prefers-reduced-motion: reduce) and (prefers-color-scheme: light)" srcset="https://github.com/glitch-vpn/glitch/raw/main/docs/assets/readme/banner-light-still.png">
    <source media="(prefers-reduced-motion: reduce)" srcset="https://github.com/glitch-vpn/glitch/raw/main/docs/assets/readme/banner-still.png">
    <source media="(prefers-color-scheme: light)" srcset="https://github.com/glitch-vpn/glitch/raw/main/docs/assets/readme/banner-light.webp">
    <source media="(prefers-color-scheme: dark)" srcset="https://github.com/glitch-vpn/glitch/raw/main/docs/assets/readme/banner.webp">
    <img src="https://github.com/glitch-vpn/glitch/raw/main/docs/assets/readme/banner-still.png" alt="Glitch" width="100%">
  </picture>
</p>

<p align="center">
  Glitch is a VPN client.<br>
  <strong><a href="https://github.com/glitch-vpn/glitch/releases">Download for Android and Windows</a></strong> (release&nbsp;candidate)
</p>

<p align="center">
  <picture>
    <source media="(max-width: 600px) and (prefers-color-scheme: light)" srcset="https://github.com/glitch-vpn/glitch/raw/main/docs/assets/readme/phone-light.png">
    <source media="(max-width: 600px)" srcset="https://github.com/glitch-vpn/glitch/raw/main/docs/assets/readme/phone-dark.png">
    <source media="(prefers-color-scheme: light)" srcset="https://github.com/glitch-vpn/glitch/raw/main/docs/assets/readme/screens-light.png">
    <img src="https://github.com/glitch-vpn/glitch/raw/main/docs/assets/readme/screens-dark.png" alt="Glitch Home connected to Amsterdam 1 through Example VPN" width="100%">
  </picture>
</p>

<p align="center">
  <a href="https://glitch-vpn.github.io/docs/guides/">Guides</a> (<a href="https://glitch-vpn.github.io/docs/ru/guides/">на русском</a>) ·
  <a href="https://glitch-vpn.github.io/docs/providers/">For providers</a> ·
  <a href="https://t.me/glitch_vpn_client">Telegram</a>
</p>

## Features

- VLESS (Reality, XHTTP), VMess, Trojan, Shadowsocks, Hysteria2, TUIC, AnyTLS, WireGuard and AmneziaWG
- Remnawave subscriptions
- Provider announcements in a notification centre, with push notifications and no Firebase
- Three Home layouts: Button, List and Table (desktop)
- Routing in two modes: presets for most people, full rules for advanced users
- Logs and a Routing Inspector
- Diagnostics for the server groups you pick
- Wi-Fi hotspot that shares the VPN with your other devices (Windows)
- Disguise as another app: its name and icon in the launcher
- No telemetry

## Build from source

Install [Flutter](https://docs.flutter.dev/get-started/install). The build fetches the native core.

```sh
flutter pub get
```

Android, the `github` flavour:

```sh
flutter build apk --release --flavor github --split-per-abi --target-platform android-arm,android-arm64,android-x64
```

Windows, with the Visual Studio C++ workload:

```sh
flutter build windows --release
```

[Contributing](CONTRIBUTING.md) · [Security](SECURITY.md) · [Privacy](PRIVACY.md)

## Licence

The sources are under [MPL-2.0](LICENSE). A built app links [libglitchcore](https://github.com/glitch-vpn/libglitchcore),
whose engines make it a combined work under GPL-3.0. [NOTICE.md](NOTICE.md) has the details. The name, logo and mascot
are not covered by either licence: [TRADEMARK.md](TRADEMARK.md).

## Acknowledgements

- [Xray-core](https://github.com/XTLS/Xray-core)
- [mihomo](https://github.com/MetaCubeX/mihomo)
- [AmneziaWG](https://github.com/amnezia-vpn/amneziawg-go)
- [sing-tun](https://github.com/SagerNet/sing-tun)
- [tun2socks](https://github.com/xjasonlyu/tun2socks)
- [Wintun](https://www.wintun.net)
