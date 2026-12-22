// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/ui/country_flag.dart';
import 'package:glitch/core/ui/glitch_search_field.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/server_choice.dart';
import 'package:glitch/features/home/application/home_notifier.dart';

import '../../support/advanced_home_harness.dart';
import '../../support/fake_vpn_service.dart';
import '../../support/fixtures.dart';
import '../../support/home_harness.dart';
import '../../support/lazy_list_rows.dart';
import '../../support/pump_screen.dart';

/// The goldens show a handful of rows, so they cannot see a table that builds
/// one widget for every server.
const _count = 4000;

List<SavedServer> _servers() => [
  for (var index = 0; index < _count; index++)
    savedServer(index + 1, 'n${index.toString().padLeft(4, '0')}'),
];

void main() {
  setUpAll(loadAppFonts);

  testWidgets(
    'K12 builds the rows in view and Tab reaches the first and the last',
    (tester) async {
      final servers = _servers();
      final groups = StreamController<List<ProviderWithServers>>();
      addTearDown(groups.close);
      groups.add([
        ProviderWithServers(provider: manualProvider, servers: servers),
      ]);

      await pumpAdvancedHome(
        tester,
        db: inMemoryStore(),
        groups: const [],
        groupsStream: groups.stream,
        vpn: FakeVpnService(),
      );
      var pumps = 0;
      while (find.text('n0000').evaluate().isEmpty && pumps < 40) {
        await tester.pump(const Duration(milliseconds: 100));
        pumps++;
      }

      final saved = [
        servers.first.copyWith(lastPingMs: const Value(12)),
        ...servers.skip(1),
      ];
      groups.add([
        ProviderWithServers(provider: manualProvider, servers: saved),
      ]);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      _expectInView(tester);
      expect(find.text('n0000'), findsOneWidget);
      expect(find.text('n3999'), findsNothing);

      await _focusServer(tester, 'n0000');
      await _shiftTabToSearch(tester);

      await _scrollToEnd(tester);
      expect(find.text('n3999'), findsOneWidget);
      _expectInView(tester);
      await _retreatAndReach(tester, 'n3999', backward: false);
      await _retreatAndReach(tester, 'n0000', backward: true);
      _expectInView(tester);
    },
    timeout: const Timeout(Duration(minutes: 5)),
  );

  testWidgets('a search over names already built reads only the rows in view, '
      'and a rebuild neither sorts nor scans a group', (tester) async {
    final reads = [0];
    final servers = [
      for (var index = 0; index < 600; index++)
        _ReadCounted(
          savedServer(index + 1, 'n${index.toString().padLeft(4, '0')}'),
          reads,
        ),
    ];
    final groups = StreamController<List<ProviderWithServers>>();
    addTearDown(groups.close);
    groups.add([
      ProviderWithServers(provider: manualProvider, servers: servers),
    ]);
    await pumpAdvancedHome(
      tester,
      db: inMemoryStore(),
      groups: const [],
      groupsStream: groups.stream,
    );
    var pumps = 0;
    while (find.text('n0000').evaluate().isEmpty && pumps < 40) {
      await tester.pump(const Duration(milliseconds: 100));
      pumps++;
    }

    final words = queryWords('n0599');
    for (final server in servers) {
      serverMatchesQuery(server, words);
    }

    reads[0] = 0;
    await tester.enterText(find.byType(EditableText), 'n0599');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.byType(CountryFlag), findsOneWidget);
    // The match is the group's last server, and only its row reads its name.
    expect(reads[0], lessThan(20));

    var sorts = 0;
    var scans = 0;
    onServerListSort = () => sorts++;
    onServerListScan = () => scans++;
    addTearDown(() {
      onServerListSort = null;
      onServerListScan = null;
    });
    reads[0] = 0;
    await advancedHomeContainer(
      tester,
    ).read(homeControllerProvider.notifier).selectAllProviders();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(reads[0], lessThan(20));
    expect((sorts, scans), (0, 0));
  });

  testWidgets('a refused ping of every server drops the held order', (
    tester,
  ) async {
    final slow = savedServer(1, 'Slow');
    final fast = savedServer(2, 'Fast');
    final groups = StreamController<List<ProviderWithServers>>();
    addTearDown(groups.close);
    groups.add([
      ProviderWithServers(provider: manualProvider, servers: [slow, fast]),
    ]);
    final vpn = FakeVpnService()..pingGate = Completer<void>();
    await pumpAdvancedHome(
      tester,
      db: inMemoryStore(),
      groups: const [],
      groupsStream: groups.stream,
      vpn: vpn,
    );
    var pumps = 0;
    while (find.text('Slow').evaluate().isEmpty && pumps < 40) {
      await tester.pump(const Duration(milliseconds: 100));
      pumps++;
    }

    final notifier = advancedHomeContainer(
      tester,
    ).read(homeControllerProvider.notifier);
    final pending = notifier.measureServerPing(fast);
    await tester.pump();
    groups.add([
      ProviderWithServers(
        provider: manualProvider,
        servers: [slow, fast.copyWith(lastPingMs: const Value(12))],
      ),
    ]);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(
      tester.getTopLeft(find.text('Slow')).dy,
      lessThan(tester.getTopLeft(find.text('Fast')).dy),
    );

    vpn.pingGate!.complete();
    vpn.pingRunFailed = true;
    await pending;
    await tester.pump();
    expect(
      tester.getTopLeft(find.text('Slow')).dy,
      lessThan(tester.getTopLeft(find.text('Fast')).dy),
    );

    await notifier.measureEveryProviderPings();
    await tester.pump();
    expect(
      tester.getTopLeft(find.text('Fast')).dy,
      lessThan(tester.getTopLeft(find.text('Slow')).dy),
    );
  });
}

void _expectInView(WidgetTester tester) {
  expectRowsFitTheViewport(
    tester,
    rows: find.byType(CountryFlag),
    total: _count,
    rowsOfSlack: 8,
    strideOf: (row) => (row.renderObject! as RenderBox).size.height,
  );
}

ScrollPosition _position(WidgetTester tester) =>
    scrollPositionOf(tester, find.byType(CountryFlag));

Future<void> _scrollToEnd(WidgetTester tester) =>
    jumpUntilVisible(tester, _position(tester), 'n3999');

Future<void> _retreatAndReach(
  WidgetTester tester,
  String name, {
  required bool backward,
}) async {
  final element = tester.element(find.byType(CountryFlag).first);
  final viewport =
      element.findAncestorRenderObjectOfType<RenderViewportBase>()!;
  final position = _position(tester);
  final retreat = cacheSpan(viewport);
  final target =
      backward
          ? retreat.clamp(0.0, position.maxScrollExtent)
          : (position.maxScrollExtent - retreat).clamp(
            0.0,
            position.maxScrollExtent,
          );
  position.jumpTo(target);
  await tester.pump();
  expect(find.text(name), findsNothing);

  final flags = find.byType(CountryFlag);
  await _focusFlag(tester, backward ? flags.first : flags.last);
  String? focused;
  final seen = <String?>[];
  for (var step = 0; step < 120 && focused != name; step++) {
    await _tab(tester, backward: backward);
    focused = _focusedServer();
    if (seen.isEmpty || seen.last != focused) seen.add(focused);
  }
  expect(focused, name, reason: seen.join(' -> '));
}

/// Shift+Tab from the first server passes the group's head and lands on the
/// search. A wrap onto the last built row never does.
Future<void> _shiftTabToSearch(WidgetTester tester) async {
  for (var step = 0; step < 24 && !_searchFocused(); step++) {
    await _tab(tester, backward: true);
    expect(_focusedServer(), isNot('n3999'));
  }
  expect(_searchFocused(), isTrue);
}

Future<void> _focusServer(WidgetTester tester, String name) async {
  final row = find.ancestor(of: find.text(name), matching: find.byType(Row));
  await _focusFlag(
    tester,
    find.descendant(of: row.first, matching: find.byType(CountryFlag)),
  );
}

Future<void> _focusFlag(WidgetTester tester, Finder flag) =>
    focusInside(tester, flag, deepest: true);

Future<void> _tab(WidgetTester tester, {required bool backward}) async {
  final before = FocusManager.instance.primaryFocus;
  if (backward) await tester.sendKeyDownEvent(LogicalKeyboardKey.shift);
  await tester.sendKeyEvent(LogicalKeyboardKey.tab);
  if (backward) await tester.sendKeyUpEvent(LogicalKeyboardKey.shift);
  // A row that is already built takes the key at once. One that is not built
  // is focused once the list has scrolled it in. The first pump runs the
  // callback the key scheduled.
  await tester.pump();
  for (
    var pump = 0;
    pump < 5 && FocusManager.instance.primaryFocus == before;
    pump++
  ) {
    await tester.pump();
  }
}

bool _searchFocused() {
  final context = FocusManager.instance.primaryFocus?.context;
  if (context == null) return false;
  return context.findAncestorWidgetOfExactType<GlitchSearchField>() != null;
}

String? _focusedServer() {
  final context = FocusManager.instance.primaryFocus?.context;
  if (context == null) return null;
  final own = _serverNameIn(context as Element);
  if (own != null) return own;
  String? name;
  context.visitAncestorElements((element) {
    final found = _serverNameIn(element);
    if (found == null) return true;
    name = found;
    return false;
  });
  return name;
}

String? _serverNameIn(Element root) {
  String? name;
  void visit(Element element) {
    if (name != null) return;
    final widget = element.widget;
    if (widget is Text) {
      final data = widget.data;
      if (data != null && RegExp(r'^n\d{4}$').hasMatch(data)) {
        name = data;
        return;
      }
    }
    element.visitChildren(visit);
  }

  visit(root);
  return name;
}

/// A server that counts how often its name is read, which building what a
/// search matches and drawing a row do.
class _ReadCounted extends SavedServer {
  _ReadCounted(SavedServer base, this.reads)
    : super(
        id: base.id,
        providerId: base.providerId,
        rawLink: base.rawLink,
        protocol: base.protocol,
        name: base.name,
        host: base.host,
        port: base.port,
        sortIndex: base.sortIndex,
        addedAt: base.addedAt,
        pendingRemoval: base.pendingRemoval,
        favourite: base.favourite,
      );

  final List<int> reads;

  @override
  String get name {
    reads[0]++;
    return super.name;
  }
}
