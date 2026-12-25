// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/shell/shell_controller.dart';
import '../../../app/shell/shell_destination.dart';
import '../../../core/l10n/failure_text.dart';
import '../../../core/layout/shell_mode.dart';
import '../../../core/result.dart';
import '../../../core/ui/failure_reporter.dart';
import '../../../core/ui/glitch_toast.dart';
import '../../../core/ui/tv_choice_level.dart';
import '../../../data/connect_cause.dart';
import '../../../data/data_providers.dart';
import '../../../data/repositories/repository_failure.dart';
import '../../../data/vpn/vpn_service.dart';
import '../../../i18n/translations.g.dart';
import '../application/held_routing_change.dart';
import '../application/routing_reconnect.dart' show sessionIsLive;
import '../application/settings_section.dart';
import 'broken_rule.dart';
import 'settings_section_row.dart';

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

  @override
  void report(ConnectFailure failure) {
    if (!mounted) return;
    if (failure.toldByStatus || !sessionIsLive(ref.read(vpnServiceProvider))) {
      return connectFailureReporter(context)(Err(failure));
    }
    unawaited(_tellOfChange(failure));
  }

  /// The session goes on without the change. The toast leads to what broke it,
  /// and to Routing where the app does not know, unless that is where the person
  /// is. A cause that has words of its own keeps them.
  Future<void> _tellOfChange(ConnectFailure failure) async {
    final openRule = switch (failure) {
      RuleUnbuildable(:final ruleId) => await ownRuleForm(
        context,
        ref.read(ruleRepositoryProvider),
        ruleId,
      ),
      _ => null,
    };
    if (!mounted) return;
    final t = context.t;
    final named = switch (failure.cause) {
      null || FailedConnectCause.other || FailedConnectCause.rule => false,
      _ => true,
    };
    final section = switch (failure) {
      // Standard shows no engine.
      NoEngineCarriesGroup(pinnedEngine: _?)
          when ref.read(preferencesProvider).value?.desktopAdvanced ?? false =>
        context.shellMode.isDesktopScope
            ? SettingsSection.interface
            : SettingsSection.connection,
      KillSwitchBlocksProxy() ||
      AlwaysOnRequiresTunnel() ||
      VpnConsentMissing() => SettingsSection.connection,
      // Nothing in the settings mends these.
      LinkCheckFailed() ||
      ConfigsUnreadable() ||
      SwitchRecordNotSaved() => null,
      _ => named ? null : SettingsSection.routing,
    };
    final isHere =
        ref.read(shellControllerProvider).destination ==
            ShellDestination.settings &&
        ref.read(shownSettingsSectionProvider) == section;
    final container = ProviderScope.containerOf(context, listen: false);
    final (String, VoidCallback)? way = switch (section) {
      _ when openRule != null => (
        t.settings.routing.openRule,
        () {
          if (mounted) unawaited(openRule(context));
        },
      ),
      final section? when !isHere => (
        // The desktop's first tab holds the engine.
        section == SettingsSection.interface
            ? t.settings.tab.general
            : settingsSectionLabel(t, section),
        () => openSettingsSection(container, section),
      ),
      _ => null,
    };
    GlitchToastMessenger.maybeOf(context)?.show(
      type: GlitchToastType.error,
      message: named ? failure.localized(t) : t.connectFailure.changeNotApplied,
      actionLabel: way?.$1,
      onAction: way?.$2,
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
