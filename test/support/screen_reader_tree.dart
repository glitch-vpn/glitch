// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/ui/glitch_checkbox.dart';
import 'package:glitch/core/ui/glitch_toggle.dart';

/// What one semantics update says about a node, besides the children the
/// bridge already checks.
typedef _ReadNode =
    ({
      String label,
      String tooltip,
      String hint,
      bool button,
      bool textField,
      bool disabled,
      bool focusable,
      int actions,
      List<int> children,
    });

extension on _ReadNode {
  bool can(ui.SemanticsAction action) => actions & action.index != 0;

  bool get pressable => button || can(ui.SemanticsAction.tap);
}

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
  final _sent = <int, _ReadNode>{};

  void clear() {
    faults.clear();
    _childrenOf.clear();
    _sent.clear();
  }

  void _apply(Map<int, _ReadNode> update) {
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
    _sent
      ..addAll(update)
      ..removeWhere((id, _) => !reached.contains(id));
    _refuseUnnamed(update, reached);
  }

  /// A pressable control with nothing to call it, a text field with nothing to
  /// call it, and a name that is said again in the same node.
  void _refuseUnnamed(Map<int, _ReadNode> update, Set<int> reached) {
    for (final MapEntry(key: id, value: node) in update.entries) {
      if (!reached.contains(id)) continue;
      final name = node.label.trim();
      final tip = node.tooltip.trim();
      final spoken = name.isEmpty ? tip : name;
      final pressable = node.pressable || node.can(ui.SemanticsAction.dismiss);
      if (pressable && !node.textField && spoken.isEmpty) {
        faults.add('$id can be pressed and has no name');
      }
      if (node.textField && spoken.isEmpty && node.hint.trim().isEmpty) {
        faults.add('$id is a text field and has no name');
      }
      if ((pressable || node.textField) && _saidTwice(name, tip)) {
        faults.add('$id says «$spoken» twice');
      }
    }
  }

  /// A control in the tree as it stands whose press or focus is on another node
  /// than its name. A route takes a frame to let its controls have the focus, so
  /// this is asked of a screen at rest and not of each update.
  List<String> controlFaults() => [
    for (final MapEntry(key: id, value: node) in _sent.entries)
      if (node.pressable && !node.disabled && !node.textField) ...[
        if (!node.can(ui.SemanticsAction.tap))
          '$id «${node.label}» is a button and has no press',
        // A scrim and a column's handle are no stops of the keyboard.
        if (!node.focusable &&
            !node.can(ui.SemanticsAction.dismiss) &&
            !node.can(ui.SemanticsAction.increase))
          '$id «${node.label}» can be pressed and does not take the focus',
      ],
  ];

  /// A checkbox the screen shows, whose node does not say whether it is ticked.
  List<String> checkboxFaults() {
    final found = <String>[];
    for (final element in find.byType(GlitchCheckbox).evaluate()) {
      final node = _stateNode(
        element,
        (flags) => flags.isChecked != ui.CheckedState.none,
      );
      final ticked = (element.widget as GlitchCheckbox).value;
      if (node == null) {
        found.add('a checkbox is not in the tree');
      } else if (node.flagsCollection.isChecked == ui.CheckedState.none) {
        found.add('a checkbox «${node.label}» has no state');
      } else if (ticked !=
          (node.flagsCollection.isChecked == ui.CheckedState.isTrue)) {
        found.add('a checkbox «${node.label}» announces the wrong state');
      }
    }
    return found;
  }

  /// A switch the screen shows, whose node does not say whether it is on.
  List<String> switchFaults() {
    final found = <String>[];
    for (final element in find.byType(GlitchToggle).evaluate()) {
      final node = _stateNode(
        element,
        (flags) => flags.isToggled != ui.Tristate.none,
      );
      if (node == null) {
        found.add('a switch is not in the tree');
        continue;
      }
      if (node.flagsCollection.isToggled == ui.Tristate.none) {
        final name = node.label.isEmpty ? node.tooltip : node.label;
        found.add('a switch «$name» has no state');
      } else {
        final toggle = element.widget as GlitchToggle;
        final isOn = node.flagsCollection.isToggled == ui.Tristate.isTrue;
        if (toggle.value != isOn) {
          found.add('a switch «${node.label}» announces the wrong state');
        }
      }
    }
    return found;
  }

  /// A node given to another parent leaves with everything under it, so the
  /// update has to hold that whole subtree again.
  void _removeMoved(Map<int, _ReadNode> update) {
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
  final _nodes = <int, _ReadNode>{};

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
      label: label,
      tooltip: tooltip,
      hint: hint,
      button: flags.isButton,
      textField: flags.isTextField,
      disabled: flags.isEnabled == ui.Tristate.isFalse,
      focusable: flags.isFocused != ui.Tristate.none,
      actions: actions,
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
    _tree._apply(_nodes);
    return ui.SemanticsUpdateBuilder().build();
  }
}

bool _saidTwice(String label, String tooltip) {
  if (label.isNotEmpty && label == tooltip) return true;
  final names = label
      .split(RegExp(r'\.\s+|\n'))
      .where((name) => name.isNotEmpty);
  return names.contains(tooltip) || names.toSet().length < names.length;
}

/// The semantics node that says the state [element] draws. The flag may sit on
/// the row that holds the control, not on the paint.
SemanticsNode? _stateNode(
  Element element,
  bool Function(ui.SemanticsFlags flags) saysState,
) {
  SemanticsNode? nearest;
  SemanticsNode? take(Element candidate) {
    final node = candidate.renderObject?.debugSemantics;
    if (node == null) return null;
    nearest ??= node;
    return saysState(node.flagsCollection) ? node : null;
  }

  final own = take(element);
  if (own != null) return own;
  SemanticsNode? found;
  element.visitAncestorElements((ancestor) {
    found = take(ancestor);
    return found == null;
  });
  return found ?? nearest;
}
