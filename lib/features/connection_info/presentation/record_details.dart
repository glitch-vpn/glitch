// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:glitch_vpn_core/vpn_conn_channel.dart';
import 'package:glitch_vpn_core/vpn_logs_channel.dart';

import '../../../core/layout/shell_mode.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/glitch_button.dart';
import '../../../core/ui/glitch_container_route.dart';
import '../../../core/ui/measure_line_width.dart';
import '../../../core/utils/timestamp_format.dart';
import '../../../data/data_providers.dart';
import '../../../data/vpn/record_redaction.dart';
import '../../../data/vpn/session_records.dart';
import '../../../data/vpn/vpn_service.dart';
import '../../../i18n/translations.g.dart';
import '../application/inspector_recording.dart';
import 'inspector_rows.dart';
import 'logs_view.dart';

/// K25's width on the advanced Info tab: the column beside the table.
const recordDetailsColumnWidth = 344.0;

const _labelColumn = 96.0;

/// The engines that report a connection's rule: mihomo prints the matched rule,
/// xray reports none.
const _engineNames = {'xray': 'Xray-Core', 'mihomo': 'Mihomo'};

String _engineName(String engine) => _engineNames[engine] ?? engine;

/// A field: the label in `label-s` `muted-fg` in a 96 column, 8, then the value
/// in `code`. [stacked] puts the value under its label, 4 apart, wrapping
/// freely: a log's message.
class DetailField extends StatelessWidget {
  const DetailField({
    required this.label,
    required this.child,
    this.stacked = false,
    super.key,
  });

  final String label;
  final Widget child;
  final bool stacked;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final style = tokens.typography.labelS.copyWith(
      color: tokens.colors.mutedFg,
    );
    final caption = ConstrainedBox(
      constraints: BoxConstraints(minHeight: 20 * metrics.scale),
      child: Align(
        alignment: Alignment.centerLeft,
        heightFactor: 1,
        child: Text(label, style: style),
      ),
    );

    if (stacked) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: metrics.spacing2xs,
        children: [caption, child],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: metrics.spacingXs,
      children: [
        ConstrainedBox(
          constraints: BoxConstraints(minWidth: _labelColumn * metrics.scale),
          child: SizedBox(
            width: measureLineWidth(context, label, style),
            child: caption,
          ),
        ),
        Expanded(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: 20 * metrics.scale),
            child: Align(alignment: Alignment.centerLeft, child: child),
          ),
        ),
      ],
    );
  }
}

class _Value extends StatelessWidget {
  const _Value(this.text, {this.color, this.wraps = false});

  final String text;
  final Color? color;
  final bool wraps;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Text(
      text,
      maxLines: wraps ? null : 1,
      overflow: wraps ? null : TextOverflow.ellipsis,
      style: tokens.typography.code.copyWith(color: color ?? tokens.colors.fg),
    );
  }
}

/// «Copy JSON»: the button confirms by its own glyph and the clipboard holds
/// what [json] makes, which is only ever a redactor's record.
class _CopyJsonButton extends StatelessWidget {
  const _CopyJsonButton({required this.json, required this.block});

  final String Function() json;
  final bool block;

  @override
  Widget build(BuildContext context) => GlitchButton.secondary(
    label: context.t.record.copyJson,
    icon: context.tokens.icons.copy,
    size: block ? GlitchButtonSize.regular : GlitchButtonSize.compact,
    block: block,
    confirmsCopy: true,
    onPressed: () => Clipboard.setData(ClipboardData(text: json())),
  );
}

class _Record {
  const _Record({
    required this.title,
    required this.fields,
    required this.json,
  });

  final String title;
  final List<Widget> fields;
  final String Function() json;
}

_Record _logRecord(BuildContext context, VpnService vpn, VpnLog log) {
  final colors = context.tokens.colors;
  final translations = context.t.record;
  return _Record(
    title: formatTimeWithMilliseconds(log.at.toLocal()),
    fields: [
      DetailField(
        label: translations.level,
        child: _Value(log.level.name, color: logLevelColor(colors, log.level)),
      ),
      DetailField(label: translations.component, child: _Value(log.component)),
      DetailField(
        label: translations.message,
        stacked: true,
        child: _Value(log.message, wraps: true),
      ),
    ],
    json: () => copyJson(vpn.recordRedactor.log(log)),
  );
}

_Record _connectionRecord(
  BuildContext context,
  VpnService vpn,
  VpnConnEvent event,
) {
  final translations = context.t.record;
  final record = InspectorRecord(
    event: event,
    outcome: routeOutcomeOf(event, poolNames: vpn.sessionPoolNames),
  );
  final engine = _engineName(event.engine);
  return _Record(
    title: event.host,
    fields: [
      DetailField(label: translations.port, child: _Value(event.port)),
      DetailField(label: translations.network, child: _Value(event.network)),
      DetailField(label: translations.source, child: _Value(event.src)),
      DetailField(label: translations.inbound, child: _Value(event.inbound)),
      DetailField(
        label: translations.outbound,
        child: InspectorOutbound(record: record, dense: false),
      ),
      DetailField(label: translations.engine, child: _Value(engine)),
      DetailField(
        label: translations.time,
        child: _Value(formatTimeWithMilliseconds(event.at.toLocal())),
      ),
      DetailField(
        label: translations.rule,
        child:
            event.engine == 'mihomo'
                ? _Value(event.rule)
                : Text(
                  translations.notReported(engine: engine),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.tokens.typography.bodyS.copyWith(
                    color: context.tokens.colors.mutedFg,
                  ),
                ),
      ),
    ],
    json: () => copyJson(vpn.recordRedactor.connection(event)),
  );
}

/// K25's advanced column: 344, a `border` line on its left, padding 16 and gap
/// 12. A 32 header with the record's name and ×, the fields scrolling, and «Copy
/// JSON» pinned at the bottom. Esc closes it.
class _RecordDetailsColumn extends StatelessWidget {
  const _RecordDetailsColumn({required this.record, required this.onClose});

  final _Record record;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;

    return CallbackShortcuts(
      bindings: {const SingleActivator(LogicalKeyboardKey.escape): onClose},
      child: Focus(
        autofocus: true,
        child: SizedBox(
          width: recordDetailsColumnWidth * metrics.scale,
          child: DecoratedBox(
            decoration: BoxDecoration(
              border: Border(
                left: BorderSide(
                  color: tokens.colors.border,
                  width: metrics.scale,
                ),
              ),
            ),
            child: Padding(
              padding: EdgeInsets.all(metrics.spacingMd),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: metrics.spacingSm,
                children: [
                  SizedBox(
                    height: 32 * metrics.scale,
                    child: Row(
                      spacing: metrics.spacingXs,
                      children: [
                        Expanded(child: _Value(record.title)),
                        GlitchButton.icon(
                          icon: tokens.icons.close,
                          semanticLabel: context.t.accessibility.close,
                          onPressed: onClose,
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: metrics.spacingSm,
                        children: record.fields,
                      ),
                    ),
                  ),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: _CopyJsonButton(json: record.json, block: false),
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

/// K25 beside the logs table (IP2): the details of [log].
class LogDetailsColumn extends ConsumerWidget {
  const LogDetailsColumn({required this.log, required this.onClose, super.key});

  final VpnLog log;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context, WidgetRef ref) => _RecordDetailsColumn(
    record: _logRecord(context, ref.read(vpnServiceProvider), log),
    onClose: onClose,
  );
}

/// K25 beside the inspector table (IP3): the details of [event].
class ConnectionDetailsColumn extends ConsumerWidget {
  const ConnectionDetailsColumn({
    required this.event,
    required this.onClose,
    super.key,
  });

  final VpnConnEvent event;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context, WidgetRef ref) => _RecordDetailsColumn(
    record: _connectionRecord(context, ref.read(vpnServiceProvider), event),
    onClose: onClose,
  );
}

GlitchPanelContent _recordPanelContent(BuildContext context, _Record record) {
  final metrics = context.tokens.metrics;
  return GlitchPanelContent(
    title: record.title,
    body: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: metrics.spacingSm,
      children: record.fields,
    ),
    footer: _CopyJsonButton(json: record.json, block: true),
    focusesField: false,
  );
}

Future<void> showLogDetails(BuildContext context, WidgetRef ref, VpnLog log) {
  final vpn = ref.read(vpnServiceProvider);
  return _showRecordPanel(context, (context) => _logRecord(context, vpn, log));
}

Future<void> showConnectionDetails(
  BuildContext context,
  WidgetRef ref,
  VpnConnEvent event,
) {
  final vpn = ref.read(vpnServiceProvider);
  return _showRecordPanel(
    context,
    (context) => _connectionRecord(context, vpn, event),
  );
}

Future<void> _showRecordPanel(
  BuildContext context,
  _Record Function(BuildContext) recordFor,
) => showGlitchPanel<void>(
  context,
  mode: context.shellMode,
  builder: (context) => _recordPanelContent(context, recordFor(context)),
);

/// The selected K25 record. Table renders its details inline and owns the
/// close action; in the other layouts the panel's dismissal clears selection.
mixin RecordDetailsOpener<T extends ConsumerStatefulWidget>
    on ConsumerState<T> {
  VpnLog? shownLog;
  VpnConnEvent? shownConnection;

  bool get showsRecordDetailsInline =>
      context.shellMode == ShellMode.desktopAdvanced;

  Future<void> showLog(VpnLog log) async {
    setState(() => shownLog = log);
    if (showsRecordDetailsInline) return;
    await showLogDetails(context, ref, log);
    if (mounted && identical(shownLog, log)) {
      setState(() => shownLog = null);
    }
  }

  Future<void> showConnection(VpnConnEvent event) async {
    setState(() => shownConnection = event);
    if (showsRecordDetailsInline) return;
    await showConnectionDetails(context, ref, event);
    if (mounted && identical(shownConnection, event)) {
      setState(() => shownConnection = null);
    }
  }
}
