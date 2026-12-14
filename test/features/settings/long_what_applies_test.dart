// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/theme/glitch_tokens.dart';
import 'package:glitch/data/data_providers.dart' hide preferences;
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/data/vpn/link_verdicts.dart';
import 'package:glitch/features/settings/application/routing_notifier.dart';
import 'package:glitch/features/settings/presentation/what_applies_panel.dart';

import '../../support/advanced_routing_host.dart';
import '../../support/fixtures.dart';
import '../../support/panel_host.dart';

/// The goldens show a few planned rules, so they cannot see that a long plan
/// builds only the rows inside the panel.
const _count = 5000;

String _value(int index) => 'd${index.toString().padLeft(4, '0')}.example';

RoutingState _rules({String? first}) => RoutingState(
  groups: [
    routingGroup(
      id: 1,
      position: 0,
      isDefault: true,
      rules: [
        for (var index = 0; index < _count; index++)
          ruleView(
            index + 1,
            RuleKind.domain,
            index == 0 && first != null ? first : _value(index),
            RuleOutcome.direct,
          ),
      ],
    ),
  ],
);

class _HeldRouting extends RoutingController {
  _HeldRouting(this._state);

  RoutingState _state;
  StreamController<RoutingState>? _extra;

  @override
  Stream<RoutingState> build() {
    final extra = StreamController<RoutingState>();
    _extra = extra;
    ref.onDispose(extra.close);
    return Stream.multi((listener) {
      listener.add(_state);
      extra.stream.listen(listener.add, onDone: listener.close);
    });
  }

  void replace(RoutingState next) {
    _state = next;
    _extra?.add(next);
  }
}

void main() {
  testWidgets(
    'What applies builds the planned rules in view and the keyboard reaches the last',
    (tester) async {
      final held = _HeldRouting(_rules());
      final host = await pumpPanelHost(
        tester,
        overrides: [
          routingControllerProvider.overrideWith(() => held),
          preferencesProvider.overrideWith(
            (ref) => Stream.value(
              preferences(
                desktopAdvanced: true,
                selection: const SelectedAllProviders(),
              ),
            ),
          ),
          configGroupsProvider.overrideWith(
            (ref) => Stream.value(sampleProviders()),
          ),
          linkVerdictsProvider.overrideWith((ref) async => LinkVerdicts.empty),
        ],
      );
      unawaited(showWhatApplies(host.context));
      await _untilRules(tester);

      final first = _measure(tester, 'first build');
      held.replace(_rules(first: 'renamed.example'));
      await tester.pump();
      final renamed = _measure(tester, 'after one rule');

      expect(find.text('renamed.example'), findsOneWidget);
      expect(find.text(_value(_count - 1)), findsNothing);
      expect(first.rows, lessThan(first.bound));
      expect(renamed.rows, lessThan(renamed.bound));

      await _scrollToEnd(tester);
      expect(find.text(_value(_count - 1)), findsOneWidget);
      final atEnd = _measure(tester, 'scrolled to the last');
      expect(atEnd.rows, lessThan(atEnd.bound));

      await _retreat(tester);
      expect(find.text(_value(_count - 1)), findsNothing);
      await _focusRow(tester, _ruleTexts.last);
      String? focused;
      for (var step = 0; step < 80 && focused != _value(_count - 1); step++) {
        focused = await _tab(tester);
      }
      expect(focused, _value(_count - 1));

      await _scrollToStart(tester);
      await _focusRow(tester, find.text('renamed.example'));
      await _shiftTab(tester);
      expect(_focusedRule(), isNull);
      expect(FocusManager.instance.primaryFocus, isNotNull);
    },
    timeout: const Timeout(Duration(minutes: 3)),
  );
}

Future<void> _untilRules(WidgetTester tester) async {
  for (var frame = 0; frame < 30 && _built(tester) == 0; frame++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

int _built(WidgetTester tester) =>
    find
        .byWidgetPredicate(
          (widget) =>
              widget is Text && (widget.data?.endsWith('.example') ?? false),
        )
        .evaluate()
        .length;

({int rows, int bound}) _measure(WidgetTester tester, String when) {
  final rows = find.byWidgetPredicate(
    (widget) => widget is Text && (widget.data?.endsWith('.example') ?? false),
  );
  final count = rows.evaluate().length;
  expect(count, greaterThan(0), reason: when);
  final element = tester.element(rows.first);
  final viewport =
      element.findAncestorRenderObjectOfType<RenderViewportBase>()!;
  final tile = tester.renderObject<RenderBox>(rows.first);
  final stride = tile.size.height + element.tokens.metrics.spacingSm;
  const cacheExtent = RenderAbstractViewport.defaultCacheExtent;
  const rowsOfSlack = 8;
  final bound =
      ((viewport.size.height + cacheExtent * 2) / stride).ceil() + rowsOfSlack;
  return (rows: count, bound: bound);
}

ScrollPosition _position(WidgetTester tester) =>
    Scrollable.of(tester.element(_ruleTexts.first)).position;

Future<void> _scrollToEnd(WidgetTester tester) async {
  final last = _value(_count - 1);
  final position = _position(tester);
  for (var step = 0; step < 40 && find.text(last).evaluate().isEmpty; step++) {
    position.jumpTo(position.maxScrollExtent);
    await tester.pump();
  }
}

Future<void> _retreat(WidgetTester tester) async {
  final element = tester.element(_ruleTexts.first);
  final viewport =
      element.findAncestorRenderObjectOfType<RenderViewportBase>()!;
  final position = Scrollable.of(element).position;
  final retreat =
      viewport.size.height + RenderAbstractViewport.defaultCacheExtent * 2;
  position.jumpTo(
    (position.maxScrollExtent - retreat).clamp(0.0, position.maxScrollExtent),
  );
  await tester.pump();
}

Finder get _ruleTexts => find.byWidgetPredicate(
  (widget) => widget is Text && (widget.data?.endsWith('.example') ?? false),
);

Future<void> _scrollToStart(WidgetTester tester) async {
  _position(tester).jumpTo(0);
  await tester.pump();
}

Future<String?> _tab(WidgetTester tester) async {
  final before = _focusedRule();
  await tester.sendKeyEvent(LogicalKeyboardKey.tab);
  String? name = before;
  for (var pump = 0; pump < 12 && (name == null || name == before); pump++) {
    await tester.pump();
    name = _focusedRule();
  }
  return name;
}

Future<void> _shiftTab(WidgetTester tester) async {
  await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
  await tester.sendKeyEvent(LogicalKeyboardKey.tab);
  await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
  await tester.pump();
}

String? _focusedRule() {
  final context = FocusManager.instance.primaryFocus?.context;
  if (context == null) return null;
  String? value;
  void take(Text text) {
    if (text.data?.endsWith('.example') ?? false) value = text.data;
  }

  void visit(Element element) {
    final widget = element.widget;
    if (widget is Text) take(widget);
    if (value == null) element.visitChildren(visit);
  }

  visit(context as Element);
  return value;
}

Future<void> _focusRow(WidgetTester tester, Finder target) async {
  final element = tester.element(target);
  final scope = Focus.maybeOf(element, scopeOk: true)?.nearestScope;
  expect(scope, isNotNull);
  FocusNode? node;
  for (final candidate in scope!.traversalDescendants) {
    final context = candidate.context;
    if (context == null ||
        !candidate.canRequestFocus ||
        candidate.skipTraversal) {
      continue;
    }
    if (_contains(element, context) || _contains(context, element)) {
      node = candidate;
      break;
    }
  }
  expect(node, isNotNull);
  node!.requestFocus();
  await tester.pump();
}

bool _contains(BuildContext ancestor, BuildContext descendant) {
  if (ancestor == descendant) return true;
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
