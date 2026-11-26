// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/shell/tv_shell.dart';
import '../../../../core/theme/glitch_tokens.dart';
import '../../../../core/ui/glitch_settings_group.dart';
import '../../../../core/ui/tv_focus.dart';
import '../../../../core/ui/tv_settings_rows.dart';
import '../../../../i18n/translations.g.dart';
import '../../application/inspector_recording.dart';
import '../recording_status.dart';
import 'tv_inspector_screen.dart';
import 'tv_logs_screen.dart';

/// K35's Info lead (TV31): the Logs and Routing Inspector rows under the
/// navigation, where Settings keeps its sections. The page opens on Logs; ↑
/// from the first row goes to the navigation, and → and ← stay put since the
/// connection card in main has nothing to hold the D-pad. While a recording
/// runs the Routing Inspector row carries its time left (TV80).
class TvInfoLinks extends ConsumerStatefulWidget {
  const TvInfoLinks({super.key});

  @override
  ConsumerState<TvInfoLinks> createState() => _TvInfoLinksState();
}

class _TvInfoLinksState extends ConsumerState<TvInfoLinks> {
  final _logs = FocusNode(debugLabel: 'tv info logs');
  final _inspector = FocusNode(debugLabel: 'tv info inspector');
  ValueNotifier<FocusNode?>? _entry;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _entry = TvPageScope.of(context).leadEntry..value = _logs;
  }

  @override
  void dispose() {
    if (_entry?.value == _logs) _entry!.value = null;
    _logs.dispose();
    _inspector.dispose();
    super.dispose();
  }

  KeyEventResult _walk(KeyEvent event, {required bool first}) {
    switch (tvDirectionOf(event)) {
      case TvDirection.up when first:
        TvPageScope.of(context).focusNavigation();
      case TvDirection.up:
        _logs.requestFocus();
      case TvDirection.down when first:
        _inspector.requestFocus();
      case TvDirection.down || TvDirection.left || TvDirection.right:
        break;
      case null:
        return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final icons = context.tokens.icons;
    final t = context.t;
    final recordingEndsAt = ref.watch(
      inspectorRecordingProvider.select((state) => state.endsAt),
    );

    return Align(
      alignment: Alignment.topCenter,
      child: GlitchSettingsGroup.unclipped(
        children: [
          TvSettingsRow(
            icon: icons.logs,
            label: t.logs.title,
            trail: GlitchRowTrail.link,
            focusNode: _logs,
            onSelect: () => pushTvLogs(context),
            onKeyEvent: (event) => _walk(event, first: true),
          ),
          TvSettingsRow(
            icon: icons.inspector,
            label: t.inspector.title,
            detail:
                recordingEndsAt == null
                    ? null
                    : RecordingClock(endsAt: recordingEndsAt),
            trail: GlitchRowTrail.link,
            focusNode: _inspector,
            onSelect: () => pushTvInspector(context),
            onKeyEvent: (event) => _walk(event, first: false),
          ),
        ],
      ),
    );
  }
}
