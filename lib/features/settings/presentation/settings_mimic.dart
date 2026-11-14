// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../../../core/launcher_identity.dart';
import '../../../core/layout/shell_mode.dart';
import '../../../core/theme/glitch_metrics.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/glitch_button.dart';
import '../../../core/ui/glitch_container_route.dart';
import '../../../core/ui/glitch_dialog.dart';
import '../../../core/ui/glitch_settings_group.dart';
import '../../../core/ui/glitch_surface.dart';
import '../../../core/ui/selectable_button_semantics.dart';
import '../../../i18n/translations.g.dart';

/// K14's identity tiles, in the phone's INTERFACE group after Scale.
class SettingsMimic extends StatefulWidget {
  const SettingsMimic({
    required this.readIdentity,
    required this.selectIdentity,
    super.key,
  });

  final Future<LauncherIdentity> Function() readIdentity;
  final Future<LauncherIdentity> Function(LauncherIdentity) selectIdentity;

  static const tileWidth = 96.0;
  static const artworkSize = 32.0;

  @override
  State<SettingsMimic> createState() => _SettingsMimicState();
}

class _SettingsMimicState extends State<SettingsMimic> {
  LauncherIdentity? _selected;
  bool _busy = true;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _apply(widget.readIdentity);
  }

  Future<void> _apply(Future<LauncherIdentity> Function() action) async {
    setState(() {
      _busy = true;
      _failed = false;
    });
    try {
      final identity = await action();
      if (mounted) setState(() => _selected = identity);
    } on Exception {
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

  Future<void> _select(LauncherIdentity identity, String name) async {
    if (_busy || identity == _selected) return;
    final labels = context.t.settings.mimic.confirm;
    final confirmed = await showGlitchDialog(
      context,
      title: labels.title(identity: name),
      body: labels.body,
      cancel: context.t.common.cancel,
      verb: labels.action,
      icon: context.tokens.icons.disguise,
      tone: GlitchDialogTone.neutral,
      mode: context.shellMode,
    );
    if (!confirmed || !mounted || _busy) return;
    await _apply(() => widget.selectIdentity(identity));
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final labels = context.t.settings.mimic;
    final names = {
      LauncherIdentity.glitch: labels.glitch,
      LauncherIdentity.weather: labels.weather,
      LauncherIdentity.camera: labels.camera,
    };
    const artwork = {
      LauncherIdentity.glitch: 'glitch-vpn',
      LauncherIdentity.weather: 'fast-weather',
      LauncherIdentity.camera: 'easy-cam',
    };

    return GlitchSettingsRow(
      icon: tokens.icons.disguise,
      label: labels.title,
      description: labels.description,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: metrics.spacingXs,
        children: [
          Wrap(
            spacing: metrics.spacingXs,
            runSpacing: metrics.spacingXs,
            children: [
              for (final identity in LauncherIdentity.values)
                SizedBox(
                  width: SettingsMimic.tileWidth * metrics.scale,
                  child: SelectableButtonSemantics(
                    label: names[identity]!,
                    selected: identity == _selected,
                    onTap:
                        _busy
                            ? null
                            : () => _select(identity, names[identity]!),
                    child: Opacity(
                      opacity: _busy ? GlitchMetrics.disabledOpacity : 1,
                      child: GlitchSurface(
                        calm: tokens.colors.surface,
                        hovered: tokens.colors.surface,
                        pressed: tokens.colors.surface,
                        enabled: !_busy,
                        onTap:
                            _busy
                                ? null
                                : () => _select(identity, names[identity]!),
                        ring:
                            identity == _selected
                                ? tokens.colors.accentGreenFg
                                : null,
                        decoration:
                            (fill, _) => BoxDecoration(
                              borderRadius: BorderRadius.circular(
                                metrics.roundControl,
                              ),
                            ),
                        child: Padding(
                          padding: EdgeInsets.all(metrics.spacingXs),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            spacing: metrics.spacingXs,
                            children: [
                              // Rasterized from the adjacent SVG to preserve its filter effects.
                              Image.asset(
                                'assets/images/mimic/${artwork[identity]}.png',
                                width:
                                    SettingsMimic.artworkSize * metrics.scale,
                                height:
                                    SettingsMimic.artworkSize * metrics.scale,
                                excludeFromSemantics: true,
                              ),
                              Text(
                                names[identity]!,
                                style: tokens.typography.labelS.copyWith(
                                  color: tokens.colors.fg,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          if (_failed)
            Row(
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
            ),
        ],
      ),
    );
  }
}
