// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/layout/tv_layout.dart';
import '../../../../core/theme/glitch_tokens.dart';
import '../../../../core/ui/tv_focus.dart';
import '../../../../data/net/device_link/link_envelope.dart';
import '../../../../core/ui/tv_link_screen.dart' show OutgoingItem;
import '../../../../core/ui/tv_link_send.dart';
import '../../../../core/ui/tv_lazy_list.dart';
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

class _TvInspectorScreen extends ConsumerStatefulWidget {
  const _TvInspectorScreen();

  @override
  ConsumerState<_TvInspectorScreen> createState() => _TvInspectorScreenState();
}

class _TvInspectorScreenState extends ConsumerState<_TvInspectorScreen> {
  static const _filters = InspectorFilter.values;

  final _walk = TvLazyWalk();

  @override
  void dispose() {
    _walk.dispose();
    super.dispose();
  }

  /// The rows on screen, as Share writes them, to a phone or computer (TV36):
  /// the rows at this press are what the card counts and what goes.
  void _send(BuildContext context, InspectorController controller) {
    final count = ref.read(inspectorControllerProvider).visible.length;
    unawaited(
      pushTvTextSend(
        context,
        kind: LinkDocumentKind.connections,
        backLabel: context.t.inspector.title,
        item: OutgoingItem(
          icon: context.tokens.icons.inspector,
          name: context.t.inspector.connections,
          facts: context.t.inspector.connectionCount(n: count),
        ),
        textFor: controller.shareSnapshot(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final fade = TvLayout.moreBelowFade * metrics.scale;
    final state = ref.watch(inspectorControllerProvider);
    final controller = ref.read(inspectorControllerProvider.notifier);
    final keys = tvIdentityKeys(state.visible);
    _walk.update(keys);

    return TvScreen(
      backLabel: context.t.navigation.info,
      title: context.t.inspector.title,
      main: false,
      actions: [
        tvSendAction(
          context,
          onSelect:
              state.visible.isEmpty ? null : () => _send(context, controller),
        ),
      ],
      child: TvFocusRoom.fading(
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
                        onStep: (next) => controller.setFilter(_filters[next]),
                      ),
                  builder:
                      (context, focused) => const IgnorePointer(
                        child: InspectorOutcomeTabs(fill: false),
                      ),
                ),
              ),
              Expanded(
                child: TvLazyAnchor(
                  walk: _walk,
                  child: InspectorTable(
                    state: state,
                    bottomInset: fade,
                    rowBuilder:
                        (context, index, record, columns) => TvLazyRow(
                          walk: _walk,
                          itemKey: keys[index],
                          radius: metrics.roundCard,
                          clearBelow: fade,
                          builder:
                              (context, focused) => InspectorRow(
                                record: record,
                                columns: columns,
                                selected: false,
                                lifted: focused,
                              ),
                        ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
