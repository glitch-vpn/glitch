// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/failure_text.dart';
import '../../../../core/l10n/provider_name.dart';
import '../../../../core/layout/tv_layout.dart';
import '../../../../core/theme/glitch_metrics.dart';
import '../../../../core/theme/glitch_tokens.dart';
import '../../../../core/ui/glitch_button.dart';
import '../../../../core/ui/tv_focus.dart';
import '../../../../core/ui/tv_lazy_list.dart';
import '../../../../core/ui/tv_remote_controls.dart';
import '../../../../core/ui/tv_screen.dart';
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

const _remote = TvRemoteControls();

class _TvDiagnosticsScreen extends ConsumerStatefulWidget {
  const _TvDiagnosticsScreen();

  @override
  ConsumerState<_TvDiagnosticsScreen> createState() =>
      _TvDiagnosticsScreenState();
}

class _TvDiagnosticsScreenState extends ConsumerState<_TvDiagnosticsScreen> {
  /// The moment the providers' facts are read against.
  final _now = DateTime.now();

  final _walk = TvLazyWalk();

  @override
  void dispose() {
    _walk.dispose();
    super.dispose();
  }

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
                DiagnosticsProviderStep(now: _now, remote: _remote),
                DiagnosticsRunFooter(
                  remote: _remote,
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
            _remote.stop(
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
      DiagnosticsFinished(:final progress) => _result(
        progress,
        t,
        metrics,
        fade,
        reach,
      ),
    };
  }

  Widget _result(
    DiagnosticsProgress progress,
    Translations t,
    GlitchMetrics metrics,
    double fade,
    double reach,
  ) {
    final checked = [
      for (final check in progress.servers)
        if (check.hasOutcome) check,
    ];
    _walk.update([for (final check in checked) check.server.id]);

    return TvScreen(
      key: const ValueKey('result'),
      main: false,
      backLabel: t.navigation.settings,
      title: t.diagnostics.title,
      child: TvFocusRoom.fading(
        child: Padding(
          padding: EdgeInsets.all(reach),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: metrics.spacingSm,
            children: [
              const DiagnosticsStepBars(step: 3),
              DiagnosticsSummary(run: progress),
              Expanded(
                child: TvLazyAnchor(
                  walk: _walk,
                  child: DiagnosticsServerList(
                    servers: checked,
                    bottomInset: fade,
                    rowBuilder:
                        (context, check) => TvLazyRow(
                          walk: _walk,
                          itemKey: check.server.id,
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
              ),
            ],
          ),
        ),
      ),
    );
  }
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
