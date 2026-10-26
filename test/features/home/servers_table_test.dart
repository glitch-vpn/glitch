// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/result.dart';
import 'package:glitch_vpn/core/theme/glitch_tokens.dart';
import 'package:glitch_vpn/core/ui/copy_glyph.dart';
import 'package:glitch_vpn/core/ui/glitch_button.dart';
import 'package:glitch_vpn/core/ui/glitch_dialog.dart';
import 'package:glitch_vpn/core/ui/glitch_options_menu.dart';
import 'package:glitch_vpn/core/ui/glitch_toast.dart';
import 'package:glitch_vpn/core/ui/inline_name_field.dart';
import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:glitch_vpn/data/db/tables.dart';
import 'package:glitch_vpn/data/repositories/active_connection.dart';
import 'package:glitch_vpn/data/repositories/config_repository.dart';
import 'package:glitch_vpn/data/repositories/repository_failure.dart';
import 'package:glitch_vpn/data/repositories/server_selection.dart';
import 'package:glitch_vpn/data/repositories/settings_repository.dart';
import 'package:glitch_vpn/data/sources/parsed_server.dart';
import 'package:glitch_vpn/features/home/application/home_notifier.dart';
import 'package:glitch_vpn/features/home/presentation/advanced_home.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';
import 'package:glitch_vpn_core/vpn_stats_channel.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart';

import '../../support/fake_vpn_service.dart';
import '../../support/home_harness.dart';
import '../../support/pump_screen.dart';

final _labels = AppLocale.en.translations;

/// A store of its own with the group of own configs holding [names] and a
/// subscription group holding [remoteNames], read back as the screen reads
/// them.
Future<({AppDatabase db, List<ProviderWithServers> groups})> _store({
  List<String> names = const [],
  List<String> remoteNames = const [],
  bool remoteFolded = false,
}) async {
  final db = inMemoryStore();
  final manual = await (db.select(db.providers)..limit(1)).getSingle();
  final remote = await db
      .into(db.providers)
      .insertReturning(
        ProvidersCompanion.insert(
          name: 'Remote',
          kind: ProviderKind.subscription,
          folded: Value(remoteFolded),
        ),
      );

  Future<List<SavedServer>> add(ConfigProvider provider, List<String> list) =>
      Future.wait([
        for (final (index, name) in list.indexed)
          db
              .into(db.servers)
              .insertReturning(
                ServersCompanion.insert(
                  providerId: provider.id,
                  rawLink: 'vless://uuid@$name.example.com:443#$name',
                  protocol: ServerProtocol.vless,
                  name: name,
                  host: '$name.example.com',
                  port: 443,
                  sortIndex: Value(index),
                  addedAt: DateTime.utc(2026),
                ),
              ),
      ]);

  return (
    db: db,
    groups: [
      ProviderWithServers(provider: manual, servers: await add(manual, names)),
      if (remoteNames.isNotEmpty)
        ProviderWithServers(
          provider: remote,
          servers: await add(remote, remoteNames),
        ),
    ],
  );
}

Future<void> _pumpTable(
  WidgetTester tester, {
  required AppDatabase db,
  required List<ProviderWithServers> groups,
  FakeVpnService? vpn,
  List<Override> extra = const [],
}) {
  final service = vpn ?? FakeVpnService();
  return pumpHome(
    tester,
    root: const AdvancedHome(),
    mode: ShellMode.desktopAdvanced,
    overrides: [
      ...homeOverrides(
        vpn: service,
        db: db,
        active: ActiveConnection(service, SettingsRepository(db)),
        groups: groups,
      ),
      ...extra,
    ],
  );
}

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
      final store = await _store(
        names: ['Alpha'],
        remoteNames: ['Beta', 'Gamma'],
      );
      await _pumpTable(tester, db: store.db, groups: store.groups);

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
      final store = await _store(
        names: ['Alpha'],
        remoteNames: ['Beta', 'Gamma'],
      );
      await _pumpTable(tester, db: store.db, groups: store.groups);

      expect(find.text(_labels.serverSelection.auto.chip), findsOneWidget);
    });

    testWidgets('picks the server of a row', (tester) async {
      final store = await _store(names: ['Alpha', 'Bravo']);
      await _pumpTable(tester, db: store.db, groups: store.groups);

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

    testWidgets('picks the balancer of a group by its chip', (tester) async {
      final store = await _store(remoteNames: ['Beta', 'Gamma']);
      await _pumpTable(tester, db: store.db, groups: store.groups);

      await tester.tap(find.text(_labels.serverSelection.auto.chip));
      await pumpFrames(tester);

      expect(
        _container(
          tester,
        ).read(homeControllerProvider).selectedBalancerProviderId,
        store.groups.last.provider.id,
      );
    });

    testWidgets('narrows the groups to what the search found', (tester) async {
      final store = await _store(names: ['Alpha'], remoteNames: ['Beta']);
      await _pumpTable(tester, db: store.db, groups: store.groups);

      await tester.enterText(find.byType(TextField), 'beta');
      await pumpFrames(tester);

      expect(find.text('Beta'), findsOneWidget);
      expect(find.text('Alpha'), findsNothing);
      expect(find.text(_labels.serverSelection.myOwnServers), findsNothing);
    });

    testWidgets('draws a folded group as its header alone', (tester) async {
      final store = await _store(remoteNames: ['Beta'], remoteFolded: true);
      await _pumpTable(tester, db: store.db, groups: store.groups);

      expect(find.text('Remote'), findsOneWidget);
      expect(find.text('Beta'), findsNothing);
    });

    testWidgets('stores a fold when a header is tapped', (tester) async {
      final store = await _store(remoteNames: ['Beta']);
      await _pumpTable(tester, db: store.db, groups: store.groups);

      await tester.tap(find.text('Remote'));
      await pumpFrames(tester);

      final stored =
          await (store.db.select(store.db.providers)..where(
            (p) => p.id.equals(store.groups.last.provider.id),
          )).getSingle();
      expect(stored.folded, isTrue);
    });

    testWidgets('stores the unfolding of a folded group', (tester) async {
      final store = await _store(remoteNames: ['Beta'], remoteFolded: true);
      await _pumpTable(tester, db: store.db, groups: store.groups);

      await tester.tap(find.text('Remote'));
      await pumpFrames(tester);

      final stored =
          await (store.db.select(store.db.providers)..where(
            (p) => p.id.equals(store.groups.last.provider.id),
          )).getSingle();
      expect(stored.folded, isFalse);
    });

    testWidgets('renames an own server where it stands', (tester) async {
      final store = await _store(names: ['Alpha']);
      await _pumpTable(tester, db: store.db, groups: store.groups);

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
      final store = await _store(names: ['Alpha']);
      await _pumpTable(tester, db: store.db, groups: store.groups);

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
      final store = await _store(remoteNames: ['Beta']);
      await _pumpTable(tester, db: store.db, groups: store.groups);

      // The subscription's header alone: its servers are rewritten on every
      // update, so there is nothing to rename or delete.
      expect(find.byType(GlitchOptionsMenu), findsOneWidget);
    });

    testWidgets('refreshes a subscription from its menu', (tester) async {
      _CountingRefresh.refreshed.clear();
      final store = await _store(remoteNames: ['Beta']);
      await _pumpTable(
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
  });

  group('the details column', () {
    String? clipboard;

    setUp(() {
      clipboard = null;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, (call) async {
            if (call.method == 'Clipboard.setData') {
              clipboard = (call.arguments as Map)['text'] as String?;
            }
            return null;
          });
    });

    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, null);
    });

    testWidgets('reads «-» and Not connected without a session', (
      tester,
    ) async {
      final store = await _store(names: ['Alpha']);
      await _pumpTable(tester, db: store.db, groups: store.groups);

      expect(find.text(_labels.home.status.notConnected), findsOneWidget);
      expect(find.text('-'), findsNWidgets(6));
    });

    testWidgets('shows the session and confirms a copy on the glyph', (
      tester,
    ) async {
      final store = await _store(names: ['Alpha']);
      final vpn = FakeVpnService();
      await _pumpTable(tester, db: store.db, groups: store.groups, vpn: vpn);
      await tester.tap(find.text('Alpha'));
      await pumpFrames(tester);

      vpn.emit(VpnStatus.connected);
      // The column listens once a session is up; a broadcast event sent
      // before that is lost.
      await pumpFrames(tester);
      vpn.emitStats(VpnStats.now(4404019, 439398, 1438000));
      vpn.emitExternalIp(ipv4: '203.0.113.7', ipv6: '2001:db8::1');
      await pumpFrames(tester);

      expect(find.text('23m 58s'), findsOneWidget);
      expect(find.text('4.2 MB'), findsOneWidget);
      expect(find.text('429 KB'), findsOneWidget);
      expect(find.text('203.0.113.7'), findsOneWidget);
      expect(find.text('2001:db8::1'), findsOneWidget);

      await tester.tap(find.byType(CopyGlyph).first);
      await pumpFrames(tester);

      expect(clipboard, '203.0.113.7');
      final glyph = tester.widget<Icon>(
        find.descendant(
          of: find.byType(CopyGlyph).first,
          matching: find.byType(Icon),
        ),
      );
      final icons = tester.element(find.byType(AdvancedHome)).tokens.icons;
      expect(glyph.icon, icons.check);

      await tester.pump(GlitchButton.copiedDuration);
      await pumpFrames(tester);
    });

    testWidgets('says why an address is missing and offers nothing to copy', (
      tester,
    ) async {
      final store = await _store(names: ['Alpha']);
      final vpn = FakeVpnService();
      await _pumpTable(tester, db: store.db, groups: store.groups, vpn: vpn);

      vpn.emit(VpnStatus.connected);
      await pumpFrames(tester);

      expect(
        find.text(_labels.connectionInfo.address.pending),
        findsNWidgets(2),
      );
      await tester.tap(find.byType(CopyGlyph).first);
      await pumpFrames(tester);
      expect(clipboard, isNull);
    });
  });
}
