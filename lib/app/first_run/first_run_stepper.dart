// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/layout/container_regions.dart';
import '../../core/layout/shell_mode.dart';
import '../../core/result.dart';
import '../../core/theme/glitch_motion.dart';
import '../../core/theme/glitch_tokens.dart';
import '../../core/ui/failure_reporter.dart';
import '../../core/ui/glitch_button.dart';
import '../../core/ui/glitch_container_motion.dart';
import '../../core/ui/glitch_step_bars.dart';
import '../../core/ui/permission_screen.dart';
import '../../data/data_providers.dart';
import '../../features/home/presentation/add_config_panel.dart';
import '../../features/home/presentation/tv/tv_add_config.dart';
import '../../features/notifications/application/notices.dart';
import '../../features/notifications/presentation/notification_centre.dart';
import '../../i18n/translations.g.dart';
import '../desktop_window.dart';
import '../reduce_motion.dart';
import '../shell/glitch_top_bar.dart';
import '../shell/glitch_wordmark.dart';
import 'first_run_bodies.dart';
import 'first_run_import_launch.dart';
import 'first_run_step.dart';

/// The first run (K44, flow O): a page of its own, not Home, with at most three
/// steps. Add servers offers Skip until something is added, and a skip goes on
/// to Home style like Next; Home style and Settings mode hold their default
/// chosen, so Next keeps it, and the last step's action is Done. The Home style
/// is written as it is made, Settings mode when the first run ends. The
/// television has the one step, Add servers, which its first server ends.
class FirstRunStepper extends ConsumerStatefulWidget {
  const FirstRunStepper({super.key});

  static const _phoneMascotWidth = 168.0;
  static const _desktopMascotWidth = 151.9;

  @override
  ConsumerState<FirstRunStepper> createState() => _FirstRunStepperState();
}

class _FirstRunStepperState extends ConsumerState<FirstRunStepper> {
  FirstRunStep _step = FirstRunStep.add;

  /// Settings mode's choice, held until the first run ends: the desktop
  /// window changes size with it.
  bool? _advancedChoice;

  /// Whether the store took the end of the first run.
  Future<bool> _finish() async {
    final report = repositoryFailureReporter(context);
    final repository = ref.read(settingsRepositoryProvider);
    if (_advancedChoice case final advanced?) {
      report(await repository.setDesktopAdvanced(advanced));
    }
    final marked = await repository.markFirstRunDone();
    report(marked);
    return marked is Ok;
  }

  @override
  Widget build(BuildContext context) {
    final mode = context.shellMode;
    final advanced =
        _advancedChoice ??
        ref.watch(preferencesProvider).value?.desktopAdvanced ??
        false;

    if (mode.isTelevision) {
      return TvFirstRunAdd(lead: const _TvLead(), onFinish: _finish);
    }

    final added = ref.watch(listedProvidersProvider)?.isNotEmpty ?? false;
    final steps = firstRunStepsFor(
      mode,
      imported: ref.watch(firstRunImportLaunchProvider),
    );
    final step = steps.contains(_step) ? _step : steps.first;
    final index = steps.indexOf(step);
    final last = index == steps.length - 1;
    final skips = step == FirstRunStep.add && !added;

    void back() => setState(() => _step = steps[index - 1]);
    void advance() =>
        last ? unawaited(_finish()) : setState(() => _step = steps[index + 1]);

    final t = context.t;
    final label =
        skips
            ? t.common.skip
            : last
            ? t.common.done
            : t.common.next;
    final stepBars = GlitchStepBars(
      step: index + 1,
      steps: steps.length,
      semanticLabel: t.settings.routing.wizard.step(
        step: index + 1,
        steps: steps.length,
      ),
    );
    final backEnabled = index > 0;

    return PopScope<Object?>(
      canPop: !backEnabled,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) back();
      },
      child: Scaffold(
        backgroundColor: context.tokens.colors.bg,
        body: switch (mode) {
          ShellMode.mobile => _PhonePage(
            step: step,
            stepBars: stepBars,
            advanced: advanced,
            onAdvancedChosen:
                (value) => setState(() => _advancedChoice = value),
            onBack: backEnabled ? back : null,
            action: _ActionButton(
              label: label,
              primary: !skips,
              block: true,
              onPressed: advance,
            ),
          ),
          ShellMode.tablet => _TabletPage(
            step: step,
            stepBars: stepBars,
            advanced: advanced,
            onAdvancedChosen:
                (value) => setState(() => _advancedChoice = value),
            onBack: backEnabled ? back : null,
            action: _ActionButton(
              label: label,
              primary: !skips,
              block: true,
              onPressed: advance,
            ),
          ),
          ShellMode.desktopSimple || ShellMode.desktopAdvanced => _DesktopPage(
            step: step,
            stepBars: stepBars,
            advanced: advanced,
            onAdvancedChosen:
                (value) => setState(() => _advancedChoice = value),
            onBack: backEnabled ? back : null,
            action: _ActionButton(
              label: label,
              primary: !skips,
              block: false,
              onPressed: advance,
            ),
          ),
          ShellMode.television => const SizedBox.shrink(),
        },
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.label,
    required this.primary,
    required this.block,
    required this.onPressed,
  });

  final String label;
  final bool primary;
  final bool block;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) =>
      primary
          ? GlitchButton.primary(
            label: label,
            block: block,
            onPressed: onPressed,
          )
          : GlitchButton.secondary(
            label: label,
            block: block,
            onPressed: onPressed,
          );
}

/// A step's content crossfading into the next one's, as K7's stepper does
/// (F14).
class _StepSwitcher extends ConsumerWidget {
  const _StepSwitcher({
    required this.step,
    required this.mascotWidth,
    required this.advanced,
    required this.onAdvancedChosen,
  });

  final FirstRunStep step;
  final double mascotWidth;
  final bool advanced;
  final ValueChanged<bool> onAdvancedChosen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reduced = ref.watch(reduceMotionProvider);

    return AnimatedSwitcher(
      duration:
          reduced ? GlitchMotion.reducedDuration : GlitchContainerMotion.step,
      switchInCurve: Curves.easeOut,
      transitionBuilder:
          (child, animation) =>
              FadeTransition(opacity: animation, child: child),
      child: FirstRunStepContent(
        key: ValueKey(step),
        step: step,
        mascotWidth: mascotWidth,
        advanced: advanced,
        onAdvancedChosen: onAdvancedChosen,
      ),
    );
  }
}

/// The page's body: the step in the middle of the height, scrolling where the
/// window is too short for it, from the top of each [step].
class _CenteredScroll extends StatefulWidget {
  const _CenteredScroll({required this.step, required this.child});

  final FirstRunStep step;
  final Widget child;

  @override
  State<_CenteredScroll> createState() => _CenteredScrollState();
}

class _CenteredScrollState extends State<_CenteredScroll> {
  final _controller = ScrollController();

  @override
  void didUpdateWidget(_CenteredScroll oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.step != widget.step && _controller.hasClients) {
      _controller.jumpTo(0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder:
        (context, constraints) => SingleChildScrollView(
          controller: _controller,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Center(child: widget.child),
          ),
        ),
  );
}

/// The phone: the status bar on the page's `bg`; a 56 row with ← from the
/// second step and the step indicator between two 32 slots; the step in the
/// column; the action at the foot, full width.
class _PhonePage extends StatelessWidget {
  const _PhonePage({
    required this.step,
    required this.stepBars,
    required this.onBack,
    required this.action,
    required this.advanced,
    required this.onAdvancedChosen,
  });

  static const _row = 56.0;

  /// The page holds the mascot over Add servers from this width.
  static const _mascotMinimumWidth = 390.0;

  final FirstRunStep step;
  final Widget stepBars;
  final VoidCallback? onBack;
  final Widget action;
  final bool advanced;
  final ValueChanged<bool> onAdvancedChosen;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final holdsMascot = MediaQuery.sizeOf(context).width >= _mascotMinimumWidth;

    return SafeArea(
      child: Column(
        children: [
          SizedBox(
            height: _row * metrics.scale,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: metrics.spacingMd),
              child: _StepRow(stepBars: stepBars, onBack: onBack),
            ),
          ),
          Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: metrics.spacingMd),
              child: _CenteredScroll(
                step: step,
                child: _StepSwitcher(
                  step: step,
                  advanced: advanced,
                  onAdvancedChosen: onAdvancedChosen,
                  mascotWidth:
                      holdsMascot
                          ? FirstRunStepper._phoneMascotWidth * metrics.scale
                          : 0,
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              metrics.spacingMd,
              metrics.spacingMd,
              metrics.spacingMd,
              metrics.spacingLg,
            ),
            child: action,
          ),
        ],
      ),
    );
  }
}

/// The back slot, the step indicator and a slot of the same width.
class _StepRow extends StatelessWidget {
  const _StepRow({required this.stepBars, required this.onBack});

  final Widget stepBars;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final slot = tokens.metrics.iconButton;

    return Row(
      spacing: tokens.metrics.spacingSm,
      children: [
        SizedBox(
          width: slot,
          child:
              onBack == null
                  ? null
                  : GlitchButton.icon(
                    icon: tokens.icons.collapse,
                    semanticLabel: context.t.accessibility.back,
                    onPressed: onBack,
                  ),
        ),
        Expanded(child: stepBars),
        SizedBox(width: slot),
      ],
    );
  }
}

/// The tablet: the phone's page in a 480 column centred on the screen, at a
/// finger's density.
class _TabletPage extends StatelessWidget {
  const _TabletPage({
    required this.step,
    required this.stepBars,
    required this.onBack,
    required this.action,
    required this.advanced,
    required this.onAdvancedChosen,
  });

  final FirstRunStep step;
  final Widget stepBars;
  final VoidCallback? onBack;
  final Widget action;
  final bool advanced;
  final ValueChanged<bool> onAdvancedChosen;

  @override
  Widget build(BuildContext context) {
    final metrics = context.tokens.metrics;

    return SafeArea(
      child: _CenteredScroll(
        step: step,
        child: SizedBox(
          width: PermissionScreen.tabletColumn * metrics.scale,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: metrics.spacingXl,
            children: [
              _StepRow(stepBars: stepBars, onBack: onBack),
              _StepSwitcher(
                step: step,
                advanced: advanced,
                onAdvancedChosen: onAdvancedChosen,
                mascotWidth: FirstRunStepper._phoneMascotWidth * metrics.scale,
              ),
              action,
            ],
          ),
        ),
      ),
    );
  }
}

/// The desktop: in the window under its header, without the rail, since the
/// app is not set up and there is nowhere to go. A 560 column: the indicator at
/// its top, the step, and at its foot Back at the left from the second step and
/// the action at the right.
class _DesktopPage extends ConsumerWidget {
  const _DesktopPage({
    required this.step,
    required this.stepBars,
    required this.onBack,
    required this.action,
    required this.advanced,
    required this.onAdvancedChosen,
  });

  static const _column = 560.0;

  final FirstRunStep step;
  final Widget stepBars;
  final VoidCallback? onBack;
  final Widget action;
  final bool advanced;
  final ValueChanged<bool> onAdvancedChosen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final mode = context.shellMode;
    // The drawers and dialogs of the first run open under the window's header.
    final underHeader = EdgeInsets.only(
      top: GlitchTopBar.heightFor(mode, metrics),
    );

    return Column(
      children: [
        GlitchTopBar(
          mode: mode,
          hasRail: false,
          onAdd: () => showAddConfig(context, ref),
          onNotifications: () => showNotificationCentre(context, ref),
          unreadNotifications: ref.watch(hasUnreadNoticeProvider),
          onDragWindow: startWindowDrag,
          onMinimize: minimizeWindow,
          onClose: closeWindow,
        ),
        Expanded(
          child: ContainerRegionInset(
            region: ContainerRegion.dialog,
            insets: underHeader,
            child: ContainerRegionInset(
              region: ContainerRegion.drawer,
              insets: underHeader,
              child: Padding(
                padding: EdgeInsets.all(metrics.spacingLg),
                child: _CenteredScroll(
                  step: step,
                  child: SizedBox(
                    width: _column * metrics.scale,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: metrics.spacingXl,
                      children: [
                        stepBars,
                        _StepSwitcher(
                          step: step,
                          advanced: advanced,
                          onAdvancedChosen: onAdvancedChosen,
                          mascotWidth:
                              FirstRunStepper._desktopMascotWidth *
                              metrics.scale,
                        ),
                        Row(
                          spacing: metrics.spacingSm,
                          children: [
                            if (onBack != null)
                              GlitchButton.secondary(
                                label: context.t.common.back,
                                icon: tokens.icons.back,
                                onPressed: onBack,
                              ),
                            const Spacer(),
                            action,
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// The logo where the television's way back would stand (K32, TV128).
class _TvLead extends StatelessWidget {
  const _TvLead();

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.all(context.tokens.metrics.spacing2xs),
    child: const GlitchWordmark(),
  );
}
