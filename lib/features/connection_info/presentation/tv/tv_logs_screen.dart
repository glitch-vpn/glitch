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
    final metrics = context.tokens.metrics;

    return TvScreen(
      backLabel: context.t.navigation.info,
      title: context.t.logs.title,
      main: false,
      actions: [
        _TvLogsSend(
          onSend:
              () => _send(context, ref.read(logsControllerProvider.notifier)),
        ),
      ],
      child: TvFocusRoom.fading(
        child: Padding(
          padding: EdgeInsets.all(TvLayout.focusRoom * metrics.scale),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: metrics.spacingSm,
            children: [
              const _TvLogsLevel(),
              const LogsTableHead(withComponent: false),
              Expanded(child: _TvLogsRows(walk: _walk)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Send reads whether any row is shown. A new line does not rebuild it.
class _TvLogsSend extends ConsumerWidget {
  const _TvLogsSend({required this.onSend});

  final VoidCallback onSend;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final empty = ref.watch(
      logsControllerProvider.select((state) => state.visible.isEmpty),
    );
    return tvSendAction(context, onSelect: empty ? null : onSend);
  }
}

/// The level. A new line does not rebuild it.
class _TvLogsLevel extends ConsumerWidget {
  const _TvLogsLevel();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final level = ref.watch(
      logsControllerProvider.select((state) => state.level),
    );
    final controller = ref.read(logsControllerProvider.notifier);
    const levels = LogLevelChoice.values;

    return Row(
      spacing: metrics.spacingSm,
      children: [
        Text(
          context.t.logs.level,
          maxLines: 1,
          style: tokens.typography.label.copyWith(color: tokens.colors.mutedFg),
        ),
        TvFocusBox(
          label: context.t.logs.level,
          radius: metrics.roundControl,
          autofocus: true,
          onKeyEvent:
              (event) => tvStepThrough(
                event,
                current: levels.indexOf(level),
                count: levels.length,
                onStep: (next) => controller.setLevel(levels[next]),
              ),
          builder:
              (context, focused) => IgnorePointer(
                child: LogLevelSegmented(selected: level, onSelected: (_) {}),
              ),
        ),
      ],
    );
  }
}

/// The rows. One read of the visible lines per build, for the keys and the list.
class _TvLogsRows extends ConsumerWidget {
  const _TvLogsRows({required this.walk});

  final TvLazyWalk walk;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final metrics = context.tokens.metrics;
    final fade = TvLayout.moreBelowFade * metrics.scale;
    final lines = ref.watch(
      logsControllerProvider.select((state) => state.visible),
    );
    final keys = tvIdentityKeys(lines);
    walk.update(keys);

    return TvLazyAnchor(
      walk: walk,
      child: FollowingList(
        items: lines,
        rowHeight: LogRow.height,
        rowText: LogRow.rowText(context),
        bottomInset: fade,
        rowBuilder:
            (context, index, line) => TvLazyRow(
              walk: walk,
              itemKey: keys[index],
              radius: metrics.roundCard,
              clearBelow: fade,
              builder:
                  (context, focused) =>
                      LogRow(line: line, lifted: focused, withComponent: false),
            ),
      ),
    );
  }
}
