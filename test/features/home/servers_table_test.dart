// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/core/theme/glitch_tokens.dart';
import 'package:glitch/core/ui/app_icons.dart';
import 'package:glitch/core/ui/badges/ping_badge.dart';
import 'package:glitch/core/ui/country_flag.dart';
import 'package:glitch/core/ui/glitch_button.dart';
import 'package:glitch/core/ui/glitch_dialog.dart';
import 'package:glitch/core/ui/glitch_drawer.dart';
import 'package:glitch/core/ui/glitch_options_menu.dart';
import 'package:glitch/core/ui/glitch_surface.dart';
import 'package:glitch/core/ui/glitch_toast.dart';
import 'package:glitch/core/ui/inline_name_field.dart';
import 'package:glitch/core/utils/timestamp_format.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/db/app_database.dart' show SavedServer;
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/repositories/repository_failure.dart';
import 'package:glitch/data/repositories/server_group.dart';
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/features/home/application/home_notifier.dart';
import 'package:glitch/features/home/presentation/advanced_home.dart';
import 'package:glitch/features/home/presentation/servers_table.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../../support/advanced_home_harness.dart';
import '../../support/fixtures.dart';
import '../../support/favourites_harness.dart';
import '../../support/pump_screen.dart';
import '../../support/subscription_details_fixture.dart';

final _labels = AppLocale.en.translations;

class _DelayedRestore extends HomeController {
  final ready = Completer<bool>();

  @override
  Future<Result<void, RepositoryFailure>> restoreServer(
    SavedServer server,
  ) async {
    if (!await ready.future) return Err(ServerMissing(server.id));
    return super.restoreServer(server);
  }
}

void main() {
  setUpAll(loadAppFonts);

  group('the servers table', () {
    testWidgets('a server line shows the run\'s ping before the store is '
        'written', (tester) async {
      final store = await storeWithGroups(
        names: ['Alpha'],
        remoteNames: ['Beta'],
      );
      await pumpAdvancedHome(tester, db: store.db, groups: store.groups);
      final server = store.groups.first.servers.single;
      expect(find.text('42'), findsNothing);

      advancedHomeContainer(tester).read(unstoredPingsProvider.notifier).add([
        ServerPing(serverId: server.id, alive: true, delayMs: 42),
      ]);
      await tester.pump();

      expect(find.text('42'), findsOneWidget);
    });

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

    testWidgets('measures every group from the pulse of its header', (
      tester,
    ) async {
      final store = await storeWithGroups(
        names: ['Alpha'],
        remoteNames: ['Beta', 'Gamma'],
      );
      await pumpAdvancedHome(tester, db: store.db, groups: store.groups);

      expect(
        find.bySemanticsLabel(_labels.serverSelection.summary.checkPing),
        findsNWidgets(2),
      );
    });

    testWidgets('picks the server of a row', (tester) async {
      final store = await storeWithGroups(names: ['Alpha', 'Bravo']);
      await pumpAdvancedHome(tester, db: store.db, groups: store.groups);

      await tester.tap(find.text('Bravo'));
      await pumpFrames(tester);

      final selection =
          advancedHomeContainer(tester).read(homeControllerProvider).selection;
      expect(selection, isA<SelectedServer>());
      expect(
        (selection! as SelectedServer).serverId,
        store.groups.first.servers.last.id,
      );
    });

    testWidgets('keeps the groups in the order they were added, not by use', (
      tester,
    ) async {
      final store = await storeWithGroups(
        names: ['Alpha'],
        remoteNames: ['Beta'],
      );
      final [own, remote] = store.groups;
      final usedLast = ProviderWithServers(
        provider: remote.provider.copyWith(
          lastUsedAt: Value(DateTime.utc(2026, 9)),
        ),
        servers: remote.servers,
      );
      await pumpAdvancedHome(tester, db: store.db, groups: [own, usedLast]);

      expect(
        tester.getTopLeft(find.text('Alpha')).dy,
        lessThan(tester.getTopLeft(find.text('Beta')).dy),
      );
    });

    testWidgets('fills the selected line with surface3 and draws no ring', (
      tester,
    ) async {
      final store = await storeWithGroups(names: ['Alpha', 'Bravo']);
      await pumpAdvancedHome(tester, db: store.db, groups: store.groups);
      await tester.tap(find.text('Alpha'));
      await pumpFrames(tester);

      final line = find.ancestor(
        of: find.text('Alpha'),
        matching: find.byType(GlitchSurface),
      );
      final colors = tester.element(find.byType(AdvancedHome)).tokens.colors;
      final fill = tester.widget<AnimatedContainer>(
        find
            .descendant(of: line, matching: find.byType(AnimatedContainer))
            .first,
      );

      expect((fill.decoration! as BoxDecoration).color, colors.surface3);
      expect(fill.foregroundDecoration, isNull);
    });

    testWidgets('draws a selected line apart from a hovered one', (
      tester,
    ) async {
      final store = await storeWithGroups(names: ['Alpha', 'Bravo']);
      await pumpAdvancedHome(tester, db: store.db, groups: store.groups);
      await tester.tap(find.text('Alpha'));
      await pumpFrames(tester);

      Color? fillOfLine(String name) {
        final line = find.ancestor(
          of: find.text(name),
          matching: find.byType(GlitchSurface),
        );
        final fill = tester.widget<AnimatedContainer>(
          find
              .descendant(of: line, matching: find.byType(AnimatedContainer))
              .first,
        );
        return (fill.decoration! as BoxDecoration).color;
      }

      final colors = tester.element(find.byType(AdvancedHome)).tokens.colors;

      final pointer = await hoverOver(tester, find.text('Bravo'));
      await pumpFrames(tester);
      expect(fillOfLine('Bravo'), colors.surface);
      expect(fillOfLine('Alpha'), colors.surface3);

      await pointer.moveTo(tester.getCenter(find.text('Alpha')));
      await pumpFrames(tester);
      expect(fillOfLine('Alpha'), colors.surface3);
      expect(fillOfLine('Alpha'), isNot(colors.surface));
    });

    testWidgets('picks the balancer of a group by its chip', (tester) async {
      final store = await storeWithGroups(remoteNames: ['Beta', 'Gamma']);
      await pumpAdvancedHome(tester, db: store.db, groups: store.groups);

      await tester.tap(find.text(_labels.serverSelection.auto.chip));
      await pumpFrames(tester);

      expect(
        advancedHomeContainer(
          tester,
        ).read(homeControllerProvider).selectedGroupAuto,
        ProviderGroupKey(store.groups.last.provider.id),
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
      expect(find.textContaining(_labels.balancer.leastping), findsNothing);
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
        advancedHomeContainer(tester).read(homeControllerProvider).selection,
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

    for (final count in [1, 2]) {
      testWidgets(
        'focus moves within a group before it disappears with $count other servers',
        (tester) async {
          final store = await storeWithGroups(
            names: ['Alpha'],
            remoteNames: ['Beta', if (count > 1) 'Gamma'],
          );
          final live = LiveGroups(advancedHomeContainer);
          addTearDown(live.stream.close);
          await pumpAdvancedHome(
            tester,
            db: store.db,
            groups: store.groups,
            groupsStream: live.stream.stream,
          );
          await live.push(tester);
          FocusNode node(String name) =>
              Focus.of(tester.element(find.text(name).first));
          node('Alpha').requestFocus();
          await tester.pump();
          expect(node('Alpha').hasFocus, isTrue);
          node(_labels.serverSelection.myOwnServers).requestFocus();
          await tester.pump();
          expect(node(_labels.serverSelection.myOwnServers).hasFocus, isTrue);
          live.stream.add([store.groups.last]);
          await pumpFrames(tester);
          if (count == 1) {
            expect(
              tester
                  .widget<EditableText>(find.byType(EditableText))
                  .focusNode
                  .hasFocus,
              isTrue,
            );
          } else {
            expect(node(_labels.serverSelection.auto.title).hasFocus, isTrue);
          }
        },
      );
    }

    Future<LiveGroups> deleteLast(
      WidgetTester tester, {
      _DelayedRestore? controller,
    }) async {
      final store = await storeWithGroups(
        names: ['Alpha'],
        remoteNames: ['Beta', 'Gamma'],
      );
      final live = LiveGroups(advancedHomeContainer);
      addTearDown(live.stream.close);
      await pumpAdvancedHome(
        tester,
        db: store.db,
        extra: [
          if (controller != null)
            homeControllerProvider.overrideWith(() => controller),
        ],
        groups: store.groups,
        groupsStream: live.stream.stream,
      );
      await live.push(tester);
      await tester.tap(find.byType(GlitchOptionsMenu).at(1));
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

      await live.push(tester);
      expect(find.text('Alpha'), findsNothing);
      expect(find.byType(GlitchToast), findsOneWidget);
      expect(find.text(_labels.home.deleteServer.undo), findsOneWidget);
      expect(find.text(_labels.serverSelection.myOwnServers), findsOneWidget);
      return live;
    }

    testWidgets(
      'Undo retains the group until the last own server is restored',
      (tester) async {
        final controller = _DelayedRestore();
        final live = await deleteLast(tester, controller: controller);
        await tester.tap(find.text(_labels.home.deleteServer.undo));
        await pumpFrames(tester);
        expect(find.text(_labels.home.deleteServer.undo), findsNothing);
        expect(find.text(_labels.serverSelection.myOwnServers), findsOneWidget);
        controller.ready.complete(true);
        await pumpFrames(tester);
        await live.push(tester);
        expect(find.text('Alpha'), findsOneWidget);
        expect(find.text(_labels.serverSelection.myOwnServers), findsOneWidget);
        expect(advancedHomeContainer(tester).read(serverUndoProvider), 0);
      },
    );

    testWidgets('every list during Undo includes My servers', (tester) async {
      final live = await deleteLast(tester);
      final container = advancedHomeContainer(tester);
      final updates = container
          .read(configRepositoryProvider)
          .watchProviders()
          .listen(live.stream.add);
      await pumpFrames(tester);
      final ownCounts = <int?>[];
      final subscription = container.listen(serverGroupsProvider(), (
        _,
        groups,
      ) {
        final own =
            groups.requireValue
                .where((group) => group.kind == ServerGroupKind.user)
                .firstOrNull;
        ownCounts.add(own?.members.length);
      }, fireImmediately: true);

      await tester.tap(find.text(_labels.home.deleteServer.undo));
      await pumpFrames(tester);
      subscription.close();
      unawaited(updates.cancel());
      await tester.pump();

      expect(find.text('Alpha'), findsOneWidget);
      expect(container.read(serverUndoProvider), 0);
      expect(ownCounts.first, 0);
      expect(ownCounts.last, 1);
      expect(ownCounts, everyElement(isNotNull));
    });

    testWidgets('a failed Undo releases the empty group', (tester) async {
      final controller = _DelayedRestore();
      await deleteLast(tester, controller: controller);
      await tester.tap(find.text(_labels.home.deleteServer.undo));
      await pumpFrames(tester);
      controller.ready.complete(false);
      await pumpFrames(tester);
      expect(find.text(_labels.serverSelection.myOwnServers), findsNothing);
      expect(advancedHomeContainer(tester).read(serverUndoProvider), 0);
    });

    testWidgets('newer toasts pushing out Undo release the empty group', (
      tester,
    ) async {
      await deleteLast(tester);
      final toasts =
          GlitchToastMessenger.maybeOf(
            tester.element(find.byType(ServersTable)),
          )!;
      for (var index = 0; index < GlitchToast.stackDepth; index++) {
        toasts.show(type: GlitchToastType.success, message: 'Toast $index');
      }
      await pumpFrames(tester);
      expect(find.text(_labels.home.deleteServer.undo), findsNothing);
      expect(find.text(_labels.serverSelection.myOwnServers), findsNothing);
    });

    testWidgets('the group leaves when Undo expires', (tester) async {
      await deleteLast(tester);
      await tester.pump(const Duration(seconds: 10));
      await pumpFrames(tester);
      expect(find.text(_labels.home.deleteServer.undo), findsNothing);
      expect(find.text(_labels.serverSelection.myOwnServers), findsNothing);
    });

    testWidgets('names the menu of a header and of an own server', (
      tester,
    ) async {
      final store = await storeWithGroups(names: ['Alpha']);
      await pumpAdvancedHome(tester, db: store.db, groups: store.groups);

      expect(
        find.bySemanticsLabel(_labels.accessibility.moreOptions),
        findsNWidgets(2),
      );
    });

    testWidgets('offers a server a subscription holds only its favourite and '
        'its ping', (tester) async {
      final store = await storeWithGroups(remoteNames: ['Beta']);
      await pumpAdvancedHome(tester, db: store.db, groups: store.groups);

      // Its servers are rewritten on every update, so there is nothing to
      // rename, share or delete.
      await tester.tap(find.byType(GlitchOptionsMenu).last);
      await pumpFrames(tester);

      expect(
        find.text(_labels.serverSelection.serverMenu.addFavourite),
        findsOneWidget,
      );
      expect(
        find.text(_labels.serverSelection.serverMenu.checkPing),
        findsOneWidget,
      );
      expect(find.text(_labels.home.rename), findsNothing);
      expect(
        find.text(_labels.serverSelection.serverMenu.editConfig),
        findsNothing,
      );
      expect(find.text(_labels.serverSelection.share), findsNothing);
      expect(find.text(_labels.deviceLink.sendToTv), findsNothing);
      expect(find.text(_labels.home.delete), findsNothing);
    });

    testWidgets('opens the details of a subscription from its menu', (
      tester,
    ) async {
      final store = await storeWithGroups(remoteNames: ['Beta']);
      await pumpAdvancedHome(
        tester,
        db: store.db,
        groups: store.groups,
        extra: [
          detailsOverride(
            securenetDetails(providerId: store.groups.last.provider.id),
          ),
        ],
      );

      // The header's menu is the first of the table; Favourites has none.
      await tester.tap(find.byType(GlitchOptionsMenu).first);
      await pumpFrames(tester);
      await tester.tap(find.text(_labels.serverSelection.details));
      await pumpFrames(tester);

      expect(find.text(_labels.subscriptionDetails.title), findsOneWidget);
    });

    testWidgets('opens Send to TV for a subscription from its menu, with its '
        'name at the top and no ←', (tester) async {
      final store = await storeWithGroups(remoteNames: ['Beta']);
      await pumpAdvancedHome(tester, db: store.db, groups: store.groups);

      await tester.tap(find.byType(GlitchOptionsMenu).first);
      await pumpFrames(tester);
      await tester.tap(find.text(_labels.deviceLink.sendToTv));
      await pumpFrames(tester);

      final name = find.descendant(
        of: find.byType(GlitchDrawer),
        matching: find.text('Remote'),
      );
      expect(name, findsOneWidget);
      expect(
        tester.getTopLeft(name).dy,
        lessThan(tester.getTopLeft(find.text(_labels.deviceLink.address)).dy),
      );
      expect(find.byIcon(const AppIcons().back), findsNothing);
    });

    testWidgets('keeps the head and a line on one set of column edges when '
        'the window is wider than the frame', (tester) async {
      final head = _labels.serverSelection.table;
      final framed = await storeWithGroups(names: ['Alpha']);
      await pumpAdvancedHome(tester, db: framed.db, groups: framed.groups);
      final updatedEdgeAtFrame =
          tester.getTopRight(find.text(head.updated.toUpperCase())).dx;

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
          tester.getTopRight(find.text(caption.toUpperCase())).dx,
          tester.getTopRight(line).dx,
          reason: caption,
        );
      }
      expect(
        tester.getTopLeft(find.text(head.server.toUpperCase())).dx,
        tester.getTopLeft(find.byType(CountryFlag).first).dx,
      );
      expect(
        tester.getTopRight(find.text(head.updated.toUpperCase())).dx,
        updatedEdgeAtFrame + wideAdvancedExtraWidth,
      );
    });

    // The goldens are drawn at scale 1 and cannot see the columns outgrow the
    // table at a larger one.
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
          tester.getTopRight(find.text(head.updated.toUpperCase())).dx,
          lessThanOrEqualTo(tester.getTopRight(find.byType(ServersTable)).dx),
        );
      });
    }
  });
}
