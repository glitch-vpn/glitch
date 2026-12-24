// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart'
    show coreGoModuleNoticesAsset;

import '../../../core/client_name.dart';
import '../../../i18n/translations.g.dart';

/// The four groups of K20's licence list, in the order they are drawn.
enum LicenceGroup { app, core, fonts, packages }

/// A row the list draws from a translation: the client's name, or a component
/// that is a description rather than a project's name. Every other row is a
/// name.
enum TranslatedComponentName {
  client,
  goModules;

  String localized(Translations t) => switch (this) {
    client => t.appName,
    goModules => t.settings.about.licences.goModules,
  };
}

/// A component a build carries whose licence text Flutter's registry does not
/// hold. The Dart packages are not here; the registry has them.
@immutable
class LicensedComponent {
  const LicensedComponent({
    required this.name,
    required this.group,
    required this.assets,
    this.licence,
    this.translatedName,
    this.windowsOnly = false,
  });

  /// The registry's package name for the entry, and the name the list draws
  /// unless [translatedName] stands for it.
  final String name;

  /// The row's name in the reader's language, for a row that is no project.
  final TranslatedComponentName? translatedName;

  /// The licence the list draws under the name: an SPDX identifier, or the
  /// licence's own name where it has none. Null for a text that holds several
  /// licences, which the row then names from none.
  final String? licence;

  final LicenceGroup group;

  /// The files of the text, joined in this order.
  final List<String> assets;

  /// Carried by the Windows build alone.
  final bool windowsOnly;
}

const _gpl3Text = 'assets/licenses/gpl-3.0.txt';

/// The direct requirements of `libglitchcore`'s `go.mod` at the release the
/// plugin pins (`libglitchcore_version` in its `pubspec.yaml`) that the shipped
/// binary links, with the Wintun binary its Makefile fetches, the fonts, the
/// icon set, the flags and the encrypted database's native library. The modules these
/// pull in are the plugin's notices file, under one entry. Each text is the
/// upstream project's own file at the version `go.mod` names; a fork carries
/// its own, and the modules a name stands for are in the comment beside it.
const licensedComponents = <LicensedComponent>[
  LicensedComponent(
    name: clientName,
    translatedName: TranslatedComponentName.client,
    licence: 'MPL-2.0',
    group: LicenceGroup.app,
    assets: ['LICENSE'],
  ),
  LicensedComponent(
    name: 'libglitchcore',
    licence: 'MIT',
    group: LicenceGroup.core,
    assets: ['assets/licenses/libglitchcore.txt'],
  ),
  // github.com/xtls/xray-core
  LicensedComponent(
    name: 'Xray-Core',
    licence: 'MPL-2.0',
    group: LicenceGroup.core,
    assets: ['assets/licenses/xray-core.txt'],
  ),
  // github.com/metacubex/mihomo
  LicensedComponent(
    name: 'Mihomo',
    licence: 'GPL-3.0',
    group: LicenceGroup.core,
    assets: [_gpl3Text],
  ),
  // github.com/glitch-vpn/sing-tun, the fork `go.mod` replaces
  // github.com/metacubex/sing-tun with. The upstream file is the notice alone,
  // so the licence it names follows it.
  LicensedComponent(
    name: 'sing-tun',
    licence: 'GPL-3.0-or-later',
    group: LicenceGroup.core,
    assets: ['assets/licenses/sing.txt', _gpl3Text],
  ),
  // github.com/metacubex/sing, a direct requirement beside its sing-tun fork;
  // the same notice and licence.
  LicensedComponent(
    name: 'sing',
    licence: 'GPL-3.0-or-later',
    group: LicenceGroup.core,
    assets: ['assets/licenses/sing.txt', _gpl3Text],
  ),
  // github.com/metacubex/amneziawg-go; the upstream amnezia-vpn project's text.
  LicensedComponent(
    name: 'AmneziaWG',
    licence: 'MIT',
    group: LicenceGroup.core,
    assets: ['assets/licenses/amneziawg-go.txt'],
  ),
  // github.com/metacubex/wireguard-go
  LicensedComponent(
    name: 'wireguard-go',
    licence: 'MIT',
    group: LicenceGroup.core,
    assets: ['assets/licenses/wireguard-go.txt'],
  ),
  // github.com/metacubex/gvisor, the fork of gvisor.dev/gvisor.
  LicensedComponent(
    name: 'gVisor',
    licence: 'Apache-2.0',
    group: LicenceGroup.core,
    assets: ['assets/licenses/gvisor.txt'],
  ),
  // Every Go module the core's release binaries link, one notice and licence
  // text each, as the core generates the file and the plugin carries it. The
  // engines above are in it too.
  LicensedComponent(
    name: 'Go modules',
    translatedName: TranslatedComponentName.goModules,
    group: LicenceGroup.core,
    assets: [coreGoModuleNoticesAsset],
  ),
  // wintun.dll in the Windows build, a prebuilt binary from wintun.net at the
  // `WINTUN_VERSION` of the core's Makefile.
  LicensedComponent(
    name: 'Wintun',
    licence: 'Prebuilt Binaries License',
    group: LicenceGroup.core,
    assets: ['assets/licenses/wintun.txt'],
    windowsOnly: true,
  ),
  // vcruntime140.dll, vcruntime140_1.dll and msvcp140.dll in the Windows build,
  // copied by `windows/CMakeLists.txt` from the Visual Studio that builds it.
  LicensedComponent(
    name: 'Microsoft Visual C++ Runtime',
    licence: 'Microsoft Software License Terms',
    group: LicenceGroup.core,
    assets: ['assets/licenses/vc-runtime.txt'],
    windowsOnly: true,
  ),
  LicensedComponent(
    name: 'Tektur',
    licence: 'OFL-1.1',
    group: LicenceGroup.fonts,
    assets: ['assets/fonts/tektur/OFL.txt'],
  ),
  LicensedComponent(
    name: 'Fira Sans',
    licence: 'OFL-1.1',
    group: LicenceGroup.fonts,
    assets: ['assets/fonts/fira_sans/OFL.txt'],
  ),
  LicensedComponent(
    name: 'JetBrains Mono',
    licence: 'OFL-1.1',
    group: LicenceGroup.fonts,
    assets: ['assets/fonts/jetbrains_mono/OFL.txt'],
  ),
  // The icon set and the font built from it: Apache-2.0 asks the statement of
  // changes to travel with the text.
  LicensedComponent(
    name: 'Material Symbols',
    licence: 'Apache-2.0',
    group: LicenceGroup.fonts,
    assets: ['assets/icons_src/NOTICE', 'assets/icons_src/LICENSE'],
  ),
  // The pictures in `assets/images/sq-flags`, which `tool/make_flags.py` draws
  // and whose text it writes.
  LicensedComponent(
    name: 'country-flag-icons',
    licence: 'MIT',
    group: LicenceGroup.fonts,
    assets: ['assets/licenses/country-flag-icons.txt'],
  ),
  // assets/geo/geoip.dat.packed. The text credits DB-IP, whose data it is made of.
  LicensedComponent(
    name: 'v2fly geoip',
    licence: 'CC-BY-SA-4.0',
    group: LicenceGroup.app,
    assets: ['assets/licenses/v2fly-geoip.txt'],
  ),
  // assets/geo/geosite.dat.packed
  LicensedComponent(
    name: 'v2fly domain-list-community',
    licence: 'MIT',
    group: LicenceGroup.app,
    assets: ['assets/licenses/v2fly-domain-list-community.txt'],
  ),
  // libsqlite3mc.so and sqlite3mc.dll, the library the `sqlite3` package's build
  // hook downloads for `source: sqlite3mc` in `pubspec.yaml`; the text names the
  // release and holds the notices of the code the library carries.
  LicensedComponent(
    name: 'SQLite3 Multiple Ciphers',
    licence: 'MIT',
    group: LicenceGroup.packages,
    assets: ['assets/licenses/sqlite3mc.txt'],
  ),
];

/// The components a build for one platform carries.
List<LicensedComponent> componentsShippedOn({required bool windows}) => [
  for (final component in licensedComponents)
    if (windows || !component.windowsOnly) component,
];

/// Adds each component's text to Flutter's licence registry, to be read with
/// the Dart packages'. Call once at start; the files are read when the registry
/// is first read.
void registerComponentLicences({required bool windows, AssetBundle? bundle}) {
  for (final component in componentsShippedOn(windows: windows)) {
    LicenseRegistry.addLicense(() async* {
      final source = bundle ?? rootBundle;
      final texts = [
        for (final path in component.assets)
          // A checkout may carry CRLF, which would hide the blank lines that
          // end a paragraph.
          (await source.loadString(path)).replaceAll('\r\n', '\n').trim(),
      ];
      yield LicenseEntryWithLineBreaks([component.name], texts.join('\n\n'));
    });
  }
}
