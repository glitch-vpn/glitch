// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/failure_text.dart';
import '../../../core/result.dart';
import '../../../core/ui/failure_reporter.dart';
import '../../../core/ui/glitch_toast.dart';
import '../../../core/ui/reconnect_notice.dart';
import '../../../data/data_providers.dart';
import '../../../data/geo/geo_file_waits.dart';
import '../../../data/repositories/repository_failure.dart';
import '../../../data/vpn/vpn_service.dart' show GeoNotReady;
import '../../../i18n/translations.g.dart';
import '../application/held_routing_change.dart';
import '../application/routing_reconnect.dart';

/// Raises the notice of the changes that wait for the next connection
/// ([HeldRoutingChange]) over whatever screen is open, and offers to start it
/// again now. Where a Reconnect cannot take them up, before one is pressed or
/// after, the session stays as it was and the notice says why. It stands with
/// the shell, since a session can lack a rule nobody has just pressed.
class HeldRoutingListener extends ConsumerStatefulWidget {
  const HeldRoutingListener({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<HeldRoutingListener> createState() =>
      _HeldRoutingListenerState();
}

class _HeldRoutingListenerState extends ConsumerState<HeldRoutingListener>
    implements HeldRoutingNotice {
  late final HeldRoutingChange _held = ref.read(
    heldRoutingChangeProvider.notifier,
  );

  @override
  void initState() {
    super.initState();
    _held.attach(this);
  }

  @override
  void dispose() {
    _held.detach(this);
    super.dispose();
  }

  @override
  void show({required bool late, GeoFileWait? missing}) => _offerReconnect(
    reason: switch (missing) {
      null => null,
      GeoFileFailed(:final failure) => failure.localized(context.t),
      GeoFileComing() ||
      GeoFileNotDownloaded() => context.t.geo.refresh.notFetched,
    },
    late: late,
  );

  @override
  void dismiss() =>
      dismissReconnectNotice(GlitchToastMessenger.maybeOf(context));

  void _offerReconnect({
    String? reason,
    bool refused = false,
    bool late = false,
  }) {
    final active = ref.read(activeConnectionProvider);
    final session = active.handedOver;
    bool current() =>
        mounted &&
        sessionIsLive(ref.read(vpnServiceProvider)) &&
        identical(active.handedOver, session);
    final reconnect = ref.read(routingReconnectProvider);
    final report = connectFailureReporter(context);
    final translations = context.t;

    showReconnectNotice(
      GlitchToastMessenger.maybeOf(context),
      translations,
      reason: reason,
      refused: refused,
      unasked: late ? current : null,
      onReconnect: () async {
        final result = await reconnect();
        switch (result) {
          case Err(:final GeoNotReady failure) when current():
            _offerReconnect(
              reason: failure.localized(translations),
              refused: true,
            );
          case Ok() || Err():
            report(result);
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Says what a press on the routing wrote: why a write failed, and that a change
/// waits for the next connection ([HeldRoutingChange]). It is taken before the
/// first write is awaited, never after: a write lands also when the screen it
/// was made on has closed.
class RoutingWriteReporter {
  RoutingWriteReporter(BuildContext context, WidgetRef ref)
    : _reportFailure = repositoryFailureReporter(context),
      _toasts = GlitchToastMessenger.maybeOf(context),
      _translations = context.t,
      _held = ref.read(heldRoutingChangeProvider.notifier);

  final FailureReport<RepositoryFailure> _reportFailure;
  final GlitchToastMessenger? _toasts;
  final Translations _translations;
  final HeldRoutingChange _held;

  void call(Result<Object?, RepositoryFailure> write) => all([write]);

  /// The [writes] of one press together. Those that landed are told beside one
  /// that failed.
  void all(Iterable<Result<Object?, RepositoryFailure>> writes) {
    writes.forEach(_reportFailure);
    unawaited(
      writes.any((write) => write is Ok)
          ? _held.changed()
          : _held.writeFailed(),
    );
  }

  /// K16 puts Undo in the confirmation toast so removal takes one action.
  /// [restore] takes back the removal.
  void removed(
    Future<Result<Object?, RepositoryFailure>> Function() restore, {
    int ruleCount = 1,
  }) {
    _toasts?.show(
      type: GlitchToastType.success,
      message: _translations.settings.routing.removed(n: ruleCount),
      actionLabel: _translations.common.undo,
      onAction: () async => call(await restore()),
    );
    unawaited(_held.changed());
  }
}
