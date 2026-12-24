// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/home_shell.dart';
import 'package:glitch/app/home_style.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/core/ui/connect_button.dart';
import 'package:glitch/core/ui/geo_files_note.dart';
import 'package:glitch/core/ui/glitch_toast.dart';
import 'package:glitch/core/ui/select_server_button.dart';
import 'package:glitch/core/ui/subscription_status_bar.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/net/subscription_client.dart';
import 'package:glitch/data/net/update_routes.dart';
import 'package:glitch/data/repositories/repository_failure.dart';
import 'package:glitch/data/repositories/server_group.dart';
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/data/repositories/rule_repository.dart';
import 'package:glitch/data/repositories/settings_repository.dart';
import 'package:glitch/data/repositories/subscription_repository.dart';
import 'package:glitch/data/sources/rule_content.dart';
import 'package:glitch/data/vpn/autostart_permissions.dart';
import 'package:glitch/features/home/application/home_notifier.dart';
import 'package:glitch/features/home/presentation/open_provider_tile.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../../support/fake_system_consents.dart';
import '../../support/fake_vpn_service.dart';
import '../../support/fixtures.dart';
import '../../support/geo_downloads.dart';
import '../../support/play_home_harness.dart';
import '../../support/home_harness.dart';
import '../../support/provider_container.dart';
import '../../support/pump_screen.dart';
import '../../support/results.dart';
import '../../support/tv_harness.dart';

const _streamGuardId = 5;

/// [homeGroups] with a server of StreamGuard starred beside Example VPN's own.
List<ProviderWithServers> _starredAcrossProviders() => [
  for (final group in homeGroups(many: true))
    if (group.provider.id == _streamGuardId)
      ProviderWithServers(
        provider: group.provider,
        servers: [
          group.servers.first.copyWith(favourite: true),
          ...group.servers.skip(1),
        ],
      )
    else
      group,
];

/// A provider that never answers.
class _SilentTransport implements SubscriptionTransport {
  @override
  Future<FetchResponse> get(
    Uri url, {
    required UpdateOwner owner,
    String? etag,
    String? lastModified,
    String? hwid,
  }) => Completer<FetchResponse>().future;
}

/// The home controller on [_selection], which counts the refreshes asked of it.
class _Refreshed extends HomeController {
  _Refreshed(this._selection, this.providerIds);

  final ServerSelection _selection;
  final List<int> providerIds;

  @override
  HomeState build() => HomeState(selection: _selection);

  @override
  Future<Result<RefreshRefusals, RepositoryFailure>> refreshSubscription(
    int providerId,
  ) async {
    providerIds.add(providerId);
    return const Ok(RefreshRefusals.empty);
  }
}

// K4's «Geo files of the provider»: whose files the note speaks of, where it
// stands and what a press on it does. How it is drawn is the goldens' to show.
void main() {
  setUpAll(loadAppFonts);

  final labels = AppLocale.en.translations;
  final note = find.byType(GeoFilesNote);

  Future<List<int>> pumpButtonHome(
    WidgetTester tester, {
    Map<int, ProviderGeoFile> files = const {2: ProviderGeoFile.failed},
    ServerSelection selection = const SelectedServer(11),
    SubscriptionWithProvider? subscription,
    ShellMode mode = ShellMode.mobile,
    Size? size,
    bool connected = false,
    AppLocale locale = AppLocale.en,
    List<ProviderWithServers>? groups,
  }) async {
    final refreshed = <int>[];
    await pumpHomeOver(
      tester,
      groups: parseableGroups(groups ?? homeGroups(many: true)),
      root: const HomeShell(animate: false),
      mode: mode,
      size: size,
      locale: locale,
      selection: null,
      connected: connected,
      liveServerId: connected ? 11 : null,
      subscriptions: {
        2:
            subscription ??
            meteredSubscription(2, 'Example VPN', 7, refillAt: refillDate),
      },
      geoFileWaits: providerGeoFilesOverride(files),
      extraOverrides: [
        homeControllerProvider.overrideWith(
          () => _Refreshed(selection, refreshed),
        ),
      ],
    );
    return refreshed;
  }

  final withoutLine = subscriptionWithProvider(providerId: 2);

  group('whose files', () {
    testWidgets('the provider in use, with no name in front', (tester) async {
      await pumpButtonHome(
        tester,
        files: {
          2: ProviderGeoFile.coming,
          _streamGuardId: ProviderGeoFile.failed,
        },
      );

      expect(tester.widget<GeoFilesNote>(note).providerName, isNull);
      expect(find.text(labels.settings.routing.geo.downloading), findsOne);
    });

    testWidgets('none while only another provider waits', (tester) async {
      await pumpButtonHome(
        tester,
        files: {_streamGuardId: ProviderGeoFile.failed},
      );

      expect(note, findsNothing);
    });
  });

  // Each choice on each Home: whether the note stands, and whether it leads
  // with the provider's name because nothing beside it gives it.
  group('each choice on each Home', () {
    const headed = {'the phone\'s List', 'the desktop\'s List', 'the tablet'};
    for (final (shell, mode, style) in const [
      ('the phone\'s Button', ShellMode.mobile, HomeStyle.button),
      ('the phone\'s List', ShellMode.mobile, HomeStyle.list),
      ('the desktop\'s Button', ShellMode.desktopSimple, HomeStyle.button),
      ('the desktop\'s List', ShellMode.desktopSimple, HomeStyle.list),
      ('the table', ShellMode.desktopAdvanced, HomeStyle.button),
      ('the tablet', ShellMode.tablet, HomeStyle.button),
      ('the television', ShellMode.television, HomeStyle.button),
    ]) {
      final hasHead = headed.contains(shell) || shell == 'the television';
      final overButton = shell == 'the phone\'s Button';

      for (final (choice, selection, severalProviders, named) in [
        ('a server', const SelectedServer(11), false, false),
        (
          'a server picked from Favourites',
          const SelectedServer(12, pickedFrom: GroupKey.favourites),
          false,
          hasHead,
        ),
        (
          'Auto over one provider',
          const SelectedAllProviders(),
          false,
          hasHead || overButton,
        ),
        (
          'the Auto of Favourites over one provider',
          const SelectedBalancer(GroupKey.favourites),
          false,
          hasHead || overButton,
        ),
        (
          'Auto over several providers',
          const SelectedAllProviders(),
          true,
          null,
        ),
        (
          'the Auto of Favourites over several providers',
          const SelectedBalancer(GroupKey.favourites),
          true,
          null,
        ),
      ]) {
        testWidgets('$shell, $choice', (tester) async {
          await pumpHomeOver(
            tester,
            groups: parseableGroups(
              severalProviders
                  ? _starredAcrossProviders()
                  : [homeGroups().first],
            ),
            subscriptions: {
              2: meteredSubscription(2, 'Example VPN', 7, refillAt: refillDate),
            },
            root: const HomeShell(animate: false),
            mode: mode,
            size: mode.frame,
            selection: selection,
            geoFileWaits: providerGeoFileOverride(2, ProviderGeoFile.failed),
            extraOverrides: [homeStyleProvider.overrideWithValue(style)],
          );

          if (named == null) {
            expect(note, findsNothing);
          } else {
            expect(
              tester.widget<GeoFilesNote>(note).providerName,
              named ? 'Example VPN' : isNull,
            );
          }
        });
      }
    }

    for (final (place, mode) in const [
      ('the phone\'s', ShellMode.mobile),
      ('the desktop\'s', ShellMode.desktopSimple),
    ]) {
      testWidgets('$place head of Favourites offers the Refresh it has no '
          'Update for', (tester) async {
        await pumpPlayHome(
          tester,
          mode: mode,
          groups: parseableGroups(homeGroups()),
          selection: const SelectedServer(12, pickedFrom: GroupKey.favourites),
          geoFileWaits: providerGeoFileOverride(2, ProviderGeoFile.failed),
        );

        expect(tester.widget<GeoFilesNote>(note).onRefresh, isNotNull);
      });
    }

    testWidgets('Auto\'s head has Update all instead', (tester) async {
      await pumpPlayHome(
        tester,
        groups: parseableGroups([homeGroups().first]),
        selection: const SelectedAllProviders(),
        geoFileWaits: providerGeoFileOverride(2, ProviderGeoFile.failed),
      );

      expect(tester.widget<GeoFilesNote>(note).onRefresh, isNull);
    });
  });

  // The files of these rules have never been fetched, and the app's own pipeline
  // says so.
  group('Connect pressed', () {
    const providerRule = RuleSpec(
      kind: RuleKind.geosite,
      value: 'category-ru',
      outcome: RuleOutcome.proxy,
    );

    Future<void> connect(
      WidgetTester tester, {
      required CatchAll catchAll,
      ConnectionMode mode = ConnectionMode.vpn,
      bool ownRuleWaits = false,
    }) async {
      final vpn = FakeVpnService();
      final db = inMemoryStore();
      var groups = const <ProviderWithServers>[];
      await tester.runAsync(() async {
        final seed = ProviderContainer(
          overrides: homeOverrides(vpn: FakeVpnService(), db: db),
        );
        final configs = seed.read(configRepositoryProvider);
        await configs.addConfigs('vless://uuid@a.example.com:443#A');
        groups = await configs.loadProviders();
        await seed.read(activeConnectionProvider).restored;
        seed.dispose();
        final server = groups.expand((group) => group.servers).single;
        await SettingsRepository(db).setSelection(SelectedServer(server.id));
        await (db.update(db.appSettings)).write(
          AppSettingsCompanion(
            catchAll: Value(catchAll),
            connectionMode: Value(mode),
          ),
        );
        valueOf(
          await RuleRepository(db).replaceProviderGroup(
            server.providerId,
            const RuleGroupContent(
              geositeUrl: 'https://panel.example.com/geosite.dat',
              rules: [providerRule],
            ),
          ),
        );
        if (ownRuleWaits) {
          final own =
              await (db.select(db.ruleGroups)
                ..where((group) => group.providerId.isNull())).getSingle();
          await db
              .into(db.rules)
              .insert(
                RulesCompanion.insert(
                  groupId: own.id,
                  kind: RuleKind.geosite,
                  value: 'category-de',
                  outcome: RuleOutcome.direct,
                ),
              );
          await (db.update(db.ruleGroups)..where(
            (group) => group.id.equals(own.id),
          )).write(const RuleGroupsCompanion(enabled: Value(true)));
        }
      });
      await pumpHome(
        tester,
        root: const HomeShell(animate: false),
        overrides: [
          ...homeOverrides(vpn: vpn, db: db, groups: groups),
          systemConsentsProvider.overrideWithValue(
            FakeSystemConsents(permissionIsAsked: false),
          ),
          systemPermissionReadsProvider.overrideWithValue(
            SystemPermissionReads(vpnConsent: () async => true),
          ),
        ],
      );

      await tester.tap(find.byType(ConnectButton));
      await pumpFrames(tester);

      expect(vpn.connected, hasLength(1));
      expect(vpn.geoRuleIdsWithoutFile, hasLength(ownRuleWaits ? 2 : 1));
    }

    testWidgets('says nothing of a provider\'s file on its way', (
      tester,
    ) async {
      await connect(tester, catchAll: CatchAll.proxyAll);

      expect(find.byType(GlitchToast), findsNothing);
    });

    for (final ownRuleWaits in [false, true]) {
      testWidgets('warns once under Only selected that sites go past the VPN, '
          'a rule of the user\'s own ${ownRuleWaits ? 'waiting too' : 'not '
                  'waiting'}', (tester) async {
        await connect(
          tester,
          catchAll: CatchAll.directAll,
          ownRuleWaits: ownRuleWaits,
        );

        final toast = tester.widget<GlitchToast>(find.byType(GlitchToast));
        expect(toast.type, GlitchToastType.warning);
        expect(find.text(labels.geo.sitesBypassVpn), findsOne);
      });
    }

    testWidgets('names the proxy in a proxy session', (tester) async {
      await connect(
        tester,
        catchAll: CatchAll.directAll,
        mode: ConnectionMode.proxy,
      );

      expect(find.byType(GlitchToast), findsOne);
      expect(find.text(labels.geo.sitesBypassProxy), findsOne);
    });

    testWidgets('warns that a rule of the user\'s own is left out', (
      tester,
    ) async {
      await connect(tester, catchAll: CatchAll.proxyAll, ownRuleWaits: true);

      expect(find.byType(GlitchToast), findsOne);
      expect(find.text(labels.geo.prepFailed), findsOne);
    });
  });

  group('where it stands', () {
    testWidgets('a provider with no line has it 8 over the button, and nothing '
        'moves', (tester) async {
      List<Rect> places() => [
        tester.getRect(find.byType(ConnectButton)),
        tester.getRect(find.byType(SelectServerButton)),
      ];
      await pumpButtonHome(
        tester,
        subscription: withoutLine,
        files: {2: ProviderGeoFile.there},
      );
      final still = places();

      await tester.pumpWidget(const SizedBox());
      await pumpButtonHome(tester, subscription: withoutLine);

      expect(places(), still);
      expect(tester.getRect(note).bottom, still.last.top - 8);
    });

    testWidgets('a short screen scrolls the mascot above it', (tester) async {
      await pumpButtonHome(
        tester,
        subscription: withoutLine,
        size: const Size(360, 520),
      );

      expect(
        tester.getRect(note).bottom,
        tester.getRect(find.byType(SelectServerButton)).top - 8,
      );
    });

    testWidgets('a refresh that failed is said in its place', (tester) async {
      await pumpButtonHome(
        tester,
        subscription: meteredSubscription(
          2,
          'Example VPN',
          7,
          state: SubscriptionState.ended,
        ),
      );

      expect(find.text(labels.subscription.ended), findsOne);
      expect(note, findsNothing);
    });

    testWidgets('the longest words fit the desktop\'s bar, the traffic\'s bar '
        'giving way', (tester) async {
      await pumpButtonHome(
        tester,
        mode: ShellMode.desktopSimple,
        connected: true,
        locale: AppLocale.de,
        subscription: subscriptionWithProvider(
          providerId: 2,
          providerName: 'Northern Lights Secure Network',
          trafficDown: 1010 * gb,
          trafficTotal: 1020 * gb,
        ),
      );

      expect(tester.takeException(), isNull);
      expect(
        find.text(AppLocale.de.buildSync().subscription.geoFilesNotDownloaded),
        findsOne,
      );
    });

    testWidgets('the desktop\'s List says it once: in the head, or in the bar '
        'while another provider is open', (tester) async {
      await pumpPlayHome(
        tester,
        mode: ShellMode.desktopSimple,
        geoFileWaits: providerGeoFileOverride(2, ProviderGeoFile.failed),
      );
      final inBar = find.descendant(
        of: find.byType(SubscriptionStatusBar),
        matching: note,
      );
      expect(note, findsOne);
      expect(inBar, findsNothing);

      ProviderScope.containerOf(
        tester.element(find.byType(HomeShell)),
      ).read(openProviderTileProvider.notifier).open(const ProviderGroupKey(3));
      await pumpFrames(tester);

      expect(note, findsOne);
      expect(inBar, findsOne);
    });

    testWidgets('the desktop\'s List says it in the bar while a search has '
        'taken the head\'s place', (tester) async {
      await pumpPlayHome(
        tester,
        mode: ShellMode.desktopSimple,
        geoFileWaits: providerGeoFileOverride(2, ProviderGeoFile.failed),
      );
      final inBar = find.descendant(
        of: find.byType(SubscriptionStatusBar),
        matching: note,
      );

      await tester.enterText(find.byType(EditableText), 'amsterdam');
      await pumpFrames(tester);

      expect(note, findsOne);
      expect(inBar, findsOne);

      await tester.enterText(find.byType(EditableText), '');
      await pumpFrames(tester);

      expect(note, findsOne);
      expect(inBar, findsNothing);
    });

    testWidgets('the head of My own servers names the provider in use', (
      tester,
    ) async {
      await pumpPlayHome(
        tester,
        geoFileWaits: providerGeoFileOverride(2, ProviderGeoFile.failed),
      );

      ProviderScope.containerOf(
        tester.element(find.byType(HomeShell)),
      ).read(openProviderTileProvider.notifier).open(const ProviderGroupKey(1));
      await pumpFrames(tester);

      final shown = tester.widget<GeoFilesNote>(note);
      expect(shown.providerName, 'Example VPN');
      expect(shown.onRefresh, isNotNull);
    });

    testWidgets('the bar of the provider a session is on says nothing of the '
        'one the next connect is for', (tester) async {
      await pumpButtonHome(
        tester,
        mode: ShellMode.desktopSimple,
        connected: true,
        selection: const SelectedBalancer(GroupKey.favourites),
        groups: [
          for (final group in _starredAcrossProviders())
            if (group.provider.id == _streamGuardId)
              group
            else
              ProviderWithServers(
                provider: group.provider,
                servers: [
                  for (final server in group.servers)
                    server.copyWith(favourite: false),
                ],
              ),
        ],
        files: {_streamGuardId: ProviderGeoFile.failed},
      );

      expect(
        tester
            .widget<SubscriptionStatusBar>(find.byType(SubscriptionStatusBar))
            .status
            .providerName,
        'Example VPN',
      );
      expect(note, findsNothing);
    });
  });

  group('Refresh', () {
    test('fetches the files the provider\'s rules wait for at once, before the '
        'provider answers', () async {
      const url = 'https://panel.example.com/geosite.dat';
      final db = inMemoryStore();
      final files = HeldGeoDownloads(db);
      final container = makeContainer(
        db,
        overrides: [
          ...files.dataOverrides,
          vpnServiceProvider.overrideWithValue(FakeVpnService()),
          subscriptionTransportProvider.overrideWithValue(_SilentTransport()),
        ],
      );
      await seedSubscription(
        db,
        id: 2,
        name: 'Example VPN',
        url: 'https://panel.example.com/sub',
      );
      valueOf(
        await files.rules.replaceProviderGroup(
          2,
          const RuleGroupContent(
            geositeUrl: url,
            rules: [
              RuleSpec(
                kind: RuleKind.geosite,
                value: 'category-ru',
                outcome: RuleOutcome.direct,
              ),
            ],
          ),
        ),
      );
      container.listen(geoFileWaitsProvider, (_, _) {});
      await pumpEventQueue();

      unawaited(
        container.read(homeControllerProvider.notifier).refreshSubscription(2),
      );
      await pumpEventQueue();

      expect(files.asked, [url]);
    });

    for (final (place, subscription) in [
      ('in the line', null),
      ('over the button', withoutLine),
    ]) {
      testWidgets('$place, the phone\'s target is 48 tall and clear of the '
          'server\'s button', (tester) async {
        final refreshed = await pumpButtonHome(
          tester,
          subscription: subscription,
        );
        final button = tester.getRect(find.byType(SelectServerButton));
        final words = tester.getRect(note);
        final below = words.top > button.bottom;
        final near = below ? button.bottom + 1 : button.top - 1;
        final far = near + (below ? 46 : -46);

        await tester.tapAt(Offset(words.center.dx, near));
        await tester.tapAt(Offset(words.center.dx, far));
        await pumpFrames(tester);

        expect(refreshed, [2, 2]);
      });
    }

    testWidgets('on the desktop it is a button after the words', (
      tester,
    ) async {
      final refreshed = await pumpButtonHome(
        tester,
        mode: ShellMode.desktopSimple,
      );

      await tester.tap(find.bySemanticsLabel(labels.common.refresh));
      await pumpFrames(tester);

      expect(refreshed, [2]);
    });

    testWidgets('a screen reader has it beside the words on the phone', (
      tester,
    ) async {
      await pumpButtonHome(tester);

      expect(find.bySemanticsLabel(labels.common.refresh), findsOne);
      expect(
        find.bySemanticsLabel(
          '${labels.settings.routing.geo.title} '
          '${labels.subscription.geoFilesNotDownloaded}',
        ),
        findsOne,
      );
    });

    testWidgets('there is none while the files come', (tester) async {
      await pumpButtonHome(tester, files: {2: ProviderGeoFile.coming});

      expect(find.bySemanticsLabel(labels.common.refresh), findsNothing);
    });
  });

  testWidgets('a screen reader hears the note as one sentence', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpButtonHome(tester, files: {2: ProviderGeoFile.coming});

    expect(
      tester.getSemantics(note),
      isSemantics(
        label:
            '${labels.settings.routing.geo.title} '
            '${labels.settings.routing.geo.downloading}',
        isLiveRegion: true,
      ),
    );
    semantics.dispose();
  });
}
