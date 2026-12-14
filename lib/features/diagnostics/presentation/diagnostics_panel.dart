// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/provider_name.dart';
import '../../../core/layout/shell_mode.dart';
import '../../../core/result.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/failure_reporter.dart';
import '../../../core/ui/glitch_container_route.dart';
import '../../../core/ui/glitch_step_bars.dart';
import '../../../core/ui/link_form.dart';
import '../../../data/data_providers.dart';
import '../../../data/repositories/repository_failure.dart';
import '../../../data/vpn/diagnostics.dart';
import '../../../i18n/translations.g.dart';
import '../../settings/application/windows_kill_switch.dart';
import '../application/diagnostics_controller.dart';
import 'diagnostics_provider_step.dart';
import 'diagnostics_result.dart';
import 'diagnostics_run_step.dart';

const _steps = 3;

/// Opens the diagnostics wizard (K26–K28; DS1–DS5, DP1–DP3, DM1–DM5): the F12
/// drawer on the desktop, the F6 sheet without × on the phone. Closing it
/// stops a run that is still going.
Future<void> showDiagnosticsPanel(BuildContext context) async {
  final container = ProviderScope.containerOf(context);
  final mode = context.shellMode;
  final now = DateTime.now();
  final changed = ValueNotifier<int>(0);
  final subscription = container.listen<DiagnosticsState>(
    diagnosticsControllerProvider,
    (_, _) => changed.value++,
  );

  try {
    await showGlitchPanel<void>(
      context,
      mode: mode,
      rebuildOn: changed,
      builder:
          (panelContext) => _content(
            panelContext,
            container: container,
            mode: mode,
            now: now,
          ),
    );
  } finally {
    // Closing the last listener disposes the controller, which stops a run.
    subscription.close();
    changed.dispose();
  }
}

/// The wizard's step indicator, which owns the number of steps.
class DiagnosticsStepBars extends StatelessWidget {
  const DiagnosticsStepBars({required this.step, super.key});

  final int step;

  @override
  Widget build(BuildContext context) => GlitchStepBars(
    step: step,
    steps: _steps,
    semanticLabel: context.t.settings.routing.wizard.step(
      step: step,
      steps: _steps,
    ),
  );
}

Widget _stack(BuildContext context, List<Widget> children) => Column(
  crossAxisAlignment: CrossAxisAlignment.stretch,
  spacing: context.tokens.metrics.spacingSm,
  children: children,
);

/// Step 1 as the panel composes it: the step bars, the providers and the check
/// addresses, then [footer]'s «Run». [now] is the moment the providers' facts
/// are read against.
@visibleForTesting
GlitchPanelContent diagnosticsProviderContent(
  BuildContext context, {
  required DateTime now,
  required Widget footer,
}) => GlitchPanelContent(
  title: context.t.diagnostics.title,
  bodyKey: 'provider',
  body: _stack(context, [
    const DiagnosticsStepBars(step: 1),
    DiagnosticsProviderStep(now: now),
  ]),
  footer: footer,
);

GlitchPanelContent _content(
  BuildContext context, {
  required ProviderContainer container,
  required ShellMode mode,
  required DateTime now,
}) {
  final t = context.t;
  final metrics = context.tokens.metrics;
  final controller = container.read(diagnosticsControllerProvider.notifier);
  final state = container.read(diagnosticsControllerProvider);

  Widget bars(int step) => DiagnosticsStepBars(step: step);

  Widget stack(List<Widget> children) => _stack(context, children);

  return switch (state) {
    DiagnosticsSteps() => diagnosticsProviderContent(
      context,
      now: now,
      footer: _ExitGuard(
        container: container,
        child: DiagnosticsRunFooter(
          onRun: (provider) {
            if (container.read(windowsKillSwitchHoldsProvider)) {
              repositoryFailureReporter(context)(
                const Err(KillSwitchHolding()),
              );
              return;
            }
            controller.run(
              provider,
              providerName: providerDisplayName(t, provider.provider),
            );
          },
        ),
      ),
    ),
    DiagnosticsRunning(:final provider, :final progress) => () {
      final servers = progress?.servers ?? const <ServerCheck>[];
      final head = stack([
        bars(2),
        DiagnosticsProgressLine(
          finished: progress?.finished ?? 0,
          total: progress?.servers.length ?? provider.servers.length,
        ),
      ]);
      final footer = _ExitGuard(
        container: container,
        child: DiagnosticsStopFooter(onStop: () => controller.stop()),
      );
      return mode.isWide
          ? GlitchPanelContent.slivers(
            title: t.diagnostics.title,
            bodyKey: 'run',
            focusesField: false,
            footer: footer,
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.only(bottom: metrics.spacingSm),
                  child: head,
                ),
              ),
              SliverFillRemaining(
                hasScrollBody: true,
                child: DiagnosticsServerList(servers: servers),
              ),
            ],
          )
          : GlitchPanelContent(
            title: t.diagnostics.title,
            bodyKey: 'run',
            focusesField: false,
            footer: footer,
            body: stack([
              head,
              DiagnosticsServerList(
                servers: servers,
                visibleRows: DiagnosticsRunLayout.phoneRows,
              ),
            ]),
          );
    }(),
    DiagnosticsFinished(:final provider, :final progress, :final report) =>
      diagnosticsResultContent(
        context,
        mode: mode,
        progress: progress,
        footer: _ExitGuard(
          container: container,
          child: DiagnosticsResultActions(
            report: report,
            supportUrl:
                container
                    .read(subscriptionsProvider)
                    .value?[provider.provider.id]
                    ?.supportUrl,
            onHandedOver: controller.markHandedOver,
          ),
        ),
      ),
  };
}

/// Takes every way out of the panel — ×, Esc, the scrim, a swipe, back — which
/// all reach it through `maybePop`. While a run is going the pop stops the run
/// and the panel moves on to the result; on a result the report guard decides;
/// otherwise the panel closes.
class _ExitGuard extends StatelessWidget {
  const _ExitGuard({required this.container, required this.child});

  final ProviderContainer container;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final state = container.read(diagnosticsControllerProvider);
    return switch (state) {
      DiagnosticsRunning() => PopScope<Object?>(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) async {
          if (didPop) return;
          await container.read(diagnosticsControllerProvider.notifier).stop();
        },
        child: child,
      ),
      DiagnosticsSteps() => child,
      DiagnosticsFinished(:final handedOver) => ReportDiscardGuard(
        handedOver: handedOver,
        onClose: closeGlitchPanel,
        child: child,
      ),
    };
  }
}

/// Step 3 as the panel composes it: the step bars, the summary, the list head
/// and the rows of the servers checked, then [footer]'s actions. The desktop
/// drawer lets the list fill the body; the phone's sheet carries every row in
/// its own scrolling body.
///
/// A report that came from a TV, named by [receivedFrom], is a container of its
/// own: titled as the report, with who sent it over the summary and no step
/// bars, since no run of this device led to it.
GlitchPanelContent diagnosticsResultContent(
  BuildContext context, {
  required ShellMode mode,
  required DiagnosticsProgress progress,
  required Widget footer,
  LinkPeer? receivedFrom,
}) {
  final t = context.t;
  final tokens = context.tokens;
  final metrics = tokens.metrics;
  final checked = progress.servers.where((check) => check.hasOutcome).toList();
  final head = Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: metrics.spacingSm,
    children: [
      if (receivedFrom case final peer?)
        LinkPeerLine.from(peer)
      else
        const DiagnosticsStepBars(step: 3),
      DiagnosticsSummary(run: progress),
    ],
  );
  final title =
      receivedFrom == null ? t.diagnostics.title : t.diagnostics.reportTitle;
  final icon = receivedFrom == null ? null : tokens.icons.supportAgent;
  return mode.isWide
      ? GlitchPanelContent.slivers(
        title: title,
        icon: icon,
        bodyKey: 'result',
        focusesField: false,
        footer: footer,
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.only(bottom: metrics.spacingSm),
              child: head,
            ),
          ),
          SliverFillRemaining(
            hasScrollBody: true,
            child: DiagnosticsServerList(servers: checked),
          ),
        ],
      )
      : GlitchPanelContent.slivers(
        title: title,
        icon: icon,
        bodyKey: 'result',
        focusesField: false,
        footer: footer,
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.only(bottom: metrics.spacingSm),
              child: head,
            ),
          ),
          DiagnosticsRowsSliver(servers: checked),
        ],
      );
}
