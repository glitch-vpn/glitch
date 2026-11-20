// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/result.dart';
import '../../../core/ui/failure_reporter.dart';
import '../../../core/ui/glitch_toast.dart';
import '../../../data/data_providers.dart';
import '../../../data/db/app_database.dart';
import '../../../data/repositories/repository_failure.dart';
import '../../../i18n/translations.g.dart';
import '../application/routing_reconnect.dart';

/// K16's first toast: a routing change waits for the next connection, and while
/// a session is up it says so and offers to start it again now.
void announceRoutingChange(BuildContext context, WidgetRef ref) {
  if (!sessionIsLive(ref)) return;

  final labels = context.t.settings.routing;
  final reconnect = ref.read(routingReconnectProvider);
  final report = connectFailureReporter(context);
  GlitchToastMessenger.maybeOf(context)?.show(
    type: GlitchToastType.warning,
    message: labels.appliesOnNextConnection,
    actionLabel: labels.reconnect,
    onAction: () async => report(await reconnect()),
  );
}

/// Reports a routing write that failed, and says the change waits for the next
/// connection when it landed.
void reportRoutingWrite(
  BuildContext context,
  WidgetRef ref,
  Result<Object?, RepositoryFailure> result,
) {
  repositoryFailureReporter(context)(result);
  if (result is Ok) announceRoutingChange(context, ref);
}

/// K16 puts Undo in the confirmation toast so removal takes one action.
void announceRemoved(
  BuildContext context,
  Future<void> Function() restore, {
  int ruleCount = 1,
}) {
  GlitchToastMessenger.maybeOf(context)?.show(
    type: GlitchToastType.success,
    message: context.t.settings.routing.removed(n: ruleCount),
    actionLabel: context.t.common.undo,
    onAction: restore,
  );
}

void announceRuleRemoved(
  BuildContext context,
  WidgetRef ref,
  List<RoutingRule> removed,
) {
  if (removed.isEmpty) return;

  final repository = ref.read(ruleRepositoryProvider);
  final report = repositoryFailureReporter(context);

  announceRemoved(context, () async {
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
  }, ruleCount: removed.length);
}
