// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../../i18n/translations.g.dart';
import '../layout/shell_mode.dart';
import '../theme/glitch_tokens.dart';
import 'glyph_slot.dart';

/// What the phone adds to K9 while a session runs: its length beside the status
/// and the traffic line under the location.
class SessionFigures {
  const SessionFigures({
    required this.duration,
    required this.downloaded,
    required this.uploaded,
  });

  final String duration;
  final String downloaded;
  final String uploaded;
}

/// K9: the status under the mascot, centred. The status is body-s, `danger` on
/// an error; under it the server's location in headline. Without a location
/// the line keeps its height, so connecting moves nothing below it.
///
/// The phone adds [session] to the status line and keeps the traffic line's
/// height in every state; the desktop's session length lives in the status bar.
///
/// [collecting] is the start, before the core's first status: the [status] and
/// three dots after it that come in one by one, with no name or traffic line.
class ConnectionStatus extends StatelessWidget {
  const ConnectionStatus({
    required this.mode,
    required this.status,
    this.collecting = false,
    this.isError = false,
    this.reconnecting = false,
    this.location,
    this.session,
    this.killSwitchHolds = false,
    super.key,
  });

  static const statusHeight = 16.0;
  static const locationHeight = 28.0;
  static const trafficHeight = 16.0;
  static const trafficIconSize = 12.0;

  final ShellMode mode;
  final String status;
  final bool collecting;
  final bool isError;

  /// The link is lost under the session: the timer is `muted-fg` and the
  /// traffic line is empty, since nothing passes.
  final bool reconnecting;
  final String? location;
  final bool killSwitchHolds;

  /// Drawn on the phone only; null while there is no session.
  final SessionFigures? session;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;
    final session = mode.isDesktopScope ? null : this.session;

    return Material(
      type: MaterialType.transparency,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: metrics.spacingXs,
        children: [
          SizedBox(
            height: ConnectionStatus.statusHeight * metrics.scale,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              spacing: metrics.spacingXs,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      status,
                      maxLines: 1,
                      style: tokens.typography.bodyS.copyWith(
                        color: isError ? colors.dangerFg : colors.mutedFg,
                      ),
                    ),
                    if (collecting) const CollectingDots(),
                  ],
                ),
                if (session != null)
                  Text(
                    session.duration,
                    maxLines: 1,
                    style: tokens.typography.codeS.copyWith(
                      color:
                          reconnecting ? colors.mutedFg : colors.accentGreenFg,
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(
            height: ConnectionStatus.locationHeight * metrics.scale,
            child: Center(
              child: switch (location) {
                final name? => Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: tokens.typography.headline.copyWith(color: colors.fg),
                ),
                null when killSwitchHolds && !isError =>
                  const KillSwitchStatusLine(),
                null => null,
              },
            ),
          ),
          if (killSwitchHolds && isError)
            SizedBox(
              height: ConnectionStatus.statusHeight * metrics.scale,
              child: const Center(child: KillSwitchStatusLine()),
            ),
          if (!mode.isDesktopScope)
            SizedBox(
              height: ConnectionStatus.trafficHeight * metrics.scale,
              child:
                  session == null || reconnecting
                      ? null
                      : Row(
                        mainAxisSize: MainAxisSize.min,
                        spacing: metrics.spacingLg,
                        children: [
                          TrafficFigure(
                            icon: tokens.icons.download,
                            value: session.downloaded,
                            gap: metrics.spacingXs,
                          ),
                          TrafficFigure(
                            icon: tokens.icons.upload,
                            value: session.uploaded,
                            gap: metrics.spacingXs,
                          ),
                        ],
                      ),
            ),
        ],
      ),
    );
  }
}

class KillSwitchStatusLine extends StatelessWidget {
  const KillSwitchStatusLine({super.key});

  static const glyphSize = 12.0;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: tokens.metrics.spacingXs,
      children: [
        GlyphSlot(
          icon: tokens.icons.blocked,
          size: glyphSize,
          color: tokens.colors.strongMuted,
        ),
        Flexible(
          child: Text(
            context.t.home.killSwitchHolds,
            style: tokens.typography.bodyS.copyWith(
              color: tokens.colors.strongMuted,
            ),
          ),
        ),
      ],
    );
  }
}

/// The three dots after the status: a slot of three dots' width, so the centred
/// line never moves, and the dots come in one by one — none, one, two, three —
/// 0.3s a step over a 1.2s cycle. With reduced motion all three stand still.
class CollectingDots extends StatefulWidget {
  const CollectingDots({super.key});

  static const cycle = Duration(milliseconds: 1200);
  static const steps = 4;

  @override
  State<CollectingDots> createState() => _CollectingDotsState();
}

class _CollectingDotsState extends State<CollectingDots>
    with SingleTickerProviderStateMixin {
  /// Starts on the last step, so a frame that never advances shows all three.
  late final AnimationController _cycle = AnimationController(
    vsync: this,
    duration: CollectingDots.cycle,
    value: (CollectingDots.steps - 1) / CollectingDots.steps,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _cycle.stop();
    } else if (!_cycle.isAnimating) {
      _cycle.repeat();
    }
  }

  @override
  void dispose() {
    _cycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final still = MediaQuery.disableAnimationsOf(context);
    final visible = tokens.colors.mutedFg;

    return ExcludeSemantics(
      child: AnimatedBuilder(
        animation: _cycle,
        builder: (context, _) {
          final shown =
              still
                  ? CollectingDots.steps - 1
                  : (_cycle.value * CollectingDots.steps).floor();
          return Text.rich(
            TextSpan(
              children: [
                for (var dot = 1; dot < CollectingDots.steps; dot++)
                  TextSpan(
                    text: '.',
                    style: TextStyle(
                      color: dot <= shown ? visible : Colors.transparent,
                    ),
                  ),
              ],
            ),
            maxLines: 1,
            style: tokens.typography.bodyS,
          );
        },
      ),
    );
  }
}

/// One direction's figure of the traffic: its glyph and the bytes, [gap] apart.
class TrafficFigure extends StatelessWidget {
  const TrafficFigure({
    required this.icon,
    required this.value,
    required this.gap,
    super.key,
  });

  final IconData icon;
  final String value;
  final double gap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;

    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: gap,
      children: [
        GlyphSlot(
          icon: icon,
          size: ConnectionStatus.trafficIconSize,
          color: tokens.colors.strongMuted,
        ),
        Text(
          value,
          maxLines: 1,
          style: tokens.typography.codeS.copyWith(
            color: tokens.colors.strongMuted,
          ),
        ),
      ],
    );
  }
}
