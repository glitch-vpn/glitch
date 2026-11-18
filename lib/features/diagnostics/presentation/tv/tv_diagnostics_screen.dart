// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/failure_text.dart';
import '../../../../core/l10n/provider_name.dart';
import '../../../../core/layout/tv_layout.dart';
import '../../../../core/theme/glitch_tokens.dart';
import '../../../../core/ui/glitch_button.dart';
import '../../../../core/ui/tv_focus.dart';
import '../../../../core/ui/tv_more_below.dart';
import '../../../../core/ui/tv_screen.dart';
import '../../../../core/ui/tv_settings_rows.dart';
import '../../../../core/utils/untrusted_input.dart';
import '../../../../data/vpn/diagnostics.dart';
import '../../../../i18n/translations.g.dart';
import '../../application/diagnostics_controller.dart';
import '../diagnostics_panel.dart' show DiagnosticsStepBars;
import '../diagnostics_provider_step.dart';
import '../diagnostics_result.dart';
import '../diagnostics_run_step.dart';

/// The diagnostics wizard on the television (TV37, TV38, TV28): the phone's
/// three steps, one screen each under Settings, the controller's state saying
/// which. The run ends with Stop or with the way back, and both lead to the
/// result; Back from the result returns to Settings.
Future<void> pushTvDiagnostics(BuildContext context) =>
    pushTvScreen<void>(context, (_) => const _TvDiagnosticsScreen());

class _TvDiagnosticsScreen extends ConsumerStatefulWidget {
  const _TvDiagnosticsScreen();

  @override
  ConsumerState<_TvDiagnosticsScreen> createState() =>
      _TvDiagnosticsScreenState();
}

class _TvDiagnosticsScreenState extends ConsumerState<_TvDiagnosticsScreen> {
  /// The moment the providers' facts are read against.
  final _now = DateTime.now();

  /// An element the D-pad stands on, drawn by [builder]; without an
  /// [onSelect] the D-pad walks past it.
  Widget _focusTarget({
    required String label,
    required double radius,
    required VoidCallback? onSelect,
    required Widget Function(bool focused) builder,
    bool autofocus = false,
  }) => TvFocusBox(
    label: label,
    radius: radius,
    enabled: onSelect != null,
    autofocus: autofocus,
    onSelect: onSelect,
    builder: (context, focused) => IgnorePointer(child: builder(focused)),
  );

  /// A text field the D-pad passes without raising the keyboard.
  Widget _fieldTarget({
    required String label,
    required double radius,
    required Widget Function(FocusNode fieldNode, VoidCallback endTyping)
    builder,
    bool startTyping = false,
  }) => _TvTypingTarget(
    label: label,
    radius: radius,
    startTyping: startTyping,
    builder: builder,
  );

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final scale = metrics.scale;
    final reach = TvLayout.focusRoom * scale;
    final fade = TvLayout.moreBelowFade * scale;
    final state = ref.watch(diagnosticsControllerProvider);
    final controller = ref.read(diagnosticsControllerProvider.notifier);

    return switch (state) {
      DiagnosticsSteps() => TvScreen(
        key: const ValueKey('provider'),
        backLabel: t.navigation.settings,
        title: t.diagnostics.title,
        child: TvFocusRoom(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(reach),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: metrics.spacingSm,
              children: [
                const DiagnosticsStepBars(step: 1),
                DiagnosticsProviderStep(
                  now: _now,
                  focusTarget: _focusTarget,
                  fieldTarget: _fieldTarget,
                ),
                DiagnosticsRunFooter(
                  focusTarget: _focusTarget,
                  onRun:
                      (provider) => controller.run(
                        provider,
                        providerName: providerDisplayName(t, provider.provider),
                      ),
                ),
              ],
            ),
          ),
        ),
      ),
      DiagnosticsRunning(:final provider, :final progress) => PopScope<Object?>(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) controller.stop();
        },
        child: TvScreen(
          key: const ValueKey('run'),
          main: false,
          backLabel: t.navigation.settings,
          title: t.diagnostics.title,
          actions: [
            _focusTarget(
              label: t.diagnostics.stop,
              radius: metrics.roundControl,
              autofocus: true,
              onSelect: controller.stop,
              builder:
                  (focused) => GlitchButton.secondary(
                    label: t.diagnostics.stop,
                    onPressed: controller.stop,
                  ),
            ),
          ],
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: metrics.spacingSm,
            children: [
              const DiagnosticsStepBars(step: 2),
              DiagnosticsProgressLine(
                finished: progress?.finished ?? 0,
                total: progress?.servers.length ?? provider.servers.length,
              ),
              Expanded(
                child: DiagnosticsServerList(
                  servers: progress?.servers ?? const <ServerCheck>[],
                ),
              ),
            ],
          ),
        ),
      ),
      DiagnosticsFinished(:final progress) => TvScreen(
        key: const ValueKey('result'),
        main: false,
        backLabel: t.navigation.settings,
        title: t.diagnostics.title,
        child: Stack(
          children: [
            TvFocusRoom(
              child: Padding(
                padding: EdgeInsets.all(reach),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: metrics.spacingSm,
                  children: [
                    const DiagnosticsStepBars(step: 3),
                    DiagnosticsSummary(run: progress),
                    Expanded(
                      child: DiagnosticsServerList(
                        servers:
                            progress.servers
                                .where((check) => check.hasOutcome)
                                .toList(),
                        bottomInset: fade,
                        rowBuilder:
                            (context, check) => TvFocusBox(
                              label: _reading(t, check),
                              radius: metrics.roundCard,
                              clearBelow: fade,
                              builder:
                                  (context, focused) => DiagnosticServerRow(
                                    check: check,
                                    lifted: focused,
                                  ),
                            ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const TvMoreBelow(),
          ],
        ),
      ),
    };
  }
}

/// A text field in a list: a stop the D-pad passes, where OK starts typing in
/// the field. Back or Done ends typing and leaves the focus on the stop, and
/// Back is spent on that, not on leaving the screen.
class _TvTypingTarget extends StatefulWidget {
  const _TvTypingTarget({
    required this.label,
    required this.radius,
    required this.startTyping,
    required this.builder,
  });

  final String label;
  final double radius;
  final bool startTyping;
  final Widget Function(FocusNode fieldNode, VoidCallback endTyping) builder;

  @override
  State<_TvTypingTarget> createState() => _TvTypingTargetState();
}

class _TvTypingTargetState extends State<_TvTypingTarget> {
  late final _stop = FocusNode(debugLabel: widget.label);
  late final _field = FocusNode(debugLabel: '${widget.label} field');
  bool _typing = false;

  @override
  void initState() {
    super.initState();
    _field.addListener(_onFieldFocusChange);
    if (widget.startTyping) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _startTyping());
    }
  }

  @override
  void dispose() {
    _field
      ..removeListener(_onFieldFocusChange)
      ..dispose();
    _stop.dispose();
    super.dispose();
  }

  void _startTyping() {
    if (!mounted || _typing) return;
    setState(() => _typing = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _typing) _field.requestFocus();
    });
  }

  void _endTyping() {
    if (mounted) _stop.requestFocus();
  }

  /// The field lost the focus, by Done, Back or the D-pad moving on.
  void _onFieldFocusChange() {
    if (_field.hasFocus || !_typing) return;
    setState(() => _typing = false);
  }

  @override
  Widget build(BuildContext context) => PopScope<Object?>(
    canPop: !_typing,
    onPopInvokedWithResult: (didPop, _) {
      // A refused pop reaches every scope of the route, the idle rows' too.
      if (!didPop && _typing) _endTyping();
    },
    child: TvFocusBox(
      label: widget.label,
      radius: widget.radius,
      holdsInput: true,
      focusNode: _stop,
      onSelect: _startTyping,
      builder:
          (context, focused) => ExcludeFocus(
            excluding: !_typing,
            child: widget.builder(_field, _endTyping),
          ),
    ),
  );
}

/// What a screen reader says of a result row: the server and how it answered.
String _reading(Translations t, ServerCheck check) {
  final name = displayedText(check.server.name);
  return switch (check) {
    ServerFailed(:final failure) =>
      '$name, ${diagnosticFailureText(failure.kind, t)}',
    ServerAnswered(:final pingMilliseconds) =>
      '$name, $pingMilliseconds${t.ping.unit}',
    ServerWaiting() || ServerChecking() => name,
  };
}
