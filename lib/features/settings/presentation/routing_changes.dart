// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/failure_text.dart';
import '../../../core/result.dart';
import '../../../core/ui/failure_reporter.dart';
import '../../../core/ui/glitch_toast.dart';
import '../../../core/ui/reconnect_notice.dart';
import '../../../data/data_providers.dart';
import '../../../data/repositories/rule_repository.dart' show RemovedRule;
import '../../../data/repositories/repository_failure.dart';
import '../../../data/vpn/vpn_service.dart' show GeoNotReady;
import '../../../i18n/translations.g.dart';
import '../application/routing_reconnect.dart';

/// While a session is up, says that a routing change waits for the next
/// connection and offers to start it again now. A Reconnect that the geo files
/// were not ready for leaves the session as it was, so the notice returns with
/// the reason.
void announceRoutingChange(BuildContext context, WidgetRef ref) {
  final vpn = ref.read(vpnServiceProvider);
  if (!sessionIsLive(vpn)) return;

  final toasts = GlitchToastMessenger.maybeOf(context);
  final translations = context.t;
  final reconnect = ref.read(routingReconnectProvider);
  final report = connectFailureReporter(context);

  void offerReconnect({String? reason}) => showReconnectNotice(
    toasts,
    translations,
    reason: reason,
    onReconnect: () async {
      final result = await reconnect();
      switch (result) {
        case Err(:final GeoNotReady failure) when sessionIsLive(vpn):
          offerReconnect(reason: failure.localized(translations));
        case Ok() || Err():
          report(result);
      }
    },
  );

  offerReconnect();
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

/// Undo puts every removed rule back whole, in one write.
void announceRuleRemoved(
  BuildContext context,
  WidgetRef ref,
  List<RemovedRule> removed,
) {
  if (removed.isEmpty) return;

  final repository = ref.read(ruleRepositoryProvider);
  final report = repositoryFailureReporter(context);

  announceRemoved(context, () async {
    report(await repository.restoreRules(removed));
  }, ruleCount: removed.length);
}
