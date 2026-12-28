// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/layout/shell_mode.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/failure_reporter.dart';
import '../../../core/ui/glitch_container_route.dart';
import '../../../core/ui/glitch_dialog.dart';
import '../../../core/ui/glitch_step_bars.dart';
import '../../../core/ui/glitch_toast.dart';
import '../../../core/ui/own_route.dart';
import '../../../data/vpn/traffic_block.dart';
import '../../../i18n/translations.g.dart';
import '../../../data/vpn/windows_kill_switch.dart';
import '../application/kill_switch_launch.dart';

/// NS25, then NS28 in the same card: Turn on holds the block at once and the
/// dialog becomes the keep. The count is 601's seconds, ticking once a second
/// with no motion. Focus stays on the left button, so Enter and Esc undo.
Future<void> showKillSwitchOnDialog(BuildContext context) =>
    showGlitchDialogWidget<void>(
      context,
      mode: context.shellMode,
      child: const KillSwitchOnDialog(),
    );

/// What a link from outside asks before it closes the open dialog.
class KillSwitchQuestion {
  Future<void>? Function()? _answer;

  /// Completes once the dialog has closed; null where closing it now turns
  /// nothing off.
  Future<void>? get answer => _answer?.call();
}

final killSwitchQuestionProvider = Provider<KillSwitchQuestion>(
  (ref) => KillSwitchQuestion(),
);

/// A refusal of the change. [TrafficBlockAnswer.applied] and
/// [TrafficBlockAnswer.noService] say nothing: the switch follows 601, and a
/// missing service is the row's own unavailable state. True when the
/// confirmation should close, which it does for every answer but applied.
bool reportTrafficBlockAnswer(BuildContext context, TrafficBlockAnswer answer) {
  final labels = context.t.settings.killSwitch;
  final toasts = GlitchToastMessenger.maybeOf(context);
  switch (answer) {
    case TrafficBlockAnswer.applied:
      return false;
    case TrafficBlockAnswer.needsRestart:
      toasts?.show(type: GlitchToastType.warning, message: labels.needsRestart);
      return true;
    case TrafficBlockAnswer.notAutomatic:
      toasts?.show(
        type: GlitchToastType.warning,
        message: labels.serviceNotAutomatic,
      );
      return true;
    case TrafficBlockAnswer.noService:
      return true;
    case TrafficBlockAnswer.failed:
    case TrafficBlockAnswer.badRequest:
    case TrafficBlockAnswer.unsupported:
      toasts?.show(
        type: GlitchToastType.error,
        message: context.t.storeFailure.notSaved,
      );
      return true;
  }
}

class KillSwitchOnDialog extends ConsumerStatefulWidget {
  const KillSwitchOnDialog({super.key});

  @override
  ConsumerState<KillSwitchOnDialog> createState() => _KillSwitchOnDialogState();
}

class _KillSwitchOnDialogState extends ConsumerState<KillSwitchOnDialog> {
  Timer? _countdown;
  int? _secondsLeft;
  int? _countedFrom;
  var _sending = false;
  var _turnedOff = false;
  var _kept = false;
  var _closed = false;

  /// True while the card is the keep, so a pop from Esc still turns the block
  /// off after the frame that asked has been replaced.
  var _keeping = false;

  late final KillSwitchQuestion _question = ref.read(
    killSwitchQuestionProvider,
  );

  @override
  void initState() {
    super.initState();
    _question._answer =
        () =>
            _sending || _keeping || _turnedOff
                ? ModalRoute.of(context)?.popped
                : null;
  }

  @override
  void dispose() {
    _question._answer = null;
    _countdown?.cancel();
    super.dispose();
  }

  /// The count starts at the seconds 601 named and steps down once a second,
  /// stopping at one. The service's clock is the one that ends the keep; this
  /// one only shows it, and a fresh 601 starts it again.
  void _armCountdown(int? awaitingKeep) {
    if (awaitingKeep == null) {
      _countdown?.cancel();
      _countdown = null;
      _secondsLeft = null;
      _countedFrom = null;
      return;
    }
    if (_countedFrom == awaitingKeep && _countdown != null) return;
    _countedFrom = awaitingKeep;
    _secondsLeft = awaitingKeep;
    _countdown?.cancel();
    _countdown = Timer.periodic(const Duration(seconds: 1), (_) {
      final left = _secondsLeft;
      if (!mounted || left == null || left <= 1) return;
      setState(() => _secondsLeft = left - 1);
    });
  }

  void _close() {
    if (_closed || !mounted) return;
    _closed = true;
    endOwnRoute(context);
  }

  void _closeAfterFrame() {
    if (_closed) return;
    WidgetsBinding.instance.addPostFrameCallback((_) => _close());
  }

  Future<void> _turnOn() async {
    if (_sending || _closed) return;
    setState(() => _sending = true);
    final reportLaunch = repositoryFailureReporter(context);
    final container = ProviderScope.containerOf(context);
    final turnedOn = await turnOnKillSwitch(container);
    final launchAtSignIn = turnedOn.launchAtSignIn;
    if (launchAtSignIn != null) reportLaunch(launchAtSignIn);
    if (!mounted || _closed) return;
    if (reportTrafficBlockAnswer(context, turnedOn.answer)) {
      _close();
      return;
    }
    setState(() => _sending = false);
  }

  Future<void> _keep() async {
    if (_sending || _kept || _closed) return;
    _kept = true;
    setState(() => _sending = true);
    final answer = await ref.read(windowsKillSwitchProvider.notifier).keep();
    if (!mounted || _closed) return;
    final refused = reportTrafficBlockAnswer(context, answer);
    if (answer == TrafficBlockAnswer.applied || refused) {
      _keeping = false;
      _close();
      return;
    }
    _kept = false;
    setState(() => _sending = false);
  }

  Future<void> _turnOff() async {
    if (_turnedOff || _closed) return;
    _turnedOff = true;
    _keeping = false;
    final answer = await ref.read(windowsKillSwitchProvider.notifier).turnOff();
    if (!mounted) return;
    reportTrafficBlockAnswer(context, answer);
    _close();
  }

  @override
  Widget build(BuildContext context) {
    final killSwitch = ref.watch(windowsKillSwitchProvider);
    final keeping = killSwitch.awaitingKeepDecision;
    _keeping = keeping;
    // The seconds are known on this frame, including the one that opens
    // already on the keep. A timer started here only writes state later.
    _armCountdown(keeping ? killSwitch.awaitingKeep : null);

    ref.listen(windowsKillSwitchProvider, (previous, next) {
      if (_closed) return;
      if (next.notKept && previous?.notKept != true) {
        _keeping = false;
        _closeAfterFrame();
        return;
      }
      final wasKeeping = previous?.awaitingKeepDecision ?? false;
      if (wasKeeping && next.on && !next.awaitingKeepDecision) {
        _keeping = false;
        _closeAfterFrame();
      }
    });

    final labels = context.t.settings.killSwitch;
    final tokens = context.tokens;
    final step = keeping ? 2 : 1;
    final seconds = _secondsLeft ?? killSwitch.awaitingKeep ?? 0;

    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) return;
        final undo = _keeping && !_kept && !_turnedOff;
        _closed = true;
        _keeping = false;
        if (!undo) return;
        _turnedOff = true;
        unawaited(ref.read(windowsKillSwitchProvider.notifier).turnOff());
      },
      child: GlitchDialog(
        tone: GlitchDialogTone.neutral,
        desktop: context.shellMode.isDesktopScope,
        tablet: context.shellMode == ShellMode.tablet,
        icon: tokens.icons.blocked,
        head: GlitchStepBars(
          step: step,
          steps: 2,
          semanticLabel: context.t.settings.routing.wizard.step(
            step: step,
            steps: 2,
          ),
        ),
        title: keeping ? labels.keep.title : labels.confirm.title,
        body: keeping ? null : labels.confirm.body,
        content:
            keeping
                ? _keepBody(tokens, labels.keep.body(n: seconds), seconds)
                : null,
        cancel: keeping ? labels.keep.turnOff : context.t.common.cancel,
        verb: keeping ? labels.keep.keep : labels.confirm.action,
        verbEnabled: !_sending,
        onCancel: keeping ? () => unawaited(_turnOff()) : null,
        onVerb: () => unawaited(keeping ? _keep() : _turnOn()),
      ),
    );
  }

  Widget _keepBody(GlitchTokens tokens, String sentence, int seconds) {
    final colors = tokens.colors;
    final muted = tokens.typography.body.copyWith(color: colors.mutedFg);
    final number = '$seconds';
    final at = sentence.indexOf(number);
    if (at < 0) return Text(sentence, style: muted);
    return Text.rich(
      TextSpan(
        style: muted,
        children: [
          TextSpan(text: sentence.substring(0, at)),
          TextSpan(
            text: number,
            style: tokens.typography.body.copyWith(
              color: colors.fg,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          TextSpan(text: sentence.substring(at + number.length)),
        ],
      ),
    );
  }
}
