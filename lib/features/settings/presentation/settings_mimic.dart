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
import '../../../core/ui/own_route.dart';
import '../../../core/ui/thumbnails/thumbnail_tile.dart';
import '../../../data/live_session.dart';
import '../../../i18n/translations.g.dart';

/// K14's Mimic to app, a value row on the phone and the tablet naming the app in
/// use; its tiles open in a sheet (NM59), and a tile other than the one in use
/// asks first in a dialog over the sheet (NM60).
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
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _apply(widget.readIdentity);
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

  Future<void> _open() {
    final current = _selected;
    // Taken before the sheet: the row can go from under it.
    final select = widget.selectIdentity;
    return showGlitchSheet<void>(
      context,
      builder: (panel) {
        final tokens = panel.tokens;
        final labels = panel.t.settings.mimic;
        final names = _names(panel.t);
        const artwork = {
          LauncherIdentity.glitch: 'glitch-vpn',
          LauncherIdentity.weather: 'fast-weather',
          LauncherIdentity.camera: 'easy-cam',
        };
        final size = SettingsMimic.artworkSize * tokens.metrics.scale;

        return GlitchPanelContent(
          title: labels.title,
          icon: tokens.icons.disguise,
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            spacing: tokens.metrics.spacingSm,
            children: [
              Text(
                labels.description,
                style: tokens.typography.bodyS.copyWith(
                  color: tokens.colors.mutedFg,
                ),
              ),
              ThumbnailTiles(
                children: [
                  for (final identity in LauncherIdentity.values)
                    ThumbnailTile(
                      label: names[identity]!,
                      selected: identity == current,
                      onTap:
                          () => _choose(
                            panel,
                            select,
                            identity,
                            names[identity]!,
                          ),
                      // Rasterized from the adjacent SVG to preserve its filter effects.
                      thumbnail: Image.asset(
                        'assets/images/mimic/${artwork[identity]}.png',
                        width: size,
                        height: size,
                        excludeFromSemantics: true,
                      ),
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  /// The app in use only closes the sheet; another asks first, and a Cancel
  /// leaves the sheet open on the app in use.
  Future<void> _choose(
    BuildContext panel,
    Future<LauncherIdentity> Function(LauncherIdentity) select,
    LauncherIdentity identity,
    String name,
  ) async {
    if (identity == _selected) {
      closeOwnRoute(panel);
      return;
    }
    final labels = panel.t.settings.mimic.confirm;
    final confirmed = await showGlitchDialog(
      panel,
      title: labels.title(identity: name),
      body:
          ProviderScope.containerOf(
                panel,
                listen: false,
              ).read(sessionReadsAsProxyProvider)
              ? labels.proxyBody
              : labels.body,
      cancel: panel.t.common.cancel,
      verb: labels.action,
      icon: panel.tokens.icons.disguise,
      tone: GlitchDialogTone.neutral,
      mode: panel.shellMode,
    );
    if (!confirmed || !panel.mounted) return;
    closeOwnRoute(panel);
    if (_busy) return;
    await _apply(() => select(identity));
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final labels = context.t.settings.mimic;
    final selected = _selected;

    return GlitchSettingsRow(
      icon: tokens.icons.disguise,
      label: labels.title,
      // A row has a value or a line of its own: a failed read puts its error
      // and Refresh where the value stands.
      value: selected == null || _failed ? null : _names(context.t)[selected],
      trail: GlitchRowTrail.link,
      onTap: _busy ? null : _open,
      detail:
          _failed
              ? Row(
                spacing: metrics.spacingXs,
                children: [
                  Text(
                    context.t.connectionInfo.state.error,
                    style: tokens.typography.bodyS.copyWith(
                      color: tokens.colors.dangerFg,
                    ),
                  ),
                  GlitchButton.secondary(
                    size: GlitchButtonSize.compact,
                    label: context.t.common.refresh,
                    onPressed: _busy ? null : () => _apply(widget.readIdentity),
                  ),
                ],
              )
              : null,
    );
  }
}
