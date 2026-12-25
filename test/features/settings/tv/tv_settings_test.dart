// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/reduce_motion.dart';
import 'package:glitch/app/shell/shell_destination.dart';
import 'package:glitch/features/settings/application/standard_routing.dart'
    show StandardProjection, adsGeositeTag, dnsServersStored;
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/geo/geo_defaults.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/core/utils/documentation_addresses.dart';
import 'package:glitch/core/theme/glitch_colors.dart';
import 'package:glitch/core/ui/tv_more_below.dart';
import 'package:glitch/core/theme/glitch_tokens.dart';
import 'package:glitch/core/theme/theme_variant.dart';
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/data/repositories/settings_repository.dart';
import 'package:glitch/data/sources/dns_editor_text.dart';
import 'package:glitch/data/vpn/engine_support.dart'
    show EngineMode, tlsFingerprintChoices;
import 'package:glitch/core/ui/tv_lazy_list.dart' show tvLazyAnchorLabel;
import 'package:glitch/features/licences/data/component_licences.dart';
import 'package:glitch/features/settings/application/announcement_switches.dart';
import 'package:glitch/core/ui/tv_choice_level.dart';
import 'package:glitch/core/ui/glitch_toggle.dart';
import 'package:glitch/core/ui/tv_settings_rows.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../../../support/advanced_routing_host.dart' show routingGroupsOverride;
import '../../../support/licence_registry.dart';
import '../../../support/tv_held_arrow.dart';
import '../../../support/fake_transport.dart';
import '../../../support/fake_vpn_service.dart';
import '../../../support/fixtures.dart' as fixtures;
import '../../../support/geo_downloads.dart' show holdGeoFile;
import '../../../support/home_harness.dart' show inMemoryStore;
import '../../../support/provider_container.dart';
import '../../../support/results.dart';
import '../../../support/pump_screen.dart';
import '../../../support/tv_harness.dart';
import '../../../support/tv_settings_harness.dart';
import '../../../support/tv_split_tunneling_host.dart' show FakeInstalledApps;

// K35: the sections in the lead, a section's plain list in main, a choice opened
// in place, split tunnelling and the licences on screens under Settings, and
// Back one level at a time.

const _up = LogicalKeyboardKey.arrowUp;
const _down = LogicalKeyboardKey.arrowDown;
const _left = LogicalKeyboardKey.arrowLeft;
const _right = LogicalKeyboardKey.arrowRight;
const _select = LogicalKeyboardKey.select;

final _notices = AppLocale.en.translations;
final _t = _notices.settings;

String _section(String name) => 'tv section SettingsSection.$name';

/// Walks the lead from the section the D-pad stands on, the first when it
/// stands elsewhere, to [name].
Future<void> _toSection(WidgetTester tester, String name) async {
  const order = [
    'interface',
    'connection',
    'routing',
    'notifications',
    'about',
  ];
  final from = order.indexWhere(
    (section) => focusedSpot() == _section(section),
  );
  final steps = order.indexOf(name) - (from < 0 ? 0 : from);
  await pressKeys(tester, [
    for (var i = 0; i < steps.abs(); i++) steps > 0 ? _down : _up,
  ]);
  expect(focusedSpot(), _section(name));
}

const _server = 'vless://a3f1c2d4-0000-0000-0000-000000000000@nl.example:443';

GlitchRowToggle _hwidSwitch(WidgetTester tester) => tester.widget(
  find.descendant(
    of: find.widgetWithText(TvSettingsRow, _t.hwid.title),
    matching: find.byType(GlitchRowToggle),
  ),
);

/// Lets the writes the keys started land, outside the test's fake clock, and
/// reads what the store holds.
Future<AppPreferences> _stored(WidgetTester tester) async {
  final container = ProviderScope.containerOf(
    tester.element(find.byType(Navigator).first),
  );
  return (await tester.runAsync(() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return container.read(settingsRepositoryProvider).read();
  }))!;
}

/// The custom address the default group stores, once the writes have landed.
Future<String?> _storedDnsServers(WidgetTester tester) async {
  final container = ProviderScope.containerOf(
    tester.element(find.byType(Navigator).first),
  );
  return tester.runAsync<String?>(() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final groups = await container.read(ruleRepositoryProvider).loadGroups();
    return groups.first.group.dnsServers;
  });
}

/// The fills the element holding the D-pad paints this frame, as drawn: a fade
/// in progress shows as a colour between two of the ladder's.
Set<Color> _focusedFills(WidgetTester tester) {
  final element = FocusManager.instance.primaryFocus!.context! as Element;
  return {
    for (final box in tester.widgetList<DecoratedBox>(
      find.descendant(
        of: find.byElementPredicate((candidate) => candidate == element),
        matching: find.byType(DecoratedBox),
      ),
    ))
      if (box.decoration case BoxDecoration(:final Color color)) color,
  };
}

GlitchColors _colors(WidgetTester tester) =>
    tester.element(find.byType(Navigator).first).tokens.colors;

void main() {
  setUpAll(loadAppFonts);

  testWidgets('opens on the first section with its rows in main', (
    tester,
  ) async {
    await pumpTvSettings(tester);

    expect(focusedSpot(), _section('interface'));
    expect(find.text(_t.language.title), findsOneWidget);
    expect(find.text(_t.theme.title), findsOneWidget);
  });

  testWidgets('the sections, with Notifications, are walked by up and down', (
    tester,
  ) async {
    await pumpTvSettings(tester);

    await pressKeys(tester, [_down]);
    expect(focusedSpot(), _section('connection'));
    expect(find.text(_t.tlsFingerprint.title), findsOneWidget);

    await pressKeys(tester, [_down]);
    expect(focusedSpot(), _section('routing'));
    expect(find.text(_t.routing.adsPreset), findsOneWidget);

    await pressKeys(tester, [_down]);
    expect(focusedSpot(), _section('notifications'));
    expect(find.text(_notices.connectionInfo.provider), findsOneWidget);
    expect(find.text(_notices.notificationCentre.settings), findsOneWidget);

    await pressKeys(tester, [_down, _down]);
    expect(focusedSpot(), _section('about'), reason: 'the last one holds');
  });

  testWidgets(
    'Announcements opens the providers in place with the D-pad on All '
    'providers, and Back returns to its row',
    (tester) async {
      await pumpTvSettings(tester);
      await _toSection(tester, 'notifications');
      await openTvNoticeSettings(tester);
      await pressKeys(tester, [_down, _select]);

      expect(focusedSpot(), _notices.serverSelection.auto.allProviders);
      expect(find.text('Example VPN'), findsOneWidget);
      expect(find.text('SecureNet VPN'), findsOneWidget);

      await pressKeys(tester, [_select]);
      expect((await _stored(tester)).announcementsEnabled, isFalse);

      await pressBack(tester);
      expect(focusedSpot(), 'tv notification announcements');
    },
  );

  group('the providers level', () {
    Future<void> openLevel(
      WidgetTester tester, {
      List<Override> overrides = const [],
    }) async {
      await pumpTvSettings(tester, extraOverrides: overrides);
      await _toSection(tester, 'notifications');
      await openTvNoticeSettings(tester);
      await pressKeys(tester, [_down, _down, _select]);
      expect(focusedSpot(), _notices.serverSelection.auto.allProviders);
    }

    testWidgets('a long list keeps the focused row above the fade', (
      tester,
    ) async {
      await openLevel(
        tester,
        overrides: [
          announcementSwitchesProvider.overrideWithValue([
            for (var index = 0; index < 20; index++)
              AnnouncementSwitch(
                providerId: index + 1,
                providerName: 'Provider $index',
                enabled: true,
              ),
          ]),
        ],
      );

      await pressKeys(tester, [for (var step = 0; step < 14; step++) _down]);
      await pumpFrames(tester, frames: 12);

      expect(focusedSpot(), 'Provider 13');
      expectFocusAboveFade(tester);
    });

    testWidgets('with All providers off the D-pad skips the providers', (
      tester,
    ) async {
      await openLevel(
        tester,
        overrides: [
          announcementsSummaryProvider.overrideWithValue(
            const AnnouncementsSummary(on: 2, total: 2, allProviders: false),
          ),
        ],
      );

      await pressKeys(tester, [_down, _down]);

      expect(focusedSpot(), _notices.serverSelection.auto.allProviders);
    });
  });

  testWidgets('every row of every section is reached by arrows alone', (
    tester,
  ) async {
    await pumpTvSettings(tester);
    final rows = <String, List<String>>{};

    for (final (name, count) in [
      ('interface', 3),
      ('connection', 4),
      ('routing', 4),
      ('notifications', 2),
      ('about', 3),
    ]) {
      await _toSection(tester, name);
      await pressKeys(tester, [_right]);
      final seen = [focusedSpot()!];
      for (var step = 1; step < count + 2; step++) {
        await pressKeys(tester, [_down]);
        if (seen.last != focusedSpot()) seen.add(focusedSpot()!);
      }
      rows[name] = seen;
      await pressKeys(tester, [_left]);
      expect(focusedSpot(), _section(name));
    }

    expect(
      {for (final entry in rows.entries) entry.key: entry.value.length},
      {
        'interface': 4,
        'connection': 4,
        'routing': 4,
        'notifications': 2,
        'about': 3,
      },
    );
    expect(rows['notifications'], [
      _notices.connectionInfo.provider,
      _notices.notificationCentre.settings,
    ]);
    expect(rows['about'], [
      _t.about.update.check,
      _t.about.collectDiagnostics,
      _t.about.licences.title,
    ]);
  });

  testWidgets(
    'select on Reduce motion turns the look a weak device holds off and keeps '
    'the choice',
    (tester) async {
      await pumpTvSettings(
        tester,
        extraOverrides: [
          isWeakDeviceProvider.overrideWith((ref) async => true),
        ],
      );
      await pressKeys(tester, [_right, _down, _down, _down]);
      expect(focusedSpot(), _t.reduceMotion.title);

      await pressKeys(tester, [_select]);

      expect((await _stored(tester)).reduceMotion, isFalse);
    },
  );

  group('into the rows and out', () {
    testWidgets('right goes into the first row, left back to the section', (
      tester,
    ) async {
      await pumpTvSettings(tester);

      await pressKeys(tester, [_right]);
      expect(focusedSpot(), _t.language.title);

      await pressKeys(tester, [_down]);
      expect(focusedSpot(), _t.theme.title);
      await pressKeys(tester, [_down]);
      expect(focusedSpot(), _t.connectButton.title);
      await pressKeys(tester, [_down]);
      expect(focusedSpot(), _t.reduceMotion.title);
      await pressKeys(tester, [_down]);
      expect(
        focusedSpot(),
        _t.reduceMotion.title,
        reason: 'the last row holds',
      );

      await pressKeys(tester, [_left]);
      expect(focusedSpot(), _section('interface'));
    });

    testWidgets('left returns to the section the rows belong to', (
      tester,
    ) async {
      await pumpTvSettings(tester);
      await _toSection(tester, 'routing');

      await pressKeys(tester, [_right, _down, _left]);

      expect(focusedSpot(), _section('routing'));
    });

    testWidgets('up from the first row goes to the navigation', (tester) async {
      await pumpTvSettings(tester);
      await pressKeys(tester, [_right, _up]);

      expect(focusedSpot(), 'pill ShellDestination.settings');
    });

    testWidgets('up from the first section goes to the navigation', (
      tester,
    ) async {
      await pumpTvSettings(tester);
      await pressKeys(tester, [_up]);

      expect(focusedSpot(), 'pill ShellDestination.settings');
    });

    testWidgets('down and OK in the navigation enter the shown section', (
      tester,
    ) async {
      await pumpTvSettings(tester);
      await _toSection(tester, 'routing');
      await pressKeys(tester, [_right]);
      await pressBack(tester);
      await pressBack(tester);
      expect(focusedSpot(), 'pill ShellDestination.settings');

      await pressKeys(tester, [_down]);
      expect(focusedSpot(), _section('routing'));

      await pressKeys(tester, [_select]);
      expect(focusedSpot(), _t.routing.mode.title, reason: 'the mode row');
    });
  });

  group('Share HWID with providers', () {
    testWidgets('stands between Start automatically and TLS fingerprint', (
      tester,
    ) async {
      await pumpTvSettings(tester);
      await pressKeys(tester, [_down, _right, _down]);
      expect(focusedSpot(), _t.autostart.title);

      await pressKeys(tester, [_down]);
      expect(focusedSpot(), _t.hwid.title);

      await pressKeys(tester, [_down]);
      expect(focusedSpot(), _t.tlsFingerprint.title);

      await pressKeys(tester, [_up]);
      expect(focusedSpot(), _t.hwid.title);
    });

    testWidgets('OK turns it off in place, and the next subscription request '
        'carries no identifier', (tester) async {
      final db = inMemoryStore();
      final transport = FakeSubscriptionTransport([
        fetchResponse(200, body: _server),
      ]);
      await pumpTvSettings(
        tester,
        db: db,
        preferencesStream: SettingsRepository(db).watch(),
      );
      await pressKeys(tester, [_down, _right, _down, _down]);
      expect(_hwidSwitch(tester).value, isTrue);

      await pressKeys(tester, [_select]);

      expect((await _stored(tester)).shareHwid, isFalse);
      expect(_hwidSwitch(tester).value, isFalse);
      expect(focusedSpot(), _t.hwid.title);

      // The screen's own container waits for the session in the test's fake
      // time, which stands still under runAsync.
      await tester.runAsync(() async {
        final container = makeContainer(
          db,
          overrides: [
            vpnServiceProvider.overrideWithValue(FakeVpnService()),
            subscriptionTransportProvider.overrideWithValue(transport),
          ],
        );
        final created = valueOf(
          await container
              .read(subscriptionRepositoryProvider)
              .createSubscription('https://provider.example/sub'),
        );
        await container
            .read(subscriptionRefresherProvider)
            .refresh(created.providerId);
      });
      expect(transport.calls.single.hwid, isNull);
    });
  });

  group('Back', () {
    testWidgets('climbs from a row to the section, the navigation, Home', (
      tester,
    ) async {
      final chosen = <ShellDestination>[];
      await pumpTvSettings(tester, chosen: chosen.add);
      await pressKeys(tester, [_right, _down]);
      expect(focusedSpot(), _t.theme.title);

      await pressBack(tester);
      expect(focusedSpot(), _section('interface'));

      await pressBack(tester);
      expect(focusedSpot(), 'pill ShellDestination.settings');
      expect(chosen, isEmpty);

      await pressBack(tester);
      expect(chosen, [ShellDestination.home]);
    });
  });

  group('Interface', () {
    testWidgets('Language opens in place under the section name and Back '
        'returns to its row', (tester) async {
      await pumpTvSettings(tester);
      await pressKeys(tester, [_right, _select]);

      // The choice is the title and the section's name over the options, the
      // lead keeps the sections, and the current language holds the D-pad.
      expect(find.text(_t.language.title), findsOneWidget);
      expect(find.text(_t.interfaceSection), findsNWidgets(2));
      expect(find.text(_t.language.en), findsOneWidget);
      expect(focusedSpot(), _t.language.en);

      await pressKeys(tester, [_down]);
      expect(focusedSpot(), isNot(_t.language.en));

      await pressBack(tester);
      expect(focusedSpot(), _t.language.title);
      expect(find.text(_t.theme.title), findsOneWidget);
    });

    testWidgets('OK on another language stores it', (tester) async {
      await pumpTvSettings(tester);
      await pressKeys(tester, [_right, _select, _down]);
      final picked = focusedSpot();
      await pressKeys(tester, [_select]);

      expect(picked, _t.language.de);
      expect((await _stored(tester)).localeCode, 'de');
    });

    testWidgets('right on a row with a chevron acts as OK', (tester) async {
      await pumpTvSettings(tester);
      await pressKeys(tester, [_right, _right]);

      expect(focusedSpot(), _t.language.en);
    });

    testWidgets('left returns to the row, not to the lead', (tester) async {
      await pumpTvSettings(tester);
      await pressKeys(tester, [_right, _select, _down, _left]);

      expect(focusedSpot(), _t.language.title);
    });

    testWidgets('OK on the current language returns to the row', (
      tester,
    ) async {
      await pumpTvSettings(tester);
      await pressKeys(tester, [_right, _select, _select]);
      await pumpFrames(tester, frames: 3);

      expect(focusedSpot(), _t.language.title);
      expect(find.text(_t.language.de), findsNothing);
    });

    testWidgets('up from the first language goes nowhere', (tester) async {
      await pumpTvSettings(tester);
      await pressKeys(tester, [_right, _select]);
      // English is the second name of the list: up reaches Russian, and there
      // the D-pad stays.
      await pressKeys(tester, [_up, _up, _up]);

      expect(focusedSpot(), _t.language.ru);
      expect(find.text(_t.language.en), findsOneWidget);
    });

    testWidgets('App theme opens in place and a pick applies and returns', (
      tester,
    ) async {
      await pumpTvSettings(tester);
      await pressKeys(tester, [_right, _down, _select]);

      expect(focusedSpot(), _t.theme.dark);
      expect(find.text(_t.theme.lightNeutral), findsOneWidget);

      await pressKeys(tester, [_down, _select]);
      await pumpFrames(tester, frames: 3);

      expect(focusedSpot(), _t.theme.title);
      final stored = await _stored(tester);
      expect(stored.themeMode, AppThemeMode.light);
      expect(stored.lightPalette, LightPalette.neutral);
    });

    testWidgets(
      'Connect button names Power Comet and opens the looks in place',
      (tester) async {
        await pumpTvSettings(tester);
        await pressKeys(tester, [_right, _down, _down]);

        expect(focusedSpot(), _t.connectButton.title);
        expect(find.text(_t.connectButton.powerComet), findsOneWidget);

        await pressKeys(tester, [_select]);

        expect(focusedSpot(), _t.connectButton.powerComet);
        expect(find.text(_t.connectButton.glitchDog), findsOneWidget);
      },
    );

    testWidgets('a look passed with the D-pad changes nothing until OK', (
      tester,
    ) async {
      await pumpTvSettings(tester);
      await pressKeys(tester, [_right, _down, _down, _select, _up]);

      expect(focusedSpot(), _t.connectButton.glitchDog);
      expect((await _stored(tester)).connectLook, isNull);

      await pressKeys(tester, [_select]);
      await pumpFrames(tester, frames: 3);

      expect(focusedSpot(), _t.connectButton.title);
      expect((await _stored(tester)).connectLook, ConnectLookChoice.glitchDog);
    });

    testWidgets('Back from App theme leaves without writing', (tester) async {
      await pumpTvSettings(tester);
      await pressKeys(tester, [_right, _down, _select, _down]);
      await pressBack(tester);

      expect(focusedSpot(), _t.theme.title);
      expect((await _stored(tester)).themeMode, AppThemeMode.dark);
    });
  });

  // A golden shows the settled frame, so only these see a fade in progress.
  group('the focus fill', () {
    testWidgets('a row takes the fill at once, with no fade', (tester) async {
      await pumpTvSettings(tester);
      await _toSection(tester, 'routing');
      await pressKeys(tester, [_right, _down]);

      expect(focusedSpot(), _t.routing.adsPreset);
      expect(_focusedFills(tester), contains(_colors(tester).surface2));
    });

    testWidgets('a language takes the fill at once, with no fade', (
      tester,
    ) async {
      await pumpTvSettings(tester);
      await pressKeys(tester, [_right, _select, _down]);

      expect(_focusedFills(tester), contains(_colors(tester).surface2));
    });

    testWidgets('a resolver takes the fill at once, with no fade', (
      tester,
    ) async {
      await pumpTvSettings(tester);
      await _toSection(tester, 'routing');
      await pressKeys(tester, [_right, _down, _down, _down, _select, _down]);

      expect(focusedSpot(), 'Cloudflare');
      expect(_focusedFills(tester), contains(_colors(tester).surface2));
    });
  });

  group('Connection', () {
    Future<void> openFingerprint(WidgetTester tester) async {
      await _toSection(tester, 'connection');
      await pressKeys(tester, [_right, _down, _down, _down, _select]);
    }

    testWidgets('the row shows the value in force', (tester) async {
      await pumpTvSettings(tester, tlsFingerprint: 'firefox');
      await _toSection(tester, 'connection');
      await pressKeys(tester, [_right, _down, _down, _down]);

      expect(focusedSpot(), _t.tlsFingerprint.title);
      expect(find.text('firefox'), findsOneWidget);
    });

    testWidgets('with none chosen the row says From the server', (
      tester,
    ) async {
      await pumpTvSettings(tester);
      await _toSection(tester, 'connection');

      expect(find.text(_t.tlsFingerprint.fromServer), findsOneWidget);
      expect(find.text(_notices.proxy.mode.title), findsNothing);
    });

    testWidgets('OK opens the names with the current one focused', (
      tester,
    ) async {
      await pumpTvSettings(tester, tlsFingerprint: 'firefox');
      await openFingerprint(tester);

      expect(find.text(_t.tlsFingerprint.fromServer), findsOneWidget);
      expect(focusedSpot(), 'firefox');
    });

    testWidgets('with none chosen the names open on From the server', (
      tester,
    ) async {
      await pumpTvSettings(tester);
      await openFingerprint(tester);

      expect(focusedSpot(), _t.tlsFingerprint.fromServer);
    });

    testWidgets('OK on a name writes it and returns to the row', (
      tester,
    ) async {
      await pumpTvSettings(tester);
      await openFingerprint(tester);
      await pressKeys(tester, [_down, _select]);
      await pumpFrames(tester, frames: 3);

      expect(focusedSpot(), _t.tlsFingerprint.title);
      expect((await _stored(tester)).tlsFingerprint, isNotNull);
    });

    testWidgets('a name reached near the foot stands above the fade', (
      tester,
    ) async {
      await pumpTvSettings(tester);
      await openFingerprint(tester);
      final names = tlsFingerprintChoices(EngineMode.auto);
      await downTo(tester, names[names.length - 2]);
      await settleTv(tester);

      expectFocusAboveFade(tester);
    });

    testWidgets('Back leaves without writing', (tester) async {
      await pumpTvSettings(tester);
      await openFingerprint(tester);
      await pressKeys(tester, [_down]);
      await pressBack(tester);

      expect(focusedSpot(), _t.tlsFingerprint.title);
      expect((await _stored(tester)).tlsFingerprint, isNull);
    });
  });

  group('Routing', () {
    testWidgets('the mode row opens in place and a pick applies and returns', (
      tester,
    ) async {
      await pumpTvSettings(tester);
      await _toSection(tester, 'routing');
      await pressKeys(tester, [_right, _select]);

      expect(focusedSpot(), _t.routing.mode.proxy);
      expect(find.text(_t.routing.mode.direct), findsOneWidget);
      expect(find.text(_t.routing.title), findsNWidgets(2));

      await pressKeys(tester, [_down, _select]);
      await pumpFrames(tester, frames: 3);

      expect(focusedSpot(), _t.routing.mode.title);
      expect(find.text(_t.routing.mode.direct), findsNothing);
      expect((await _stored(tester)).catchAll, CatchAll.directAll);
    });

    testWidgets('left on the mode choice returns to the row unchanged', (
      tester,
    ) async {
      await pumpTvSettings(tester);
      await _toSection(tester, 'routing');
      await pressKeys(tester, [_right, _right, _down, _left]);

      expect(focusedSpot(), _t.routing.mode.title);
      expect((await _stored(tester)).catchAll, CatchAll.proxyAll);
    });

    testWidgets('the mode row is named and Split tunneling counts its apps', (
      tester,
    ) async {
      await pumpTvSettings(tester);
      await _toSection(tester, 'routing');

      expect(find.text(_t.routing.mode.title), findsOneWidget);
      expect(find.text(_t.routing.appCount(n: 2)), findsOneWidget);
    });

    testWidgets('the rows are walked in order', (tester) async {
      await pumpTvSettings(tester);
      await _toSection(tester, 'routing');
      await pressKeys(tester, [_right]);
      expect(focusedSpot(), _t.routing.mode.title, reason: 'the mode row');

      await pressKeys(tester, [_down]);
      expect(focusedSpot(), _t.routing.adsPreset);
      await pressKeys(tester, [_down]);
      expect(focusedSpot(), _t.routing.splitTunneling);
      await pressKeys(tester, [_down]);
      expect(focusedSpot(), _t.routing.dnsServer.title);
    });

    testWidgets('OK on Split tunneling opens its screen under Settings', (
      tester,
    ) async {
      await pumpTvSettings(
        tester,
        extraOverrides: [
          installedAppsSourceProvider.overrideWithValue(FakeInstalledApps()),
        ],
      );
      await _toSection(tester, 'routing');
      await pressKeys(tester, [_right, _down, _down, _select]);

      expect(find.text(_t.routing.splitTunneling), findsOneWidget);
      expect(find.text(_t.routing.chooseApps.toUpperCase()), findsOneWidget);

      await pressBack(tester);
      expect(focusedSpot(), _t.routing.splitTunneling);
    });

    testWidgets('the DNS server opens in place on the choice in force', (
      tester,
    ) async {
      await pumpTvSettings(tester);
      await _toSection(tester, 'routing');
      await pressKeys(tester, [_right, _down, _down, _down, _select]);

      expect(focusedSpot(), _t.routing.dnsServer.automatic);

      // Provider sets no DNS here, so the D-pad passes it.
      await pressKeys(tester, [_down]);
      expect(focusedSpot(), 'Cloudflare');
      expect(find.text(_t.routing.dnsServer.custom), findsOneWidget);

      await pressBack(tester);
      expect(focusedSpot(), _t.routing.dnsServer.title);
    });

    testWidgets('Provider\'s DNS under Auto across providers reads Automatic, '
        'and its level says why', (tester) async {
      final projection = tvRoutingProjectionWith(
        providerDnsServers: '["https://dns.example.com/dns-query"]',
      );
      await pumpTvSettings(
        tester,
        preferencesStream: Stream.value(
          fixtures.preferences(
            standardDns: StandardDns.provider,
            selection: const SelectedAllProviders(),
          ),
        ),
        routingProjection: () => Stream.value(projection),
        extraOverrides: [routingGroupsOverride(projection.providers)],
      );
      await _toSection(tester, 'routing');
      await pressKeys(tester, [_right, _down, _down, _down]);
      final dns = _t.routing.dnsServer;
      expect(find.text(dns.automatic), findsOneWidget);
      expect(find.text(dns.provider), findsNothing);

      await pressKeys(tester, [_select]);
      expect(focusedSpot(), dns.provider);
      expect(find.text(dns.outOfForce.everyProviderAuto), findsOneWidget);
      expect(find.text(dns.outOfForce.instead), findsOneWidget);
    });

    group('Custom', () {
      final labels = AppLocale.en.translations;

      Future<void> openCustom(WidgetTester tester) async {
        await pumpTvSettings(tester);
        await _toSection(tester, 'routing');
        await pressKeys(tester, [_right, _down, _down, _down, _select]);
        await downTo(tester, _t.routing.dnsServer.custom);
        await pressKeys(tester, [_select]);
      }

      testWidgets('is the last row, and OK opens the overlay on the keyboard '
          'with the formats line', (tester) async {
        await underAndroid(() async {
          await openCustom(tester);

          expect(tester.testTextInput.hasAnyClients, isTrue);
          expect(find.text(_t.dns.serverFormats), findsOneWidget);
          expect(find.text(labels.common.save), findsNothing);
        });
      });

      testWidgets('an address that does not read stays open with its message', (
        tester,
      ) async {
        await underAndroid(() async {
          await openCustom(tester);
          await typeOnKeyboard(tester, 'https//dns.google/dns-query');

          await pressKeyboardDone(tester);

          expect(find.text(_t.routing.invalid.dnsServer), findsOneWidget);
          expect(tester.testTextInput.hasAnyClients, isTrue);
        });
      });

      testWidgets(
        'an address that reads is stored, chosen as Custom, and returns to the DNS '
        'server row',
        (tester) async {
          await underAndroid(() async {
            await openCustom(tester);
            await typeOnKeyboard(tester, '1.1.1.1');

            await pressKeyboardDone(tester);
            await pumpFrames(tester, frames: 5);

            expect(focusedSpot(), _t.routing.dnsServer.title);
            final container = ProviderScope.containerOf(
              tester.element(find.byType(Navigator).first),
            );
            expect((await _stored(tester)).standardDns, StandardDns.custom);
            final groups =
                await container.read(ruleRepositoryProvider).loadGroups();
            expect(dnsResolvers(groups.first.group.dnsServers), ['1.1.1.1']);
          });
        },
      );

      testWidgets('an emptied address saved clears the stored one and its '
          'second line, and keeps the choice', (tester) async {
        await underAndroid(() async {
          // The projection is a stand-in for the store, so the test moves it
          // with each write it checks in the store.
          final projection = StreamController<StandardProjection>();
          addTearDown(projection.close);
          projection.add(tvRoutingProjectionWith());
          await pumpTvSettings(
            tester,
            routingProjection: () => projection.stream,
          );
          await _toSection(tester, 'routing');
          await pressKeys(tester, [_right, _down, _down, _down, _select]);
          await downTo(tester, _t.routing.dnsServer.custom);
          await pressKeys(tester, [_select]);
          await typeOnKeyboard(tester, '1.1.1.1');
          await pressKeyboardDone(tester);
          await pumpFrames(tester, frames: 5);
          expect(dnsResolvers(await _storedDnsServers(tester)), ['1.1.1.1']);
          projection.add(
            tvRoutingProjectionWith(
              customDnsServers: dnsServersStored('1.1.1.1'),
            ),
          );

          await pressKeys(tester, [_select]);
          await downTo(tester, _t.routing.dnsServer.custom);
          await pumpFrames(tester, frames: 5);
          expect(find.text('1.1.1.1'), findsNWidgets(2));
          await pressKeys(tester, [_select]);
          await typeOnKeyboard(tester, '');
          await pressKeyboardDone(tester);
          await pumpFrames(tester, frames: 5);
          projection.add(tvRoutingProjectionWith());
          await pumpFrames(tester, frames: 5);

          expect(dnsResolvers(await _storedDnsServers(tester)), isEmpty);
          // Only the Cloudflare preset's hint is left; Custom has no line.
          expect(find.text('1.1.1.1'), findsOneWidget);
          expect((await _stored(tester)).standardDns, StandardDns.custom);
          expect(focusedSpot(), _t.routing.dnsServer.custom);
        });
      });

      testWidgets('two Backs close it without choosing', (tester) async {
        await underAndroid(() async {
          await openCustom(tester);
          await typeOnKeyboard(tester, '1.1.1.1');

          await pressBack(tester);
          expect(focusedSpot(), labels.common.save);
          await pressBack(tester);

          expect(focusedSpot(), _t.routing.dnsServer.custom);
          expect(await _storedDnsServers(tester), isNull);
        });
      });
    });

    testWidgets('OK on a resolver applies it and returns to the row', (
      tester,
    ) async {
      await pumpTvSettings(tester);
      await _toSection(tester, 'routing');
      await pressKeys(tester, [_right, _down, _down, _down, _select]);

      await pressKeys(tester, [_down, _select]);
      await pumpFrames(tester, frames: 3);

      expect(focusedSpot(), _t.routing.dnsServer.title);
    });

    testWidgets('two quick OKs on a resolver leave the page under it', (
      tester,
    ) async {
      await pumpTvSettings(tester);
      await _toSection(tester, 'routing');
      await pressKeys(tester, [_right, _down, _down, _down, _select]);
      await pressKeys(tester, [_down]);

      await tester.sendKeyEvent(_select);
      await tester.sendKeyEvent(_select);
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 200)),
      );
      await pumpFrames(tester, frames: 5);

      expect(find.text(_t.routing.dnsServer.title), findsOneWidget);
      expect(focusedSpot(), _t.routing.dnsServer.title);
    });
  });

  group('The Reconnect toast', () {
    const toastAction = 'toast action';

    Future<List<String>> pumpWithSession(WidgetTester tester) async {
      final reconnects = <String>[];
      final db = inMemoryStore();
      await holdGeoFile(db, builtInGeosite.url, GeoTagKind.site, [
        adsGeositeTag,
      ]);
      await pumpTvSettings(
        tester,
        db: db,
        sessionUp: true,
        reconnect: () async {
          reconnects.add('reconnect');
          return const Ok(null);
        },
      );
      await _toSection(tester, 'routing');
      await pressKeys(tester, [_right]);
      return reconnects;
    }

    testWidgets('the ads switch raises it with the D-pad on Reconnect', (
      tester,
    ) async {
      await pumpWithSession(tester);
      await pressKeys(tester, [_down, _select]);
      await pumpFrames(tester, frames: 3);

      expect(find.text(_t.routing.appliesOnNextConnection), findsOneWidget);
      expect(find.text(_t.routing.reconnect), findsOneWidget);
      expect(focusedSpot(), toastAction);

      await pressKeys(tester, [_down, _left, _up]);
      expect(focusedSpot(), toastAction);
    });

    testWidgets('OK reconnects and the D-pad is back on the ads row', (
      tester,
    ) async {
      final reconnects = await pumpWithSession(tester);
      await pressKeys(tester, [_down, _select]);
      await pumpFrames(tester, frames: 3);

      await pressKeys(tester, [_select]);

      expect(reconnects, ['reconnect']);
      expect(find.text(_t.routing.reconnect), findsNothing);
      expect(focusedSpot(), _t.routing.adsPreset);
    });

    testWidgets('Back closes it with no reconnect, and the mode row has the '
        'D-pad again', (tester) async {
      final reconnects = await pumpWithSession(tester);
      await pressKeys(tester, [_right, _down, _select]);
      await pumpFrames(tester, frames: 3);
      expect(focusedSpot(), toastAction);

      await pressBack(tester);

      expect(find.text(_t.routing.reconnect), findsNothing);
      expect(reconnects, isEmpty);
      expect(focusedSpot(), _t.routing.mode.title);
      expect(find.text(_t.routing.mode.title), findsOneWidget);
    });

    testWidgets('a resolver raises it over the list the level returned to', (
      tester,
    ) async {
      final reconnects = await pumpWithSession(tester);
      await pressKeys(tester, [_down, _down, _down, _select, _down, _select]);
      await pumpFrames(tester, frames: 8);

      expect(find.text(_t.routing.reconnect), findsOneWidget);
      expect(focusedSpot(), toastAction);

      await pressBack(tester);

      expect(reconnects, isEmpty);
      expect(focusedSpot(), _t.routing.dnsServer.title);
    });

    testWidgets('a typed address raises it over the list, after the overlay '
        'and the level have gone', (tester) async {
      await underAndroid(() async {
        final reconnects = await pumpWithSession(tester);
        await pressKeys(tester, [_down, _down, _down, _select]);
        await downTo(tester, _t.routing.dnsServer.custom);
        await pressKeys(tester, [_select]);
        await typeOnKeyboard(tester, '1.1.1.1');

        await tester.testTextInput.receiveAction(TextInputAction.done);
        for (var frame = 0; frame < 30; frame++) {
          await tester.pump(const Duration(milliseconds: 16));
          expect(
            find.text(_t.routing.reconnect).evaluate().isNotEmpty &&
                tester.testTextInput.hasAnyClients,
            isFalse,
            reason: 'the toast stood over the typing overlay',
          );
        }

        expect(find.text(_t.routing.reconnect), findsOneWidget);
        expect(find.byType(TvChoiceLevel), findsNothing);
        expect(tester.testTextInput.hasAnyClients, isFalse);
        expect(focusedSpot(), toastAction);

        await pressBack(tester);

        expect(reconnects, isEmpty);
        expect(focusedSpot(), _t.routing.dnsServer.title);
      });
    });

    testWidgets('the DNS server already in force writes nothing and raises '
        'nothing', (tester) async {
      await pumpWithSession(tester);
      await pressKeys(tester, [_down, _down, _down, _select]);
      expect(focusedSpot(), _t.routing.dnsServer.automatic);

      await pressKeys(tester, [_select]);
      await pumpFrames(tester, frames: 8);

      expect(find.text(_t.routing.reconnect), findsNothing);
      expect(focusedSpot(), _t.routing.dnsServer.title);
    });

    testWidgets('a second change replaces the toast', (tester) async {
      await pumpWithSession(tester);
      await pressKeys(tester, [_right, _down, _select]);
      await pressBack(tester);
      await pressKeys(tester, [_down, _select]);
      await pumpFrames(tester, frames: 3);

      expect(find.text(_t.routing.reconnect), findsOneWidget);
      expect(focusedSpot(), toastAction);
    });

    testWidgets('with no session up nothing is raised', (tester) async {
      await pumpTvSettings(tester);
      await _toSection(tester, 'routing');
      await pressKeys(tester, [_right, _down, _select]);
      await pumpFrames(tester, frames: 3);

      expect(find.text(_t.routing.reconnect), findsNothing);
      expect(focusedSpot(), _t.routing.adsPreset);
    });
  });

  group('About', () {
    testWidgets('the versions are no stops and carry no copy button', (
      tester,
    ) async {
      await pumpTvSettings(tester);
      await _toSection(tester, 'about');
      await pressKeys(tester, [_right]);

      expect(find.text(tvVersions.core!), findsOneWidget);
      expect(
        find.byTooltip(AppLocale.en.translations.accessibility.copy),
        findsNothing,
      );
      expect(focusedSpot(), _t.about.update.check);
      final group = DocumentationAddresses.communityGroupShown;
      expect(find.text(group), findsOneWidget);
      expect(
        tester.getTopLeft(find.text(group)).dy,
        greaterThan(tester.getTopLeft(find.text(tvVersions.core!)).dy),
      );
      expect(
        tester.getTopLeft(find.text(group)).dy,
        lessThan(tester.getTopLeft(find.text(_t.about.collectDiagnostics)).dy),
      );

      await pressKeys(tester, [_down]);
      expect(focusedSpot(), _t.about.collectDiagnostics);

      await pressKeys(tester, [_down]);
      expect(focusedSpot(), _t.about.licences.title);
    });

    testWidgets('the licences list fades into the page where it goes on', (
      tester,
    ) async {
      await pumpTvSettings(tester);
      await _toSection(tester, 'about');
      await pressKeys(tester, [_right, _down, _down, _select]);
      await pumpFrames(tester, frames: 3);

      expect(find.byType(TvMoreBelow), findsOneWidget);
      final fade = tester.widget<DecoratedBox>(
        find.descendant(
          of: find.byType(TvMoreBelow),
          matching: find.byType(DecoratedBox),
        ),
      );
      expect((fade.decoration as BoxDecoration).gradient, isNotNull);
    });

    testWidgets('down in the lazy licences list passes through every row', (
      tester,
    ) async {
      await pumpTvSettings(tester);
      await _toSection(tester, 'about');
      await pressKeys(tester, [_right, _down, _down, _select]);
      await pumpFrames(tester, frames: 3);

      final catalogue = await readFilledLicenceCatalogue(
        tester,
        windows: false,
      );
      // The screen opens on the first row.
      final expected =
          [
            for (final group in LicenceGroup.values)
              for (final item in catalogue.groups[group]!) item.name,
          ].skip(1).toList();

      final walked = <String?>[];
      for (var step = 0; step < expected.length; step++) {
        await pressKeys(tester, [_down]);
        walked.add(focusedSpot());
      }

      expect(walked, expected);
    });

    for (final perFrame in <int?>[null, 1, 3, 10, 40]) {
      testWidgets('a held arrow walks the licences row by row and ends in view '
          '(${perFrame ?? 'no'} repeats per frame)', (tester) async {
        await pumpTvSettings(tester);
        await _toSection(tester, 'about');
        await pressKeys(tester, [_right, _down, _down, _select]);
        await pumpFrames(tester, frames: 3);

        final catalogue = await readFilledLicenceCatalogue(
          tester,
          windows: false,
        );
        final names = [
          for (final group in LicenceGroup.values)
            for (final item in catalogue.groups[group]!) item.name,
        ];
        expect(names.length, greaterThan(40));
        bool inList(String? spot) =>
            names.contains(spot) || spot == tvLazyAnchorLabel;

        final down = await holdArrow(
          tester,
          _down,
          30,
          spot: focusedSpot,
          perFrame: perFrame,
        );
        expect(down.where((spot) => !inList(spot)), isEmpty, reason: '$down');
        expect(focusedSpot(), names[31]);
        expectFocusInView(tester);

        final up = await holdArrow(
          tester,
          _up,
          20,
          spot: focusedSpot,
          perFrame: perFrame,
        );
        expect(up.where((spot) => !inList(spot)), isEmpty, reason: '$up');
        expect(focusedSpot(), names[10]);
        expectFocusInView(tester);

        await holdArrow(
          tester,
          _down,
          names.length + 20,
          spot: focusedSpot,
          perFrame: perFrame,
        );
        expect(focusedSpot(), names.last);
        expectFocusInView(tester);
      });
    }

    testWidgets('the licences open as a screen and Back walks up through two', (
      tester,
    ) async {
      await pumpTvSettings(tester);
      await _toSection(tester, 'about');
      await pressKeys(tester, [_right, _down, _down, _select]);
      await pumpFrames(tester, frames: 3);

      // The note writes the source's address out: a television has no browser.
      expect(find.text(_t.about.licences.note), findsOneWidget);
      expect(find.text('github.com/glitch-vpn/glitch'), findsOneWidget);
      expect(find.text(_t.about.licences.sourceCode), findsNothing);

      // OK on a row opens its text under the list.
      await pressKeys(tester, [_down]);
      final row = focusedSpot();
      expect(row, isNotNull);
      await pressKeys(tester, [_select]);
      await pumpFrames(tester, frames: 3);
      expect(find.text(row!), findsWidgets, reason: 'the title of the text');

      expect(find.text(_t.about.licences.backLabel), findsOneWidget);

      await pressBack(tester);
      expect(focusedSpot(), row, reason: 'the list returns to its row');

      await pressBack(tester);
      expect(focusedSpot(), _t.about.licences.title);
    });
  });
}
