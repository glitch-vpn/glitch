// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/layout/tv_layout.dart';
import '../../../../core/theme/glitch_tokens.dart';
import '../../../../core/ui/tv_focus.dart';
import '../../../../core/ui/tv_more_below.dart';
import '../../../../core/ui/tv_screen.dart';
import '../../../../core/ui/tv_settings_rows.dart';
import '../../../../i18n/translations.g.dart';
import '../../application/inspector_controller.dart';
import '../inspector_rows.dart';
import '../inspector_view.dart';

/// K35's Routing Inspector under Info (TV36): the outcome tabs in the level's
/// place above K24's rows, read with the remote. The core's inspector runs while
/// the screen is open: the controller is watched here, so leaving the screen by
/// Back or the way back, and the app going to the background, switch it off.
Future<void> pushTvInspector(BuildContext context) =>
    pushTvScreen<void>(context, (_) => const _TvInspectorScreen());

class _TvInspectorScreen extends ConsumerWidget {
  const _TvInspectorScreen();

  static const _filters = InspectorFilter.values;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final state = ref.watch(inspectorControllerProvider);
    final controller = ref.read(inspectorControllerProvider.notifier);
    final records = state.visible;

    return TvScreen(
      backLabel: context.t.navigation.info,
      title: context.t.inspector.title,
      main: false,
      child: Stack(
        children: [
          TvFocusRoom(
            child: Padding(
              padding: EdgeInsets.all(TvLayout.focusRoom * metrics.scale),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: metrics.spacingSm,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TvFocusBox(
                      label: context.t.inspector.title,
                      radius: metrics.roundControl,
                      autofocus: true,
                      onKeyEvent:
                          (event) => tvStepThrough(
                            event,
                            current: _filters.indexOf(state.filter),
                            count: _filters.length,
                            onStep:
                                (next) => controller.setFilter(_filters[next]),
                          ),
                      builder:
                          (context, focused) => const IgnorePointer(
                            child: InspectorOutcomeTabs(fill: false),
                          ),
                    ),
                  ),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final columns = InspectorColumns.within(
                          (constraints.maxWidth - 2 * metrics.spacingMd) /
                              metrics.scale,
                          hasRule: state.reportsRule,
                        );
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: metrics.spacingXs,
                          children: [
                            InspectorTableHead(columns: columns),
                            if (records.isEmpty)
                              InspectorNoConnections(
                                height: InspectorRow.height,
                                inset: metrics.spacingMd,
                              )
                            else
                              Expanded(
                                child: ListView.builder(
                                  itemCount: records.length,
                                  itemExtent:
                                      InspectorRow.height * metrics.scale,
                                  itemBuilder:
                                      (context, index) => TvFocusBox(
                                        radius: metrics.roundCard,
                                        builder:
                                            (context, focused) => InspectorRow(
                                              record: records[index],
                                              columns: columns,
                                              selected: false,
                                              lifted: focused,
                                            ),
                                      ),
                                ),
                              ),
                          ],
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          const TvMoreBelow(),
        ],
      ),
    );
  }
}
