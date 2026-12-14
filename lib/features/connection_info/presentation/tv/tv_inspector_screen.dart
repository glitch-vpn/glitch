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
  KeyEventResult _onTabsKey(KeyEvent event) {
    final current = _filters.indexOf(
      ref.read(inspectorControllerProvider).filter,
    );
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

  /// ↓ from Send: to the recording button, which stands under it at the end of
  /// the tabs' line.
  KeyEventResult _onSendKey(FocusNode node, KeyEvent event) {
    if (tvDirectionOf(event) != TvDirection.down) return KeyEventResult.ignored;
    _recordingButton.requestFocus();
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
    final metrics = context.tokens.metrics;
    ref.listen(inspectorControllerProvider.select((state) => state.isIdle), (
      _,
      isIdle,
    ) {
      // The tabs go off with the buffer, and the D-pad on them goes to the one
      // action left.
      if (isIdle && _tabs.hasFocus) _recordingButton.requestFocus();
    });

    return TvScreen(
      backLabel: context.t.navigation.info,
      title: context.t.inspector.title,
      main: false,
      backFocusNode: _back,
      actions: [
        _TvInspectorSend(
          focusNode: _send,
          onKey: _onSendKey,
          onSend:
              () => _sendRoutes(
                context,
                ref.read(inspectorControllerProvider.notifier),
              ),
        ),
      ],
      child: TvFocusRoom.fading(
        child: Padding(
          padding: EdgeInsets.all(TvLayout.focusRoom * metrics.scale),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: metrics.spacingSm,
            children: [
              _TvInspectorChrome(
                tabs: _tabs,
                recordingButton: _recordingButton,
                opensIdle: _opensIdle,
                onTabsKey: _onTabsKey,
                onRecordingKey: _onRecordingKey,
              ),
              Expanded(
                child: _TvInspectorRows(walk: _walk, onListKey: _onListKey),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Send reads whether any row is shown. A new route does not rebuild it.
class _TvInspectorSend extends ConsumerWidget {
  const _TvInspectorSend({
    required this.focusNode,
    required this.onKey,
    required this.onSend,
  });

  final FocusNode focusNode;
  final KeyEventResult Function(FocusNode node, KeyEvent event) onKey;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final empty = ref.watch(
      inspectorControllerProvider.select((state) => state.visible.isEmpty),
    );
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: onKey,
      child: tvSendAction(
        context,
        focusNode: focusNode,
        onSelect: empty ? null : onSend,
      ),
    );
  }
}

/// The tabs, the time left and the recording button. A new route does not
/// rebuild them: the count is read only once the recording has stopped.
class _TvInspectorChrome extends ConsumerWidget {
  const _TvInspectorChrome({
    required this.tabs,
    required this.recordingButton,
    required this.opensIdle,
    required this.onTabsKey,
    required this.onRecordingKey,
  });

  final FocusNode tabs;
  final FocusNode recordingButton;
  final bool opensIdle;
  final KeyEventResult Function(KeyEvent event) onTabsKey;
  final KeyEventResult Function(KeyEvent event) onRecordingKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final metrics = context.tokens.metrics;
    final idle = ref.watch(
      inspectorControllerProvider.select((state) => state.isIdle),
    );
    final phase = ref.watch(
      inspectorRecordingProvider.select((recording) => recording.phase),
    );
    final endsAt = ref.watch(
      inspectorRecordingProvider.select((recording) => recording.endsAt),
    );
    final isRecording = ref.watch(
      inspectorRecordingProvider.select((recording) => recording.isRecording),
    );
    final recorder = ref.read(inspectorRecordingProvider.notifier);

    return Row(
      children: [
        TvFocusBox(
          label: context.t.inspector.title,
          focusNode: tabs,
          radius: metrics.roundControl,
          enabled: !idle,
          autofocus: !opensIdle,
          onKeyEvent: onTabsKey,
          builder:
              (context, focused) =>
                  const IgnorePointer(child: InspectorOutcomeTabs(fill: false)),
        ),
        const Spacer(),
        _TvRecordingStatus(
          phase: phase,
          endsAt: endsAt,
          isRecording: isRecording,
        ),
        SizedBox(width: metrics.spacingSm),
        TvFocusBox(
          label:
              isRecording
                  ? context.t.inspector.stopRecording
                  : context.t.inspector.startRecording,
          focusNode: recordingButton,
          radius: metrics.roundControl,
          autofocus: opensIdle,
          onSelect: isRecording ? recorder.stop : recorder.start,
          onKeyEvent: onRecordingKey,
          builder:
              (context, focused) => IgnorePointer(
                child: RecordingButton(
                  recording: isRecording,
                  onPressed: () {},
                ),
              ),
        ),
      ],
    );
  }
}

/// [RecordingStatus] without the route list: the clock while recording, the
/// count only after it stops.
class _TvRecordingStatus extends ConsumerWidget {
  const _TvRecordingStatus({
    required this.phase,
    required this.endsAt,
    required this.isRecording,
  });

  final RecordingPhase phase;
  final DateTime? endsAt;
  final bool isRecording;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (isRecording && endsAt != null) return RecordingClock(endsAt: endsAt!);
    if (phase != RecordingPhase.stopped) return const SizedBox.shrink();
    final count = ref.watch(
      inspectorRecordingProvider.select((recording) => recording.count),
    );
    if (count == 0) return const SizedBox.shrink();
    return RecordingCount(count: count);
  }
}

/// The rows. One read of the visible routes per build, for the keys and the list.
class _TvInspectorRows extends ConsumerWidget {
  const _TvInspectorRows({required this.walk, required this.onListKey});

  final TvLazyWalk walk;
  final KeyEventResult Function(FocusNode node, KeyEvent event) onListKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final metrics = context.tokens.metrics;
    final fade = TvLayout.moreBelowFade * metrics.scale;
    final state = ref.watch(inspectorControllerProvider);
    final keys = tvIdentityKeys(state.visible);
    walk.update(keys);

    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: onListKey,
      child: TvLazyAnchor(
        walk: walk,
        child: InspectorTable(
          state: state,
          resizable: false,
          bottomInset: fade,
          rowBuilder:
              (context, index, record) => TvLazyRow(
                walk: walk,
                itemKey: keys[index],
                radius: metrics.roundCard,
                clearBelow: fade,
                builder:
                    (context, focused) => InspectorRow(
                      record: record,
                      selected: false,
                      lifted: focused,
                    ),
              ),
        ),
      ),
    );
  }
}
