// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/layout/shell_mode.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/config_editor/budgeted_column.dart';
import '../../../core/ui/glitch_button.dart';
import '../../../core/ui/glitch_config_preview.dart';
import '../../../core/ui/glitch_container_route.dart';
import '../../../core/ui/glitch_field.dart';
import '../../../core/ui/glitch_panel_body_budget.dart';
import '../../../core/ui/glitch_settings_group.dart';
import '../../../core/ui/glitch_toggle.dart';
import '../../../core/ui/link_form.dart';
import '../../../core/ui/text_sharer.dart';
import '../../../i18n/translations.g.dart';

/// K31, opened by Share in Logs and the Routing Inspector: a drawer on the
/// desktop (IP4, IP5), a sheet without × on the phone (IM6, IM7). [textFor] is
/// what would leave for either position of «Hide app names», which is off every
/// time the container opens.
///
/// Nothing leaves the device before Copy or Share, and closing hands nothing
/// over; both take exactly the preview's text.
Future<void> showRecordShare(
  BuildContext context, {
  required String Function({required bool hideAppNames}) textFor,
}) {
  final hideAppNames = ValueNotifier(false);
  return showGlitchPanel<void>(
    context,
    mode: context.shellMode,
    rebuildOn: hideAppNames,
    builder: (panelContext) {
      final text = textFor(hideAppNames: hideAppNames.value);
      return GlitchPanelContent(
        title: panelContext.t.serverSelection.share,
        focusesField: false,
        body: _ShareBody(
          text: text,
          hideAppNames: hideAppNames.value,
          onToggle: () => hideAppNames.value = !hideAppNames.value,
        ),
        footer: _ShareActions(text: text),
      );
    },
  ).whenComplete(hideAppNames.dispose);
}

/// What a TV sent as logs or connections, in K31's container (DS8, DP4, DM9):
/// titled by [title] and [icon], with who sent it over the preview and no «Hide
/// app names» row, since the TV applied it before sending. Copy and Share take
/// exactly [text]; nothing is written before either.
GlitchPanelContent receivedRecordsContent(
  BuildContext context, {
  required String title,
  required IconData icon,
  required String peerName,
  required String text,
}) => GlitchPanelContent(
  title: title,
  icon: icon,
  bodyKey: 'received',
  focusesField: false,
  body: _ShareBody.received(text: text, peerName: peerName),
  footer: _ShareActions(text: text),
);

/// «Hide app names», and 12 under it the preview, which gives way first when
/// the container reaches its limit. A [peerName] stands over the preview in the
/// row's place: the text came from that TV.
class _ShareBody extends StatelessWidget {
  const _ShareBody({
    required this.text,
    required bool this.hideAppNames,
    required VoidCallback this.onToggle,
  }) : peerName = null;

  const _ShareBody.received({required this.text, required String this.peerName})
    : hideAppNames = null,
      onToggle = null;

  final String text;

  /// Null draws no «Hide app names» row.
  final bool? hideAppNames;
  final VoidCallback? onToggle;
  final String? peerName;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final budget = GlitchPanelBodyBudget.maybeOf(context);
    final hide = hideAppNames;
    final peer = peerName;
    final aboveField =
        (hide == null ? 0 : metrics.listRow + metrics.spacingSm) +
        (peer == null ? 0 : _peerLineHeight(tokens) + metrics.spacingSm);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: metrics.spacingSm,
      children: [
        if (peer != null) LinkPeerLine.from(peer),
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
          stretching: GlitchConfigPreview(text: text),
          fixed: const SizedBox.shrink(),
        ),
      ],
    );
  }
}

/// Copy and Share: two secondaries of equal width, 12 apart, both off while
/// there is nothing to hand over.
class _ShareActions extends ConsumerWidget {
  const _ShareActions({required this.text});

  final String text;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final hasText = text.isNotEmpty;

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
                hasText
                    ? () => Clipboard.setData(ClipboardData(text: text))
                    : null,
          ),
        ),
        Expanded(
          child: GlitchButton.secondary(
            label: context.t.serverSelection.share,
            icon: tokens.icons.share,
            block: true,
            onPressed:
                hasText ? () => ref.read(textSharerProvider)(text) : null,
          ),
        ),
      ],
    );
  }
}

double _peerLineHeight(GlitchTokens tokens) {
  final body = tokens.typography.body;
  return body.fontSize! * body.height!;
}
