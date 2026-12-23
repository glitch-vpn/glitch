// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/core/ui/glitch_button.dart';
import 'package:glitch/core/ui/ping_gauge.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/ping_runs.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/repositories/repository_failure.dart';
import 'package:glitch/data/repositories/server_group.dart';
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/data/server_choice.dart';
import 'package:glitch/features/home/application/home_notifier.dart';
import 'package:glitch/features/home/presentation/ping_all_button.dart';
import 'package:glitch/features/home/presentation/provider_servers.dart';
import 'package:glitch/features/home/presentation/server_selection_panel.dart';
import 'package:glitch/features/home/presentation/servers_table.dart';
import 'package:glitch/features/home/presentation/tv/tv_home.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../../support/fake_vpn_service.dart';
import '../../support/fixtures.dart';
import '../../support/home_harness.dart';
import '../../support/pump_screen.dart';
import '../../support/tv_harness.dart';

const _count = 2000;

List<SavedServer> _servers(int count) => [
  for (var index = 0; index < count; index++)
    savedServer(
      index + 1,
      'n${index.toString().padLeft(4, '0')}',
      countryCode: 'nl',
    ),
];

List<ProviderWithServers> _groups(int count) => [
  ProviderWithServers(provider: manualProvider, servers: _servers(count)),
];

class _ServesGroups extends ConfigRepository {
  _ServesGroups(super.db, super.active, this.groups);

  final List<ProviderWithServers> groups;

  @override
  Future<List<ProviderWithServers>> loadProviders() async => groups;

  @override
  Future<ProviderWithServers?> loadProvider(int providerId) async =>
      groups.where((group) => group.provider.id == providerId).firstOrNull;

  @override
  Future<Result<void, RepositoryFailure>> savePings(
    Iterable<ServerPing> pings,
  ) async => const Ok(null);
}

var sorts = 0;
var scans = 0;

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  if (binding is AutomatedTestWidgetsFlutterBinding) {
    binding.defaultTestTimeout = const Timeout(Duration(minutes: 1));
  }

  setUpAll(loadAppFonts);

  setUp(() {
    sorts = 0;
    scans = 0;
    onServerListSort = () => sorts++;
    onServerListScan = () => scans++;
    debugPingRowBuild = null;
  });

  tearDown(() {
    onServerListSort = null;
    onServerListScan = null;
    debugPingRowBuild = null;
    _openVpn?.endPingRun();
    _openVpn = null;
  });

  group('a result window rebuilds only the rows it touched', () {
    testWidgets('the provider list', (tester) async {
      await _burst(tester, const _ProviderList(), ShellMode.mobile);
    });

    testWidgets('the choice list', (tester) async {
      await _burst(
        tester,
        CustomScrollView(
          slivers: [
            ServerChoiceBody(
              group: ProviderGroupKey(manualProvider.id),
              now: DateTime.utc(2026, 8, 26),
              onShare: (_) {},
              onSendToTv: (_) {},
              onPicked: () {},
            ),
          ],
        ),
        ShellMode.mobile,
      );
    });

    testWidgets('the table', (tester) async {
      await _burst(
        tester,
        const ServersTable(),
        ShellMode.desktopAdvanced,
        size: const Size(1400, 800),
      );
    });

    testWidgets('the television', (tester) async {
      await _burst(tester, null, ShellMode.television);
    });
  });

  group('a press on the running face stops the run', () {
    testWidgets('on the phone', (tester) async {
      await _stopByTap(
        tester,
        CustomScrollView(
          slivers: [
            ServerChoiceBody(
              group: ProviderGroupKey(manualProvider.id),
              now: DateTime.utc(2026, 8, 26),
              onShare: (_) {},
              onSendToTv: (_) {},
              onPicked: () {},
            ),
          ],
        ),
        ShellMode.mobile,
      );
    });

    testWidgets('on the desktop', (tester) async {
      await _stopByTap(
        tester,
        CustomScrollView(
          slivers: [
            ServerChoiceBody(
              group: ProviderGroupKey(manualProvider.id),
              now: DateTime.utc(2026, 8, 26),
              onShare: (_) {},
              onSendToTv: (_) {},
              onPicked: () {},
            ),
          ],
        ),
        ShellMode.desktopSimple,
      );
    });

    testWidgets('on the table', (tester) async {
      await _stopByTap(
        tester,
        const ServersTable(),
        ShellMode.desktopAdvanced,
        size: const Size(1400, 800),
      );
    });

    testWidgets('on the tablet', (tester) async {
      await _stopByTap(
        tester,
        const _LabelledPing(),
        ShellMode.tablet,
        rows: false,
      );
    });

    testWidgets('on the television, with OK', (tester) async {
      final vpn = FakeVpnService()..holdPingRun = true;
      final run = await _open(
        tester,
        vpn,
        null,
        ShellMode.television,
        count: 3,
      );
      expect(find.byType(PingGauge), findsOneWidget);

      final button = tester.widget<GlitchButton>(
        find.ancestor(
          of: find.byType(PingGauge),
          matching: find.byType(GlitchButton),
        ),
      );
      button.focusNode!.requestFocus();
      await tester.pump();
      final pingSpot = focusedSpot();
      expect(pingSpot, isNotNull);
      await tester.sendKeyEvent(LogicalKeyboardKey.select);
      await tester.pump();
      expect(vpn.pingCancelCount, 1);
      expect(focusedSpot(), pingSpot);
      expect(button.focusNode!.hasFocus, isTrue);

      await _end(tester, vpn, run);
      expect(focusedSpot(), pingSpot);
      expect(button.focusNode!.hasFocus, isTrue);
    });
  });

  testWidgets('the running face names how far the run is', (tester) async {
    final vpn = FakeVpnService()..holdPingRun = true;
    final run = await _open(
      tester,
      vpn,
      const _NamedPing(),
      ShellMode.mobile,
      count: 4241,
      rows: false,
    );
    final container = ProviderScope.containerOf(
      tester.element(find.byType(PingAllButton)),
    );
    final key = ProviderGroupKey(manualProvider.id);
    container.read(pingRunsProvider.notifier).arrived(key, [
      for (var id = 1; id <= 1800; id++) id,
    ]);
    await tester.pump();

    expect(find.byTooltip('Stop ping, 1,800 of 4,241'), findsOneWidget);
    // The name sits on the button. The tooltip's own node has no label, so
    // reading it walks up to an empty one.
    expect(
      find.descendant(
        of: find.byType(PingAllButton),
        matching: find.bySemanticsLabel('Stop ping, 1,800 of 4,241'),
      ),
      findsOneWidget,
    );

    await _end(tester, vpn, run);
  });

  testWidgets('a worded resting button gives no tooltip repeating its word', (
    tester,
  ) async {
    final vpn = FakeVpnService()..holdPingRun = true;
    final run = await _open(
      tester,
      vpn,
      const _LabelledPing(),
      ShellMode.tablet,
      count: 3,
      rows: false,
    );
    expect(find.byTooltip('Ping all'), findsNothing);
    expect(find.byTooltip(RegExp('^Stop ping')), findsOneWidget);

    await _end(tester, vpn, run);
    await tester.pump();
    expect(find.text('Ping all'), findsWidgets);
    expect(find.byTooltip('Ping all'), findsNothing);
  });
}

/// Pumps [root] over a group of [_count] servers, opens a run, and checks a
/// burst rebuilds the gauge and the rows whose servers arrived.
Future<void> _burst(
  WidgetTester tester,
  Widget? root,
  ShellMode mode, {
  Size? size,
}) async {
  final builds = <int, int>{};
  debugPingRowBuild = (id) => builds[id] = (builds[id] ?? 0) + 1;
  final vpn = FakeVpnService()..holdPingRun = true;
  final run = await _open(tester, vpn, root, mode, size: size, count: _count);

  expect(builds.containsKey(1), isTrue);
  final before = Map<int, int>.of(builds);
  final sortsBefore = sorts;
  final scansBefore = scans;
  vpn.emitPing(index: 0, alive: true, delayMs: 12);
  for (var index = 500; index < 520; index++) {
    vpn.emitPing(index: index, alive: true, delayMs: 20);
  }
  await tester.pump(const Duration(milliseconds: 80));

  expect(
    builds[1],
    greaterThan(before[1]!),
    reason: 'the row whose result arrived',
  );
  for (final entry in before.entries) {
    if (entry.key == 1) continue;
    expect(builds[entry.key], entry.value, reason: 'row ${entry.key}');
  }
  expect(builds[501], isNull);
  expect(sorts, sortsBefore);
  expect(scans, scansBefore);
  expect(find.byType(PingGauge), findsWidgets);

  await _end(tester, vpn, run);
}

Future<void> _stopByTap(
  WidgetTester tester,
  Widget root,
  ShellMode mode, {
  Size? size,
  bool rows = true,
}) async {
  final vpn = FakeVpnService()..holdPingRun = true;
  final run = await _open(
    tester,
    vpn,
    root,
    mode,
    size: size,
    count: 3,
    rows: rows,
  );
  expect(find.byType(PingGauge), findsWidgets);
  await tester.tap(find.byType(PingGauge).first);
  await tester.pump();
  expect(vpn.pingCancelCount, 1);
  await _end(tester, vpn, run);
}

/// The run, held open. Wrapped so awaiting [_open] does not wait for it.
class _Run {
  _Run(this.measuring);

  final Future<Result<void, RepositoryFailure>> measuring;
}

/// The service of the run [_open] started. A test that fails first still
/// closes it, so the next test is not left with the probe's stream.
FakeVpnService? _openVpn;

/// A home controller that opens on [group] and ends a ping run still going
/// when the tree is disposed.
class _GroupOpen extends HomeController {
  _GroupOpen(this.group);

  final GroupKey group;

  @override
  HomeState build() => super.build().withSelection(SelectedBalancer(group));
}

/// Stops [run] the way a second press does, closes the held probe, and pumps
/// until the run has answered. The test clock moves when a frame is pumped,
/// so awaiting the run on its own never reaches the answer.
Future<void> _end(WidgetTester tester, FakeVpnService vpn, _Run run) async {
  final buttons = find.byType(PingAllButton);
  if (buttons.evaluate().isNotEmpty) {
    final container = ProviderScope.containerOf(tester.element(buttons.first));
    final home = container.read(homeControllerProvider);
    final notifier = container.read(homeControllerProvider.notifier);
    if (home.pingingEveryProvider) {
      unawaited(notifier.measureEveryProviderPings());
    } else if (home.pinging.isNotEmpty) {
      unawaited(notifier.measureGroupPings(home.pinging.first));
    }
  }
  vpn.endPingRun();
  var finished = false;
  Object? failure;
  unawaited(
    run.measuring.then(
      (_) => finished = true,
      onError: (Object error, StackTrace _) {
        finished = true;
        failure = error;
      },
    ),
  );
  for (var frame = 0; frame < 30 && !finished; frame++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  expect(finished, isTrue, reason: 'the run ended');
  if (failure != null) throw failure!;
}

/// Opens a ping run of the manual group and pumps until its gauge is up.
Future<_Run> _open(
  WidgetTester tester,
  FakeVpnService vpn,
  Widget? root,
  ShellMode mode, {
  Size? size,
  required int count,
  bool rows = true,
}) async {
  _openVpn = vpn;
  final groups = _groups(count);
  const host = Key('ping-host');
  final opened = homeControllerProvider.overrideWith(
    () => _GroupOpen(ProviderGroupKey(manualProvider.id)),
  );
  if (mode == ShellMode.television) {
    await pumpHomeOver(
      tester,
      vpn: vpn,
      groups: groups,
      subscriptions: const {},
      selection: null,
      extraOverrides: [_repository(groups), opened],
    );
  } else {
    await pumpHome(
      tester,
      root: KeyedSubtree(key: host, child: root!),
      mode: mode,
      size: size,
      overrides: [
        ...homeOverrides(vpn: vpn, groups: groups, subscriptions: const {}),
        opened,
        _repository(groups),
      ],
    );
  }

  final scope =
      mode == ShellMode.television ? find.byType(TvHome) : find.byKey(host);
  final container = ProviderScope.containerOf(tester.element(scope.first));
  final home = container.read(homeControllerProvider.notifier);
  home.pingShowWindow = const Duration(milliseconds: 40);
  final measuring = home.measureGroupPings(ProviderGroupKey(manualProvider.id));
  for (var frame = 0; frame < 40 && vpn.pingedLinks.isEmpty; frame++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
  expect(vpn.pingedLinks, isNotEmpty, reason: 'the run reached the core');
  if (rows) expect(find.text('n0000'), findsOneWidget);
  expect(find.byType(PingGauge), findsWidgets);
  return _Run(measuring);
}

Override _repository(List<ProviderWithServers> groups) =>
    configRepositoryProvider.overrideWith(
      (ref) => _ServesGroups(
        ref.watch(appDatabaseProvider),
        ref.watch(carriedServersProvider),
        groups,
      ),
    );

class _ProviderList extends ConsumerStatefulWidget {
  const _ProviderList();

  @override
  ConsumerState<_ProviderList> createState() => _ProviderListState();
}

class _ProviderListState extends ConsumerState<_ProviderList> {
  final _list = ScrollController();
  final _countries = ScrollController();
  final _inView = ValueNotifier<String?>(null);
  final _search = TextEditingController();

  @override
  void dispose() {
    _list.dispose();
    _countries.dispose();
    _inView.dispose();
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final stored = ref.watch(serverGroupsProvider()).value;
    if (stored == null) return const SizedBox.shrink();
    final group = stored.firstWhere(
      (item) => item.key == ProviderGroupKey(manualProvider.id),
    );
    final ranked = serversByPing(group.servers);
    final button = PingAllButton(
      group: group.key,
      restingName: context.t.serverSelection.pingAll,
      onPressed:
          () => ref
              .read(homeControllerProvider.notifier)
              .measureGroupPings(group.key),
    );
    final rows = ProviderServerRows.watch(
      ref,
      model: ProviderServersModel(
        tiles: const [],
        openId: group.key,
        groups: {group.key: group},
        subscriptions: const {},
        allServers: group.servers,
        layout: null,
      ),
      handlers: ProviderServersHandlers(
        update: (_) async {},
        pingAll:
            (listed) => ref
                .read(homeControllerProvider.notifier)
                .measureGroupPings(listed as GroupKey),
        pickAuto: (_) async {},
        pickServer: (_, _) async {},
        pickFoundServer: (_, _) async {},
        openTile: (_) {},
        searchText: _search,
        onSearch: (_) {},
        refreshEverySubscription: () async {},
        rename: (_) {},
        renamingServerId: null,
        failedUpdateId: null,
        scrollToCountry: (_) {},
        onUserScroll: (_) => false,
        listScroll: _list,
        countryScroll: _countries,
        countryInView: _inView,
      ),
      group: group,
    );
    return Column(
      children: [
        button,
        Expanded(
          child: CustomScrollView(
            controller: _list,
            slivers: [
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) => rows.row(context, ref, ranked[index]),
                  childCount: ranked.length,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Ping all in words, as the tablet holds it.
class _LabelledPing extends ConsumerWidget {
  const _LabelledPing();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return PingAllButton(
      group: ProviderGroupKey(manualProvider.id),
      labelled: true,
      restingName: context.t.serverSelection.pingAll,
      onPressed:
          () => ref
              .read(homeControllerProvider.notifier)
              .measureGroupPings(ProviderGroupKey(manualProvider.id)),
    );
  }
}

/// An icon Ping all whose accessibility name is the running count.
class _NamedPing extends ConsumerWidget {
  const _NamedPing();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return PingAllButton(
      group: ProviderGroupKey(manualProvider.id),
      restingName: context.t.serverSelection.pingAll,
      onPressed: () {},
    );
  }
}
