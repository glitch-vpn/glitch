<p align="center">
  <picture>
    <source media="(prefers-reduced-motion: reduce) and (prefers-color-scheme: light)" srcset="docs/assets/readme/banner-light-still.png">
    <source media="(prefers-reduced-motion: reduce)" srcset="docs/assets/readme/banner-still.png">
    <source media="(prefers-color-scheme: light)" srcset="docs/assets/readme/banner-light.webp">
    <source media="(prefers-color-scheme: dark)" srcset="docs/assets/readme/banner.webp">
    <img src="docs/assets/readme/banner-still.png" alt="Glitch VPN" width="100%">
  </picture>
</p>

Glitch VPN is a VPN client.

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: light)" srcset="docs/assets/readme/screens-light.png">
    <img src="docs/assets/readme/screens-dark.png" alt="Glitch VPN on a phone, a desktop and a TV" width="100%">
  </picture>
</p>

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

## Licence

The sources are under [MPL-2.0](LICENSE). A built app links the engines below, which makes it a combined work under
GPL-3.0. [NOTICE.md](NOTICE.md) has the details. The name, logo and mascot are not covered by either licence:
[TRADEMARK.md](TRADEMARK.md).

## Built on

- [Xray-core](https://github.com/XTLS/Xray-core), MPL-2.0
- [mihomo](https://github.com/MetaCubeX/mihomo), GPL-3.0
- [AmneziaWG](https://github.com/amnezia-vpn/amneziawg-go), MIT
