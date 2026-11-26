// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/inspector_text.dart';
import '../../../../core/layout/tv_layout.dart';
import '../../../../core/theme/glitch_tokens.dart';
import '../../../../core/ui/tv_focus.dart';
import '../../../../core/ui/tv_lazy_list.dart';
import '../../../../core/ui/tv_link_send.dart';
import '../../../../core/ui/tv_screen.dart';
import '../../../../core/ui/tv_settings_rows.dart';
import '../../../../data/net/device_link/link_envelope.dart';
import '../../../../i18n/translations.g.dart';
import '../../application/inspector_controller.dart';
import '../../application/inspector_recording.dart';
import '../following_list.dart';
import '../inspector_rows.dart';
import '../inspector_view.dart';
import '../recording_status.dart';

/// K35's Routing Inspector under Info (TV36): the outcome tabs in the level's
/// place, with the recording's status and button at the end of their line,
/// above K24's rows, read with the remote. Leaving the screen, by Back or the
/// way back, leaves a recording running.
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
  final _tabs = FocusNode(debugLabel: 'Routing Inspector');
  final _recordingButton = FocusNode(debugLabel: 'tv inspector recording');
  final _send = FocusNode(debugLabel: 'tv inspector send');
  final _back = FocusNode(debugLabel: 'tv screen back');

  /// Before the first recording the tabs are off and Start recording is the
  /// screen's one action, so the D-pad opens on it.
  late final bool _opensIdle = ref.read(inspectorControllerProvider).isIdle;

  /// The stop of the tabs' line that ↓ left for the list, which ↑ from the
  /// list's first row returns to.
  FocusNode? _lineStop;

  @override
  void dispose() {
    _walk.dispose();
    _tabs.dispose();
    _recordingButton.dispose();
    _send.dispose();
    _back.dispose();
    super.dispose();
  }

  /// The rows on screen, as Share writes them, to a phone or computer (TV36):
  /// the rows at this press are what the card counts and what goes.
  void _sendRoutes(BuildContext context, InspectorController controller) {
    final count = ref.read(inspectorControllerProvider).visible.length;
    unawaited(
      pushTvTextSend(
        context,
        kind: LinkDocumentKind.connections,
        backLabel: context.t.inspector.title,
        item: OutgoingItem(
          icon: context.tokens.icons.inspector,
          name: context.t.inspector.routes,
          facts: context.t.routeCountText(count),
        ),
        textFor: controller.shareSnapshot(),
      ),
    );
  }

  /// ↓ from the tabs' line: into the list, which takes the press even where it
  /// has no row.
  KeyEventResult _enterList(FocusNode from) {
    _lineStop = from;
    _walk.enter();
    return KeyEventResult.handled;
  }

  /// ← and → step the tabs; → from the last one reaches the button.
  KeyEventResult _onTabsKey(KeyEvent event, InspectorState state) {
    final current = _filters.indexOf(state.filter);
    final direction = tvDirectionOf(event);
    if (direction == TvDirection.down) return _enterList(_tabs);
    if (direction == TvDirection.right && current == _filters.length - 1) {
      _recordingButton.requestFocus();
      return KeyEventResult.handled;
    }
    return tvStepThrough(
      event,
      current: current,
      count: _filters.length,
      onStep:
          (next) => ref
              .read(inspectorControllerProvider.notifier)
              .setFilter(_filters[next]),
    );
  }

  /// ← to the last tab where the tabs are on, ↑ to Send, or to the way back
  /// while Send is off.
  KeyEventResult _onRecordingKey(KeyEvent event) {
    switch (tvDirectionOf(event)) {
      case TvDirection.left:
        if (_tabs.canRequestFocus) _tabs.requestFocus();
      case TvDirection.up:
        (_send.canRequestFocus ? _send : _back).requestFocus();
      case TvDirection.down:
        return _enterList(_recordingButton);
      case TvDirection.right:
        break;
      case null:
        return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  /// ↑ from the list's first row, the one press the list leaves to its screen:
  /// to the stop of the tabs' line it was entered from.
  KeyEventResult _onListKey(FocusNode node, KeyEvent event) {
    if (tvDirectionOf(event) != TvDirection.up) return KeyEventResult.ignored;
    final entered = _lineStop;
    final stop =
        entered != null && entered.canRequestFocus
            ? entered
            : (_tabs.canRequestFocus ? _tabs : _recordingButton);
    stop.requestFocus();
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final fade = TvLayout.moreBelowFade * metrics.scale;
    final state = ref.watch(inspectorControllerProvider);
    final controller = ref.read(inspectorControllerProvider.notifier);
    final recording = ref.watch(inspectorRecordingProvider);
    final recorder = ref.read(inspectorRecordingProvider.notifier);
    ref.listen(inspectorControllerProvider.select((state) => state.isIdle), (
      _,
      isIdle,
    ) {
      // The tabs go off with the buffer, and the D-pad on them goes to the one
      // action left.
      if (isIdle && _tabs.hasFocus) _recordingButton.requestFocus();
    });
    final keys = tvIdentityKeys(state.visible);
    _walk.update(keys);

    return TvScreen(
      backLabel: context.t.navigation.info,
      title: context.t.inspector.title,
      main: false,
      backFocusNode: _back,
      actions: [
        tvSendAction(
          context,
          focusNode: _send,
          onSelect:
              state.visible.isEmpty
                  ? null
                  : () => _sendRoutes(context, controller),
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
                children: [
                  TvFocusBox(
                    label: context.t.inspector.title,
                    focusNode: _tabs,
                    radius: metrics.roundControl,
                    enabled: !state.isIdle,
                    autofocus: !_opensIdle,
                    onKeyEvent: (event) => _onTabsKey(event, state),
                    builder:
                        (context, focused) => const IgnorePointer(
                          child: InspectorOutcomeTabs(fill: false),
                        ),
                  ),
                  const Spacer(),
                  RecordingStatus(recording: recording),
                  SizedBox(width: metrics.spacingSm),
                  TvFocusBox(
                    label:
                        recording.isRecording
                            ? context.t.inspector.stopRecording
                            : context.t.inspector.startRecording,
                    focusNode: _recordingButton,
                    radius: metrics.roundControl,
                    autofocus: _opensIdle,
                    onSelect:
                        recording.isRecording ? recorder.stop : recorder.start,
                    onKeyEvent: _onRecordingKey,
                    builder:
                        (context, focused) => IgnorePointer(
                          child: RecordingButton(
                            recording: recording.isRecording,
                            onPressed: () {},
                          ),
                        ),
                  ),
                ],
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
                        if (state.visible.isEmpty)
                          InspectorNoRoutes(
                            height: InspectorRow.height,
                            inset: metrics.spacingMd,
                            bufferIsEmpty: state.count == 0,
                          )
                        else
                          Expanded(
                            child: Focus(
                              canRequestFocus: false,
                              skipTraversal: true,
                              onKeyEvent: _onListKey,
                              child: TvLazyAnchor(
                                walk: _walk,
                                child: FollowingList<InspectorRecord>(
                                  items: state.visible,
                                  rowHeight: InspectorRow.height,
                                  bottomInset: fade,
                                  rowBuilder:
                                      (context, index, record) => TvLazyRow(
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
    );
  }
}
