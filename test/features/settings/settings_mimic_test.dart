// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:ui' show Tristate;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart' show StateProvider;
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/launcher_identity.dart';
import 'package:glitch/core/ui/glitch_dialog.dart';
import 'package:glitch/core/ui/glitch_settings_group.dart';
import 'package:glitch/core/ui/thumbnails/thumbnail_tile.dart';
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
    ConnectionPhase? phase,
    double? width,
    List<Override> overrides = const [],
  }) => pumpScreen(
    tester,
    Align(
      alignment: Alignment.topCenter,
      child: SizedBox(
        width: width,
        child: GlitchSettingsGroup(
          children: [SettingsMimic(readIdentity: read, selectIdentity: select)],
        ),
      ),
    ),
    // The tests drive asynchronous selection and the control's focus animation.
    tickersEnabled: true,
    settle: settle,
    overrides: [
      if (phase ?? (runningMode == null ? null : ConnectionPhase.connected)
          case final phase?)
        connectionPhaseProvider.overrideWithValue(phase),
      if (runningMode != null)
        runningSessionModeProvider.overrideWithValue(runningMode),
      ...overrides,
    ],
  );

  final labels = t.settings.mimic;
  String warning(String status) =>
      '$status Android still shows Glitch in notifications and the app list.';

  testWidgets('the line and the three tiles stand on the row, in use ringed', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpControl(
      tester,
      read: () async => LauncherIdentity.weather,
      select: (identity) async => identity,
    );

    expect(find.text('Home screen name and icon'), findsOneWidget);
    expectSelectableButton(tester, labels.glitch, selected: false);
    expectSelectableButton(tester, labels.weather, selected: true);
    expectSelectableButton(tester, labels.camera, selected: false);
    semantics.dispose();
  });

  testWidgets('three tiles share a line in the row of a phone of 360', (
    tester,
  ) async {
    await pumpControl(
      tester,
      read: () async => LauncherIdentity.glitch,
      select: (identity) async => identity,
      // The block of the phone's page at 360.
      width: 328,
    );

    final tops = {
      for (final name in [labels.glitch, labels.weather, labels.camera])
        tester.getTopLeft(find.text(name)).dy,
    };
    expect(tops, hasLength(1));
  });

  testWidgets('a tile is disabled while the app in use is being read', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final loaded = Completer<LauncherIdentity>();
    await pumpControl(
      tester,
      read: () => loaded.future,
      select: (identity) async => identity,
      settle: false,
    );
    final flags =
        tester
            .getSemantics(find.bySemanticsLabel(labels.weather))
            .getSemanticsData()
            .flagsCollection;
    expect(flags.isEnabled, Tristate.isFalse);
    loaded.complete(LauncherIdentity.glitch);
    await tester.pumpAndSettle();
    semantics.dispose();
  });

  testWidgets('two presses before the question is up ask once', (tester) async {
    await pumpControl(
      tester,
      read: () async => LauncherIdentity.glitch,
      select: (identity) async => identity,
    );

    // A key or a screen reader reaches the tiles twice before a frame; a second
    // pointer is absorbed by the navigator.
    for (final name in [labels.weather, labels.camera]) {
      tester
          .widget<ThumbnailTile>(find.widgetWithText(ThumbnailTile, name))
          .onTap!();
    }
    await tester.pumpAndSettle();
    expect(find.byType(GlitchDialog), findsOneWidget);

    await tester.tap(find.text(t.common.cancel));
    await tester.pumpAndSettle();
    await tester.tap(find.text(labels.camera));
    await tester.pumpAndSettle();
    expect(find.byType(GlitchDialog), findsOneWidget, reason: 'asked again');
  });

  testWidgets('waits for Android and ignores the tiles during a switch', (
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
    await tester.tap(find.text(labels.camera));
    await tester.pumpAndSettle();
    await tester.tap(find.text(labels.confirm.action));
    await tester.pumpAndSettle();

    expect(changes, 1);
    await tester.tap(find.text(labels.weather));
    await tester.pumpAndSettle();
    expect(find.text(labels.confirm.action), findsNothing);

    switched.complete(LauncherIdentity.camera);
    await tester.pumpAndSettle();
    expectSelectableButton(tester, labels.camera, selected: true);
    semantics.dispose();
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
      await tester.tap(find.text(labels.weather));
      await tester.pumpAndSettle();
      await tester.tap(find.text(labels.confirm.action));
      await tester.pumpAndSettle();
      expect(find.text(t.connectionInfo.state.error), findsOneWidget);
      expect(find.text(labels.description), findsNothing);
      expect(find.textContaining('native details'), findsNothing);
      await tester.tap(find.text(t.common.refresh));
      await tester.pumpAndSettle();
      expect(find.text(t.connectionInfo.state.error), findsNothing);
      expect(find.text(labels.description), findsOneWidget);
    },
  );

  testWidgets('a tile asks first, and Cancel changes nothing', (tester) async {
    var changes = 0;
    await pumpControl(
      tester,
      read: () async => LauncherIdentity.glitch,
      select: (identity) async {
        changes++;
        return identity;
      },
      runningMode: ConnectionMode.vpn,
    );

    await tester.tap(find.text(labels.weather));
    await tester.pumpAndSettle();
    expect(
      find.text(labels.confirm.title(identity: 'Fast Weather')),
      findsOneWidget,
    );
    expect(find.text(warning(labels.confirm.body)), findsOneWidget);
    expect(changes, 0);

    await tester.tap(find.text(t.common.cancel));
    await tester.pumpAndSettle();
    expect(changes, 0);
    expect(find.text(labels.confirm.action), findsNothing);
  });

  testWidgets('the question names the proxy that stays on', (tester) async {
    await pumpControl(
      tester,
      read: () async => LauncherIdentity.glitch,
      select: (identity) async => identity,
      runningMode: ConnectionMode.proxy,
    );
    await tester.tap(find.text(labels.weather));
    await tester.pumpAndSettle();

    expect(find.text(warning(labels.confirm.proxyBody)), findsOneWidget);
    expect(find.text(labels.confirm.body), findsNothing);
  });

  for (final (phase, body) in [
    (ConnectionPhase.disconnected, labels.confirm.offBody),
    (ConnectionPhase.error, labels.confirm.offBody),
    (ConnectionPhase.connecting, labels.confirm.offBody),
    (ConnectionPhase.switching, labels.confirm.body),
  ]) {
    testWidgets('while ${phase.name} the question says «$body»', (
      tester,
    ) async {
      await pumpControl(
        tester,
        read: () async => LauncherIdentity.glitch,
        select: (identity) async => identity,
        phase: phase,
      );
      await tester.tap(find.text(labels.weather));
      await tester.pumpAndSettle();

      expect(find.text(warning(body)), findsOneWidget);
    });
  }

  testWidgets('the open question follows the session', (tester) async {
    final phase = StateProvider((_) => ConnectionPhase.connecting);
    await pumpControl(
      tester,
      read: () async => LauncherIdentity.glitch,
      select: (identity) async => identity,
      overrides: [
        connectionPhaseProvider.overrideWith((ref) => ref.watch(phase)),
      ],
    );
    await tester.tap(find.text(labels.weather));
    await tester.pumpAndSettle();
    expect(find.text(warning(labels.confirm.offBody)), findsOneWidget);

    final container = ProviderScope.containerOf(
      tester.element(find.byType(SettingsMimic)),
    );
    container.read(phase.notifier).state = ConnectionPhase.connected;
    await tester.pumpAndSettle();
    expect(find.text(warning(labels.confirm.body)), findsOneWidget);

    container.read(phase.notifier).state = ConnectionPhase.disconnected;
    await tester.pumpAndSettle();
    expect(find.text(warning(labels.confirm.offBody)), findsOneWidget);
  });

  testWidgets('only another disguise warns about the installed name', (
    tester,
  ) async {
    await pumpControl(
      tester,
      read: () async => LauncherIdentity.camera,
      select: (identity) async => identity,
    );
    await tester.tap(find.text(labels.weather));
    await tester.pumpAndSettle();
    expect(find.text(warning(labels.confirm.offBody)), findsOneWidget);
    await tester.tap(find.text(t.common.cancel));
    await tester.pumpAndSettle();
    await tester.tap(find.text(labels.glitch));
    await tester.pumpAndSettle();
    expect(find.text(labels.confirm.offBody), findsOneWidget);
  });

  testWidgets('the tile in use asks nothing', (tester) async {
    await pumpControl(
      tester,
      read: () async => LauncherIdentity.glitch,
      select: (identity) async => identity,
    );

    await tester.tap(find.text(labels.glitch).last);
    await tester.pumpAndSettle();

    expect(find.text(labels.confirm.action), findsNothing);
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
    expect(find.text(labels.description), findsOneWidget);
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

  group('a switch from the keyboard that fails', () {
    Future<Completer<LauncherIdentity>> switching(WidgetTester tester) async {
      final switched = Completer<LauncherIdentity>();
      await pumpControl(
        tester,
        read: () async => LauncherIdentity.glitch,
        select: (identity) => switched.future,
      );
      Focus.of(tester.element(find.text(labels.weather))).requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      await tester.tap(find.text(labels.confirm.action));
      await tester.pumpAndSettle();
      return switched;
    }

    bool focusedOn(WidgetTester tester, String label) =>
        Focus.of(tester.element(find.text(label))).hasPrimaryFocus;

    testWidgets('leaves the focus on Refresh', (tester) async {
      final switched = await switching(tester);

      switched.completeError(PlatformException(code: 'launcher_unavailable'));
      await tester.pumpAndSettle();

      expect(focusedOn(tester, t.common.refresh), isTrue);
    });

    testWidgets('leaves the focus where the person has moved it', (
      tester,
    ) async {
      final switched = await switching(tester);
      final elsewhere = FocusNode();
      addTearDown(elsewhere.dispose);
      FocusManager.instance.rootScope.requestFocus(elsewhere);
      elsewhere.attach(tester.element(find.text(labels.title)));
      await tester.pump();
      elsewhere.requestFocus();
      await tester.pump();

      switched.completeError(PlatformException(code: 'launcher_unavailable'));
      await tester.pumpAndSettle();

      expect(focusedOn(tester, t.common.refresh), isFalse);
    });
  });
}
