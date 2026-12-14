// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/features/settings/application/app_picker_controller.dart';
import 'package:glitch/features/settings/application/routing_notifier.dart';
import 'package:glitch/features/settings/presentation/routing_rules_section.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../../support/advanced_routing_host.dart';
import '../../support/pump_screen.dart';

const _rules = 5000;
const _package = 'pkg.one';

class _AppLabel extends Notifier<String> {
  @override
  String build() => 'Alpha';

  void rename(String next) => state = next;
}

final _appLabelProvider = NotifierProvider<_AppLabel, String>(_AppLabel.new);

RoutingState _longGroup() => RoutingState(
  groups: [
    routingGroup(
      id: 1,
      position: 0,
      isDefault: true,
      rules: [
        ruleView(1, RuleKind.app, _package, RuleOutcome.proxy, groupId: 1),
        for (var index = 2; index <= _rules; index++)
          ruleView(
            index,
            RuleKind.domain,
            _value(index),
            RuleOutcome.direct,
            groupId: 1,
          ),
      ],
    ),
  ],
);

String _value(int index) => 'r${index.toString().padLeft(4, '0')}.example';

/// Rows a viewport can have built: the window, plus the cache ahead of it
/// and behind it, at the shortest row the table draws.
int _rowBound(Size viewport) {
  const shortestRow = 24.0;
  const cacheExtent = 250.0;
  return ((viewport.height + cacheExtent * 2) / shortestRow).ceil();
}

void main() {
  setUpAll(loadAppFonts);

  final labels = AppLocale.en.translations.settings.routing;

  Future<void> pumpGroup(WidgetTester tester, ShellMode mode) => pumpScreen(
    tester,
    framed(advancedRoutingPage()),
    mode: mode,
    overrides: [
      ...advancedRoutingOverrides(
        repository: recordingRuleRepository(),
        state: _longGroup(),
      ),
      installedAppLabelProvider(
        _package,
      ).overrideWith((ref) => ref.watch(_appLabelProvider)),
      installedAppIconProvider(_package).overrideWith((ref) async => null),
    ],
    settle: false,
    tickersEnabled: true,
  );

  for (final mode in [ShellMode.mobile, ShellMode.desktopAdvanced]) {
    testWidgets(
      'a group of $_rules rules builds the rows in view on $mode',
      (tester) async {
        final previous = debugOnRebuildDirtyWidget;
        addTearDown(() => debugOnRebuildDirtyWidget = previous);
        var rebuilt = 0;
        debugOnRebuildDirtyWidget = (element, builtOnce) {
          if (element.widget is RuleRow) rebuilt++;
        };

        await pumpGroup(tester, mode);
        await pumpFrames(tester, frames: 12);
        final built = find.byType(RuleRow).evaluate().length;
        expect(find.text('Alpha'), findsOneWidget);
        rebuilt = 0;
        ProviderScope.containerOf(
          tester.element(find.byType(RoutingRulesSection)),
        ).read(_appLabelProvider.notifier).rename('Beta');
        await pumpFrames(tester, frames: 8);
        final bound = _rowBound(mode.frame);
        expect(built, lessThan(bound));
        expect(rebuilt, 1);
        expect(find.text('Beta'), findsOneWidget);
        expect(find.text('Alpha'), findsNothing);
        expect(find.text(_value(_rules)), findsNothing);
        debugOnRebuildDirtyWidget = previous;

        final scroll = _rulesScroll(tester);
        for (
          var step = 0;
          step < 8 && find.text(_value(_rules)).evaluate().isEmpty;
          step++
        ) {
          scroll.position.jumpTo(scroll.position.maxScrollExtent);
          await tester.pump();
        }
        expect(find.text(_value(_rules)), findsOneWidget);
        expect(find.text('Beta'), findsNothing);
        expect(find.byType(RuleRow).evaluate().length, lessThan(bound));

        for (
          var step = 0;
          step < 6 && find.text(_value(_rules)).evaluate().isNotEmpty;
          step++
        ) {
          final position = scroll.position;
          position.jumpTo(
            (position.pixels - 200).clamp(
              position.minScrollExtent,
              position.maxScrollExtent,
            ),
          );
          await tester.pump();
        }
        expect(find.text(_value(_rules)), findsNothing);
        await _requestFocus(tester, find.byType(RuleRow).last);
        final last = _value(_rules);
        for (var step = 0; step < 24 && _focusedValue(tester) != last; step++) {
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          for (
            var pump = 0;
            pump < 30 && _focusedValue(tester) != last;
            pump++
          ) {
            await tester.pump();
          }
        }
        expect(_focusedValue(tester), last);

        scroll.position.jumpTo(scroll.position.minScrollExtent);
        await tester.pump();
        expect(find.text('Beta'), findsOneWidget);
        expect(find.byType(RuleRow).evaluate().length, lessThan(bound));
        await _requestFocus(tester, find.byType(RuleRow).at(1));
        await _shiftTab(tester);
        for (
          var pump = 0;
          pump < 30 && _focusedValue(tester) != _package;
          pump++
        ) {
          await tester.pump();
        }
        expect(_focusedValue(tester), _package);
      },
      timeout: const Timeout(Duration(minutes: 30)),
    );
  }

  testWidgets('text mode parses after a pause and keeps what was typed', (
    tester,
  ) async {
    await pumpGroup(tester, ShellMode.mobile);
    await pumpFrames(tester, frames: 8);
    await tester.ensureVisible(find.text(labels.viewMode.text));
    await tester.tap(find.text(labels.viewMode.text));
    await pumpFrames(tester, frames: 4);

    const typed = 'direct domain:kept.example\nnope';
    await tester.enterText(find.byType(EditableText), typed);
    await tester.pump(const Duration(milliseconds: 40));
    final error = labels.textView.unknownType(line: 'nope');
    expect(find.text(error), findsNothing);

    await tester.ensureVisible(find.text(labels.viewMode.table));
    await tester.tap(find.text(labels.viewMode.table));
    await pumpFrames(tester, frames: 4);
    await tester.tap(find.text(labels.viewMode.text));
    await pumpFrames(tester, frames: 4);
    expect(
      tester.widget<EditableText>(find.byType(EditableText)).controller.text,
      typed,
    );

    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text(error), findsOneWidget);
  });
}

ScrollableState _rulesScroll(WidgetTester tester) {
  final section = tester.element(find.byType(RoutingRulesSection));
  ScrollableState? scroll;
  section.visitAncestorElements((element) {
    if (element is StatefulElement && element.state is ScrollableState) {
      scroll = element.state as ScrollableState;
      return false;
    }
    return true;
  });
  expect(scroll, isNotNull);
  return scroll!;
}

Future<void> _requestFocus(WidgetTester tester, Finder finder) async {
  final element = tester.element(finder);
  final scope = Focus.maybeOf(element, scopeOk: true)?.nearestScope;
  expect(scope, isNotNull);
  FocusNode? node;
  var top = double.infinity;
  for (final candidate in scope!.traversalDescendants) {
    final context = candidate.context;
    if (context == null ||
        !candidate.canRequestFocus ||
        candidate.skipTraversal) {
      continue;
    }
    if (!_contains(element, context)) continue;
    final dy = candidate.rect.top;
    if (dy < top) {
      top = dy;
      node = candidate;
    }
  }
  expect(node, isNotNull);
  node!.requestFocus();
  await tester.pump();
}

Future<void> _shiftTab(WidgetTester tester) async {
  await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
  await tester.sendKeyEvent(LogicalKeyboardKey.tab);
  await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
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

String? _focusedValue(WidgetTester tester) {
  final context = FocusManager.instance.primaryFocus?.context;
  if (context == null) return null;
  String? value;
  context.visitAncestorElements((element) {
    final widget = element.widget;
    if (widget is RuleRow) {
      value = widget.view.rule.value;
      return false;
    }
    return true;
  });
  return value;
}
