// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/app/home_shell.dart';
import 'package:glitch_vpn/app/os_link_listener.dart';
import 'package:glitch_vpn/app/os_link_source.dart';
import 'package:glitch_vpn/core/theme/glitch_icons.g.dart';
import 'package:glitch_vpn/data/repositories/config_repository.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../support/fake_vpn_service.dart';
import '../support/fixtures.dart';
import '../support/home_harness.dart';
import '../support/pump_screen.dart';

final _labels = AppLocale.en.translations.addConfig;

const _link = 'glitchvpn://import/aHR0cHM6Ly9zdWIuZXhhbXBsZS5pbnZhbGlkL3g=';

class _FakeSource implements OsLinkSource {
  _FakeSource([this.initial]);

  String? initial;
  final controller = StreamController<String>.broadcast();

  @override
  Stream<String> get links => controller.stream;

  @override
  Future<String?> takeInitialLink() async {
    final link = initial;
    initial = null;
    return link;
  }
}

Future<void> _pump(WidgetTester tester, _FakeSource source) => pumpHome(
  tester,
  root: const OsLinkListener(child: HomeShell()),
  overrides: [
    ...homeOverrides(
      db: inMemoryStore(),
      vpn: FakeVpnService(),
      groups: [
        ProviderWithServers(
          provider: manualProvider,
          servers: [savedServer(1, 'A')],
        ),
      ],
    ),
    osLinkSourceProvider.overrideWithValue(source),
  ],
);

String? _fieldText(WidgetTester tester) {
  final fields = find.byType(TextField);
  if (fields.evaluate().isEmpty) return null;
  return tester.widget<TextField>(fields).controller?.text;
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets('a link the app was started with opens the stepper filled', (
    tester,
  ) async {
    await _pump(tester, _FakeSource(_link));
    await pumpFrames(tester);

    expect(find.text(_labels.submit), findsOneWidget);
    expect(_fieldText(tester), _link);
  });

  testWidgets('a link that arrives while running opens the stepper filled', (
    tester,
  ) async {
    final source = _FakeSource();
    await _pump(tester, source);
    expect(_fieldText(tester), isNull);

    source.controller.add(_link);
    await pumpFrames(tester);

    expect(_fieldText(tester), _link);
  });

  testWidgets('a link of another scheme opens nothing', (tester) async {
    final source = _FakeSource('happ://add/abc');
    await _pump(tester, source);

    source.controller.add('incy://import/abc');
    source.controller.add('://import/abc');
    await pumpFrames(tester);

    expect(_fieldText(tester), isNull);
  });

  testWidgets('a link fills a stepper the user opened by hand', (tester) async {
    final source = _FakeSource();
    await _pump(tester, source);

    await tester.tap(find.byIcon(GlitchIcons.add).first);
    await pumpFrames(tester);
    expect(_fieldText(tester), '');

    source.controller.add(_link);
    await pumpFrames(tester);

    expect(find.byType(TextField), findsOneWidget);
    expect(_fieldText(tester), _link);
  });

  testWidgets('a second link fills the open stepper, not another one', (
    tester,
  ) async {
    final source = _FakeSource();
    await _pump(tester, source);

    source.controller.add(_link);
    await pumpFrames(tester);
    const second = 'glitchvpn://add/aHR0cHM6Ly9vdGhlci5leGFtcGxlLmludmFsaWQv';
    source.controller.add(second);
    await pumpFrames(tester);

    expect(find.byType(TextField), findsOneWidget);
    expect(_fieldText(tester), second);
  });
}
