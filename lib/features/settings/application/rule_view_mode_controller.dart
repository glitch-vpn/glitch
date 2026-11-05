// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'rule_view_mode_controller.g.dart';

/// How a rule group draws its rules: the table of rows, or the three outcome
/// text boxes. Transient per group.
enum RuleViewMode { table, text }

@riverpod
class RuleViewModeController extends _$RuleViewModeController {
  @override
  RuleViewMode build(int groupId) => RuleViewMode.table;

  void select(RuleViewMode mode) => state = mode;
}
