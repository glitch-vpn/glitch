<p align="center">
  <picture>
    <source media="(prefers-reduced-motion: reduce) and (prefers-color-scheme: light)" srcset="https://github.com/glitch-vpn/glitch/raw/main/docs/assets/readme/banner-light-still.png">
    <source media="(prefers-reduced-motion: reduce)" srcset="https://github.com/glitch-vpn/glitch/raw/main/docs/assets/readme/banner-still.png">
    <source media="(prefers-color-scheme: light)" srcset="https://github.com/glitch-vpn/glitch/raw/main/docs/assets/readme/banner-light.webp">
    <source media="(prefers-color-scheme: dark)" srcset="https://github.com/glitch-vpn/glitch/raw/main/docs/assets/readme/banner.webp">
    <img src="https://github.com/glitch-vpn/glitch/raw/main/docs/assets/readme/banner-still.png" alt="Glitch" width="100%">
  </picture>
</p>

Glitch is a VPN client.

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: light)" srcset="https://github.com/glitch-vpn/glitch/raw/main/docs/assets/readme/screens-light.png">
    <img src="https://github.com/glitch-vpn/glitch/raw/main/docs/assets/readme/screens-dark.png" alt="Glitch on a phone, a desktop and a TV" width="100%">
  </picture>
</p>

## Features

- VLESS (Reality, XHTTP), VMess, Trojan, Shadowsocks, Hysteria2, TUIC, AnyTLS, WireGuard and AmneziaWG
- Wi-Fi hotspot that shares the VPN with your other devices (Windows)
- Remnawave subscriptions
- Logs and a Routing Inspector
- Three Home layouts: Button, List and Table (desktop)
- Routing in two modes: presets for most people, full rules for advanced users
- Diagnostics for the server groups you pick
- Provider announcements in a notification centre, with push notifications and no Firebase
- Disguise as another app: its name and icon in the launcher
- No telemetry

## Documentation

- [Guides](https://glitch-vpn.github.io/docs/guides/) ([на русском](https://glitch-vpn.github.io/docs/ru/guides/))
- [For providers](https://glitch-vpn.github.io/docs/providers/)

## Download

[GitHub releases](https://github.com/glitch-vpn/glitch/releases)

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

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md).

## Security

See [SECURITY.md](SECURITY.md).

## Privacy

See [PRIVACY.md](PRIVACY.md).

## Community

[Telegram](https://t.me/glitch_vpn_client)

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
