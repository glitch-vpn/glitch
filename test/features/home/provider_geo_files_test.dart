// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/home_shell.dart';
import 'package:glitch/app/home_style.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/core/ui/connect_button.dart';
import 'package:glitch/core/ui/geo_files_note.dart';
import 'package:glitch/core/ui/select_server_button.dart';
import 'package:glitch/core/ui/subscription_status_bar.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/net/subscription_client.dart';
import 'package:glitch/data/net/update_routes.dart';
import 'package:glitch/data/repositories/repository_failure.dart';
import 'package:glitch/data/repositories/server_group.dart';
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/data/repositories/subscription_repository.dart';
import 'package:glitch/data/sources/rule_content.dart';
import 'package:glitch/features/home/application/home_notifier.dart';
import 'package:glitch/features/home/application/provider_geo_files.dart';
import 'package:glitch/features/home/presentation/open_provider_tile.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../../support/fake_vpn_service.dart';
import '../../support/fixtures.dart';
import '../../support/geo_downloads.dart';
import '../../support/play_home_harness.dart';
import '../../support/home_harness.dart' show inMemoryStore;
import '../../support/provider_container.dart';
import '../../support/pump_screen.dart';
import '../../support/results.dart';
import '../../support/tv_harness.dart';

const _streamGuardId = 5;

/// [groups] with links that parse, so a pool over them holds their servers:
/// the harness names a link's host after the server, spaces and all.
List<ProviderWithServers> _parseable(List<ProviderWithServers> groups) => [
  for (final group in groups)
    ProviderWithServers(
      provider: group.provider,
      servers: [
        for (final server in group.servers)
          server.copyWith(
            rawLink: xrayCarriedLink('vless', 'node-${server.id}'),
          ),
      ],
    ),
];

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
      groups: _parseable(groups ?? homeGroups(many: true)),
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

    testWidgets('a server picked from Favourites names its own '
        'provider\'s', (tester) async {
      await pumpButtonHome(
        tester,
        selection: const SelectedServer(12, pickedFrom: GroupKey.favourites),
      );

      expect(tester.widget<GeoFilesNote>(note).providerName, isNull);
    });

    for (final (pool, selection) in const [
      ('Auto', SelectedAllProviders()),
      ('the Auto of Favourites', SelectedBalancer(GroupKey.favourites)),
    ]) {
      testWidgets('under $pool over one provider, that one by name', (
        tester,
      ) async {
        await pumpButtonHome(
          tester,
          selection: selection,
          groups: [homeGroups().first],
        );

        expect(tester.widget<GeoFilesNote>(note).providerName, 'Example VPN');
      });
    }

    testWidgets('none under Auto over several providers, whose rules a connect '
        'leaves out', (tester) async {
      await pumpButtonHome(
        tester,
        selection: const SelectedAllProviders(),
        files: {
          2: ProviderGeoFile.coming,
          _streamGuardId: ProviderGeoFile.failed,
        },
      );

      expect(note, findsNothing);
    });

    testWidgets('none under the Auto of Favourites over several providers', (
      tester,
    ) async {
      await pumpButtonHome(
        tester,
        selection: const SelectedBalancer(GroupKey.favourites),
        groups: _starredAcrossProviders(),
      );

      expect(note, findsNothing);
    });

    for (final (shell, mode, style) in const [
      ('the phone\'s List', ShellMode.mobile, HomeStyle.list),
      ('the desktop', ShellMode.desktopSimple, HomeStyle.button),
      ('the desktop\'s List', ShellMode.desktopSimple, HomeStyle.list),
      ('the table', ShellMode.desktopAdvanced, HomeStyle.button),
      ('the tablet', ShellMode.tablet, HomeStyle.button),
      ('the television', ShellMode.television, HomeStyle.button),
    ]) {
      testWidgets('$shell says nothing under Auto over several providers', (
        tester,
      ) async {
        await pumpHomeOver(
          tester,
          groups: _parseable(homeGroups(many: true)),
          root: const HomeShell(animate: false),
          mode: mode,
          size: mode.frame,
          selection: const SelectedAllProviders(),
          geoFileWaits: providerGeoFileOverride(2, ProviderGeoFile.failed),
          extraOverrides: [homeStyleProvider.overrideWithValue(style)],
        );

        expect(note, findsNothing);
      });
    }
  });

  group('what spares Connect its toast', () {
    Set<Object> standing(WidgetTester tester) => ProviderScope.containerOf(
      tester.element(find.byType(HomeShell)),
    ).read(standingGeoFilesNotesProvider);

    testWidgets('a note on the screen, for as long as it stands', (
      tester,
    ) async {
      await pumpButtonHome(tester);
      final notes = standing(tester);

      expect(notes, hasLength(1));

      await tester.pumpWidget(const SizedBox());

      expect(notes, isEmpty);
    });

    testWidgets('not the words of a failed update in its place', (
      tester,
    ) async {
      await pumpButtonHome(
        tester,
        subscription: meteredSubscription(
          2,
          'Example VPN',
          7,
          state: SubscriptionState.ended,
        ),
      );

      expect(standing(tester), isEmpty);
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
