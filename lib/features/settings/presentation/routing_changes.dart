// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/ui/failure_reporter.dart';
import '../../../core/ui/glitch_toast.dart';
import '../../../data/data_providers.dart';
import '../../../data/db/app_database.dart';
import '../../../i18n/translations.g.dart';
import '../application/routing_reconnect.dart';

/// K16's first toast: a routing change waits for the next connection, and while
/// a session is up it says so and offers to start it again now.
void announceRoutingChange(BuildContext context, WidgetRef ref) {
  if (!sessionIsLive(ref)) return;

  final labels = context.t.settings.routing;
  final reconnect = ref.read(routingReconnectProvider);
  GlitchToastMessenger.maybeOf(context)?.show(
    type: GlitchToastType.warning,
    message: labels.appliesOnNextConnection,
    actionLabel: labels.reconnect,
    onAction: reconnect,
  );
}

/// K16's second toast: removed rules come back with Undo, with no dialog in
/// between.
void announceRuleRemoved(
  BuildContext context,
  WidgetRef ref,
  List<RoutingRule> removed,
) {
  final toasts = GlitchToastMessenger.maybeOf(context);
  final repository = ref.read(ruleRepositoryProvider);
  final report = repositoryFailureReporter(context);

  toasts?.show(
    type: GlitchToastType.success,
    message: context.t.settings.routing.removed,
    actionLabel: context.t.common.undo,
    onAction: () async {
      for (final rule in removed) {
        report(
          await repository.addRule(
            groupId: rule.groupId,
            kind: rule.kind,
            value: rule.value,
            outcome: rule.outcome,
          ),
        );
      }
    },
  );
}
