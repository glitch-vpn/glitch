// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/shell/play_bar.dart';
import '../../../core/layout/shell_mode.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/glitch_settings_group.dart';
import '../../../core/ui/glitch_tab_strip.dart';
import '../../../i18n/translations.g.dart';
import '../application/connection_info.dart';
import '../application/inspector_recording.dart';
import 'connection_strip.dart';
import 'connection_summary_card.dart';
import 'info_tabs.dart';
import 'info_toolbar.dart';
import 'inspector_toolbar.dart';
import 'inspector_view.dart';
import 'logs_view.dart';
import 'record_details.dart';
import 'recording_status.dart';

/// [selection] is the home's, which names the node until the core reports one.
class ConnectionInfoPage extends StatelessWidget {
  const ConnectionInfoPage({
    this.selection = ConnectionSelection.none,
    super.key,
  });

  final ConnectionSelection selection;

  @override
  Widget build(BuildContext context) =>
      context.shellMode.isDesktopScope
          ? _DesktopInfo(selection: selection)
          : _PhoneInfo(selection: selection);
}

class _DesktopInfo extends ConsumerStatefulWidget {
  const _DesktopInfo({required this.selection});

  final ConnectionSelection selection;

  @override
  ConsumerState<_DesktopInfo> createState() => _DesktopInfoState();
}

class _DesktopInfoState extends ConsumerState<_DesktopInfo>
    with RecordDetailsOpener<_DesktopInfo> {
  InfoTab _tab = InfoTab.logs;

  void _selectTab(InfoTab tab) => setState(() {
    _tab = tab;
    shownLog = null;
    shownConnection = null;
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ConnectionStrip(selection: widget.selection),
        GlitchTabStrip<InfoTab>(
          tabs: infoTabs(context),
          selected: _tab,
          onSelected: _selectTab,
        ),
        Expanded(
          child: switch (_tab) {
            InfoTab.logs => InfoTabBody(
              toolbar: const LogsToolbar(),
              table: LogsView(selected: shownLog, onSelected: showLog),
              details: switch (shownLog) {
                final log? when showsRecordDetailsInline => LogDetailsColumn(
                  log: log,
                  onClose: () => setState(() => shownLog = null),
                ),
                _ => null,
              },
            ),
            InfoTab.inspector => InfoTabBody(
              toolbar: const InspectorToolbar(),
              table: InspectorView(
                compact: context.shellMode == ShellMode.desktopSimple,
                selected: shownConnection,
                onSelect: showConnection,
              ),
              details: switch (shownConnection) {
                final event? when showsRecordDetailsInline =>
                  ConnectionDetailsColumn(
                    event: event,
                    onClose: () => setState(() => shownConnection = null),
                  ),
                _ => null,
              },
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

class _PhoneInfoState extends ConsumerState<_PhoneInfo>
    with RecordDetailsOpener<_PhoneInfo> {
  _PhoneScreen _screen = _PhoneScreen.info;

  void _open(_PhoneScreen screen) => setState(() => _screen = screen);

  void _back() => setState(() {
    _screen = _PhoneScreen.info;
    shownLog = null;
    shownConnection = null;
  });

  @override
  Widget build(BuildContext context) {
    final inset = BottomBarPlayScope.clearanceOf(context);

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
          selected: shownLog,
          onSelected: showLog,
          bottomInset: inset,
        ),
        _PhoneScreen.inspector => PhoneInspectorScreen(
          onBack: _back,
          selected: shownConnection,
          onSelect: showConnection,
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
        BottomBarPlayScope.clearanceOf(context),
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
