// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../../i18n/translations.g.dart';
import '../layout/shell_mode.dart';
import '../theme/glitch_tokens.dart';
import 'glitch_button.dart';
import 'glitch_tap_reach.dart';
import 'glyph_slot.dart';
import 'measure_line_width.dart';
import 'text_row_extent.dart';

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
    this.still = false,
    this.isError = false,
    this.reconnecting = false,
    this.location,
    this.session,
    this.killSwitchHolds = false,
    this.modeWord,
    this.address,
    this.onAddress,
    super.key,
  });

  static const statusHeight = 16.0;
  static const locationHeight = 28.0;
  static const trafficHeight = 16.0;
  static const trafficIconSize = 12.0;

  static BoxConstraints statusConstraints(
    BuildContext context, {
    required bool withDuration,
  }) {
    final tokens = context.tokens;
    final designHeight = statusHeight * tokens.metrics.scale;
    return withDuration
        ? BoxConstraints.tightFor(
          height: textRowExtent(
            context: context,
            designHeight: designHeight,
            style: tokens.typography.codeS,
            lines: 1,
          ),
        )
        : BoxConstraints(minHeight: designHeight);
  }

  final ShellMode mode;

  /// Null while a running proxy's [modeWord] stands in its place.
  final String? status;
  final bool collecting;
  final bool still;
  final bool isError;

  /// The link is lost under the session: the timer is `muted-fg` and the
  /// traffic line is empty, since nothing passes.
  final bool reconnecting;
  final String? location;
  final bool killSwitchHolds;

  /// Drawn on the phone only; null while there is no session.
  final SessionFigures? session;

  /// The proxy mode's word, before [status] or [address], or alone. Null for a
  /// tunnel and for the not-running phrase.
  final String? modeWord;

  /// The listening address, drawn as a link in place of [status].
  final String? address;

  /// Opens the address and credentials. Used with [address].
  final VoidCallback? onAddress;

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
          ConstrainedBox(
            constraints: statusConstraints(
              context,
              withDuration: session != null,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              spacing: metrics.spacingXs,
              children: [
                Flexible(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Flexible(
                        child: ProxyStatusWords(
                          status: status,
                          statusColor:
                              isError ? colors.dangerFg : colors.mutedFg,
                          modeWord: modeWord,
                          address: address,
                          onAddress: onAddress,
                          maxLines: session == null ? null : 1,
                        ),
                      ),
                      if (collecting) CollectingDots(still: still),
                    ],
                  ),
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
          ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: locationHeight * metrics.scale,
            ),
            child: Center(
              heightFactor: 1,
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
            ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: statusHeight * metrics.scale,
              ),
              child: const Center(
                heightFactor: 1,
                child: KillSwitchStatusLine(),
              ),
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
  const CollectingDots({this.still = false, super.key});

  static const stepInterval = Duration(milliseconds: 300);
  static const steps = 4;

  /// The width of the dots, shown or not.
  static double widthIn(BuildContext context) => measureLineWidth(
    context,
    '.' * (steps - 1),
    context.tokens.typography.bodyS,
  );

  final bool still;

  @override
  State<CollectingDots> createState() => _CollectingDotsState();
}

class _CollectingDotsState extends State<CollectingDots> {
  Timer? _stepTimer;
  int _shown = CollectingDots.steps - 1;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncTimer();
  }

  @override
  void didUpdateWidget(covariant CollectingDots oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncTimer();
  }

  void _syncTimer() {
    final systemStill = MediaQuery.disableAnimationsOf(context);
    final enabled = TickerMode.valuesOf(context).enabled;
    if (widget.still || systemStill || !enabled) {
      _stepTimer?.cancel();
      _stepTimer = null;
      _shown = CollectingDots.steps - 1;
    } else {
      _stepTimer ??= Timer.periodic(CollectingDots.stepInterval, (_) {
        setState(() => _shown = (_shown + 1) % CollectingDots.steps);
      });
    }
  }

  @override
  void dispose() {
    _stepTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final visible = tokens.colors.mutedFg;

    return ExcludeSemantics(
      child: Text.rich(
        TextSpan(
          children: [
            for (var dot = 1; dot < CollectingDots.steps; dot++)
              TextSpan(
                text: '.',
                style: TextStyle(
                  color: dot <= _shown ? visible : Colors.transparent,
                ),
              ),
          ],
        ),
        maxLines: 1,
        style: tokens.typography.bodyS,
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

  /// The width of a figure of [value].
  static double widthIn(
    BuildContext context,
    String value, {
    required double gap,
  }) {
    final tokens = context.tokens;
    return ConnectionStatus.trafficIconSize * tokens.metrics.scale +
        gap +
        measureLineWidth(context, value, tokens.typography.codeS);
  }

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

/// The status words of every Home (K9). A running proxy says its mode and its
/// address in the status word's place, or its mode alone while the port is not
/// known; coming up, failing or leaving, the mode stands before the word.
class ProxyStatusWords extends StatelessWidget {
  const ProxyStatusWords({
    required this.status,
    required this.statusColor,
    this.modeWord,
    this.address,
    this.onAddress,
    this.maxLines,
    super.key,
  });

  final String? status;
  final Color statusColor;
  final String? modeWord;
  final String? address;

  /// Null draws [address] to be read: the television's hero has nothing to
  /// press but Connect.
  final VoidCallback? onAddress;
  final int? maxLines;

  /// The width of the words on one line, whole.
  double widthIn(BuildContext context) {
    final typography = context.tokens.typography;
    return [
      if (modeWord case final modeWord?)
        measureLineWidth(context, modeWord, typography.bodyS),
      if (address case final address?)
        measureLineWidth(context, address, typography.codeS),
      if (status case final status?)
        measureLineWidth(context, status, typography.bodyS),
    ].reduce((line, word) => line + context.tokens.metrics.spacingXs + word);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final words = [
      if (modeWord case final modeWord?)
        Flexible(
          child: Text(
            modeWord,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: tokens.typography.bodyS.copyWith(color: colors.strongMuted),
          ),
        ),
      if (address case final address?)
        onAddress == null
            ? Text(
              address,
              maxLines: 1,
              style: tokens.typography.codeS.copyWith(
                color: colors.strongMuted,
              ),
            )
            : ProxyAddressLink(
              address: address,
              onPressed: onAddress,
              compact: true,
            ),
      if (status case final status?)
        Flexible(
          child: Text(
            status,
            maxLines: maxLines,
            style: tokens.typography.bodyS.copyWith(color: statusColor),
          ),
        ),
    ];
    if (words case [Flexible(:final child)]) return child;

    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: tokens.metrics.spacingXs,
      children: words,
    );
  }
}

/// F1 link · code for the address a proxy listens on. A `GlitchTapReach`
/// around its line brings it a finger's 48.
class ProxyAddressLink extends StatelessWidget {
  const ProxyAddressLink({
    required this.address,
    required this.onPressed,
    this.compact = false,
    super.key,
  });

  final String address;
  final VoidCallback? onPressed;

  /// Centres the 24 link on a 16 line of text, which does not grow.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final metrics = context.tokens.metrics;
    final linkHeight = GlitchButton.linkHeight * metrics.scale;
    final link = GlitchTapReachTarget(
      minimum: metrics.isDesktopScope ? linkHeight : metrics.iconButtonHit,
      child: GlitchButton.link(
        label: address,
        code: true,
        shrinkWrap: true,
        onPressed: onPressed,
      ),
    );
    if (!compact) return link;
    return SizedBox(
      height: ConnectionStatus.statusHeight * metrics.scale,
      child: OverflowBox(
        fit: OverflowBoxFit.deferToChild,
        maxHeight: linkHeight,
        child: link,
      ),
    );
  }
}
