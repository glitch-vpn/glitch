// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/launcher_identity.dart';
import 'package:glitch_vpn/core/ui/glitch_settings_group.dart';
import 'package:glitch_vpn/features/settings/presentation/settings_mimic.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../../support/pump_screen.dart';
import '../../support/semantics_expectations.dart';

void main() {
  setUpAll(loadAppFonts);

  Future<void> pumpControl(
    WidgetTester tester, {
    required Future<LauncherIdentity> Function() read,
    required Future<LauncherIdentity> Function(LauncherIdentity) select,
    bool settle = true,
  }) => pumpScreen(
    tester,
    GlitchSettingsGroup(
      children: [SettingsMimic(readIdentity: read, selectIdentity: select)],
    ),
    // The tests drive asynchronous selection and the control's focus animation.
    tickersEnabled: true,
    settle: settle,
  );

  testWidgets('loads the native selection and names all identity buttons', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final loaded = Completer<LauncherIdentity>();
    var changes = 0;
    await pumpControl(
      tester,
      read: () => loaded.future,
      select: (identity) async {
        changes++;
        return identity;
      },
      settle: false,
    );
    await tester.tap(find.text(t.settings.mimic.camera));
    expect(changes, 0);
    loaded.complete(LauncherIdentity.weather);
    await tester.pumpAndSettle();
    expectSelectableButton(tester, t.settings.mimic.glitch, selected: false);
    expectSelectableButton(tester, t.settings.mimic.weather, selected: true);
    expectSelectableButton(tester, t.settings.mimic.camera, selected: false);
    await tester.tap(find.text(t.settings.mimic.weather));
    expect(changes, 0);
    semantics.dispose();
  });

  testWidgets('waits for Android and ignores repeated taps during a switch', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final switched = Completer<LauncherIdentity>();
    var changes = 0;
    await pumpControl(
      tester,
      read: () async => LauncherIdentity.glitch,
      select: (identity) {
        changes++;
        return switched.future;
      },
    );
    await tester.tap(find.text(t.settings.mimic.camera));
    await tester.pumpAndSettle();
    await tester.tap(find.text(t.settings.mimic.confirm.action));
    await tester.pumpAndSettle();
    await tester.tap(find.text(t.settings.mimic.weather));
    await tester.pumpAndSettle();
    expect(find.text(t.settings.mimic.confirm.action), findsNothing);
    expect(changes, 1);
    expectSelectableButton(tester, t.settings.mimic.glitch, selected: true);
    switched.complete(LauncherIdentity.camera);
    await tester.pumpAndSettle();
    expectSelectableButton(tester, t.settings.mimic.camera, selected: true);
    semantics.dispose();
  });

  testWidgets(
    'failed switch rereads the actual identity without displaying native details',
    (tester) async {
      final semantics = tester.ensureSemantics();
      var current = LauncherIdentity.glitch;
      await pumpControl(
        tester,
        read: () async => current,
        select: (identity) async {
          current = identity;
          throw PlatformException(
            code: 'launcher_unavailable',
            message: 'native details',
          );
        },
      );
      await tester.tap(find.text(t.settings.mimic.weather));
      await tester.pumpAndSettle();
      await tester.tap(find.text(t.settings.mimic.confirm.action));
      await tester.pumpAndSettle();
      expectSelectableButton(tester, t.settings.mimic.weather, selected: true);
      expect(find.text(t.connectionInfo.state.error), findsOneWidget);
      expect(find.textContaining('native details'), findsNothing);
      await tester.tap(find.text(t.common.refresh));
      await tester.pumpAndSettle();
      expect(find.text(t.connectionInfo.state.error), findsNothing);
      semantics.dispose();
    },
  );

  testWidgets('a tile asks first, and Cancel leaves the disguise as it is', (
    tester,
  ) async {
    var changes = 0;
    await pumpControl(
      tester,
      read: () async => LauncherIdentity.glitch,
      select: (identity) async {
        changes++;
        return identity;
      },
    );

    await tester.tap(find.text(t.settings.mimic.weather));
    await tester.pumpAndSettle();
    expect(
      find.text(t.settings.mimic.confirm.title(identity: 'Fast Weather')),
      findsOneWidget,
    );
    expect(find.text(t.settings.mimic.confirm.body), findsOneWidget);
    expect(changes, 0);

    await tester.tap(find.text(t.common.cancel));
    await tester.pumpAndSettle();
    expect(changes, 0);
    expect(find.text(t.settings.mimic.confirm.action), findsNothing);
  });

  testWidgets('the active tile asks nothing', (tester) async {
    await pumpControl(
      tester,
      read: () async => LauncherIdentity.glitch,
      select: (identity) async => identity,
    );

    await tester.tap(find.text(t.settings.mimic.glitch));
    await tester.pumpAndSettle();

    expect(find.text(t.settings.mimic.confirm.action), findsNothing);
  });

  testWidgets('failed initial read can be retried', (tester) async {
    var fail = true;
    await pumpControl(
      tester,
      read: () async {
        if (fail) throw PlatformException(code: 'launcher_unavailable');
        return LauncherIdentity.camera;
      },
      select: (identity) async => identity,
    );
    expect(find.text(t.connectionInfo.state.error), findsOneWidget);
    fail = false;
    await tester.tap(find.text(t.common.refresh));
    await tester.pumpAndSettle();
    expect(find.text(t.connectionInfo.state.error), findsNothing);
  });

  testWidgets('disposing during a native read ignores its late reply', (
    tester,
  ) async {
    final loaded = Completer<LauncherIdentity>();
    await pumpControl(
      tester,
      read: () => loaded.future,
      select: (identity) async => identity,
      settle: false,
    );
    await tester.pumpWidget(const SizedBox.shrink());
    loaded.complete(LauncherIdentity.camera);
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}
