// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/glitch_tab_strip.dart';
import '../application/connection_info.dart';
import 'connection_summary_card.dart';
import 'info_tabs.dart';
import 'inspector_toolbar.dart' show InspectorRecordingPair;
import 'inspector_view.dart';
import 'logs_view.dart';
import 'record_details.dart' show RecordDetailsOpener;

/// K36's Info, the lead column: the connection's K22 card where Home has its
/// mascot.
class TabletInfoLead extends StatelessWidget {
  const TabletInfoLead({required this.selection, super.key});

  final ConnectionSelection selection;

  @override
  Widget build(BuildContext context) =>
      SingleChildScrollView(child: ConnectionSummaryCard(selection: selection));
}

/// K36's Info, the main column: the Logs and Routing Inspector tabs with the
/// stream's actions at the end of their line (the Inspector's with its
/// recording), under them the tab's toolbar on one line and the phone's two-line
/// rows across the whole column. A record opens its details in the drawer.
class TabletInfoMain extends ConsumerStatefulWidget {
  const TabletInfoMain({super.key});

  @override
  ConsumerState<TabletInfoMain> createState() => _TabletInfoMainState();
}

class _TabletInfoMainState extends ConsumerState<TabletInfoMain>
    with RecordDetailsOpener<TabletInfoMain> {
  InfoTab _tab = InfoTab.logs;

  @override
  Widget build(BuildContext context) {
    final metrics = context.tokens.metrics;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: metrics.spacingSm,
      children: [
        SizedBox(
          height: metrics.control,
          child: Row(
            spacing: metrics.spacingMd,
            children: [
              Expanded(
                child: GlitchTabStrip<InfoTab>(
                  inline: true,
                  tabs: infoTabs(context),
                  selected: _tab,
                  onSelected: (tab) => setState(() => _tab = tab),
                ),
              ),
              ...switch (_tab) {
                InfoTab.logs => const [LogsStreamActions()],
                InfoTab.inspector => const [
                  InspectorRecordingPair(),
                  InspectorStreamActions(),
                ],
              },
            ],
          ),
        ),
        Expanded(
          child: switch (_tab) {
            InfoTab.logs => LogsView(
              toolbar: const TabletLogsToolbar(),
              selected: shownLog,
              onSelected: showLog,
            ),
            InfoTab.inspector => TouchInspectorBody(
              toolbar: const TabletInspectorToolbar(),
              selected: shownConnection,
              onSelect: showConnection,
            ),
          },
        ),
      ],
    );
  }
}
