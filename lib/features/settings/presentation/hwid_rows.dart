// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/layout/shell_mode.dart';
import '../../../core/result.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/failure_reporter.dart';
import '../../../core/ui/glitch_button.dart';
import '../../../core/ui/glitch_container_route.dart';
import '../../../core/ui/glitch_dialog.dart';
import '../../../core/ui/glitch_settings_group.dart';
import '../../../core/ui/glitch_toggle.dart';
import '../../../core/ui/measure_line_width.dart';
import '../../../core/ui/tv_settings_rows.dart';
import '../../../data/data_providers.dart';
import '../../../i18n/translations.g.dart';

/// K15's HWID row of Settings › Connection: the switch that shares it, and
/// under it the number with its change and copy.
class HwidRow extends ConsumerStatefulWidget {
  const HwidRow({required this.shared, required this.hwid, super.key});

  final bool shared;

  /// Null while no request has needed one yet.
  final String? hwid;

  @override
  ConsumerState<HwidRow> createState() => _HwidRowState();
}

class _HwidRowState extends ConsumerState<HwidRow> {
  bool _changed = false;
  Timer? _changedTimer;

  @override
  void dispose() {
    _changedTimer?.cancel();
    super.dispose();
  }

  Future<void> _change() async {
    if (!await _changeHwid(context, ref) || !mounted) return;
    _changedTimer?.cancel();
    setState(() => _changed = true);
    _changedTimer = Timer(GlitchButton.copiedDuration, () {
      if (mounted) setState(() => _changed = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final labels = context.t.settings.hwid;
    final hwid = _hwidInForce(ref, widget.hwid);
    final copyLabel = context.t.accessibility.copy;

    return GlitchSettingsRow(
      icon: tokens.icons.shareHwid,
      label: labels.title,
      description: labels.description,
      control: GlitchRowToggle(value: widget.shared),
      onTap: () => _toggleSharing(context, ref, shared: widget.shared),
      footer: _HwidLine(
        hwid: hwid ?? '',
        muted: !widget.shared,
        actions: [
          Tooltip(
            message: labels.change.title,
            excludeFromSemantics: true,
            child: GlitchButton.icon(
              icon: tokens.icons.refresh,
              semanticLabel: labels.change.title,
              confirmed: _changed,
              onPressed: _change,
            ),
          ),
          Tooltip(
            message: copyLabel,
            excludeFromSemantics: true,
            child: GlitchButton.icon(
              icon: tokens.icons.copy,
              semanticLabel: copyLabel,
              confirmsCopy: true,
              onPressed:
                  hwid == null
                      ? null
                      : () => Clipboard.setData(ClipboardData(text: hwid)),
            ),
          ),
        ],
      ),
    );
  }
}

/// The number and its two buttons. The number starts level with the row's text
/// where it fits so on one line beside them, and at the icon's edge elsewhere.
class _HwidLine extends StatelessWidget {
  const _HwidLine({
    required this.hwid,
    required this.muted,
    required this.actions,
  });

  final String hwid;
  final bool muted;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final style = tokens.typography.codeS.copyWith(
      color: muted ? tokens.colors.mutedFg : tokens.colors.fg,
    );
    final textInset =
        GlitchSettingsRow.iconSize * metrics.scale + metrics.spacingSm;
    final actionsWidth =
        actions.length * metrics.iconButton +
        (actions.length - 1) * metrics.spacingXs;
    final levelWidth =
        textInset +
        measureLineWidth(context, hwid, style) +
        metrics.spacingSm +
        actionsWidth;

    return LayoutBuilder(
      builder:
          (context, constraints) => Row(
            children: [
              if (levelWidth <= constraints.maxWidth)
                SizedBox(width: textInset),
              Expanded(child: Text(hwid, style: style)),
              SizedBox(width: metrics.spacingSm),
              Row(
                mainAxisSize: MainAxisSize.min,
                spacing: metrics.spacingXs,
                children: actions,
              ),
            ],
          ),
    );
  }
}

/// The HWID on the television (K35), two stops of its `TvList`: the switch, and
/// Change HWID with the number to read off the screen.
class TvHwidRows extends ConsumerWidget {
  const TvHwidRows({required this.shared, required this.hwid, super.key});

  final bool shared;

  /// Null while no request has needed one yet.
  final String? hwid;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final labels = context.t.settings.hwid;
    final hwid = _hwidInForce(ref, this.hwid);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: tokens.metrics.spacing2xs,
      children: [
        TvSettingsRow(
          icon: tokens.icons.shareHwid,
          label: labels.title,
          description: labels.description,
          control: GlitchRowToggle(value: shared),
          onSelect: () => _toggleSharing(context, ref, shared: shared),
        ),
        TvSettingsRow(
          icon: tokens.icons.refresh,
          label: labels.change.title,
          semanticLabel: [
            labels.change.title,
            if (hwid != null) hwid,
          ].join(', '),
          // Drawn empty while the number is made, so the rows keep their place.
          value: hwid ?? '',
          address: true,
          onSelect: () => _changeHwid(context, ref),
        ),
      ],
    );
  }
}

String? _hwidInForce(WidgetRef ref, String? stored) =>
    stored ?? ref.watch(firstHwidProvider).value;

/// Sharing goes on at once and off after a question: a provider with a device
/// limit stops sending servers.
Future<void> _toggleSharing(
  BuildContext context,
  WidgetRef ref, {
  required bool shared,
}) async {
  // Taken before the question: a turned tablet can rebuild the row under it.
  final report = repositoryFailureReporter(context);
  final settings = ref.read(settingsRepositoryProvider);
  if (shared) {
    final labels = context.t.settings.hwid.turnOff;
    final turnedOff = await showGlitchDialog(
      context,
      title: labels.title,
      body: labels.body,
      cancel: context.t.common.cancel,
      verb: context.t.settings.killSwitch.keep.turnOff,
      icon: context.tokens.icons.shareHwid,
      mode: context.shellMode,
      tone: GlitchDialogTone.neutral,
    );
    if (!turnedOff) return;
  }
  report(await settings.setShareHwid(!shared));
}

/// Asks, then makes a new number; true once it is stored.
Future<bool> _changeHwid(BuildContext context, WidgetRef ref) async {
  final labels = context.t.settings.hwid.change.confirm;
  // Taken before the question: a turned tablet can rebuild the row under it.
  final report = repositoryFailureReporter(context);
  final settings = ref.read(settingsRepositoryProvider);
  final confirmed = await showGlitchDialog(
    context,
    title: labels.title,
    body: labels.body,
    cancel: context.t.common.cancel,
    verb: labels.action,
    icon: context.tokens.icons.refresh,
    mode: context.shellMode,
  );
  if (!confirmed) return false;
  final changed = await settings.regenerateHwid();
  report(changed);
  return changed is Ok;
}
