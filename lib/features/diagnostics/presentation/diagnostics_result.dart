// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show PlatformException;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/failure_text.dart';
import '../../../core/layout/shell_mode.dart';
import '../../../core/theme/glitch_effects.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/glitch_button.dart';
import '../../../core/ui/glitch_container_route.dart';
import '../../../core/ui/glitch_toast.dart';
import '../../../core/utils/off_ui_thread.dart';
import '../../../core/utils/open_url.dart';
import '../../../data/vpn/diagnostics.dart';
import '../../../data/vpn/diagnostics_report.dart';
import '../../../i18n/translations.g.dart';
import '../application/report_files.dart';

/// How many servers of [run] answered and how many have an outcome, the two
/// numbers «28 of 30 servers answering» is made of.
({int answering, int checked}) diagnosticsCounts(DiagnosticsProgress run) => (
  answering: run.servers.whereType<ServerAnswered>().length,
  checked: run.finished,
);

/// K28, the summary of step 3: «28 of 30 servers answering» in the title role,
/// under it, for a run stopped part-way, how far it got, then each kind of
/// failure with its count.
class DiagnosticsSummary extends StatelessWidget {
  const DiagnosticsSummary({required this.run, super.key});

  final DiagnosticsProgress run;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;
    final texts = context.t.diagnostics;

    final (:answering, :checked) = diagnosticsCounts(run);
    final failed = run.servers.whereType<ServerFailed>().toList();
    final stoppedEarly = run.stopped && checked < run.servers.length;

    final counts = <DiagnosticFailureKind, int>{};
    for (final server in failed) {
      counts.update(
        server.failure.kind,
        (count) => count + 1,
        ifAbsent: () => 1,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: metrics.spacingXs,
      children: [
        Text(
          texts.answering(n: checked, answering: answering),
          style: tokens.typography.title.copyWith(color: colors.fg),
        ),
        if (stoppedEarly)
          Text(
            texts.stoppedAt(n: run.servers.length, checked: checked),
            style: tokens.typography.bodyS.copyWith(color: colors.mutedFg),
          ),
        if (counts.isNotEmpty)
          Wrap(
            spacing: metrics.spacingLg,
            runSpacing: metrics.spacingXs,
            children: [
              for (final MapEntry(:key, :value) in counts.entries)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: metrics.spacingXs,
                  children: [
                    Flexible(
                      child: Text(
                        diagnosticFailureText(key, context.t),
                        style: tokens.typography.labelS.copyWith(
                          color: colors.mutedFg,
                        ),
                      ),
                    ),
                    Text(
                      '$value',
                      style: tokens.typography.codeS.copyWith(
                        color: colors.dangerFg,
                      ),
                    ),
                  ],
                ),
            ],
          ),
      ],
    );
  }
}

/// The footer of step 3: «Open provider support», only when the provider set an
/// address, then Save and Share. Desktop has Save as the main button, the phone
/// Share. [onHandedOver] runs once the report has gone to a file or a share
/// target; a dialog the user closed hands nothing over. Both buttons stay off
/// while the report is encoding or being handed over, so a second tap cannot
/// clear the share folder out from under the first.
class DiagnosticsResultActions extends ConsumerStatefulWidget {
  const DiagnosticsResultActions({
    required this.report,
    required this.onHandedOver,
    this.supportUrl,
    this.openUrl = openExternalUrl,
    super.key,
  });

  final DiagnosticsReport report;
  final VoidCallback onHandedOver;

  /// The provider's support address; null or empty draws no link.
  final String? supportUrl;
  final Future<void> Function(String url) openUrl;

  @override
  ConsumerState<DiagnosticsResultActions> createState() =>
      _DiagnosticsResultActionsState();
}

class _DiagnosticsResultActionsState
    extends ConsumerState<DiagnosticsResultActions> {
  var _busy = false;

  void _save() {
    if (_busy) return;
    setState(() => _busy = true);
    unawaited(_finishSave());
  }

  Future<void> _finishSave() async {
    final toasts = GlitchToastMessenger.maybeOf(context);
    final failureText = context.t.diagnostics.saveFailed;
    final offUiThread = ref.read(offUiThreadProvider);
    final files = ref.read(reportFilesProvider);
    try {
      final bytes = await widget.report.encodeBytes(offUiThread: offUiThread);
      final handedOver = await files.save(widget.report.fileName, bytes);
      if (handedOver) widget.onHandedOver();
    } on PlatformException {
      toasts?.show(type: GlitchToastType.error, message: failureText);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _share() {
    if (_busy) return;
    setState(() => _busy = true);
    unawaited(_finishShare());
  }

  Future<void> _finishShare() async {
    final offUiThread = ref.read(offUiThreadProvider);
    final files = ref.read(reportFilesProvider);
    try {
      final bytes = await widget.report.encodeBytes(offUiThread: offUiThread);
      final handedOver = await files.share(widget.report.fileName, bytes);
      if (handedOver) widget.onHandedOver();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final t = context.t;
    final desktopScope = context.shellMode.isDesktopScope;

    final saveButton = (desktopScope
        ? GlitchButton.primary
        : GlitchButton.secondary)(
      label: t.common.save,
      icon: tokens.icons.download,
      block: true,
      onPressed: _busy ? null : _save,
    );
    final shareButton = (desktopScope
        ? GlitchButton.secondary
        : GlitchButton.primary)(
      label: t.serverSelection.share,
      icon: tokens.icons.share,
      block: true,
      onPressed: _busy ? null : _share,
    );
    final support = widget.supportUrl;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: metrics.spacingSm,
      children: [
        if (support != null && support.isNotEmpty)
          Align(
            alignment: Alignment.centerLeft,
            child: GlitchButton.link(
              label: t.diagnostics.openProviderSupport,
              external: true,
              onPressed: () => widget.openUrl(support),
            ),
          ),
        Row(
          spacing: metrics.spacingSm,
          children: [
            Expanded(child: desktopScope ? shareButton : saveButton),
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(
                  right: GlitchEffects.buttonPrimaryReach * metrics.scale,
                ),
                child: desktopScope ? saveButton : shareButton,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// F13 «Discard the report?»: true when Discard is chosen.
Future<bool> confirmDiscardReport(BuildContext context) {
  final t = context.t;
  return showGlitchDialog(
    context,
    title: t.diagnostics.discard.title,
    body: t.diagnostics.discard.body,
    cancel: t.common.cancel,
    verb: t.diagnostics.discard.verb,
    icon: context.tokens.icons.delete,
    mode: context.shellMode,
  );
}

/// Takes every way out of a report that was neither saved nor shared and asks
/// whether to discard it first, since nothing else on this device keeps it.
/// [onClose] closes the surface once Discard is chosen.
class ReportDiscardGuard extends StatelessWidget {
  const ReportDiscardGuard({
    required this.handedOver,
    required this.onClose,
    required this.child,
    super.key,
  });

  final bool handedOver;
  final void Function(BuildContext context) onClose;
  final Widget child;

  @override
  Widget build(BuildContext context) => PopScope<Object?>(
    canPop: handedOver,
    onPopInvokedWithResult: (didPop, _) async {
      if (didPop) return;
      if (await confirmDiscardReport(context) && context.mounted) {
        onClose(context);
      }
    },
    child: child,
  );
}
