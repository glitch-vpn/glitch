// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/features/licences/data/component_licences.dart';
import 'package:glitch_vpn/features/licences/data/licence_catalogue.dart';
import 'package:glitch_vpn/features/settings/presentation/rule_labels.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnEngine;

/// Written out rather than read from the manifest, so that a component dropped
/// from it fails the test.
const _shippedEverywhere = [
  'Glitch VPN',
  'libglitchcore',
  'Xray-Core',
  'Mihomo',
  'sing',
  'sing-tun',
  'AmneziaWG',
  'wireguard-go',
  'tun2socks',
  'gVisor',
  'Tektur',
  'Fira Sans',
  'JetBrains Mono',
  'Material Symbols',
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
        unorderedEquals([..._shippedEverywhere, if (windows) 'Wintun']),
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
      final named = identifyLicence(texts[component.name]!);
      if (component.name == 'Wintun') {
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
