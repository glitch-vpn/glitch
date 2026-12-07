// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/format/units.dart';
import '../../../core/l10n/country_names.dart';
import '../../../core/l10n/provider_name.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/badges/protocol_line.dart';
import '../../../core/ui/country_flag.dart';
import '../../../core/ui/glyph_slot.dart';
import '../../../core/ui/list_row_extent.dart';
import '../../../i18n/translations.g.dart';
import '../application/connection_info.dart';
import 'connection_values.dart';

/// K22's connection card, IM1: the phone's Info screen. A `surface` card with
/// the status word in its colour on its header and, under it, a row of 24 for
/// each fact: the label at the left, the value at the right edge. It does not
/// collapse; it is the screen's main content.
class ConnectionSummaryCard extends ConsumerWidget {
  const ConnectionSummaryCard({
    this.selection = ConnectionSelection.none,
    super.key,
  });

  static const headerHeight = 32.0;
  static const rowHeight = 24.0;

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
    final bodyS = tokens.typography.bodyS.copyWith(color: colors.fg);

    Widget name(String text) =>
        Text(text, maxLines: 1, overflow: TextOverflow.ellipsis, style: bodyS);

    Widget figure(String? text) =>
        text == null ? const NoValue() : SessionFigure(text);

    final labels = translations.connectionInfo;
    final rows = <(String, Widget)>[
      if (node != null) ...[
        (
          labels.provider,
          node.provider == null
              ? const NoValue()
              : name(providerDisplayName(translations, node.provider!)),
        ),
        (
          labels.serverName,
          name(
            node.balancer
                ? node.poolSize == null
                    ? translations.home.balancer
                    : labels.live.balancing(n: node.poolSize!)
                : node.name ?? '',
          ),
        ),
        if (!node.balancer)
          (
            labels.country,
            switch (node.countryCode) {
              final code? => Row(
                mainAxisSize: MainAxisSize.min,
                spacing: metrics.spacingXs,
                children: [
                  CountryFlag.row(countryCode: code),
                  Flexible(
                    child: name(
                      countryName(
                        code,
                        translations.$meta.locale.flutterLocale,
                      ),
                    ),
                  ),
                ],
              ),
              null => const NoValue(),
            },
          ),
        (
          labels.protocol,
          switch (node.protocol) {
            final protocol? => ProtocolLine(
              protocol: protocol,
              rawLink: node.rawLink,
              transport: node.transport,
            ),
            null => const NoValue(),
          },
        ),
      ],
      (
        labels.ipv4,
        info.live ? AddressValue(reading: info.ipv4) : const NoValue(),
      ),
      (
        labels.ipv6,
        info.live ? AddressValue(reading: info.ipv6) : const NoValue(),
      ),
      (
        labels.downloaded,
        figure(stats == null ? null : formatBytes(stats.downloadBytes, units)),
      ),
      (
        labels.uploaded,
        figure(stats == null ? null : formatBytes(stats.uploadBytes, units)),
      ),
      (
        labels.duration,
        figure(
          info.live && stats != null ? formatDuration(stats.durationMs) : null,
        ),
      ),
    ];

    return Material(
      color: colors.surface,
      borderRadius: BorderRadius.circular(metrics.roundCard),
      child: Padding(
        padding: EdgeInsets.all(metrics.spacingSm),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: metrics.spacingXs,
          children: [
            SizedBox(
              height: listRowExtent(
                designHeight: headerHeight * metrics.scale,
                textScaler: MediaQuery.textScalerOf(context),
                style: tokens.typography.label,
                lines: 1,
                devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
              ),
              child: Row(
                spacing: metrics.spacingXs,
                children: [
                  GlyphSlot(icon: tokens.icons.info, size: 16, box: 32),
                  Expanded(
                    child: Text(
                      phaseWord(translations, info.phase),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: tokens.typography.label.copyWith(
                        color: phaseColor(colors, info.phase),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (node == null)
              Text(
                labels.notSelected,
                style: tokens.typography.body.copyWith(color: colors.mutedFg),
              )
            else
              for (final (label, value) in rows)
                _Row(label: label, value: value),
          ],
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.value});

  final String label;
  final Widget value;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;

    return SizedBox(
      height: listRowExtent(
        designHeight: ConnectionSummaryCard.rowHeight * metrics.scale,
        textScaler: MediaQuery.textScalerOf(context),
        style: tokens.typography.labelS,
        lines: 1,
        devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
      ),
      child: Row(
        spacing: metrics.spacingSm,
        children: [
          Text(
            label,
            maxLines: 1,
            style: tokens.typography.labelS.copyWith(
              color: tokens.colors.mutedFg,
            ),
          ),
          Expanded(
            child: Align(alignment: Alignment.centerRight, child: value),
          ),
        ],
      ),
    );
  }
}
