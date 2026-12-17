// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../../../core/theme/glitch_metrics.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/glitch_button.dart';
import '../../../core/ui/glitch_section.dart';
import '../../../core/ui/glyph_slot.dart';
import '../../../core/ui/glitch_surface.dart';
import '../../../core/ui/glitch_tap_target.dart';
import '../../../core/utils/documentation_addresses.dart';
import '../../../core/utils/open_url.dart';
import '../../../i18n/translations.g.dart';

/// K6: the formats the add stepper reads, as a row that opens a card of chips
/// and a link to the documentation. The chips are the formats' own spellings,
/// not product copy.
class SupportedFormats extends StatelessWidget {
  const SupportedFormats({
    required this.open,
    required this.onToggle,
    this.trailing,
    super.key,
  });

  static const _deepLinks = ['incy://', 'happ://', 'glitch://'];
  static const _serverLinks = ['vless://', 'hysteria2://', 'awg://'];
  static const _configFiles = ['[Interface] …', '{ "outbound" }'];

  static const toggleHeight = 24.0;
  final bool open;
  final VoidCallback onToggle;

  /// What stands at the right end of the toggle's line (K38's «Send to TV»).
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;
    final labels = context.t.addConfig.formats;

    final toggle = _Toggle(
      label: labels.toggle,
      open: open,
      onToggle: onToggle,
    );
    // The link wraps under the toggle where the line is too narrow for both.
    final line = Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: metrics.spacingSm,
      runSpacing: metrics.spacingXs,
      children: [toggle, if (trailing case final trailing?) trailing],
    );
    if (!open) return line;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        line,
        SizedBox(height: metrics.spacingXs),
        DecoratedBox(
          decoration: BoxDecoration(
            color: colors.bg,
            borderRadius: BorderRadius.circular(metrics.roundCard),
          ),
          child: Padding(
            padding: EdgeInsets.all(metrics.spacingSm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: metrics.spacingSm,
              children: [
                _Group(
                  label: labels.deepLinks,
                  chips: _deepLinks,
                  color: colors.accentBlueFg,
                ),
                _Group(
                  label: labels.serverLinks,
                  chips: _serverLinks,
                  color: colors.accentBlueFg,
                ),
                _Group(
                  label: labels.configFiles,
                  chips: _configFiles,
                  color: colors.fg,
                ),
                GlitchButton.link(
                  label: labels.docs(host: DocumentationAddresses.docsHost),
                  external: true,
                  onPressed:
                      () => openExternalUrl(DocumentationAddresses.docsUrl),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// The whole row is the button.
class _Toggle extends StatelessWidget {
  const _Toggle({
    required this.label,
    required this.open,
    required this.onToggle,
  });

  final String label;
  final bool open;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;

    return GlitchTapTarget(
      focus: GlitchSurfaceFocus.outside,
      radius: metrics.roundXs,
      onTap: onToggle,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: SupportedFormats.toggleHeight * metrics.scale,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: metrics.spacing2xs,
          children: [
            Flexible(
              child: Text(
                label,
                style: tokens.typography.bodyS.copyWith(
                  color: tokens.colors.strongMuted,
                ),
              ),
            ),
            GlyphSlot(
              icon: open ? tokens.icons.chevronUp : tokens.icons.chevronDown,
              size: GlitchMetrics.chevronGlyphSize,
              color: tokens.colors.strongMuted,
            ),
          ],
        ),
      ),
    );
  }
}

class _Group extends StatelessWidget {
  const _Group({required this.label, required this.chips, required this.color});

  final String label;
  final List<String> chips;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final colors = tokens.colors;

    return GlitchSection(
      title: label,
      spacing: metrics.spacingXs,
      children: [
        Wrap(
          spacing: metrics.spacing2xs,
          runSpacing: metrics.spacing2xs,
          children: [
            for (final chip in chips)
              DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.surface2,
                  borderRadius: BorderRadius.circular(metrics.roundXs),
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: metrics.spacingXs,
                    vertical: metrics.spacing2xs,
                  ),
                  child: Text(
                    chip,
                    style: tokens.typography.codeS.copyWith(color: color),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
