// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/launcher_identity.dart';
import 'package:glitch/core/ui/glitch_settings_group.dart';
import 'package:glitch/data/db/tables.dart' show ConnectionMode;
import 'package:glitch/data/live_session.dart';
import 'package:glitch/features/settings/presentation/settings_mimic.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../../support/pump_screen.dart';
import '../../support/semantics_expectations.dart';

void main() {
  setUpAll(loadAppFonts);

  Future<void> pumpControl(
    WidgetTester tester, {
    required Future<LauncherIdentity> Function() read,
    required Future<LauncherIdentity> Function(LauncherIdentity) select,
    bool settle = true,
    ConnectionMode? runningMode,
  }) => pumpScreen(
    tester,
    GlitchSettingsGroup(
      children: [SettingsMimic(readIdentity: read, selectIdentity: select)],
    ),
    // The tests drive asynchronous selection and the control's focus animation.
    tickersEnabled: true,
    settle: settle,
    overrides: [
      if (runningMode != null)
        runningSessionModeProvider.overrideWithValue(runningMode),
    ],
  );

  final labels = t.settings.mimic;

  Future<void> openSheet(WidgetTester tester) async {
    await tester.tap(find.text(labels.title));
    await tester.pumpAndSettle();
  }

  testWidgets('the row names the app in use and waits for the first read', (
    tester,
  ) async {
    final loaded = Completer<LauncherIdentity>();
    await pumpControl(
      tester,
      read: () => loaded.future,
      select: (identity) async => identity,
      settle: false,
    );
    await tester.tap(find.text(labels.title));
    await tester.pumpAndSettle();
    expect(find.text(labels.description), findsNothing, reason: 'no sheet yet');

    loaded.complete(LauncherIdentity.weather);
    await tester.pumpAndSettle();
    expect(find.text(labels.weather), findsOneWidget);
    expect(find.text(labels.camera), findsNothing);
  });

  testWidgets('the sheet holds the line and the three tiles, in use ringed', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpControl(
      tester,
      read: () async => LauncherIdentity.weather,
      select: (identity) async => identity,
    );
    await openSheet(tester);

    expect(find.text(labels.description), findsOneWidget);
    expectSelectableButton(tester, labels.glitch, selected: false);
    expectSelectableButton(tester, labels.weather, selected: true);
    expectSelectableButton(tester, labels.camera, selected: false);
    semantics.dispose();
  });

  testWidgets('waits for Android and ignores the row during a switch', (
    tester,
  ) async {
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
    await openSheet(tester);
    await tester.tap(find.text(labels.camera));
    await tester.pumpAndSettle();
    await tester.tap(find.text(labels.confirm.action));
    await tester.pumpAndSettle();

    expect(find.text(labels.description), findsNothing, reason: 'sheet closed');
    expect(changes, 1);
    await tester.tap(find.text(labels.title));
    await tester.pumpAndSettle();
    expect(find.text(labels.description), findsNothing);

    switched.complete(LauncherIdentity.camera);
    await tester.pumpAndSettle();
    expect(find.text(labels.camera), findsOneWidget);
  });

  testWidgets(
    'failed switch rereads the actual identity without displaying native details',
    (tester) async {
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
      await openSheet(tester);
      await tester.tap(find.text(labels.weather));
      await tester.pumpAndSettle();
      await tester.tap(find.text(labels.confirm.action));
      await tester.pumpAndSettle();
      expect(find.text(t.connectionInfo.state.error), findsOneWidget);
      expect(find.textContaining('native details'), findsNothing);
      await tester.tap(find.text(t.common.refresh));
      await tester.pumpAndSettle();
      expect(find.text(t.connectionInfo.state.error), findsNothing);
      expect(find.text(labels.weather), findsOneWidget);
    },
  );

  testWidgets(
    'a tile asks first, and Cancel leaves the sheet on the app in use',
    (tester) async {
      var changes = 0;
      await pumpControl(
        tester,
        read: () async => LauncherIdentity.glitch,
        select: (identity) async {
          changes++;
          return identity;
        },
      );
      await openSheet(tester);

      await tester.tap(find.text(labels.weather));
      await tester.pumpAndSettle();
      expect(
        find.text(labels.confirm.title(identity: 'Fast Weather')),
        findsOneWidget,
      );
      expect(find.text(labels.confirm.body), findsOneWidget);
      expect(changes, 0);

      await tester.tap(find.text(t.common.cancel));
      await tester.pumpAndSettle();
      expect(changes, 0);
      expect(find.text(labels.confirm.action), findsNothing);
      expect(
        find.text(labels.description),
        findsOneWidget,
        reason: 'sheet open',
      );
    },
  );

  testWidgets('the question names the proxy that stays on', (tester) async {
    await pumpControl(
      tester,
      read: () async => LauncherIdentity.glitch,
      select: (identity) async => identity,
      runningMode: ConnectionMode.proxy,
    );
    await openSheet(tester);
    await tester.tap(find.text(labels.weather));
    await tester.pumpAndSettle();

    expect(find.text(labels.confirm.proxyBody), findsOneWidget);
    expect(find.text(labels.confirm.body), findsNothing);
  });

  testWidgets('the active tile asks nothing and closes the sheet', (
    tester,
  ) async {
    await pumpControl(
      tester,
      read: () async => LauncherIdentity.glitch,
      select: (identity) async => identity,
    );
    await openSheet(tester);

    await tester.tap(find.text(labels.glitch).last);
    await tester.pumpAndSettle();

    expect(find.text(labels.confirm.action), findsNothing);
    expect(find.text(labels.description), findsNothing);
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
    expect(find.text(labels.camera), findsOneWidget);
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
