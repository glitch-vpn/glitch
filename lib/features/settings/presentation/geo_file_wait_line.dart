// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/failure_text.dart';
import '../../../core/result.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/failure_reporter.dart';
import '../../../core/ui/glitch_button.dart';
import '../../../core/ui/measure_line_width.dart';
import '../../../data/data_providers.dart';
import '../../../data/geo/geo_file_waits.dart';
import '../../../data/repositories/repository_failure.dart';
import '../../../data/vpn/windows_kill_switch.dart';
import '../../../i18n/translations.g.dart';

/// What the rules of [ruleIds] wait for; null when their files are there.
GeoFileWait? watchGeoFileWait(WidgetRef ref, List<int> ruleIds) => ref.watch(
  geoFileWaitsProvider.select((waits) => waits.value?.ofRules({...ruleIds})),
);

/// The words of K16's «A rule that waits for its geo file».
String geoFileWaitText(Translations t, GeoFileWait wait) => switch (wait) {
  GeoFileComing() => t.settings.routing.geo.downloading,
  GeoFileNotDownloaded() => t.settings.routing.geo.never,
  GeoFileFailed(:final failure) => failure.localized(t),
};

Color geoFileWaitColor(BuildContext context, GeoFileWait wait) =>
    wait is GeoFileFailed
        ? context.tokens.colors.dangerFg
        : context.tokens.colors.mutedFg;

/// The second line of a rule whose geo file is not there: «Downloading…» with a
/// 4 bar and the size, the words alone until the size is known, or why there is
/// no file, wrapped and never cut. Where the three do not fit one line, the bar
/// and the size go under the words together (K16).
class GeoFileWaitLine extends StatelessWidget {
  const GeoFileWaitLine({required this.wait, super.key});

  static const _barMinWidth = 24.0;
  static const _barMaxWidth = 160.0;
  static const _barHeight = 4.0;
  static const _lineHeight = 16.0;

  final GeoFileWait wait;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;
    final scale = metrics.scale;
    final words = geoFileWaitText(context.t, wait);
    final wordsStyle = tokens.typography.bodyS.copyWith(
      color: geoFileWaitColor(context, wait),
    );
    final wordsText = Text(words, style: wordsStyle);
    final (received, total) = switch (wait) {
      GeoFileComing(:final received, :final total) => (received, total ?? 0),
      GeoFileNotDownloaded() || GeoFileFailed() => (0, 0),
    };
    if (total <= 0) return wordsText;

    const megabyte = 1024 * 1024;
    final sizeText = context.t.settings.routing.entryStatus.progress(
      done: received ~/ megabyte,
      total: total ~/ megabyte,
    );
    final sizeStyle = tokens.typography.codeS.copyWith(color: colors.mutedFg);
    final barAndSize = [
      Flexible(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: _barMinWidth * scale,
            maxWidth: _barMaxWidth * scale,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(metrics.roundPill),
            child: LinearProgressIndicator(
              value: (received / total).clamp(0, 1),
              minHeight: _barHeight * scale,
              backgroundColor: colors.surface3,
              color: colors.accentGreen,
            ),
          ),
        ),
      ),
      Text(sizeText, style: sizeStyle),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final oneLine =
            measureLineWidth(context, words, wordsStyle) +
                _barMinWidth * scale +
                measureLineWidth(context, sizeText, sizeStyle) +
                2 * metrics.spacingXs <=
            constraints.maxWidth;
        return oneLine
            ? ConstrainedBox(
              constraints: BoxConstraints(minHeight: _lineHeight * scale),
              child: Row(
                spacing: metrics.spacingXs,
                children: [wordsText, ...barAndSize],
              ),
            )
            : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: metrics.spacing2xs,
              children: [
                wordsText,
                Row(spacing: metrics.spacingXs, children: barAndSize),
              ],
            );
      },
    );
  }
}

/// Fetches the file the rules of [ruleIds] wait for again, before the row's own
/// control. Standard has no Geo files row, so a person asks for the file where
/// the rule is; while the file is coming there is nothing to press.
class GeoFileRefresh extends ConsumerWidget {
  const GeoFileRefresh({required this.ruleIds, super.key});

  final List<int> ruleIds;

  @override
  Widget build(BuildContext context, WidgetRef ref) => GlitchButton.icon(
    icon: context.tokens.icons.refresh,
    semanticLabel: context.t.common.refresh,
    onPressed: () async {
      final report = repositoryFailureReporter(context);
      if (await windowsHoldsPressedDownload(ref.container)) {
        report(const Err(KillSwitchHolding()));
        return;
      }
      final waits = ref.read(geoFileWaitsProvider).value;
      if (waits == null) return;
      unawaited(
        ref
            .read(geoGroupFetcherProvider)
            .refreshAwaited(waits.addressesOf({...ruleIds})),
      );
    },
  );
}
