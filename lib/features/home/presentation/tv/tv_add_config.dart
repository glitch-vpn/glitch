// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/layout/tv_layout.dart';
import '../../../../core/theme/glitch_tokens.dart';
import '../../../../core/ui/failure_reporter.dart';
import '../../../../core/ui/glitch_settings_group.dart';
import '../../../../core/ui/glitch_toast.dart';
import '../../../../core/ui/tv_focus.dart';
import '../../../../core/ui/tv_screen.dart';
import '../../../../core/ui/tv_settings_rows.dart';
import '../../../../i18n/translations.g.dart';
import '../../application/add_config_flow.dart';
import '../../application/config_file_picker.dart';
import '../../application/home_notifier.dart';
import '../add_config_panel.dart';
import '../add_config_stepper.dart';

/// Adding a config on the television (TV18, TV20, TV21): the ways to add, a
/// typed link, and K7's step 2.2 with Add holding the ring. Nothing is stored
/// before Add; leaving the step asks «Stop adding?» as K7 does, and a finished
/// or abandoned add returns to the page that opened it.
Future<void> pushTvAddConfig(BuildContext context, WidgetRef ref) async {
  final open = ref.read(openAddConfigProvider);
  final existing = open.flow;
  if (existing != null && !existing.isDisposed) return;

  final controller = ref.read(homeControllerProvider.notifier);
  final flow = AddConfigFlow(
    addSubscription: controller.addSubscription,
    deleteSubscription: controller.deleteProvider,
    addConfigs: controller.addConfigs,
  );
  open.flow = flow;

  final navigator = Navigator.of(context);
  final opener = ModalRoute.of(context);
  final actions = AddConfigActions(
    flow: flow,
    close: () => navigator.popUntil((route) => route == opener),
    toasts: GlitchToastMessenger.maybeOf(context),
    translations: context.t,
    report: repositoryFailureReporter(context),
  );
  final picker = ref.read(configFilePickerProvider);

  try {
    await pushTvScreen<void>(
      context,
      (_) => _TvAddWays(flow: flow, actions: actions, picker: picker),
    );
  } finally {
    if (identical(open.flow, flow)) open.flow = null;
    flow.dispose();
  }
}

/// Opens the step the flow stands on: K7's step 2.2 once the text reads, else
/// the typed link, whose field says why it does not.
Future<void> _openReadStep(
  BuildContext context,
  AddConfigFlow flow,
  AddConfigActions actions,
) {
  if (flow.step == AddConfigStep.empty) {
    return pushTvScreen<void>(
      context,
      (_) => _TvTypeLink(flow: flow, actions: actions),
    );
  }
  return pushTvScreen<void>(
    context,
    (_) => _TvAddConfig(flow: flow, actions: actions),
  );
}

/// TV18.
class _TvAddWays extends StatelessWidget {
  const _TvAddWays({
    required this.flow,
    required this.actions,
    required this.picker,
  });

  final AddConfigFlow flow;
  final AddConfigActions actions;
  final ConfigFilePicker picker;

  /// Puts the picked file's text where a paste would, and waits for the flow
  /// to have read it, since the step it stands on says where to go next.
  Future<void> _importFile(BuildContext context) async {
    final text = await picker.pick();
    if (text == null || !context.mounted) return;
    if (flow.input.text != text) {
      final read = Completer<void>();
      void onRead() {
        if (!read.isCompleted) read.complete();
      }

      flow.addListener(onRead);
      try {
        flow.input.text = text;
        await read.future;
      } finally {
        flow.removeListener(onRead);
      }
    }
    if (!context.mounted) return;
    await _openReadStep(context, flow, actions);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final tokens = context.tokens;
    final reach = TvLayout.focusRoom * tokens.metrics.scale;

    return TvScreen(
      backLabel: t.navigation.home,
      title: t.addConfig.title,
      child: TvFocusRoom(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(reach),
          child: GlitchSettingsGroup.unclipped(
            children: [
              TvSettingsRow(
                autofocus: true,
                icon: tokens.icons.importFromFile,
                label: t.settings.routing.newGroup.fromFile,
                trail: GlitchRowTrail.link,
                onSelect: () => unawaited(_importFile(context)),
              ),
              TvSettingsRow(
                icon: tokens.icons.typeLink,
                label: t.addConfig.tvTypeLink,
                trail: GlitchRowTrail.link,
                onSelect:
                    () => unawaited(
                      pushTvScreen<void>(
                        context,
                        (_) => _TvTypeLink(flow: flow, actions: actions),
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

/// TV20: the field holds the focus and the system's keyboard stands over the
/// lower half. Done on that keyboard takes a link that reads on to step 2.2.
class _TvTypeLink extends StatelessWidget {
  const _TvTypeLink({required this.flow, required this.actions});

  final AddConfigFlow flow;
  final AddConfigActions actions;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final reach = TvLayout.focusRoom * context.tokens.metrics.scale;

    return TvScreen(
      backLabel: t.addConfig.title,
      title: t.addConfig.tvTypeLink,
      child: ListenableBuilder(
        listenable: flow,
        builder:
            (context, _) => TvFocusRoom(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(reach),
                child: AddConfigField.singleValue(
                  flow: flow,
                  autofocus: true,
                  onSubmitted: (_) {
                    if (flow.step == AddConfigStep.empty) return;
                    unawaited(
                      pushTvScreen<void>(
                        context,
                        (_) => _TvAddConfig(flow: flow, actions: actions),
                      ),
                    );
                  },
                ),
              ),
            ),
      ),
    );
  }
}

/// TV21: K7's step 2.2 and what follows it, without Paste or the camera. Back
/// ends the adding, asking first where K7 does.
class _TvAddConfig extends StatelessWidget {
  const _TvAddConfig({required this.flow, required this.actions});

  final AddConfigFlow flow;
  final AddConfigActions actions;

  Future<void> _leave(BuildContext context, bool didPop) async {
    if (didPop) return;
    if (!flow.asksBeforeClosing || await confirmAddConfigExit(context, flow)) {
      actions.close();
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final reach = TvLayout.focusRoom * metrics.scale;

    Widget focusTarget({
      required String label,
      required VoidCallback onSelect,
      required Widget button,
    }) => TvFocusBox(
      label: label,
      radius: metrics.roundControl,
      autofocus: true,
      onSelect: onSelect,
      builder: (context, focused) => IgnorePointer(child: button),
    );

    return PopScope<Object?>(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) => _leave(context, didPop),
      child: TvScreen(
        backLabel: t.navigation.home,
        title: t.addConfig.title,
        child: ListenableBuilder(
          listenable: flow,
          builder:
              (context, _) => TvFocusRoom(
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(reach),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: metrics.spacingSm,
                    children: [
                      AddConfigStepperBody(flow: flow, showPaste: false),
                      AddConfigStepperActions(
                        flow: flow,
                        onSubmit: actions.submit,
                        onDeleteUnfetched: actions.deleteUnfetched,
                        onClose: actions.close,
                        focusTarget: focusTarget,
                      ),
                    ],
                  ),
                ),
              ),
        ),
      ),
    );
  }
}
