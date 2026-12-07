// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/layout/shell_mode.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/config_editor/budgeted_column.dart';
import '../../../core/ui/glitch_button.dart';
import '../../../core/ui/glitch_container_route.dart';
import '../../../core/ui/glitch_field.dart';
import '../../../core/ui/glitch_panel_body_budget.dart';
import '../../../core/ui/glitch_record_preview.dart';
import '../../../core/ui/glitch_settings_group.dart';
import '../../../core/ui/glitch_toggle.dart';
import '../../../core/ui/link_form.dart';
import '../../../i18n/translations.g.dart';
import '../application/record_share_file.dart';

/// K31, opened by Share in Logs and the Routing Inspector: a drawer on the
/// desktop (IP4, IP5), a sheet without × on the phone (IM6, IM7). [linesFor]
/// is what would leave for either position of «Hide app names», which is off
/// every time the container opens. Both lists are taken once at that
/// opening; a later rebuild, a resize included, shows the list already
/// taken. [filePrefix] is [logsShareFilePrefix] or [routesShareFilePrefix].
///
/// Nothing leaves the device before Copy or Share, and closing hands nothing
/// over. Share writes every line to a file. Copy puts on the clipboard the
/// newest whole lines that fit [clipboardCopyByteLimit], and is off when the
/// newest non-empty line does not fit.
Future<void> showRecordShare(
  BuildContext context, {
  required List<String> Function({required bool hideAppNames}) linesFor,
  required String filePrefix,
}) {
  final hideAppNames = ValueNotifier(false);
  final shown = linesFor(hideAppNames: false);
  final hidden = linesFor(hideAppNames: true);
  return showGlitchPanel<void>(
    context,
    mode: context.shellMode,
    rebuildOn: hideAppNames,
    builder: (panelContext) {
      final lines = hideAppNames.value ? hidden : shown;
      return GlitchPanelContent(
        title: panelContext.t.serverSelection.share,
        focusesField: false,
        body: _ShareBody(
          lines: lines,
          hideAppNames: hideAppNames.value,
          onToggle: () => hideAppNames.value = !hideAppNames.value,
        ),
        footer: _ShareActions(lines: lines, filePrefix: filePrefix),
      );
    },
  ).whenComplete(hideAppNames.dispose);
}

/// What a TV sent as logs or connections, in K31's container (DS8, DP4, DM9):
/// titled by [title] and [icon], with who sent it over the preview and no «Hide
/// app names» row, since the TV applied it before sending. Share and Copy
/// follow the same rule as [showRecordShare]. Nothing is written before either.
GlitchPanelContent receivedRecordsContent({
  required String title,
  required IconData icon,
  required LinkPeer peer,
  required String text,
  required String filePrefix,
}) {
  final lines = text.isEmpty ? const <String>[] : text.split('\n');
  return GlitchPanelContent(
    title: title,
    icon: icon,
    bodyKey: 'received',
    focusesField: false,
    body: _ShareBody.received(lines: lines, peer: peer),
    footer: _ShareActions(lines: lines, filePrefix: filePrefix),
  );
}

/// «Hide app names», and 12 under it the preview, which gives way first when
/// the container reaches its limit. A [peer] stands over the preview in the
/// row's place: the text came from that TV.
class _ShareBody extends StatelessWidget {
  const _ShareBody({
    required this.lines,
    required bool this.hideAppNames,
    required VoidCallback this.onToggle,
  }) : peer = null;

  const _ShareBody.received({required this.lines, required LinkPeer this.peer})
    : hideAppNames = null,
      onToggle = null;

  final List<String> lines;

  /// Null draws no «Hide app names» row.
  final bool? hideAppNames;
  final VoidCallback? onToggle;
  final LinkPeer? peer;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final budget = GlitchPanelBodyBudget.maybeOf(context);
    final hide = hideAppNames;
    final receivedFrom = peer;
    final aboveField =
        (hide == null ? 0 : metrics.listRow + metrics.spacingSm) +
        (receivedFrom == null
            ? 0
            : LinkPeerLine.height(tokens) + metrics.spacingSm);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: metrics.spacingSm,
      children: [
        if (receivedFrom != null) LinkPeerLine.from(receivedFrom),
        if (hide != null)
          GlitchSettingsGroup(
            children: [
              GlitchSettingsRow(
                icon: tokens.icons.hideAppNames,
                label: context.t.shareSheet.hideAppNames,
                control: GlitchRowToggle(value: hide),
                onTap: onToggle,
              ),
            ],
          ),
        BudgetedColumn(
          budget: budget == null ? null : budget - aboveField,
          minimumHeight:
              (2 * GlitchField.textVerticalPadding +
                  GlitchField.minimumCodeLines * GlitchField.codeLineHeight) *
              metrics.scale,
          stretching: GlitchRecordPreview(lines: lines),
          fixed: const SizedBox.shrink(),
        ),
      ],
    );
  }
}

/// Copy and Share: two secondaries of equal width, 12 apart. Both are off
/// while there is nothing to hand over. Copy is also off when the newest
/// non-empty line does not fit [clipboardCopyByteLimit]; Share still sends
/// the file. Share is off while one file is being handed over, so a second
/// tap does not clear the folder the first is writing.
class _ShareActions extends ConsumerStatefulWidget {
  const _ShareActions({required this.lines, required this.filePrefix});

  final List<String> lines;
  final String filePrefix;

  @override
  ConsumerState<_ShareActions> createState() => _ShareActionsState();
}

class _ShareActionsState extends ConsumerState<_ShareActions> {
  var _sharing = false;

  void _share() {
    if (_sharing) return;
    setState(() => _sharing = true);
    unawaited(_finishShare());
  }

  Future<void> _finishShare() async {
    try {
      await ref
          .read(recordShareTargetProvider)
          .share(filePrefix: widget.filePrefix, lines: widget.lines);
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final lines = widget.lines;
    final hasText = lines.any((line) => line.isNotEmpty);

    return Row(
      spacing: tokens.metrics.spacingSm,
      children: [
        Expanded(
          child: GlitchButton.secondary(
            label: context.t.shareSheet.copy,
            icon: tokens.icons.copy,
            block: true,
            confirmsCopy: true,
            onPressed:
                newestLineFitsClipboard(lines)
                    ? () => unawaited(
                      ref.read(recordShareTargetProvider).copy(lines),
                    )
                    : null,
          ),
        ),
        Expanded(
          child: GlitchButton.secondary(
            label: context.t.serverSelection.share,
            icon: tokens.icons.share,
            block: true,
            onPressed: hasText && !_sharing ? _share : null,
          ),
        ),
      ],
    );
  }
}
