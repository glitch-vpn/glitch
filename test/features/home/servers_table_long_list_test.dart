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

import '../../support/advanced_home_harness.dart';
import '../../support/fake_vpn_service.dart';
import '../../support/fixtures.dart';
import '../../support/home_harness.dart';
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
}

/// The server rows a viewport can have built: the visible box, the cache on
/// both sides of it, and a few rows of slack for a head or a partial row.
void _expectInView(WidgetTester tester) {
  final rows = find.byType(CountryFlag);
  final count = rows.evaluate().length;
  expect(count, greaterThan(0));
  final element = tester.element(rows.first);
  final viewport = element.findAncestorRenderObjectOfType<RenderViewportBase>();
  expect(viewport, isNotNull);
  final height = viewport!.size.height;
  expect(height.isFinite, isTrue);
  final row = tester.renderObject<RenderBox>(rows.first);
  final stride = row.size.height;
  expect(stride, greaterThan(0));
  final cacheExtent = RenderAbstractViewport.defaultCacheExtent;
  const rowsOfSlack = 8;
  final bound = ((height + cacheExtent * 2) / stride).ceil() + rowsOfSlack;
  expect(bound, lessThan(_count ~/ 10));
  expect(count, lessThan(bound));
}

ScrollPosition _position(WidgetTester tester) =>
    Scrollable.of(tester.element(find.byType(CountryFlag).first)).position;

Future<void> _scrollToEnd(WidgetTester tester) async {
  final position = _position(tester);
  for (
    var step = 0;
    step < 30 && find.text('n3999').evaluate().isEmpty;
    step++
  ) {
    position.jumpTo(position.maxScrollExtent);
    await tester.pump();
  }
}

Future<void> _retreatAndReach(
  WidgetTester tester,
  String name, {
  required bool backward,
}) async {
  final element = tester.element(find.byType(CountryFlag).first);
  final viewport =
      element.findAncestorRenderObjectOfType<RenderViewportBase>()!;
  final position = _position(tester);
  final retreat =
      viewport.size.height + RenderAbstractViewport.defaultCacheExtent * 2;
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

Future<void> _focusFlag(WidgetTester tester, Finder flag) async {
  final element = tester.element(flag);
  final scope = Focus.maybeOf(element, scopeOk: true)?.nearestScope;
  expect(scope, isNotNull);
  FocusNode? node;
  var depth = -1;
  for (final candidate in scope!.traversalDescendants) {
    final context = candidate.context;
    if (context == null ||
        !candidate.canRequestFocus ||
        candidate.skipTraversal) {
      continue;
    }
    // The row's focus node wraps the flag; a control inside the flag is the
    // other way around. The deepest of those is the row, not the page.
    if (!_contains(context, element) && !_contains(element, context)) {
      continue;
    }
    final candidateDepth = _depth(context);
    if (candidateDepth > depth) {
      depth = candidateDepth;
      node = candidate;
    }
  }
  expect(node, isNotNull);
  node!.requestFocus();
  await tester.pump();
}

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

int _depth(BuildContext context) {
  var depth = 0;
  context.visitAncestorElements((_) {
    depth++;
    return true;
  });
  return depth;
}

bool _contains(BuildContext ancestor, BuildContext descendant) {
  var found = false;
  descendant.visitAncestorElements((element) {
    if (element == ancestor) {
      found = true;
      return false;
    }
    return true;
  });
  return found;
}
