// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/ui/glitch_toast.dart';
import '../../../data/data_providers.dart';
import '../../../data/repositories/server_group.dart';
import '../../../i18n/translations.g.dart';
import '../application/empty_subscription.dart';
import '../application/home_notifier.dart';
import 'add_config_panel.dart';

/// Says once that a subscription which had brought no servers has them now
/// (SM81), whoever asked for the fetch, while the app is on the screen. An add
/// stepper that is open over that subscription says it itself, which one that
/// fetches is asked once its fetch has ended.
class ArrivedServersListener extends ConsumerStatefulWidget {
  const ArrivedServersListener({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<ArrivedServersListener> createState() =>
      _ArrivedServersListenerState();
}

class _ArrivedServersListenerState
    extends ConsumerState<ArrivedServersListener> {
  Set<GroupKey> _empty = const {};

  @override
  void initState() {
    super.initState();
    ref.listenManual(serverGroupsProvider(), (_, next) {
      final groups = next.value;
      if (groups == null) return;
      final arrived = [
        for (final group in groups)
          if (_empty.contains(group.key) && group.members.isNotEmpty)
            group.provider!.id,
      ];
      _empty = {
        for (final group in groups)
          if (isEmptySubscription(group)) group.key,
      };
      for (final providerId in arrived) {
        unawaited(_say(providerId));
      }
    }, fireImmediately: true);
  }

  Future<void> _say(int providerId) async {
    if (await _stepperSays(providerId) || !mounted) return;
    final arrived = await ref
        .read(homeControllerProvider.notifier)
        .arrivedSubscription(providerId);
    if (arrived == null || !mounted || !_onScreen) return;
    GlitchToastMessenger.maybeOf(context)?.show(
      type: GlitchToastType.success,
      message: context.t.serverSelection.serverCount(n: arrived.serverCount),
    );
  }

  Future<bool> _stepperSays(int providerId) async {
    final flow = ref.read(openAddConfigProvider).flow;
    if (flow == null) return false;
    await flow.fetchEnded;
    if (flow.isDisposed) return false;
    return flow.added?.providerId == providerId ||
        flow.showsTriesOf(providerId);
  }

  /// A window that lost the focus is still seen.
  static bool get _onScreen => switch (WidgetsBinding.instance.lifecycleState) {
    null || AppLifecycleState.resumed || AppLifecycleState.inactive => true,
    AppLifecycleState.hidden ||
    AppLifecycleState.paused ||
    AppLifecycleState.detached => false,
  };

  @override
  Widget build(BuildContext context) => widget.child;
}
