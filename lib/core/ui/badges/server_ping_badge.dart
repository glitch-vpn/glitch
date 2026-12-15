// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/data_providers.dart';
import 'ping_badge.dart';

/// One server's ping. An open run's result for [serverId] is drawn over
/// [storedMilliseconds]; a result for any other server leaves this badge as
/// it was. With no result, the stored number stands.
class ServerPingBadge extends ConsumerWidget {
  const ServerPingBadge({
    required this.serverId,
    required this.storedMilliseconds,
    this.showUnit = true,
    super.key,
  });

  final int serverId;

  /// The ping the store holds, shown while the run has no result for this
  /// server.
  final int? storedMilliseconds;

  /// The servers table heads its column with the unit, so its cells are the
  /// number alone.
  final bool showUnit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final measured = ref.watch(
      unstoredPingsProvider.select((view) => view.of(serverId)),
    );
    final milliseconds = switch (measured) {
      null => storedMilliseconds,
      (:final milliseconds) => milliseconds,
    };
    return PingBadge(milliseconds: milliseconds, showUnit: showUnit);
  }
}
