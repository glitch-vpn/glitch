// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/result.dart';
import '../../../core/ui/failure_reporter.dart';
import '../../../core/ui/glitch_toast.dart';
import '../../../core/ui/tv_choice_level.dart';
import '../../../data/connect_cause.dart';
import '../../../data/data_providers.dart';
import '../../../data/repositories/repository_failure.dart';
import '../../../data/vpn/vpn_service.dart' show ConnectFailure;
import '../../../i18n/translations.g.dart';
import '../application/held_routing_change.dart';
import '../application/routing_reconnect.dart' show sessionIsLive;

/// Keeps [HeldRoutingChange] reconnecting for as long as the shell stands, and
/// tells it when the hand is off the settings. It stands in the shell's route,
/// so whatever opens over that is a container.
class HeldRoutingListener extends ConsumerStatefulWidget {
  const HeldRoutingListener({
    required this.child,
    this.routeObserver,
    super.key,
  });

  final RouteObserver<ModalRoute<void>>? routeObserver;
  final Widget child;

  @override
  ConsumerState<HeldRoutingListener> createState() =>
      _HeldRoutingListenerState();
}

class _HeldRoutingListenerState extends ConsumerState<HeldRoutingListener>
    with RouteAware
    implements HeldRoutingHost {
  late final HeldRoutingChange _held = ref.read(
    heldRoutingChangeProvider.notifier,
  );

  late final AppLifecycleListener _lifecycle;
  ModalRoute<void>? _route;

  /// Runs on from the last touch, whichever window is in front: a container left
  /// open holds no change back for longer.
  Timer? _hand;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: _held.handLifted,
      onStateChange: _onAppState,
    );
    GestureBinding.instance.pointerRouter.addGlobalRoute(_onPointer);
    HardwareKeyboard.instance.addHandler(_onKey);
    _held.attach(this);
  }

  void _onAppState(AppLifecycleState state) {
    if (_isLeft(state)) _held.appLeft();
  }

  void _onPointer(PointerEvent event) {
    if (event is PointerHoverEvent ||
        event is PointerAddedEvent ||
        event is PointerRemovedEvent) {
      return;
    }
    _touched();
  }

  bool _onKey(KeyEvent event) {
    // A synthesized one only catches up on keys let go behind another window.
    if (!event.synthesized) _touched();
    return false;
  }

  void _touched() {
    _hand?.cancel();
    _hand = Timer(changeHeldAtMost, _held.handLifted);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (identical(route, _route)) return;
    widget.routeObserver?.unsubscribe(this);
    _route = route;
    if (route != null) widget.routeObserver?.subscribe(this, route);
  }

  @override
  void didPopNext() => _held.handLifted();

  @override
  void dispose() {
    widget.routeObserver?.unsubscribe(this);
    GestureBinding.instance.pointerRouter.removeGlobalRoute(_onPointer);
    HardwareKeyboard.instance.removeHandler(_onKey);
    _hand?.cancel();
    _lifecycle.dispose();
    _held.detach(this);
    super.dispose();
  }

  /// Whether a phone, a tablet or a television has turned to something else and
  /// may stop the app's timers. `inactive` there is a system dialog of the app's
  /// own. A desktop app runs on behind another window, minimised and in the tray.
  static bool _isLeft(AppLifecycleState? state) =>
      const {
        TargetPlatform.android,
        TargetPlatform.iOS,
      }.contains(defaultTargetPlatform) &&
      const {
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
        AppLifecycleState.detached,
      }.contains(state);

  /// The television opens a choice in the settings' own column, not over it.
  static bool get _inTvChoice =>
      FocusManager.instance.primaryFocus?.context
          ?.findAncestorWidgetOfExactType<TvChoiceLevel>() !=
      null;

  @override
  bool get handAtWork =>
      (!(_route?.isCurrent ?? true) || _inTvChoice) &&
      (_hand?.isActive ?? false) &&
      !_isLeft(WidgetsBinding.instance.lifecycleState);

  /// Over a session that goes on, a failure with no words of its own is the
  /// change's, and neither a change of server nor a VPN that did not start.
  @override
  void report(ConnectFailure failure) {
    if (!mounted) return;
    final named = switch (failure.cause) {
      null || FailedConnectCause.other => false,
      _ => true,
    };
    if (named ||
        failure.toldByStatus ||
        !sessionIsLive(ref.read(vpnServiceProvider))) {
      return connectFailureReporter(context)(Err(failure));
    }
    GlitchToastMessenger.maybeOf(context)?.show(
      type: GlitchToastType.error,
      message: context.t.connectFailure.changeNotApplied,
    );
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// The toast of a rule taken away: K16 puts Undo in it, so removal takes one
/// action. It is taken before the write is awaited, since the panel it was
/// pressed in can be gone when it lands.
class RemovedRuleToast {
  RemovedRuleToast(BuildContext context)
    : _reportFailure = repositoryFailureReporter(context),
      _toasts = GlitchToastMessenger.maybeOf(context),
      _translations = context.t;

  final FailureReport<RepositoryFailure> _reportFailure;
  final GlitchToastMessenger? _toasts;
  final Translations _translations;

  /// [restore] takes back the removal.
  void show(
    Future<Result<Object?, RepositoryFailure>> Function() restore, {
    int ruleCount = 1,
  }) => _toasts?.show(
    type: GlitchToastType.success,
    message: _translations.settings.routing.removed(n: ruleCount),
    actionLabel: _translations.common.undo,
    onAction: () async => _reportFailure(await restore()),
  );
}
