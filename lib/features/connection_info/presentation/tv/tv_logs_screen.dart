// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/layout/tv_layout.dart';
import '../../../../core/theme/glitch_tokens.dart';
import '../../../../core/ui/tv_focus.dart';
import '../../../../core/ui/tv_lazy_list.dart';
import '../../../../core/ui/tv_link_send.dart';
import '../../../../core/ui/tv_screen.dart';
import '../../../../core/ui/tv_settings_rows.dart';
import '../../../../data/net/device_link/link_envelope.dart';
import '../../../../data/vpn/session_records.dart';
import '../../../../i18n/translations.g.dart';
import '../../application/logs_controller.dart';
import '../following_list.dart';
import '../logs_view.dart';

/// K35's Logs under Info (TV32): the level above K23's rows across the safe
/// area with no Component column, read with the remote. The screen opens on
/// the level, whose ← and → step Off to Debug; ↓ walks the rows and ↑ from the
/// level goes to the way back.
Future<void> pushTvLogs(BuildContext context) =>
    pushTvScreen<void>(context, (_) => const _TvLogsScreen());

class _TvLogsScreen extends ConsumerStatefulWidget {
  const _TvLogsScreen();

  @override
  ConsumerState<_TvLogsScreen> createState() => _TvLogsScreenState();
}

class _TvLogsScreenState extends ConsumerState<_TvLogsScreen> {
  static const _levels = LogLevelChoice.values;

  final _walk = TvLazyWalk();

  @override
  void dispose() {
    _walk.dispose();
    super.dispose();
  }

  /// The rows on screen, as Share writes them, to a phone or computer (TV33):
  /// the rows at this press are what the card counts and what goes.
  void _send(BuildContext context, LogsController controller) {
    final count = ref.read(logsControllerProvider).visible.length;
    unawaited(
      pushTvTextSend(
        context,
        kind: LinkDocumentKind.logs,
        backLabel: context.t.logs.title,
        item: OutgoingItem(
          icon: context.tokens.icons.logs,
          name: context.t.logs.title,
          facts: context.t.deviceLink.records(n: count),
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
    final state = ref.watch(logsControllerProvider);
    final controller = ref.read(logsControllerProvider.notifier);
    final keys = tvIdentityKeys(state.visible);
    _walk.update(keys);

    return TvScreen(
      backLabel: context.t.navigation.info,
      title: context.t.logs.title,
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
              Row(
                spacing: metrics.spacingSm,
                children: [
                  Text(
                    context.t.logs.level,
                    maxLines: 1,
                    style: tokens.typography.label.copyWith(
                      color: tokens.colors.mutedFg,
                    ),
                  ),
                  TvFocusBox(
                    label: context.t.logs.level,
                    radius: metrics.roundControl,
                    autofocus: true,
                    onKeyEvent:
                        (event) => tvStepThrough(
                          event,
                          current: _levels.indexOf(state.level),
                          count: _levels.length,
                          onStep: (next) => controller.setLevel(_levels[next]),
                        ),
                    builder:
                        (context, focused) => IgnorePointer(
                          child: LogLevelSegmented(
                            selected: state.level,
                            onSelected: (_) {},
                          ),
                        ),
                  ),
                ],
              ),
              const LogsTableHead(withComponent: false),
              Expanded(
                child: TvLazyAnchor(
                  walk: _walk,
                  child: FollowingList(
                    items: state.visible,
                    rowHeight: LogRow.height,
                    rowText: LogRow.rowText(context),
                    bottomInset: fade,
                    rowBuilder:
                        (context, index, line) => TvLazyRow(
                          walk: _walk,
                          itemKey: keys[index],
                          radius: metrics.roundCard,
                          clearBelow: fade,
                          builder:
                              (context, focused) => LogRow(
                                line: line,
                                lifted: focused,
                                withComponent: false,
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
