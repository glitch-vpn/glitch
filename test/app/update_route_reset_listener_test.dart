// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/app/update_route_reset_listener.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/ui/glitch_container_route.dart';
import 'package:glitch_vpn/data/data_providers.dart';
import 'package:glitch_vpn/data/repositories/update_route_resetter.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../support/pump_screen.dart';

final _labels = AppLocale.en.buildSync().settings.updates;

void main() {
  setUpAll(loadAppFonts);

  late StreamController<UpdateRouteReset> resets;

  setUp(() => resets = StreamController<UpdateRouteReset>());
  tearDown(() => resets.close());

  Future<BuildContext> pumpListener(WidgetTester tester) async {
    await pumpScreen(
      tester,
      const UpdateRouteResetListener(child: SizedBox.expand(key: Key('home'))),
      overrides: [
        updateRouteResetsProvider.overrideWith((ref) => resets.stream),
      ],
    );
    return tester.element(find.byKey(const Key('home')));
  }

  Future<void> emit(WidgetTester tester, UpdateRouteReset reset) async {
    resets.add(reset);
    // Settling would run out the toast's own timer.
    await pumpFrames(tester);
  }

  testWidgets("a provider's server that is gone names the provider's Auto", (
    tester,
  ) async {
    await pumpListener(tester);

    await emit(tester, const UpdateRouteReset.providerAuto('Glitch VPN'));

    expect(
      find.text(_labels.providerReset(provider: 'Glitch VPN')),
      findsOneWidget,
    );
  });

  testWidgets(
    'a server of the user\'s own that is gone says it goes directly',
    (tester) async {
      await pumpListener(tester);

      await emit(tester, UpdateRouteReset.directly);

      expect(find.text(_labels.ownReset), findsOneWidget);
    },
  );

  testWidgets("a provider's name is drawn as any name from a subscription is", (
    tester,
  ) async {
    await pumpListener(tester);

    await emit(tester, const UpdateRouteReset.providerAuto('Glitch\u200bVPN'));

    expect(
      find.text(_labels.providerReset(provider: 'GlitchVPN')),
      findsOneWidget,
    );
  });

  testWidgets('a notice under an open container waits for it to close', (
    tester,
  ) async {
    final home = await pumpListener(tester);
    unawaited(
      showGlitchPanel<void>(
        home,
        mode: ShellMode.mobile,
        builder:
            (_) => const GlitchPanelContent(
              title: 'Download updates',
              body: SizedBox(height: 40),
            ),
      ),
    );
    await tester.pumpAndSettle();

    await emit(tester, UpdateRouteReset.directly);
    expect(find.text(_labels.ownReset), findsNothing);

    await Navigator.of(home).maybePop();
    await pumpFrames(tester);

    expect(find.text(_labels.ownReset), findsOneWidget);
  });

  testWidgets('a reset after an earlier notice has left is shown again', (
    tester,
  ) async {
    await pumpListener(tester);

    await emit(tester, UpdateRouteReset.directly);
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    expect(find.text(_labels.ownReset), findsNothing);

    await emit(tester, const UpdateRouteReset.providerAuto('Glitch VPN'));

    expect(
      find.text(_labels.providerReset(provider: 'Glitch VPN')),
      findsOneWidget,
    );
  });
}
