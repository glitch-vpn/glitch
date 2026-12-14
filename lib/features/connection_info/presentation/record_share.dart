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
import '../../../core/ui/glitch_button_loader.dart';
import '../../../core/ui/glitch_container_route.dart';
import '../../../core/ui/glitch_field.dart';
import '../../../core/ui/glitch_field_box.dart';
import '../../../core/ui/glitch_panel_body_budget.dart';
import '../../../core/ui/glitch_record_preview.dart';
import '../../../core/ui/glitch_settings_group.dart';
import '../../../core/ui/glitch_toast.dart';
import '../../../core/ui/glitch_toggle.dart';
import '../../../core/ui/link_form.dart';
import '../../../i18n/translations.g.dart';
import '../application/record_share_file.dart';

/// K31, opened by Share in Logs and the Routing Inspector: a drawer on the
/// desktop (IP4, IP5), a sheet without × on the phone (IM6, IM7). [linesFor]
/// produces the redacted lines on a worker for either position of «Hide app
/// names», which is off every time the container opens. The panel opens at once
/// in its loading state while the visible-app lines are redacted; the
/// hidden-app lines are computed only when the toggle is first turned.
/// [filePrefix] is [logsShareFilePrefix] or [routesShareFilePrefix].
///
/// Nothing leaves the device before Copy or Share, and closing hands nothing
/// over. Share writes every line to a file. Copy puts on the clipboard the
/// newest whole lines that fit [clipboardCopyByteLimit], and is off when the
/// newest non-empty line does not fit.
Future<void> showRecordShare(
  BuildContext context, {
  required Future<List<String>> Function({required bool hideAppNames}) linesFor,
  required String filePrefix,
}) {
  final toasts = GlitchToastMessenger.maybeOf(context);
  final failureText = context.t.deviceLink.unreadableData;
  final state = ValueNotifier<int>(0);
  var hideAppNames = false;
  List<String>? shown;
  List<String>? hidden;
  var loadingShown = false;
  var loadingHidden = false;
  var failedShown = false;
  var failedHidden = false;
  var closed = false;

  void load({required bool hide}) {
    if (hide) {
      if (hidden != null || loadingHidden) return;
      loadingHidden = true;
      failedHidden = false;
    } else {
      if (shown != null || loadingShown) return;
      loadingShown = true;
      failedShown = false;
    }
    unawaited(
      linesFor(hideAppNames: hide).then(
        (lines) {
          if (hide) {
            hidden = lines;
            loadingHidden = false;
          } else {
            shown = lines;
            loadingShown = false;
          }
          if (!closed) state.value++;
        },
        onError: (Object _, StackTrace _) {
          if (hide) {
            failedHidden = true;
            loadingHidden = false;
          } else {
            failedShown = true;
            loadingShown = false;
          }
          if (!closed) {
            toasts?.show(type: GlitchToastType.error, message: failureText);
            state.value++;
          }
        },
      ),
    );
  }

  load(hide: false);

  return showGlitchPanel<void>(
    context,
    mode: context.shellMode,
    rebuildOn: state,
    builder: (panelContext) {
      final lines = hideAppNames ? hidden : shown;
      final failed = hideAppNames ? failedHidden : failedShown;
      return GlitchPanelContent(
        title: panelContext.t.serverSelection.share,
        focusesField: false,
        body: _ShareBody(
          lines: lines,
          loading: lines == null && !failed,
          hideAppNames: hideAppNames,
          onToggle: () {
            hideAppNames = !hideAppNames;
            load(hide: hideAppNames);
            state.value++;
          },
        ),
        footer: _ShareActions(lines: lines, filePrefix: filePrefix),
      );
    },
  ).whenComplete(() {
    closed = true;
    state.dispose();
  });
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
    required this.loading,
    required bool this.hideAppNames,
    required VoidCallback this.onToggle,
  }) : peer = null;

  const _ShareBody.received({required this.lines, required LinkPeer this.peer})
    : loading = false,
      hideAppNames = null,
      onToggle = null;

  final List<String>? lines;
  final bool loading;

  /// Null draws no «Hide app names» row.
  final bool? hideAppNames;
  final VoidCallback? onToggle;
  final LinkPeer? peer;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;
    final budget = GlitchPanelBodyBudget.maybeOf(context);
    final hide = hideAppNames;
    final receivedFrom = peer;
    final readyLines = lines;
    final aboveField =
        (hide == null ? 0 : metrics.listRow + metrics.spacingSm) +
        (receivedFrom == null
            ? 0
            : LinkPeerLine.height(tokens) + metrics.spacingSm);
    final minimumPreviewHeight =
        (2 * GlitchField.textVerticalPadding +
            GlitchField.minimumCodeLines * GlitchField.codeLineHeight) *
        metrics.scale;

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
          minimumHeight: minimumPreviewHeight,
          stretching:
              loading
                  ? GlitchFieldBox(
                    minHeight: minimumPreviewHeight,
                    look: (_) => (fill: colors.bg, ring: colors.strongMuted),
                    child: const Center(child: GlitchButtonLoader()),
                  )
                  : GlitchRecordPreview(lines: readyLines ?? const []),
          fixed: const SizedBox.shrink(),
        ),
      ],
    );
  }
}

/// Copy and Share: two secondaries of equal width, 12 apart. Both are off
/// while lines are loading or there is nothing to hand over. Copy is also off
/// when the newest non-empty line does not fit [clipboardCopyByteLimit]; Share
/// still sends the file. Share is off while one file is being handed over, so a
/// second tap does not clear the folder the first is writing.
class _ShareActions extends ConsumerStatefulWidget {
  const _ShareActions({required this.lines, required this.filePrefix});

  final List<String>? lines;
  final String filePrefix;

  @override
  ConsumerState<_ShareActions> createState() => _ShareActionsState();
}

class _ShareActionsState extends ConsumerState<_ShareActions> {
  var _sharing = false;

  void _share() {
    final lines = widget.lines;
    if (_sharing || lines == null) return;
    setState(() => _sharing = true);
    unawaited(_finishShare(lines));
  }

  Future<void> _finishShare(List<String> lines) async {
    try {
      await ref
          .read(recordShareTargetProvider)
          .share(filePrefix: widget.filePrefix, lines: lines);
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final lines = widget.lines;
    final hasText = lines != null && lines.any((line) => line.isNotEmpty);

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
                lines != null && newestLineFitsClipboard(lines)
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
