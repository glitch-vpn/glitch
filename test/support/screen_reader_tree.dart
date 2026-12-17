// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';

/// The widgets test binding, with every semantics update it sends also given
/// to [tree]. A suite creates it first thing in `main`, before anything asks
/// for a binding.
class ScreenReaderBinding extends AutomatedTestWidgetsFlutterBinding {
  final tree = ScreenReaderTree();

  @override
  ui.SemanticsUpdateBuilder createSemanticsUpdateBuilder() =>
      _ReadUpdateBuilder(tree);
}

/// The tree Windows' accessibility bridge keeps out of the updates the
/// framework sends, held to the bridge's own rules
/// (`shell/platform/common/accessibility_bridge.cc` in the engine). The bridge
/// answers a broken rule by standing still, and ends the process a few updates
/// later; here it is a line in [faults].
class ScreenReaderTree {
  static const _root = 0;

  final faults = <String>[];
  final _childrenOf = <int, List<int>>{};

  void clear() {
    faults.clear();
    _childrenOf.clear();
  }

  void apply(Map<int, ({String label, List<int> children})> update) {
    _removeMoved(update);
    for (final MapEntry(key: id, value: node) in update.entries) {
      _childrenOf[id] = node.children;
    }

    final reached = <int>{};
    void visit(int id, int parent) {
      if (!_childrenOf.containsKey(id)) {
        faults.add('$id is a child of $parent and was never sent');
        return;
      }
      if (!reached.add(id)) {
        faults.add('$id has a second parent, $parent');
        return;
      }
      for (final child in _childrenOf[id]!) {
        visit(child, id);
      }
    }

    visit(_root, _root);
    for (final MapEntry(key: id, value: node) in update.entries) {
      if (!reached.contains(id)) {
        faults.add('$id «${node.label}» was sent and no node names it');
      }
    }
    _childrenOf.removeWhere((id, _) => !reached.contains(id));
  }

  /// A node given to another parent leaves with everything under it, so the
  /// update has to hold that whole subtree again.
  void _removeMoved(Map<int, ({String label, List<int> children})> update) {
    final parentOf = {
      for (final MapEntry(key: id, value: children) in _childrenOf.entries)
        for (final child in children) child: id,
    };
    for (final MapEntry(key: id, value: node) in update.entries) {
      for (final child in node.children) {
        final parent = parentOf[child];
        if (parent == null || parent == id) continue;
        _childrenOf[parent] = [..._childrenOf[parent] ?? const []]
          ..remove(child);
        _remove(child);
      }
    }
  }

  void _remove(int id) {
    for (final child in _childrenOf.remove(id) ?? const <int>[]) {
      _remove(child);
    }
  }
}

class _ReadUpdateBuilder implements ui.SemanticsUpdateBuilder {
  _ReadUpdateBuilder(this._tree);

  final ScreenReaderTree _tree;
  final _nodes = <int, ({String label, List<int> children})>{};

  @override
  void updateNode({
    required int id,
    required ui.SemanticsFlags flags,
    required int actions,
    required int maxValueLength,
    required int currentValueLength,
    required int textSelectionBase,
    required int textSelectionExtent,
    required int platformViewId,
    required int scrollChildren,
    required int scrollIndex,
    required int traversalParent,
    required double scrollPosition,
    required double scrollExtentMax,
    required double scrollExtentMin,
    required ui.Rect rect,
    required String identifier,
    required String label,
    required List<ui.StringAttribute> labelAttributes,
    required String value,
    required List<ui.StringAttribute> valueAttributes,
    required String increasedValue,
    required List<ui.StringAttribute> increasedValueAttributes,
    required String decreasedValue,
    required List<ui.StringAttribute> decreasedValueAttributes,
    required String hint,
    required List<ui.StringAttribute> hintAttributes,
    required String tooltip,
    required ui.TextDirection? textDirection,
    required Float64List transform,
    required Float64List hitTestTransform,
    required Int32List childrenInTraversalOrder,
    required Int32List childrenInHitTestOrder,
    required Int32List additionalActions,
    int headingLevel = 0,
    String linkUrl = '',
    ui.SemanticsRole role = ui.SemanticsRole.none,
    required List<String>? controlsNodes,
    ui.SemanticsValidationResult validationResult =
        ui.SemanticsValidationResult.none,
    ui.SemanticsHitTestBehavior hitTestBehavior =
        ui.SemanticsHitTestBehavior.defer,
    required ui.SemanticsInputType inputType,
    required ui.Locale? locale,
    required String minValue,
    required String maxValue,
  }) {
    _nodes[id] = (
      label: label.isEmpty ? tooltip : label,
      children: childrenInTraversalOrder,
    );
  }

  @override
  void updateCustomAction({
    required int id,
    String? label,
    String? hint,
    int overrideId = -1,
  }) {}

  @override
  ui.SemanticsUpdate build() {
    _tree.apply(_nodes);
    return ui.SemanticsUpdateBuilder().build();
  }
}
