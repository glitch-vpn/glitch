// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:glitch/core/ui/glitch_surface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/core/theme/glitch_tokens.dart';
import 'package:glitch/core/ui/glitch_settings_group.dart';
import 'package:glitch/data/data_providers.dart' hide preferences;
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/repositories/repository_failure.dart';
import 'package:glitch/data/repositories/settings_repository.dart';
import 'package:glitch/data/vpn/autostart_permissions.dart';
import 'package:glitch/features/settings/application/autostart_row_found.dart';
import 'package:glitch/data/vpn/system_consents.dart';
import 'package:glitch/features/settings/presentation/autostart_block.dart';
import 'package:glitch/i18n/translations.g.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnBatteryState;

import '../../support/fake_system_consents.dart';
import '../../support/fixtures.dart';
import '../../support/pump_screen.dart';

final _labels = AppLocale.en.buildSync();

class _ToggleStore extends SettingsRepository {
  _ToggleStore(super.db, this._out);

  final StreamController<AppPreferences> _out;
  var startWithSystem = false;
  var connectOnLaunch = false;

  @override
  Future<Result<void, RepositoryFailure>> setStartWithSystem(
    bool enabled,
  ) async {
    startWithSystem = enabled;
    _out.add(
      preferences(startWithSystem: enabled, connectOnLaunch: connectOnLaunch),
    );
    return const Ok(null);
  }

  @override
  Future<Result<void, RepositoryFailure>> setConnectOnLaunch(
    bool enabled,
  ) async {
    connectOnLaunch = enabled;
    _out.add(
      preferences(startWithSystem: startWithSystem, connectOnLaunch: enabled),
    );
    return const Ok(null);
  }
}

/// The found fill held, so a golden and a test can read it without the fade.
class HeldAutostartFound extends AutostartRowFound {
  @override
  AutostartRowHighlight build() =>
      const AutostartRowHighlight(visible: true, animated: false);
}

void main() {
  setUpAll(loadAppFonts);

  Future<_ToggleStore> pumpBlock(
    WidgetTester tester, {
    bool start = false,
    bool launch = false,
    bool? vpn = true,
    VpnBatteryState? battery = VpnBatteryState.unrestricted,
    bool? notifications = true,
    XiaomiAutostart? xiaomi,
    bool holdFound = false,
    bool tallScroll = false,
    FakeSystemConsents? consents,
    Future<void> Function()? openXiaomi,
    Override? vpnRead,
    Override? batteryRead,
    Override? notificationRead,
    Override? xiaomiRead,
    List<Override> extra = const [],
  }) async {
    final db = AppDatabase.inMemory();
    final stream = StreamController<AppPreferences>();
    final store =
        _ToggleStore(db, stream)
          ..startWithSystem = start
          ..connectOnLaunch = launch;
    addTearDown(() async {
      await stream.close();
      await db.close();
    });
    stream.add(preferences(startWithSystem: start, connectOnLaunch: launch));
    final grants = consents ?? FakeSystemConsents();

    await pumpScreen(
      tester,
      tallScroll
          ? const SingleChildScrollView(
            child: Column(
              children: [
                SizedBox(height: 1200),
                AutostartBlock(),
                SizedBox(height: 1200),
              ],
            ),
          )
          : const Material(child: AutostartBlock()),
      settle: false,
      tickersEnabled: true,
      overrides: [
        settingsRepositoryProvider.overrideWithValue(store),
        preferencesProvider.overrideWith((ref) => stream.stream),
        systemConsentsProvider.overrideWithValue(grants),
        vpnRead ?? vpnConsentProvider.overrideWith((ref) async => vpn),
        batteryRead ??
            batteryStateProvider.overrideWith((ref) async => battery),
        notificationRead ??
            notificationPermissionProvider.overrideWith(
              (ref) async => notifications,
            ),
        xiaomiRead ??
            xiaomiAutostartProvider.overrideWith((ref) async => xiaomi),
        if (openXiaomi != null)
          openXiaomiAutostartProvider.overrideWith((ref) => openXiaomi),
        if (holdFound)
          autostartRowFoundProvider.overrideWith(HeldAutostartFound.new),
        ...extra,
      ],
    );
    await pumpFrames(tester);
    return store;
  }

  GlitchSettingsRow row(WidgetTester tester, String label) {
    return tester.widget<GlitchSettingsRow>(
      find
          .ancestor(
            of: find.text(label),
            matching: find.byType(GlitchSettingsRow),
          )
          .first,
    );
  }

  /// Continue on the disclosure the VPN access row opens.
  Future<void> continueDisclosure(WidgetTester tester) async {
    await tester.tap(find.text(_labels.common.kContinue));
    await pumpFrames(tester);
  }

  testWidgets('both switches off draws no permission', (tester) async {
    await pumpBlock(tester);

    expect(find.text(_labels.settings.connectOnLaunch), findsOneWidget);
    expect(find.text(_labels.settings.autostart.title), findsOneWidget);
    expect(find.text(_labels.settings.autostart.description), findsOneWidget);
    expect(row(tester, _labels.settings.connectOnLaunch).description, isNull);
    expect(find.text(_labels.settings.autostart.vpnAccess.title), findsNothing);
    expect(find.text(_labels.settings.autostart.xiaomiAutostart), findsNothing);
  });

  testWidgets(
    'VPN status warns beside Start automatically until granted or switched off',
    (tester) async {
      final consents = FakeSystemConsents();
      await pumpBlock(
        tester,
        start: true,
        consents: consents,
        notificationRead: notificationPermissionProvider.overrideWith(
          (ref) async => consents.allowed,
        ),
      );
      final status = _labels.notification.channel;
      final start = find.text(_labels.settings.autostart.title);
      final warning = tester.element(start).tokens.colors.warningFg;
      expect(row(tester, status).descriptionColor, warning);
      expect(row(tester, status).description, _labels.settings.autostart.off);
      await tester.tap(find.text(status));
      await pumpFrames(tester);
      expect(consents.channelsOpened, [NoticeChannel.vpnStatus]);
      await tester.tap(start);
      await pumpFrames(tester);
      expect(find.text(status), findsNothing);
      await tester.tap(start);
      await pumpFrames(tester);
      expect(find.text(status), findsOneWidget);
      consents.allowed = true;
      ProviderScope.containerOf(
        tester.element(start),
      ).invalidate(notificationPermissionProvider);
      await pumpFrames(tester);
      expect(find.text(status), findsNothing);
    },
  );

  testWidgets(
    'an unreadable notification permission also blocks automatic start',
    (tester) async {
      await pumpBlock(tester, start: true, notifications: null);
      expect(
        row(tester, _labels.notification.channel).description,
        _labels.settings.autostart.unreadable,
      );
    },
  );

  testWidgets('a tap stores the opposite of each switch', (tester) async {
    final store = await pumpBlock(tester);

    await tester.tap(find.text(_labels.settings.connectOnLaunch));
    await pumpFrames(tester);
    expect(store.connectOnLaunch, isTrue);

    await tester.tap(find.text(_labels.settings.autostart.title));
    await pumpFrames(tester);
    expect(store.startWithSystem, isTrue);
    expect(
      find.text(_labels.settings.autostart.vpnAccess.allowed),
      findsOneWidget,
    );
  });

  testWidgets('granted reads are facts and not targets', (tester) async {
    await pumpBlock(tester, start: true, xiaomi: XiaomiAutostart.on);
    final words = _labels.settings.autostart;

    for (final label in [words.vpnAccess.allowed]) {
      final drawn = tester.widgetList<GlitchSettingsRow>(
        find.ancestor(
          of: find.text(label),
          matching: find.byType(GlitchSettingsRow),
        ),
      );
      expect(drawn, isNotEmpty);
      for (final granted in drawn) {
        expect(granted.onTap, isNull);
        expect(granted.trail, isNull);
        expect(granted.descriptionColor, isNull);
      }
    }
  });

  testWidgets('a missing or unreadable row opens its grant', (tester) async {
    final consents = FakeSystemConsents();
    await pumpBlock(tester, start: true, vpn: false, consents: consents);
    final words = _labels.settings.autostart;
    final warning =
        tester.element(find.byType(AutostartBlock)).tokens.colors.warningFg;

    final drawn = row(tester, words.vpnAccess.notAllowed);
    expect(drawn.descriptionColor, warning);
    expect(drawn.trail, GlitchRowTrail.external);
    await tester.tap(find.text(words.vpnAccess.notAllowed));
    await pumpFrames(tester);
    await continueDisclosure(tester);

    expect(consents.vpnConsentsRequested, 1);
    expect(find.text(_labels.vpnConsent.alwaysOnElsewhere), findsNothing);
    expect(find.text(words.batteryUsage.title), findsNothing);
    expect(find.text(words.xiaomiAutostart), findsNothing);
  });

  testWidgets('a consent closed at once shows VPN settings', (tester) async {
    final consents = FakeSystemConsents(
      vpnConsentAnswer: VpnConsentAnswer.closedAtOnce,
    );
    await pumpBlock(tester, start: true, vpn: false, consents: consents);

    await tester.tap(
      find.text(_labels.settings.autostart.vpnAccess.notAllowed),
    );
    await pumpFrames(tester);
    await continueDisclosure(tester);

    expect(consents.vpnConsentsRequested, 1);
    expect(find.text(_labels.vpnConsent.alwaysOnElsewhere), findsOneWidget);
  });

  testWidgets('a stock Android draws no Autostart row', (tester) async {
    await pumpBlock(tester, start: true);

    expect(find.text(_labels.settings.autostart.xiaomiAutostart), findsNothing);
    expect(
      find.text(_labels.settings.autostart.vpnAccess.title),
      findsOneWidget,
    );
  });

  testWidgets('an unreadable permission still opens the grant', (tester) async {
    final consents = FakeSystemConsents();
    await pumpBlock(tester, start: true, vpn: null, consents: consents);

    expect(find.text(_labels.settings.autostart.unreadable), findsOneWidget);
    await tester.tap(find.text(_labels.settings.autostart.unreadable));
    await pumpFrames(tester);
    await continueDisclosure(tester);
    expect(consents.vpnConsentsRequested, 1);
  });

  testWidgets('the found fill is the accent and a tap clears it', (
    tester,
  ) async {
    final store = await pumpBlock(tester, holdFound: true);
    final colors = tester.element(find.byType(AutostartBlock)).tokens.colors;

    expect(
      row(tester, _labels.settings.autostart.title).spotlight,
      colors.accentBgBlue,
    );

    await tester.tap(find.text(_labels.settings.autostart.title));
    await pumpFrames(tester);

    expect(store.startWithSystem, isTrue);
    expect(
      ProviderScope.containerOf(
        tester.element(find.byType(AutostartBlock)),
      ).read(autostartRowFoundProvider).visible,
      isFalse,
    );
  });

  testWidgets('a failed read is unreadable and opens the grant', (
    tester,
  ) async {
    final consents = FakeSystemConsents();
    await pumpBlock(
      tester,
      start: true,
      consents: consents,
      vpnRead: vpnConsentProvider.overrideWith(
        (ref) => Future<bool?>.error(StateError('unread')),
      ),
    );

    expect(
      find.text(_labels.settings.autostart.vpnAccess.allowed),
      findsNothing,
    );
    expect(find.text(_labels.settings.autostart.unreadable), findsOneWidget);
    await tester.tap(find.text(_labels.settings.autostart.unreadable));
    await pumpFrames(tester);
    await continueDisclosure(tester);
    expect(consents.vpnConsentsRequested, 1);
  });

  testWidgets('a refresh that fails replaces a granted read', (tester) async {
    final step = NotifierProvider<_ReadStep, int>(_ReadStep.new);
    final consents = FakeSystemConsents();
    await pumpBlock(
      tester,
      start: true,
      consents: consents,
      vpnRead: vpnConsentProvider.overrideWith((ref) async {
        if (ref.watch(step) == 0) return true;
        throw StateError('unread');
      }),
    );
    expect(
      find.text(_labels.settings.autostart.vpnAccess.allowed),
      findsOneWidget,
    );

    final container = ProviderScope.containerOf(
      tester.element(find.byType(AutostartBlock)),
    );
    container.read(step.notifier).fail();
    await pumpFrames(tester);

    expect(
      find.text(_labels.settings.autostart.vpnAccess.allowed),
      findsNothing,
    );
    expect(find.text(_labels.settings.autostart.unreadable), findsOneWidget);
    await tester.tap(find.text(_labels.settings.autostart.unreadable));
    await pumpFrames(tester);
    await continueDisclosure(tester);
    expect(consents.vpnConsentsRequested, 1);
  });

  testWidgets('a refresh keeps the row that was already drawn', (tester) async {
    final step = NotifierProvider<_ReadStep, int>(_ReadStep.new);
    final pending = Completer<bool?>();
    addTearDown(() {
      if (!pending.isCompleted) pending.complete(true);
    });
    await pumpBlock(
      tester,
      start: true,
      vpnRead: vpnConsentProvider.overrideWith((ref) {
        if (ref.watch(step) == 0) return Future<bool?>.value(true);
        return pending.future;
      }),
    );
    expect(
      find.text(_labels.settings.autostart.vpnAccess.allowed),
      findsOneWidget,
    );

    final container = ProviderScope.containerOf(
      tester.element(find.byType(AutostartBlock)),
    );
    container.read(step.notifier).fail();
    await tester.pump();

    expect(
      find.text(_labels.settings.autostart.vpnAccess.allowed),
      findsOneWidget,
    );
    expect(find.text(_labels.settings.autostart.unreadable), findsNothing);
  });

  testWidgets('a failed read that runs again stays unreadable', (tester) async {
    final step = NotifierProvider<_ReadStep, int>(_ReadStep.new);
    final pending = Completer<bool?>();
    addTearDown(() {
      if (!pending.isCompleted) pending.complete(true);
    });
    await pumpBlock(
      tester,
      start: true,
      vpnRead: vpnConsentProvider.overrideWith((ref) {
        if (ref.watch(step) == 0) {
          return Future<bool?>.error(StateError('unread'));
        }
        return pending.future;
      }),
    );
    expect(find.text(_labels.settings.autostart.unreadable), findsOneWidget);

    final container = ProviderScope.containerOf(
      tester.element(find.byType(AutostartBlock)),
    );
    container.read(step.notifier).fail();
    await tester.pump();

    expect(find.text(_labels.settings.autostart.unreadable), findsOneWidget);
  });

  testWidgets('the first read draws no permission row yet', (tester) async {
    final pending = Completer<bool?>();
    addTearDown(() => pending.complete(null));
    await pumpBlock(
      tester,
      start: true,
      vpnRead: vpnConsentProvider.overrideWith((ref) => pending.future),
    );

    expect(find.text(_labels.settings.autostart.vpnAccess.title), findsNothing);
    expect(find.text(_labels.settings.autostart.unreadable), findsNothing);
  });

  testWidgets('a press shows the pressed rung over the found fill', (
    tester,
  ) async {
    await pumpBlock(tester, holdFound: true);
    final colors = tester.element(find.byType(AutostartBlock)).tokens.colors;
    final row =
        find
            .ancestor(
              of: find.text(_labels.settings.autostart.title),
              matching: find.byType(GlitchSettingsRow),
            )
            .first;
    final gesture = await tester.startGesture(tester.getCenter(row));
    try {
      await tester.pump();

      final surface = find.descendant(
        of: row,
        matching: find.byType(GlitchSurface),
      );
      final decoration =
          tester
                  .widget<AnimatedContainer>(
                    find
                        .descendant(
                          of: surface.first,
                          matching: find.byType(AnimatedContainer),
                        )
                        .first,
                  )
                  .decoration
              as BoxDecoration;
      expect(decoration.color, isNot(colors.accentBgBlue));
    } finally {
      await gesture.up();
    }
  });

  testWidgets('a scroll clears the found fill', (tester) async {
    await pumpBlock(tester, tallScroll: true);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(AutostartBlock)),
    );
    container.read(autostartRowFoundProvider.notifier).show();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(container.read(autostartRowFoundProvider).visible, isTrue);

    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(0, -400),
    );
    await tester.pump();
    expect(container.read(autostartRowFoundProvider).visible, isFalse);
  });
}

class _ReadStep extends Notifier<int> {
  @override
  int build() => 0;

  void fail() => state = 1;
}
