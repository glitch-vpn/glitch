// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/provider_name.dart';
import '../../../../core/layout/tv_layout.dart';
import '../../../../core/theme/glitch_tokens.dart';
import '../../../../core/ui/glitch_button.dart';
import '../../../../core/ui/glitch_step_bars.dart';
import '../../../../core/ui/tv_focus.dart';
import '../../../../core/ui/tv_more_below.dart';
import '../../../../core/ui/tv_screen.dart';
import '../../../../core/ui/tv_settings_rows.dart';
import '../../../../data/vpn/diagnostics.dart';
import '../../../../i18n/translations.g.dart';
import '../../application/diagnostics_controller.dart';
import '../diagnostics_provider_step.dart';
import '../diagnostics_result.dart';
import '../diagnostics_run_step.dart';

const _steps = 3;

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

  Widget _stepBars(int step) => GlitchStepBars(
    step: step,
    steps: _steps,
    semanticLabel: context.t.settings.routing.wizard.step(
      step: step,
      steps: _steps,
    ),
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
                _stepBars(1),
                DiagnosticsProviderStep(now: _now),
                DiagnosticsRunFooter(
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
          backLabel: t.navigation.settings,
          title: t.diagnostics.title,
          actions: [
            TvFocusBox(
              label: t.diagnostics.stop,
              radius: metrics.roundControl,
              autofocus: true,
              onSelect: controller.stop,
              builder:
                  (context, focused) => IgnorePointer(
                    child: GlitchButton.secondary(
                      label: t.diagnostics.stop,
                      onPressed: () {},
                    ),
                  ),
            ),
          ],
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: metrics.spacingSm,
            children: [
              _stepBars(2),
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
                    _stepBars(3),
                    DiagnosticsSummary(run: progress),
                    Expanded(
                      child: DiagnosticsServerList(
                        servers:
                            progress.servers
                                .where((check) => check.hasOutcome)
                                .toList(),
                        focusable: true,
                        bottomInset: fade,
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
