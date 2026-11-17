// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/ui/choice_rows.dart';
import 'package:glitch_vpn/core/ui/glitch_button.dart';
import 'package:glitch_vpn/core/ui/glitch_container_route.dart';
import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:glitch_vpn/data/repositories/config_repository.dart';
import 'package:glitch_vpn/features/home/application/home_notifier.dart';
import 'package:glitch_vpn/features/home/presentation/server_selection_panel.dart';
import 'package:glitch_vpn/data/data_providers.dart';

import '../support/advanced_home_harness.dart' show storeWithGroups;
import '../support/fake_vpn_service.dart';
import '../support/fixtures.dart';
import '../support/home_harness.dart';
import '../support/panel_host.dart';
import '../support/pump_screen.dart';

// The phone's favourites as flow S draws them: the Favourites row (SM3, SM18),
// the opened list (SM14), a server's options by a long press (SM15), one
// server's ping (SM16) and the list after its last star was removed (SM17).
final _now = DateTime(2026, 8, 26, 13, 4);

SavedServer _server(
  int id,
  String name,
  String country,
  int? ping,
  int providerId, {
  bool favourite = false,
}) => savedServer(
  id,
  name,
  countryCode: country,
  providerId: providerId,
).copyWith(lastPingMs: Value(ping), favourite: favourite);

final _glitch = subscriptionProvider(2, 'Glitch VPN');

List<ProviderWithServers> _groups({required bool favourites}) => [
  ProviderWithServers(
    provider: manualProvider,
    servers: [
      _server(10, 'Home lab', 'nl', 24, 1, favourite: favourites),
      _server(11, 'Office', 'de', 112, 1),
    ],
  ),
  ProviderWithServers(
    provider: _glitch,
    servers: [
      _server(40, 'Amsterdam 1 Amsterdam 2', 'nl', 87, 2, favourite: favourites),
      _server(41, 'Sindre Germany', 'de', 320, 2),
      _server(42, 'Ragadas Helsinki 4', 'fi', 720, 2, favourite: favourites),
    ],
  ),
];

class _PingingOne extends HomeController {
  _PingingOne(this.id);

  final int id;

  @override
  HomeState build() => HomeState(pingingServers: {id});
}

Widget _providers() => ProviderChoiceBody(
  now: _now,
  onOpen: (_) {},
  onDetails: (_) {},
  onOpenFavourites: () {},
  onShare: (_) {},
  onPicked: () {},
);

Widget _own() => ServerChoiceBody(
  providerId: manualProvider.id,
  now: _now,
  onShare: (_) {},
  onPicked: () {},
);

Widget _favourites() => FavouritesChoiceBody(onShare: (_) {}, onPicked: () {});

Future<void> _settle(WidgetTester tester) async {
  await precacheVisibleImages(tester, settle: false);
  await tester.pump(const Duration(milliseconds: 300));
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pump(const Duration(milliseconds: 100));
  await tester.pump(const Duration(milliseconds: 400));
}

void main() {
  setUpAll(loadAppFonts);

  for (final variant in goldenVariants.entries) {
    Future<void> frame(
      WidgetTester tester,
      String name, {
      required Widget Function(BuildContext) body,
      required String title,
      bool favourites = true,
      bool settles = true,
      HomeController Function()? controller,
      Future<void> Function()? act,
      Stream<List<ProviderWithServers>>? stream,
      AppDatabase? db,
    }) async {
      await pumpPanelHost(
        tester,
        variant: variant.value,
        overrides: [
          ...homeOverrides(
            vpn: FakeVpnService(),
            db: db,
            groups: _groups(favourites: favourites),
            groupsStream: stream,
          ),
          if (controller != null)
            homeControllerProvider.overrideWith(controller),
        ],
      );
      await showPanelOverHost(
        tester,
        settle: settles,
        builder:
            (panelContext) => GlitchPanelContent(
              title: title,
              onBack: () {},
              body: body(panelContext),
            ),
      );
      await _settle(tester);
      if (act != null) {
        await act();
        await _settle(tester);
      }
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile(
          'goldens/server_favourites_${name}_${variant.key}.png',
        ),
      );
    }

    testWidgets('providers with favourites ${variant.key}', (tester) async {
      await frame(
        tester,
        'providers',
        title: 'Choose a provider',
        body: (_) => _providers(),
      );
    });

    testWidgets('favourites ${variant.key}', (tester) async {
      await frame(
        tester,
        'list',
        title: 'Favourites',
        body: (_) => _favourites(),
      );
    });

    testWidgets('options of an own server ${variant.key}', (tester) async {
      await frame(
        tester,
        'options',
        title: 'My own servers',
        favourites: false,
        body: (_) => _own(),
        act: () async {
          await tester.longPress(find.text('Office'));
          await tester.pump(const Duration(milliseconds: 400));
        },
      );
    });

    testWidgets('ping of one server ${variant.key}', (tester) async {
      await frame(
        tester,
        'pinging',
        title: 'My own servers',
        favourites: false,
        // The ping's loader animates for as long as the frame is held.
        settles: false,
        controller: () => _PingingOne(11),
        body: (_) => _own(),
      );
    });

    testWidgets('the last star removed ${variant.key}', (tester) async {
      final store = await storeWithGroups(names: ['Alpha', 'Beta']);
      await (store.db.update(store.db.servers)..where(
        (table) => table.name.equals('Beta'),
      )).write(const ServersCompanion(favourite: Value(true)));
      final live = StreamController<List<ProviderWithServers>>();
      addTearDown(live.close);
      await frame(
        tester,
        'unstarred',
        title: 'Favourites',
        // The body shows a loader until the first push of the groups.
        settles: false,
        db: store.db,
        stream: live.stream,
        body: (_) => _favourites(),
        act: () async {
          final container = ProviderScope.containerOf(
            tester.element(find.byType(FavouritesChoiceBody)),
          );
          Future<void> push() async {
            live.add(
              await container.read(configRepositoryProvider).loadProviders(),
            );
            await tester.pump(const Duration(milliseconds: 500));
          }

          await push();
          await tester.pumpAndSettle();
          await tester.tap(
            find.descendant(
              of: find.byType(ServerChoiceRow),
              matching: find.byWidgetPredicate(
                (widget) => widget is GlitchButton && widget.on != null,
              ),
            ),
          );
          await pumpFrames(tester);
          await push();
        },
      );
    });

    testWidgets('no favourites ${variant.key}', (tester) async {
      await frame(
        tester,
        'empty',
        title: 'Choose a provider',
        favourites: false,
        body: (_) => _providers(),
      );
    });
  }
}
