// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/launcher_identity.dart';
import '../../../core/layout/shell_mode.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/glitch_button.dart';
import '../../../core/ui/glitch_container_route.dart';
import '../../../core/ui/glitch_dialog.dart';
import '../../../core/ui/glitch_settings_group.dart';
import '../../../core/ui/thumbnails/thumbnail_tile.dart';
import '../../../data/live_session.dart';
import '../../../i18n/translations.g.dart';

/// K14's Mimic to app on the phone and the tablet: the app's identities as
/// tiles under the row's label. A tile other than the one in use asks first in a
/// dialog over the page (NM60).
class SettingsMimic extends ConsumerStatefulWidget {
  const SettingsMimic({
    required this.readIdentity,
    required this.selectIdentity,
    super.key,
  });

  final Future<LauncherIdentity> Function() readIdentity;
  final Future<LauncherIdentity> Function(LauncherIdentity) selectIdentity;

  static const artworkSize = 32.0;

  @override
  ConsumerState<SettingsMimic> createState() => _SettingsMimicState();
}

class _SettingsMimicState extends ConsumerState<SettingsMimic> {
  LauncherIdentity? _selected;
  bool _busy = true;
  bool _asking = false;
  final _row = FocusNode(
    debugLabel: 'disguise row',
    canRequestFocus: false,
    skipTraversal: true,
  );
  final _refresh = FocusNode(debugLabel: 'disguise refresh');
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _apply(widget.readIdentity);
  }

  @override
  void dispose() {
    _row.dispose();
    _refresh.dispose();
    super.dispose();
  }

  Future<void> _apply(Future<LauncherIdentity> Function() action) async {
    if (mounted) {
      setState(() {
        _busy = true;
        _failed = false;
      });
    }
    try {
      final identity = await action();
      if (mounted) setState(() => _selected = identity);
    } on Exception {
      if (!mounted) return;
      // A native switch may fail after enabling its replacement; read the identity in force.
      try {
        final identity = await widget.readIdentity();
        if (mounted) setState(() => _selected = identity);
      } on Exception {
        if (mounted) setState(() => _selected = null);
      }
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Map<LauncherIdentity, String> _names(Translations translations) {
    final labels = translations.settings.mimic;
    return {
      LauncherIdentity.glitch: labels.glitch,
      LauncherIdentity.weather: labels.weather,
      LauncherIdentity.camera: labels.camera,
    };
  }

  /// The app in use does nothing; another asks first.
  Future<void> _choose(LauncherIdentity identity, String name) async {
    if (_asking || _busy || identity == _selected) return;
    _asking = true;
    final focused = _row.hasFocus;
    // Taken before the question: the row can go from under it.
    final select = widget.selectIdentity;
    final labels = context.t.settings.mimic.confirm;
    final mode = context.shellMode;
    final confirmed = await showGlitchDialogWidget<bool>(
      context,
      mode: mode,
      // A session can start or end while the question stands.
      child: Consumer(
        builder: (context, ref, _) {
          final status = switch (ref.watch(connectionPhaseProvider)) {
            final phase when !phase.carriesSession => labels.offBody,
            _ when ref.watch(sessionReadsAsProxyProvider) => labels.proxyBody,
            _ => labels.body,
          };
          return GlitchDialog(
            title: labels.title(identity: name),
            body:
                identity == LauncherIdentity.glitch
                    ? status
                    : labels.disclosure(status: status),
            cancel: context.t.common.cancel,
            verb: labels.action,
            icon: context.tokens.icons.disguise,
            tone: GlitchDialogTone.neutral,
            desktop: mode.isDesktopScope,
            tablet: mode == ShellMode.tablet,
          );
        },
      ),
    );
    _asking = false;
    if (confirmed != true || _busy) return;
    final switching = _apply(() => select(identity));
    // The disabled tiles let go of the keyboard's focus. A failed switch puts
    // it on Refresh, unless the person has moved it since.
    await WidgetsBinding.instance.endOfFrame;
    final leftOn = FocusManager.instance.primaryFocus;
    await switching;
    if (!focused || !mounted || !_failed) return;
    if (FocusManager.instance.primaryFocus != leftOn) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _refresh.requestFocus();
    });
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final labels = context.t.settings.mimic;
    final names = _names(context.t);
    final artworkSide = SettingsMimic.artworkSize * metrics.scale;
    const artwork = {
      LauncherIdentity.glitch: 'glitch-vpn',
      LauncherIdentity.weather: 'fast-weather',
      LauncherIdentity.camera: 'easy-cam',
    };

    final row = GlitchSettingsRow(
      icon: tokens.icons.disguise,
      label: labels.title,
      // A failed read puts its error and Refresh where the line stands.
      description: _failed ? null : labels.description,
      detail:
          _failed
              // A large text leaves no room for both on one line.
              ? Wrap(
                spacing: metrics.spacingXs,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    context.t.connectionInfo.state.error,
                    style: tokens.typography.bodyS.copyWith(
                      color: tokens.colors.dangerFg,
                    ),
                  ),
                  // At the largest sizes the word is wider than the row, and
                  // is drawn smaller rather than cut.
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: GlitchButton.secondary(
                      size: GlitchButtonSize.compact,
                      label: context.t.common.refresh,
                      focusNode: _refresh,
                      onPressed:
                          _busy ? null : () => _apply(widget.readIdentity),
                    ),
                  ),
                ],
              )
              : null,
      child: ThumbnailTiles(
        children: [
          for (final identity in LauncherIdentity.values)
            ThumbnailTile(
              label: names[identity]!,
              selected: identity == _selected,
              onTap: _busy ? null : () => _choose(identity, names[identity]!),
              // Rasterized from the adjacent SVG to preserve its filter effects.
              thumbnail: Image.asset(
                'assets/images/mimic/${artwork[identity]}.png',
                width: artworkSide,
                height: artworkSide,
                excludeFromSemantics: true,
              ),
            ),
        ],
      ),
    );
    return Focus(focusNode: _row, includeSemantics: false, child: row);
  }
}
