// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../core/layout/tv_layout.dart';
import '../core/theme/glitch_tokens.dart';
import '../core/ui/glitch_button.dart';
import '../core/ui/tv_focus.dart';
import '../core/ui/tv_screen.dart';
import '../data/updates/release_manifest.dart';
import '../i18n/translations.g.dart';

/// K47's window on the television (TV140, TV142): a screen of its own over
/// Home, as K45's disclosure stands. Back is Later, the mark of the window
/// stands in the lead column, and the D-pad starts on Update. Resolves true
/// when Update was chosen.
Future<bool> showTvAppUpdate(
  BuildContext context, {
  required ReleaseManifest release,
  required Widget content,
}) async {
  final update = await pushTvScreen<bool>(
    context,
    (_) => _TvAppUpdateScreen(release: release, content: content),
  );
  return update ?? false;
}

class _TvAppUpdateScreen extends StatefulWidget {
  const _TvAppUpdateScreen({required this.release, required this.content});

  final ReleaseManifest release;
  final Widget content;

  @override
  State<_TvAppUpdateScreen> createState() => _TvAppUpdateScreenState();
}

class _TvAppUpdateScreenState extends State<_TvAppUpdateScreen> {
  final _update = FocusNode(debugLabel: 'tv update');
  final _later = FocusNode(debugLabel: 'tv update later');

  @override
  void dispose() {
    _update.dispose();
    _later.dispose();
    super.dispose();
  }

  /// → from Update goes to Later and ← back; at either end the key is taken, so
  /// it never reaches the screen's order, which walks ↑ and ↓.
  KeyEventResult _walkWays(KeyEvent event) {
    switch (tvDirectionOf(event)) {
      case TvDirection.right:
        _later.requestFocus();
      case TvDirection.left:
        _update.requestFocus();
      case TvDirection.up || TvDirection.down || null:
        return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;
    final words = context.t.appUpdate;
    final security = widget.release.security;
    final reach = TvLayout.focusRoom * metrics.scale;

    return TvScreen(
      backLabel: context.t.navigation.home,
      title: words.title(version: widget.release.version),
      main: false,
      child: TvFocusRoom(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(reach),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: TvLayout.gutter * metrics.scale,
            children: [
              SizedBox(
                width: TvLayout.leadWidth * metrics.scale,
                child: Align(
                  alignment: Alignment.topCenter,
                  child: Container(
                    width: _markSide * metrics.scale,
                    height: _markSide * metrics.scale,
                    decoration: BoxDecoration(
                      color: security ? colors.accentBgYellow : colors.surface2,
                      borderRadius: BorderRadius.circular(metrics.roundControl),
                    ),
                    child: Icon(
                      security
                          ? tokens.icons.shieldLock
                          : tokens.icons.download,
                      size: _markGlyph * metrics.scale,
                      color: security ? colors.warningMark : colors.fg,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: metrics.spacingMd,
                  children: [
                    widget.content,
                    TvKeyRelay(
                      onKeyEvent: _walkWays,
                      child: Row(
                        spacing: metrics.spacingSm,
                        children: [
                          GlitchButton.secondary(
                            label: words.update,
                            focusNode: _update,
                            autofocus: true,
                            onPressed: () => Navigator.of(context).pop(true),
                          ),
                          GlitchButton.secondary(
                            label: words.later,
                            focusNode: _later,
                            onPressed: () => Navigator.of(context).pop(false),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// The mark K44 and K45 use: a plate 56 holding a 32 glyph.
  static const _markSide = 56.0;
  static const _markGlyph = 32.0;
}
