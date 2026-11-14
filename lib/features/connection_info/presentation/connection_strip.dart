// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/format/units.dart';
import '../../../core/l10n/country_names.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/badges/protocol_line.dart';
import '../../../core/ui/country_flag.dart';
import '../../../core/ui/glyph_slot.dart';
import '../../../data/live_session.dart';
import '../../../i18n/translations.g.dart';
import '../application/connection_info.dart';
import 'connection_values.dart';

/// K22's strip, IP1–IP3: the advanced Info page's first line, under the window
/// header across the body. Server, session time, the two exit addresses, the
/// protocol, the traffic and, at the right edge, the status. Slots stand 24
/// apart with no separator glyph; the server's name takes all the width the other
/// slots leave.
class ConnectionStrip extends ConsumerWidget {
  const ConnectionStrip({this.selection = ConnectionSelection.none, super.key});

  /// The strip's height; the page reserves it.
  static const height = 40.0;

  final ConnectionSelection selection;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final info = ref.watch(connectionInfoProvider(selection));
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;
    final translations = context.t;
    final units = translations.notification.units;
    final stats = info.stats;
    final node = info.node;
    final label = tokens.typography.labelS.copyWith(color: colors.mutedFg);

    Widget labelled(String text, AddressReading reading) => Row(
      mainAxisSize: MainAxisSize.min,
      spacing: metrics.spacingXs,
      children: [
        Text(text, maxLines: 1, style: label),
        info.live ? AddressValue(reading: reading) : const NoValue(),
      ],
    );

    Widget figure(IconData icon, String? text) => Row(
      mainAxisSize: MainAxisSize.min,
      spacing: metrics.spacing2xs,
      children: [
        GlyphSlot(icon: icon, size: 12, color: colors.mutedFg),
        text == null ? const NoValue() : SessionFigure(text),
      ],
    );

    return Material(
      type: MaterialType.transparency,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(color: colors.border, width: metrics.scale),
          ),
        ),
        child: SizedBox(
          height: height * metrics.scale,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: metrics.spacingLg),
            child: Row(
              spacing: metrics.spacingLg,
              children: [
                Expanded(
                  child: Row(
                    spacing: metrics.spacingLg,
                    children: [
                      Expanded(child: _ServerSlot(node: node)),
                      figure(
                        tokens.icons.sessionTime,
                        info.live && stats != null
                            ? formatDuration(stats.durationMs)
                            : null,
                      ),
                      labelled(translations.connectionInfo.ipv4, info.ipv4),
                      labelled(translations.connectionInfo.ipv6, info.ipv6),
                      if (node?.protocol case final protocol?)
                        ProtocolLine(
                          protocol: protocol,
                          rawLink: node?.rawLink,
                          transport: node?.transport,
                        ),
                      figure(
                        tokens.icons.download,
                        stats == null
                            ? null
                            : formatBytes(stats.downloadBytes, units),
                      ),
                      figure(
                        tokens.icons.upload,
                        stats == null
                            ? null
                            : formatBytes(stats.uploadBytes, units),
                      ),
                    ],
                  ),
                ),
                Text(
                  phaseWord(translations, info.phase),
                  maxLines: 1,
                  style: tokens.typography.labelS.copyWith(
                    color: phaseColor(colors, info.phase),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ServerSlot extends StatelessWidget {
  const _ServerSlot({required this.node});

  final LiveNode? node;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final translations = context.t;
    final bodyS = tokens.typography.bodyS;

    Text name(String text, Color color) => Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: bodyS.copyWith(color: color),
    );

    final node = this.node;
    if (node == null) {
      return name(translations.connectionInfo.notSelected, colors.mutedFg);
    }
    if (node.balancer) {
      return name(
        node.poolSize == null
            ? translations.home.balancer
            : translations.connectionInfo.live.balancing(count: node.poolSize!),
        colors.fg,
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: tokens.metrics.spacingXs,
      children: [
        CountryFlag.row(countryCode: node.countryCode),
        Flexible(
          // The tooltip carries the whole name where the line ends in an
          // ellipsis, and a selection copies the whole name.
          child: Tooltip(
            message: node.name ?? '',
            child: SelectionArea(child: name(node.name ?? '', colors.fg)),
          ),
        ),
        if (node.countryCode case final code?)
          name(
            countryName(code, translations.$meta.locale.flutterLocale),
            colors.mutedFg,
          ),
      ],
    );
  }
}
