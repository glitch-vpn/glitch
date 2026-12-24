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

/// K4's note that the geo files a provider's rules read are coming, or are not
/// here: «Geo files» and their state in one line, the state under the name
/// where the line is narrower than [widthOf]. Its words are never cut.
class GeoFilesNote extends StatelessWidget {
  const GeoFilesNote({
    required this.wait,
    this.providerName,
    this.onRefresh,
    super.key,
  });

  /// The most a leading [providerName] takes at the ordinary text size, the
  /// width K4 gives a provider's name beside its figures.
  static const nameWidth = 80.0;

  final GeoFileWait wait;

  /// Leads the note where nothing beside it names the provider.
  final String? providerName;

  /// Fetches the files again, offered once none is coming. Null where the
  /// provider's own Refresh stands beside the note.
  final VoidCallback? onRefresh;

  bool get _refreshes =>
      onRefresh != null &&
      switch (wait) {
        GeoFileComing() => false,
        GeoFileNotDownloaded() || GeoFileFailed() => true,
      };

  String _state(BuildContext context) => switch (wait) {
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
                      color: switch (wait) {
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

    return _Standing(
      child: Semantics(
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
      ),
    );
  }
}

/// Where the [GeoFilesNote]s built below enter themselves for as long as they
/// stand, so what would say the same can tell that it is said.
class StandingGeoFilesNotes extends InheritedWidget {
  const StandingGeoFilesNotes({
    required this.notes,
    required super.child,
    super.key,
  });

  final Set<Object> notes;

  @override
  bool updateShouldNotify(StandingGeoFilesNotes old) => notes != old.notes;
}

class _Standing extends StatefulWidget {
  const _Standing({required this.child});

  final Widget child;

  @override
  State<_Standing> createState() => _StandingState();
}

class _StandingState extends State<_Standing> {
  Set<Object>? _notes;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _notes?.remove(this);
    _notes =
        context
            .dependOnInheritedWidgetOfExactType<StandingGeoFilesNotes>()
            ?.notes
          ?..add(this);
  }

  @override
  void dispose() {
    _notes?.remove(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
