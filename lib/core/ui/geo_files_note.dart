// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../../data/geo/geo_file_waits.dart';
import '../../i18n/translations.g.dart';
import '../theme/glitch_motion.dart';
import '../theme/glitch_tokens.dart';
import 'glitch_button.dart';
import 'glitch_surface.dart' show GlitchSurfaceFocus;
import 'glitch_tap_reach.dart';
import 'glitch_tap_target.dart';
import 'glyph_slot.dart';
import 'measure_line_width.dart';

/// K4's note of files a connect would lack or routing waiting for a reconnect.
/// The words wrap when the line is narrower than [widthOf].
class GeoFilesNote extends StatelessWidget {
  const GeoFilesNote({
    required GeoFileWait this.wait,
    this.providerName,
    this.onRefresh,
    super.key,
  }) : _onReconnect = null;

  /// The most a leading [providerName] takes at the ordinary text size, the
  /// width K4 gives a provider's name beside its figures.
  static const nameWidth = 80.0;

  const GeoFilesNote.reconnect({required VoidCallback onReconnect, super.key})
    : _onReconnect = onReconnect,
      wait = null,
      providerName = null,
      onRefresh = null;

  final VoidCallback? _onReconnect;
  final GeoFileWait? wait;

  /// Leads the note where nothing beside it names the provider.
  final String? providerName;

  /// Fetches the files again, offered once none is coming. Null where a
  /// provider's own Refresh stands beside the note.
  final VoidCallback? onRefresh;

  bool get _refreshes =>
      onRefresh != null &&
      switch (wait!) {
        GeoFileComing() => false,
        GeoFileNotDownloaded() || GeoFileFailed() => true,
      };

  String _state(BuildContext context) => switch (wait!) {
    GeoFileComing() => context.t.settings.routing.geo.downloading,
    GeoFileNotDownloaded() ||
    GeoFileFailed() => context.t.subscription.geoFilesNotDownloaded,
  };

  double _nameWidth(BuildContext context) => MediaQuery.textScalerOf(
    context,
  ).scale(nameWidth * context.tokens.metrics.scale);

  /// The width of the note on one line.
  double widthOf(BuildContext context) {
    final metrics = context.tokens.metrics;
    final style = context.tokens.typography.bodyS;
    double measured(String text) => measureLineWidth(context, text, style);

    if (_onReconnect != null) {
      return measured(context.t.settings.routing.appliesOnNextConnection) +
          metrics.spacingXs +
          measured(context.t.settings.routing.reconnect);
    }
    return [
      if (providerName case final name?)
        measured(name).clamp(0.0, _nameWidth(context)),
      measured(context.t.settings.routing.geo.title),
      measured(_state(context)),
      if (_refreshes) metrics.iconButtonDense,
    ].reduce((line, part) => line + metrics.spacingXs + part);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;
    final bodyS = tokens.typography.bodyS;
    if (_onReconnect case final reconnect?) {
      final labels = context.t.settings.routing;
      return Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: metrics.spacingXs,
        children: [
          Text(
            labels.appliesOnNextConnection,
            style: bodyS.copyWith(color: colors.warningFg),
          ),
          GlitchButton.link(
            label: labels.reconnect,
            onPressed: reconnect,
            shrinkWrap: true,
          ),
        ],
      );
    }
    final title = context.t.settings.routing.geo.title;
    final state = _state(context);
    final refreshLabel = context.t.common.refresh;
    final touch = !metrics.isDesktopScope;

    final words = Wrap(
      spacing: metrics.spacingXs,
      runSpacing: metrics.spacing2xs,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (providerName case final name?)
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: _nameWidth(context)),
            child: ExcludeSemantics(
              child: Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: bodyS.copyWith(color: colors.fg),
              ),
            ),
          ),
        ExcludeSemantics(
          child: Text(title, style: bodyS.copyWith(color: colors.strongMuted)),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          spacing: metrics.spacingXs,
          children: [
            Flexible(
              child: ExcludeSemantics(
                child: AnimatedSwitcher(
                  duration:
                      MediaQuery.disableAnimationsOf(context)
                          ? GlitchMotion.reducedDuration
                          : GlitchMotion.stateDuration,
                  // The old words leave at once: the longer of the two would
                  // hold the line's width through the fade.
                  layoutBuilder: (current, _) => current!,
                  child: Text(
                    state,
                    key: ValueKey(wait.runtimeType),
                    style: bodyS.copyWith(
                      color: switch (wait!) {
                        GeoFileFailed() => colors.dangerFg,
                        GeoFileComing() ||
                        GeoFileNotDownloaded() => colors.mutedFg,
                      },
                    ),
                  ),
                ),
              ),
            ),
            if (_refreshes)
              touch
                  // The glyph in its slot's width, no taller than the line.
                  ? SizedBox(
                    width: metrics.iconButtonDense,
                    child: Align(
                      heightFactor: 1,
                      child: GlyphSlot(
                        icon: tokens.icons.refresh,
                        size: GlitchButton.iconSize,
                        color: colors.fg,
                      ),
                    ),
                  )
                  : GlitchButton.icon(
                    icon: tokens.icons.refresh,
                    semanticLabel: refreshLabel,
                    dense: true,
                    onPressed: onRefresh,
                  ),
          ],
        ),
      ],
    );

    return Semantics(
      container: true,
      // Refresh is a control of its own, not part of the sentence.
      explicitChildNodes: true,
      liveRegion: true,
      label: [providerName, title, state].nonNulls.join(' '),
      child:
          _refreshes && touch
              ? GlitchTapReachTarget(
                minimum: metrics.iconButtonHit,
                child: GlitchTapTarget(
                  semanticLabel: refreshLabel,
                  focus: GlitchSurfaceFocus.outside,
                  radius: metrics.roundControl,
                  onTap: onRefresh,
                  child: words,
                ),
              )
              : words,
    );
  }
}
