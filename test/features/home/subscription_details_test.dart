// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' show ProviderScope;
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/ui/app_icons.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/ui/select_server_button.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/sources/incoming_link.dart';
import 'package:glitch/features/home/application/home_notifier.dart';
import 'package:glitch/features/home/application/subscription_details.dart';
import 'package:glitch/features/home/presentation/subscription_details_body.dart';
import 'package:glitch/features/home/presentation/tv/tv_subscription_details.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../../support/copy_button.dart';
import '../../support/fake_vpn_service.dart';
import '../../support/fixtures.dart';
import '../../support/home_harness.dart';
import '../../support/pump_screen.dart';

final _labels = AppLocale.en.translations;
final _words = _labels.subscriptionDetails;
const _icons = AppIcons();

const _providerId = 42;
const _address = 'https://spellbox.io/sub/8f3ac91e2b7dasdpja';
const _masked = 'https://spellbox.io/********';
const _routing = 'https://spellbox.io/routing/default.json';
const _geoip = 'https://cdn.spellbox.io/geo/geoip.dat';
const _geosite = 'https://cdn.spellbox.io/geo/geosite.dat';

void main() {
  setUpAll(loadAppFonts);

  late AppDatabase db;
  late String? clipboard;

  setUp(() {
    clipboard = null;
    captureSecretClipboard((text) => clipboard = text);
  });

  /// A subscription of provider 42 in the store, which the writes go to, with
  /// the groups and projections the screen reads handed over as plain streams.
  Future<List<Override>> overrides({
    String? fingerprint,
    DateTime? lastSuccessAt,
    RefreshInterval interval = RefreshInterval.auto,
    bool withProfile = true,
    int? port,
    int? duplicate,
  }) async {
    db = inMemoryStore();
    await db
        .into(db.providers)
        .insert(
          ProvidersCompanion.insert(
            id: const Value(_providerId),
            name: 'Spellbox VPN',
            kind: ProviderKind.subscription,
            fingerprint: Value(fingerprint),
          ),
        );
    await db
        .into(db.subscriptions)
        .insert(
          SubscriptionsCompanion.insert(
            providerId: const Value(_providerId),
            url: _address,
          ),
        );
    final servers = [
      savedServer(1, 'Amsterdam 1').copyWith(providerId: _providerId),
      savedServer(2, 'Amsterdam 2').copyWith(providerId: _providerId),
      savedServer(3, 'Retired', providerId: _providerId, pendingRemoval: true),
    ];
    return [
      ...homeOverrides(
        vpn: FakeVpnService(),
        db: db,
        groups: [
          if (duplicate != null)
            ProviderWithServers(
              provider: subscriptionProvider(duplicate, 'Original'),
              servers: [savedServer(4, 'Original', providerId: duplicate)],
            ),
          ProviderWithServers(
            provider: subscriptionProvider(
              _providerId,
              'Spellbox VPN',
            ).copyWith(fingerprint: Value(fingerprint)),
            servers: servers,
          ),
        ],
        subscriptions: {
          if (duplicate != null)
            duplicate: subscriptionWithProvider(
              providerId: duplicate,
              providerName: 'Original',
              subscriptionHost: 'spellbox.io',
              state: SubscriptionState.rejected,
            ),
          _providerId: subscriptionWithProvider(
            providerId: _providerId,
            providerName: 'Spellbox VPN',
            subscriptionHost: 'spellbox.io',
            subscriptionPort: port,
            lastSuccessAt: lastSuccessAt,
            refreshInterval: interval,
            autoroutingUrl: withProfile ? _routing : null,
          ),
        },
      ),
      ruleGroupsProvider.overrideWith(
        (ref) => Stream.value([
          if (withProfile)
            ruleGroupWithRules(
              provider: true,
              geoipUrl: _geoip,
              geositeUrl: _geosite,
              dnsServers: '["tls://dns.spellbox.io"]',
              dnsDirectServers: '["1.1.1.1","77.88.8.8"]',
            ),
        ]),
      ),
      homeControllerProvider.overrideWith(CountingRefresh.new),
    ];
  }

  Future<void> pumpBody(
    WidgetTester tester,
    List<Override> overrides, {
    bool showServers = true,
  }) => pumpHome(
    tester,
    overrides: overrides,
    root: SingleChildScrollView(
      child: SubscriptionDetailsBody(
        providerId: _providerId,
        showServers: showServers,
      ),
    ),
    size: const Size(390, 1600),
  );

  group('a subscription\'s details', () {
    testWidgets('draw five sections with what the subscription carries', (
      tester,
    ) async {
      await pumpBody(
        tester,
        await overrides(lastSuccessAt: DateTime(2026, 8, 26, 9, 12)),
      );

      for (final title in [
        _words.section.subscription,
        _words.section.updates,
        _words.section.routingProfile,
        _labels.settings.routing.dns.title,
        _words.section.connection,
      ]) {
        expect(find.text(title.toUpperCase()), findsOneWidget, reason: title);
      }
      expect(find.text(_masked), findsOneWidget);
      expect(find.text('09:12 26.08.2026'), findsOneWidget);
      expect(find.text(_labels.addConfig.facts.servers), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
      expect(find.text(_routing), findsOneWidget);
      expect(find.text(_geoip), findsOneWidget);
      expect(find.text(_geosite), findsOneWidget);
      expect(find.text('tls://dns.spellbox.io'), findsOneWidget);
      expect(find.text('1.1.1.1, 77.88.8.8'), findsOneWidget);
      expect(find.text(_words.row.interval), findsOneWidget);
      expect(find.text(_words.fromSettings), findsOneWidget);
    });

    testWidgets('mask an address with a port the way the link confirmation '
        'does', (tester) async {
      await pumpBody(tester, await overrides(port: 18765));

      final confirmation =
          (incomingLinkFrom(
                    'glitch://import/https://spellbox.io:18765/sub/token',
                  )
                  as IncomingSubscription)
              .maskedAddress;
      expect(confirmation, 'https://spellbox.io:18765/********');
      expect(find.text(confirmation), findsOneWidget);
    });

    testWidgets('leave out the Servers row under the add stepper', (
      tester,
    ) async {
      await pumpBody(tester, await overrides(), showServers: false);

      expect(find.text(_labels.addConfig.facts.servers), findsNothing);
      expect(find.text(_masked), findsOneWidget);
    });

    testWidgets('mark a fact the last response did not carry', (tester) async {
      await pumpBody(tester, await overrides(withProfile: false));

      expect(find.text(SubscriptionDetailsBody.absent), findsWidgets);
      expect(find.text(_routing), findsNothing);
    });

    testWidgets('keep the address masked until it is revealed, then hide it '
        'again', (tester) async {
      await pumpBody(tester, await overrides());
      expect(find.text(_address), findsNothing);

      await tester.tap(findIconButton(_labels.accessibility.showAddress));
      await pumpFrames(tester);

      expect(find.text(_address), findsOneWidget);
      expect(find.text(_masked), findsNothing);

      await tester.tap(findIconButton(_labels.accessibility.hideAddress));
      await pumpFrames(tester);

      expect(find.text(_address), findsNothing);
      expect(find.text(_masked), findsOneWidget);
    });

    testWidgets('a revealed address follows a move on the same host', (
      tester,
    ) async {
      await pumpBody(tester, await overrides());
      await tester.tap(findIconButton(_labels.accessibility.showAddress));
      await pumpFrames(tester);
      expect(find.text(_address), findsOneWidget);
      const changed = 'https://spellbox.io/next';
      await db
          .update(db.subscriptions)
          .write(const SubscriptionsCompanion(url: Value(changed)));
      await pumpFrames(tester);
      expect(find.text(_address), findsNothing);
      expect(find.text(changed), findsOneWidget);
    });

    testWidgets('copy the whole address while it is masked, and the button '
        'confirms it', (tester) async {
      await pumpBody(tester, await overrides());
      final copy = findIconButton(_labels.accessibility.copy);

      await tester.tap(copy);
      await tester.pump();

      expect(clipboard, _address);
      expect(find.text(_address), findsNothing);
      expect(
        find.descendant(of: copy, matching: find.byIcon(_icons.check)),
        findsOneWidget,
      );
      await tester.pumpAndSettle(const Duration(seconds: 2));
    });

    const remaining = 41;
    Future<List<Override>> withDuplicate() async {
      final setup = await overrides(duplicate: remaining);
      await db
          .into(db.providers)
          .insert(
            ProvidersCompanion.insert(
              id: const Value(remaining),
              name: 'Original',
              kind: ProviderKind.subscription,
            ),
          );
      await db
          .into(db.subscriptions)
          .insert(
            SubscriptionsCompanion.insert(
              providerId: const Value(remaining),
              url: _address,
            ),
          );
      return setup;
    }

    Future<void> join(WidgetTester tester, Type screen) async {
      final container = ProviderScope.containerOf(
        tester.element(find.byType(screen)),
        listen: false,
      );
      await container.read(configRepositoryProvider).joinSameAddress();
      await pumpFrames(tester);
    }

    testWidgets('TV Update follows the surviving subscription', (tester) async {
      await pumpHome(
        tester,
        overrides: await withDuplicate(),
        mode: ShellMode.television,
        root: const TvSubscriptionDetails(
          providerId: _providerId,
          name: 'Spellbox VPN',
        ),
      );
      await join(tester, TvSubscriptionDetails);
      expect(find.text(_labels.subscription.updateRejected), findsOneWidget);
      CountingRefresh.refreshed.clear();
      await tester.tap(find.text(_labels.serverSelection.update));
      await pumpFrames(tester);
      expect(CountingRefresh.refreshed, [remaining]);
    });

    testWidgets('the open picker follows the remaining group and its title', (
      tester,
    ) async {
      await pumpHome(tester, overrides: await withDuplicate());
      await tester.tap(find.byType(SelectServerButton));
      await pumpFrames(tester);
      await tester.tap(find.text('Spellbox VPN').last);
      await pumpFrames(tester);
      expect(find.text('Amsterdam 1'), findsOneWidget);
      await join(tester, SelectServerButton);
      expect(find.text('Amsterdam 1'), findsNothing);
      expect(find.text('Original'), findsAtLeastNWidgets(2));
    });

    testWidgets(
      'a joined subscription keeps its open details on the remaining provider',
      (tester) async {
        await pumpBody(tester, await withDuplicate());
        expect(find.text('2'), findsOneWidget);
        await join(tester, SubscriptionDetailsBody);
        expect(find.text('1'), findsOneWidget);
        CountingRefresh.refreshed.clear();
        await tester.tap(findIconButton(_labels.accessibility.update));
        await pumpFrames(tester);
        expect(CountingRefresh.refreshed, [remaining]);
      },
    );

    testWidgets('refresh the subscription from the Updated row', (
      tester,
    ) async {
      CountingRefresh.refreshed.clear();
      await pumpBody(tester, await overrides());

      await tester.tap(findIconButton(_labels.accessibility.update));
      await pumpFrames(tester);

      expect(CountingRefresh.refreshed, [_providerId]);
    });

    testWidgets('keep the interval that is picked', (tester) async {
      await pumpBody(tester, await overrides());

      await tester.tap(find.text('4 ${_labels.duration.hours}'));
      await pumpFrames(tester);

      final stored =
          await (db.select(db.subscriptions)
            ..where((row) => row.providerId.equals(_providerId))).getSingle();
      expect(stored.refreshIntervalHours, 4);
    });

    Future<String?> storedFingerprint() async =>
        (await (db.select(db.providers)
              ..where((row) => row.id.equals(_providerId))).getSingle())
            .fingerprint;

    testWidgets('keep the fingerprint that is picked', (tester) async {
      await pumpBody(tester, await overrides());

      await tester.tap(find.text(_words.fromSettings));
      await pumpFrames(tester);
      await tester.tap(find.text('chrome'));
      await pumpFrames(tester);

      expect(await storedFingerprint(), 'chrome');
    });

    testWidgets(
      'clear the fingerprint when From the settings is picked again',
      (tester) async {
        await pumpBody(tester, await overrides(fingerprint: 'chrome'));

        await tester.tap(find.text('chrome'));
        await pumpFrames(tester);
        await tester.tap(find.text(_words.fromSettings));
        await pumpFrames(tester);

        expect(await storedFingerprint(), isNull);
      },
    );

    testWidgets('show the provider\'s own fingerprint', (tester) async {
      await pumpBody(tester, await overrides(fingerprint: 'firefox'));

      expect(find.text('firefox'), findsOneWidget);
      expect(find.text(_words.fromSettings), findsNothing);
    });
  });
}
