// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/features/licences/data/component_licences.dart';
import 'package:glitch/features/licences/data/licence_catalogue.dart';
import 'package:glitch/features/settings/presentation/rule_labels.dart';
import 'package:glitch/i18n/translations.g.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart'
    show VpnEngine, coreGoModuleNoticesAsset;

/// Written out rather than read from the manifest, so that a component dropped
/// from it fails the test.
const _shippedEverywhere = [
  'Glitch',
  'libglitchcore',
  'Xray-Core',
  'Mihomo',
  'sing',
  'sing-tun',
  'AmneziaWG',
  'wireguard-go',
  'gVisor',
  'Go modules',
  'Tektur',
  'Fira Sans',
  'JetBrains Mono',
  'Material Symbols',
  'country-flag-icons',
  'v2fly geoip',
  'v2fly domain-list-community',
  'SQLite3 Multiple Ciphers',
];

Future<Map<String, String>> _registeredTexts({required bool windows}) async {
  LicenseRegistry.reset();
  registerComponentLicences(windows: windows);
  final texts = <String, String>{};
  await for (final entry in LicenseRegistry.licenses) {
    for (final package in entry.packages) {
      texts[package] = entry.paragraphs.map((p) => p.text).join('\n');
    }
  }
  return texts;
}

Future<LicenceCatalogue> _catalogue({required bool windows}) {
  LicenseRegistry.reset();
  registerComponentLicences(windows: windows);
  return readLicenceCatalogue(LicenseRegistry.licenses);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(LicenseRegistry.reset);

  for (final windows in [false, true]) {
    final platform = windows ? 'Windows' : 'Android';

    test('every component the $platform build ships has its licence '
        'registered', () async {
      final texts = await _registeredTexts(windows: windows);

      expect(
        texts.keys,
        unorderedEquals([
          ..._shippedEverywhere,
          if (windows) ...['Wintun', 'Microsoft Visual C++ Runtime'],
        ]),
        reason: 'the registry holds what the build ships, and no more',
      );
      for (final MapEntry(:key, :value) in texts.entries) {
        expect(value.trim(), isNotEmpty, reason: key);
      }
    });
  }

  test('every engine the app selects has its licence registered', () async {
    final texts = await _registeredTexts(windows: false);

    for (final engine in VpnEngine.values) {
      expect(texts, contains(engineName(engine)), reason: engine.name);
    }
  });

  test('the text of each component is the licence its row names', () async {
    final texts = await _registeredTexts(windows: true);

    for (final component in licensedComponents) {
      if (component.licence == null) continue;
      final named = identifyLicence(texts[component.name]!);
      if (component.name == 'Wintun' ||
          component.name == 'Microsoft Visual C++ Runtime') {
        expect(named, isNull, reason: 'a licence of its own, named in full');
      } else {
        expect(
          component.licence,
          startsWith(named ?? '<unidentified>'),
          reason: component.name,
        );
      }
    }
  });

  test('every file of a component is a file of the app', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final declared =
        RegExp(
          r'^\s+- (\S+)\s*$',
          multiLine: true,
        ).allMatches(pubspec).map((match) => match.group(1)!).toList();

    for (final component in licensedComponents) {
      for (final path in component.assets) {
        if (path == coreGoModuleNoticesAsset) continue;
        expect(File(path).existsSync(), isTrue, reason: path);
        expect(
          declared.any(
            (entry) =>
                entry == path ||
                (entry.endsWith('/') && path.startsWith(entry)),
          ),
          isTrue,
          reason: '$path is not under assets: in pubspec.yaml',
        );
      }
    }
  });

  test('the Go modules entry is the core notices the plugin carries', () async {
    final texts = await _registeredTexts(windows: false);

    expect(texts['Go modules'], contains('Module:  github.com/'));
  });

  test('the Go modules row names no licence from its text', () async {
    final catalogue = await _catalogue(windows: false);

    final row = catalogue.groups[LicenceGroup.core]!.singleWhere(
      (item) => item.name == 'Go modules',
    );
    expect(row.licence, isNull);
  });

  test(
    'a translated row draws its translation, and the rest their own name',
    () async {
      final catalogue = await _catalogue(windows: false);
      final core = catalogue.groups[LicenceGroup.core]!;
      final english = AppLocale.en.translations;

      expect(
        catalogue.groups[LicenceGroup.app]!.map(
          (item) => item.displayName(english),
        ),
        contains(english.appName),
      );
      expect(
        core
            .singleWhere((item) => item.name == 'Go modules')
            .displayName(english),
        english.settings.about.licences.goModules,
      );
      expect(
        core.singleWhere((item) => item.name == 'Mihomo').displayName(english),
        'Mihomo',
      );
    },
  );

  test(
    'the encrypted database library names its release and the code it carries',
    () async {
      final texts = await _registeredTexts(windows: false);
      final text = texts['SQLite3 Multiple Ciphers']!;

      expect(text, contains('SQLite3 Multiple Ciphers 2.7.1'));
      expect(text, contains('Ulrich Telle'));
      expect(text, contains('Frank Denis'));
      expect(text, contains('libsodium'));
      expect(text, contains('Olivier Gay'));
      expect(text, contains('RAD Game Tools'));
    },
  );

  test('the Windows driver is carried by the Windows build alone', () {
    expect(
      componentsShippedOn(windows: false).map((c) => c.name),
      isNot(contains('Wintun')),
    );
    expect(
      componentsShippedOn(windows: true).map((c) => c.name),
      contains('Wintun'),
    );
  });
}
