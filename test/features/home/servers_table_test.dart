// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:ui' show ImageByteFormat;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/result.dart';
import 'package:glitch_vpn/core/theme/glitch_tokens.dart';
import 'package:glitch_vpn/core/ui/badges/ping_badge.dart';
import 'package:glitch_vpn/core/ui/country_flag.dart';
import 'package:glitch_vpn/core/ui/glitch_button.dart';
import 'package:glitch_vpn/core/ui/glitch_dialog.dart';
import 'package:glitch_vpn/core/ui/glitch_options_menu.dart';
import 'package:glitch_vpn/core/ui/glitch_surface.dart';
import 'package:glitch_vpn/core/ui/glitch_toast.dart';
import 'package:glitch_vpn/core/ui/inline_name_field.dart';
import 'package:glitch_vpn/core/utils/timestamp_format.dart';
import 'package:glitch_vpn/data/repositories/repository_failure.dart';
import 'package:glitch_vpn/data/repositories/server_selection.dart';
import 'package:glitch_vpn/features/home/application/home_notifier.dart';
import 'package:glitch_vpn/features/home/presentation/advanced_home.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../../support/advanced_home_harness.dart';
import '../../support/fixtures.dart';
import '../../support/pump_screen.dart';

final _labels = AppLocale.en.translations;

ProviderContainer _container(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(AdvancedHome)));

class _CountingRefresh extends HomeController {
  static final refreshed = <int>[];

  @override
  Future<Result<RefreshRefusals, RepositoryFailure>> refreshSubscription(
    int providerId,
  ) async {
    refreshed.add(providerId);
    return const Ok(RefreshRefusals());
  }
}

void main() {
  setUpAll(loadAppFonts);

  group('the servers table', () {
    testWidgets('lists the groups with their counts and every server', (
      tester,
    ) async {
      final store = await storeWithGroups(
        names: ['Alpha'],
        remoteNames: ['Beta', 'Gamma'],
      );
      await pumpAdvancedHome(tester, db: store.db, groups: store.groups);

      expect(find.text(_labels.serverSelection.myOwnServers), findsOneWidget);
      expect(find.text('Remote'), findsOneWidget);
      expect(
        find.text(_labels.serverSelection.serverCount(n: 2)),
        findsOneWidget,
      );
      for (final name in ['Alpha', 'Beta', 'Gamma']) {
        expect(find.text(name), findsOneWidget);
      }
    });

    testWidgets('offers the Automatic chip only on a group of several', (
      tester,
    ) async {
      final store = await storeWithGroups(
        names: ['Alpha'],
        remoteNames: ['Beta', 'Gamma'],
      );
      await pumpAdvancedHome(tester, db: store.db, groups: store.groups);

      expect(find.text(_labels.serverSelection.auto.chip), findsOneWidget);
    });

    testWidgets('picks the server of a row', (tester) async {
      final store = await storeWithGroups(names: ['Alpha', 'Bravo']);
      await pumpAdvancedHome(tester, db: store.db, groups: store.groups);

      await tester.tap(find.text('Bravo'));
      await pumpFrames(tester);

      final selection =
          _container(tester).read(homeControllerProvider).selection;
      expect(selection, isA<SelectedServer>());
      expect(
        (selection! as SelectedServer).serverId,
        store.groups.first.servers.last.id,
      );
    });

    // The goldens show the ring to an eye; this holds each side, the one the
    // next line paints over included, to the exact pixel.
    testWidgets('draws the ring of the selected line on all four sides, '
        'the next line notwithstanding', (tester) async {
      final store = await storeWithGroups(names: ['Alpha', 'Bravo']);
      await pumpAdvancedHome(tester, db: store.db, groups: store.groups);
      await tester.tap(find.text('Alpha'));
      await pumpFrames(tester);

      final line = find.ancestor(
        of: find.text('Alpha'),
        matching: find.byType(GlitchSurface),
      );
      final rect = tester.getRect(line);
      final boundary =
          find
              .descendant(
                of: find.byType(MaterialApp),
                matching: find.byType(RepaintBoundary),
              )
              .first;
      final origin = tester.getTopLeft(boundary);
      final image = await tester.runAsync(
        () => tester.renderObject<RenderRepaintBoundary>(boundary).toImage(),
      );
      final bytes =
          (await tester.runAsync(
            () => image!.toByteData(format: ImageByteFormat.rawRgba),
          ))!;

      Color pixel(double x, double y) {
        final offset =
            ((y - origin.dy).floor() * image!.width + (x - origin.dx).floor()) *
            4;
        return Color.fromARGB(
          bytes.getUint8(offset + 3),
          bytes.getUint8(offset),
          bytes.getUint8(offset + 1),
          bytes.getUint8(offset + 2),
        );
      }

      final green =
          tester.element(find.byType(AdvancedHome)).tokens.colors.accentGreen;
      final middleX = rect.center.dx;
      final middleY = rect.center.dy;
      expect(pixel(middleX, rect.top + 0.5), green, reason: 'top');
      expect(pixel(middleX, rect.bottom - 0.5), green, reason: 'bottom');
      expect(pixel(rect.left + 0.5, middleY), green, reason: 'left');
      expect(pixel(rect.right - 0.5, middleY), green, reason: 'right');
    });

    testWidgets('picks the balancer of a group by its chip', (tester) async {
      final store = await storeWithGroups(remoteNames: ['Beta', 'Gamma']);
      await pumpAdvancedHome(tester, db: store.db, groups: store.groups);

      await tester.tap(find.text(_labels.serverSelection.auto.chip));
      await pumpFrames(tester);

      expect(
        _container(
          tester,
        ).read(homeControllerProvider).selectedBalancerProviderId,
        store.groups.last.provider.id,
      );
    });

    testWidgets('draws the Auto line across providers above the groups', (
      tester,
    ) async {
      final store = await storeWithGroups(
        names: ['Alpha'],
        remoteNames: ['Beta'],
      );
      await pumpAdvancedHome(tester, db: store.db, groups: store.groups);

      expect(find.text(_labels.serverSelection.auto.title), findsOneWidget);
      expect(
        find.text(
          _labels.serverSelection.auto.strategyAllProviders(
            strategy: _labels.balancer.leastping,
          ),
        ),
        findsOneWidget,
      );
      expect(
        tester.getTopLeft(find.text(_labels.serverSelection.auto.title)).dy,
        lessThan(
          tester.getTopLeft(find.text(_labels.serverSelection.myOwnServers)).dy,
        ),
      );
    });

    testWidgets('picks Auto across providers by its line', (tester) async {
      final store = await storeWithGroups(
        names: ['Alpha'],
        remoteNames: ['Beta'],
      );
      await pumpAdvancedHome(tester, db: store.db, groups: store.groups);

      await tester.tap(find.text(_labels.serverSelection.auto.title));
      await pumpFrames(tester);

      expect(
        _container(tester).read(homeControllerProvider).selection,
        const SelectedAllProviders(),
      );
    });

    testWidgets('leaves the Auto line out of a search', (tester) async {
      final store = await storeWithGroups(
        names: ['Alpha'],
        remoteNames: ['Beta'],
      );
      await pumpAdvancedHome(tester, db: store.db, groups: store.groups);

      await tester.enterText(find.byType(TextField), 'beta');
      await pumpFrames(tester);

      expect(find.text(_labels.serverSelection.auto.title), findsNothing);
    });

    testWidgets('narrows the groups to what the search found', (tester) async {
      final store = await storeWithGroups(
        names: ['Alpha'],
        remoteNames: ['Beta'],
      );
      await pumpAdvancedHome(tester, db: store.db, groups: store.groups);

      await tester.enterText(find.byType(TextField), 'beta');
      await pumpFrames(tester);

      expect(find.text('Beta'), findsOneWidget);
      expect(find.text('Alpha'), findsNothing);
      expect(find.text(_labels.serverSelection.myOwnServers), findsNothing);
    });

    testWidgets('draws a folded group as its header alone', (tester) async {
      final store = await storeWithGroups(
        remoteNames: ['Beta'],
        remoteFolded: true,
      );
      await pumpAdvancedHome(tester, db: store.db, groups: store.groups);

      expect(find.text('Remote'), findsOneWidget);
      expect(find.text('Beta'), findsNothing);
    });

    testWidgets('stores a fold when a header is tapped', (tester) async {
      final store = await storeWithGroups(remoteNames: ['Beta']);
      await pumpAdvancedHome(tester, db: store.db, groups: store.groups);

      await tester.tap(find.text('Remote'));
      await pumpFrames(tester);

      final stored =
          await (store.db.select(store.db.providers)..where(
            (p) => p.id.equals(store.groups.last.provider.id),
          )).getSingle();
      expect(stored.folded, isTrue);
    });

    testWidgets('stores the unfolding of a folded group', (tester) async {
      final store = await storeWithGroups(
        remoteNames: ['Beta'],
        remoteFolded: true,
      );
      await pumpAdvancedHome(tester, db: store.db, groups: store.groups);

      await tester.tap(find.text('Remote'));
      await pumpFrames(tester);

      final stored =
          await (store.db.select(store.db.providers)..where(
            (p) => p.id.equals(store.groups.last.provider.id),
          )).getSingle();
      expect(stored.folded, isFalse);
    });

    testWidgets('dates a subscription server by its last fetch', (
      tester,
    ) async {
      final store = await storeWithGroups(
        names: ['Alpha'],
        remoteNames: ['Beta'],
      );
      await pumpAdvancedHome(
        tester,
        db: store.db,
        groups: store.groups,
        subscriptions: {
          store.groups.last.provider.id: subscriptionWithProvider(
            providerId: store.groups.last.provider.id,
            lastSuccessAt: DateTime(2026, 8, 12, 22, 30),
          ),
        },
      );

      expect(find.text('12.08.2026'), findsOneWidget);
      expect(find.text('01.01.2026'), findsOneWidget);
    });

    testWidgets('renames an own server where it stands', (tester) async {
      final store = await storeWithGroups(names: ['Alpha']);
      await pumpAdvancedHome(tester, db: store.db, groups: store.groups);

      // The header's menu comes first, the server's after it.
      await tester.tap(find.byType(GlitchOptionsMenu).last);
      await pumpFrames(tester);
      await tester.tap(find.text(_labels.home.rename));
      await pumpFrames(tester);
      expect(find.byType(InlineNameField), findsOneWidget);

      await tester.enterText(find.byType(InlineNameField), 'Renamed');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await pumpFrames(tester);

      final servers = await store.db.select(store.db.servers).get();
      expect(servers.single.name, 'Renamed');
    });

    testWidgets('deletes an own server after the dialog, offering Undo', (
      tester,
    ) async {
      final store = await storeWithGroups(names: ['Alpha']);
      await pumpAdvancedHome(tester, db: store.db, groups: store.groups);

      await tester.tap(find.byType(GlitchOptionsMenu).last);
      await pumpFrames(tester);
      await tester.tap(find.text(_labels.home.delete));
      await pumpFrames(tester);
      expect(find.byType(GlitchDialog), findsOneWidget);
      expect(await store.db.select(store.db.servers).get(), isNotEmpty);

      await tester.tap(
        find
            .descendant(
              of: find.byType(GlitchDialog),
              matching: find.byType(GlitchButton),
            )
            .last,
      );
      await pumpFrames(tester);

      expect(await store.db.select(store.db.servers).get(), isEmpty);
      expect(find.byType(GlitchToast), findsOneWidget);
      expect(find.text(_labels.home.deleteServer.undo), findsOneWidget);
    });

    testWidgets('has no menu on a server a subscription holds', (tester) async {
      final store = await storeWithGroups(remoteNames: ['Beta']);
      await pumpAdvancedHome(tester, db: store.db, groups: store.groups);

      // The subscription's header alone: its servers are rewritten on every
      // update, so there is nothing to rename or delete.
      expect(find.byType(GlitchOptionsMenu), findsOneWidget);
    });

    testWidgets('refreshes a subscription from its menu', (tester) async {
      _CountingRefresh.refreshed.clear();
      final store = await storeWithGroups(remoteNames: ['Beta']);
      await pumpAdvancedHome(
        tester,
        db: store.db,
        groups: store.groups,
        extra: [homeControllerProvider.overrideWith(_CountingRefresh.new)],
      );

      await tester.tap(find.byType(GlitchOptionsMenu).last);
      await pumpFrames(tester);
      await tester.tap(find.text(_labels.accessibility.update));
      await pumpFrames(tester);

      expect(_CountingRefresh.refreshed, [store.groups.last.provider.id]);
    });

    testWidgets('keeps the head and a line on one set of column edges when '
        'the window is wider than the frame', (tester) async {
      final head = _labels.serverSelection.table;
      final framed = await storeWithGroups(names: ['Alpha']);
      await pumpAdvancedHome(tester, db: framed.db, groups: framed.groups);
      final updatedEdgeAtFrame = tester.getTopRight(find.text(head.updated)).dx;

      final store = await storeWithGroups(names: ['Alpha']);
      await pumpAdvancedHome(
        tester,
        db: store.db,
        groups: store.groups,
        size: wideAdvancedWindow,
      );

      final updated = formatDate(DateTime.utc(2026).toLocal());
      for (final (caption, line) in [
        (head.ping, find.byType(PingBadge).first),
        (head.updated, find.text(updated).first),
      ]) {
        expect(
          tester.getTopRight(find.text(caption)).dx,
          tester.getTopRight(line).dx,
          reason: caption,
        );
      }
      expect(
        tester.getTopLeft(find.text(head.server)).dx,
        tester.getTopLeft(find.byType(CountryFlag).first).dx,
      );
      expect(
        tester.getTopRight(find.text(head.updated)).dx,
        updatedEdgeAtFrame + wideAdvancedExtraWidth,
      );
    });

    for (final scale in [0.75, 1.25, 1.5]) {
      testWidgets('overflows nowhere at interface scale $scale in the frame', (
        tester,
      ) async {
        final store = await storeWithGroups(
          names: ['A server whose name is far too long to fit its column'],
          remoteNames: ['Beta', 'Gamma'],
        );
        await pumpAdvancedHome(
          tester,
          db: store.db,
          groups: store.groups,
          scale: scale,
        );

        expect(tester.takeException(), isNull);
        final head = _labels.serverSelection.table;
        expect(
          tester.getTopRight(find.text(head.updated)).dx,
          lessThanOrEqualTo(
            tester.getTopLeft(find.byType(Scrollable).first).dx +
                tester.getSize(find.byType(Scrollable).first).width,
          ),
        );
      });
    }
  });
}
