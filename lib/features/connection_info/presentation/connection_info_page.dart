// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:glitch_vpn_core/vpn_conn_channel.dart';
import 'package:glitch_vpn_core/vpn_logs_channel.dart';

import '../../../app/shell/bottom_bar.dart';
import '../../../core/layout/shell_mode.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/glitch_settings_group.dart';
import '../../../core/ui/glitch_tab_strip.dart';
import '../../../i18n/translations.g.dart';
import '../application/connection_info.dart';
import '../application/inspector_recording.dart';
import 'connection_strip.dart';
import 'connection_summary_card.dart';
import 'inspector_view.dart';
import 'logs_view.dart';
import 'record_details.dart';
import 'recording_status.dart';
import '../../../core/ui/glitch_focus_group.dart';

/// The Info destination (flow I): on the advanced desktop the connection strip
/// over the Logs and Routing Inspector tabs, on the phone the connection card
/// and the entries to its pushed screens. The simple desktop has none.
/// [selection] is the home's, which names the node until the core reports one.
class ConnectionInfoPage extends StatelessWidget {
  const ConnectionInfoPage({
    this.selection = ConnectionSelection.none,
    super.key,
  });

  final ConnectionSelection selection;

  @override
  Widget build(BuildContext context) =>
      context.shellMode == ShellMode.mobile
          ? _PhoneInfo(selection: selection)
          : _AdvancedInfo(selection: selection);
}

enum _InfoTab { logs, inspector }

/// IP1–IP3. Each tab's view is in the tree only while its tab is open, so the
/// core's inspector runs only then; changing the tab drops the open record.
class _AdvancedInfo extends StatefulWidget {
  const _AdvancedInfo({required this.selection});

  final ConnectionSelection selection;

  @override
  State<_AdvancedInfo> createState() => _AdvancedInfoState();
}

class _AdvancedInfoState extends State<_AdvancedInfo> {
  _InfoTab _tab = _InfoTab.logs;
  VpnLog? _log;
  VpnConnEvent? _connection;

  void _selectTab(_InfoTab tab) => setState(() {
    _tab = tab;
    _log = null;
    _connection = null;
  });

  @override
  Widget build(BuildContext context) {
    final icons = context.tokens.icons;
    final translations = context.t;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ConnectionStrip(selection: widget.selection),
        GlitchTabStrip<_InfoTab>(
          tabs: [
            GlitchTab(
              id: _InfoTab.logs,
              icon: icons.logs,
              label: translations.logs.title,
            ),
            GlitchTab(
              id: _InfoTab.inspector,
              icon: icons.inspector,
              label: translations.inspector.title,
            ),
          ],
          selected: _tab,
          onSelected: _selectTab,
        ),
        Expanded(
          child: switch (_tab) {
            _InfoTab.logs => Row(
              children: [
                Expanded(
                  child: GlitchFocusGroup(
                    child: LogsView(
                      selected: _log,
                      onSelected: (line) => setState(() => _log = line),
                    ),
                  ),
                ),
                if (_log case final line?)
                  GlitchFocusGroup(
                    child: LogDetailsColumn(
                      log: line,
                      onClose: () => setState(() => _log = null),
                    ),
                  ),
              ],
            ),
            _InfoTab.inspector => Row(
              children: [
                Expanded(
                  child: GlitchFocusGroup(
                    child: InspectorView(
                      selected: _connection,
                      onSelect: (event) => setState(() => _connection = event),
                    ),
                  ),
                ),
                if (_connection case final event?)
                  GlitchFocusGroup(
                    child: ConnectionDetailsColumn(
                      event: event,
                      onClose: () => setState(() => _connection = null),
                    ),
                  ),
              ],
            ),
          },
        ),
      ],
    );
  }
}

enum _PhoneScreen { info, logs, inspector }

/// IM1–IM5: the Info screen and, over it, Logs and the Routing Inspector as
/// pushed screens (K21's pattern); back returns to the Info screen. A record's
/// details are the F6 sheet, which clears the selection when it closes.
class _PhoneInfo extends ConsumerStatefulWidget {
  const _PhoneInfo({required this.selection});

  final ConnectionSelection selection;

  @override
  ConsumerState<_PhoneInfo> createState() => _PhoneInfoState();
}

class _PhoneInfoState extends ConsumerState<_PhoneInfo> {
  _PhoneScreen _screen = _PhoneScreen.info;
  VpnLog? _log;
  VpnConnEvent? _connection;

  void _open(_PhoneScreen screen) => setState(() => _screen = screen);

  void _back() => setState(() {
    _screen = _PhoneScreen.info;
    _log = null;
    _connection = null;
  });

  Future<void> _showLog(VpnLog line) async {
    setState(() => _log = line);
    await showLogDetails(context, ref, line);
    if (mounted) setState(() => _log = null);
  }

  Future<void> _showConnection(VpnConnEvent event) async {
    setState(() => _connection = event);
    await showConnectionDetails(context, ref, event);
    if (mounted) setState(() => _connection = null);
  }

  @override
  Widget build(BuildContext context) {
    final inset = GlitchBottomBar.clearance * context.tokens.metrics.scale;

    return PopScope(
      canPop: _screen == _PhoneScreen.info,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: switch (_screen) {
        _PhoneScreen.info => _InfoScreen(
          selection: widget.selection,
          onOpenLogs: () => _open(_PhoneScreen.logs),
          onOpenInspector: () => _open(_PhoneScreen.inspector),
        ),
        _PhoneScreen.logs => LogsScreen(
          onBack: _back,
          selected: _log,
          onSelected: _showLog,
          bottomInset: inset,
        ),
        _PhoneScreen.inspector => PhoneInspectorScreen(
          onBack: _back,
          selected: _connection,
          onSelect: _showConnection,
          bottomInset: inset,
        ),
      },
    );
  }
}

/// IM1: the title, the K22 connection card and, 24 under it, one F19 block of
/// the rows that open Logs and the Routing Inspector.
class _InfoScreen extends ConsumerWidget {
  const _InfoScreen({
    required this.selection,
    required this.onOpenLogs,
    required this.onOpenInspector,
  });

  final ConnectionSelection selection;
  final VoidCallback onOpenLogs;
  final VoidCallback onOpenInspector;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final translations = context.t;
    final recordingEndsAt = ref.watch(
      inspectorRecordingProvider.select((state) => state.endsAt),
    );

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        metrics.spacingMd,
        metrics.spacingMd,
        metrics.spacingMd,
        GlitchBottomBar.clearance * metrics.scale,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: metrics.spacingLg,
        children: [
          Text(
            translations.connectionInfo.title,
            style: tokens.typography.display.copyWith(color: tokens.colors.fg),
          ),
          ConnectionSummaryCard(selection: selection),
          GlitchSettingsGroup(
            children: [
              GlitchSettingsRow(
                icon: tokens.icons.logs,
                label: translations.logs.title,
                trail: GlitchRowTrail.link,
                onTap: onOpenLogs,
              ),
              GlitchSettingsRow(
                icon: tokens.icons.inspector,
                label: translations.inspector.title,
                detail:
                    recordingEndsAt == null
                        ? null
                        : RecordingClock(endsAt: recordingEndsAt),
                trail: GlitchRowTrail.link,
                onTap: onOpenInspector,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
