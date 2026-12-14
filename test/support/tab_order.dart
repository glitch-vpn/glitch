// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'pump_screen.dart';

/// One stop of the Tab order: what had focus, and where.
class TabStop {
  const TabStop(this.node, this.rect);

  final FocusNode node;

  /// The control's box in the window.
  final Rect rect;

  /// The element of the nearest [T] above the control, or null. Two groups of
  /// one type tell apart by their elements.
  Element? elementOf<T extends Widget>() {
    final context = node.context;
    if (context == null || !context.mounted) return null;
    Element? found;
    context.visitAncestorElements((ancestor) {
      if (ancestor.widget is T) {
        found = ancestor;
        return false;
      }
      return true;
    });
    return found;
  }
}

/// Presses Tab until focus comes back to the control it started on, and returns
/// every stop of that one round in order. [limit] stops a screen whose Tab
/// never comes back.
Future<List<TabStop>> tabRound(WidgetTester tester, {int limit = 80}) async {
  final stops = <TabStop>[];
  FocusNode? first;

  for (var press = 0; press < limit; press++) {
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await pumpFrames(tester, frames: 12);

    final node = FocusManager.instance.primaryFocus!;
    if (node == first) return stops;

    first ??= node;
    stops.add(TabStop(node, node.rect));
  }

  fail('Tab did not come back to its first stop within $limit presses');
}

/// Fails when [owners], read in Tab order, leaves an owner and later comes back
/// to it: a group is finished before the next one starts. A round is a loop, so
/// one that began inside a group is read from where its first group begins.
void expectEachOwnerFinished(List<Object?> owners, {String reason = 'Tab'}) {
  final begin =
      owners.indexed
          .firstWhere(
            (entry) => entry.$2 != owners[(entry.$1 - 1) % owners.length],
            orElse: () => (0, owners.first),
          )
          .$1;
  final rotated = [...owners.skip(begin), ...owners.take(begin)];

  final left = <Object?>{};
  Object? current;

  for (final (index, owner) in rotated.indexed) {
    if (index > 0 && owner != current) left.add(current);
    expect(
      left.contains(owner),
      isFalse,
      reason: '$reason came back to $owner at stop ${index + 1}',
    );
    current = owner;
  }
}

/// Fails when a stop's box holds other stops' controls and they do not follow it
/// directly: a row is followed by its own menu, not by a control a column away.
void expectContainedStopsFollow(List<TabStop> stops) {
  for (final (index, stop) in stops.indexed) {
    final inside = [
      for (final (other, candidate) in stops.indexed)
        if (other != index &&
            candidate.rect != stop.rect &&
            stop.rect.contains(candidate.rect.center))
          other,
    ];
    for (final (offset, other) in inside.indexed) {
      expect(
        other,
        index + 1 + offset,
        reason:
            'stop ${index + 1} holds stop ${other + 1}, which does not '
            'follow it directly',
      );
    }
  }
}
