// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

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
class ConnectionStatus extends StatelessWidget {
  const ConnectionStatus({
    required this.mode,
    required this.status,
    this.isError = false,
    this.location,
    this.session,
    super.key,
  });

  static const statusHeight = 16.0;
  static const locationHeight = 28.0;
  static const trafficHeight = 16.0;
  static const trafficIconSize = 12.0;

  final ShellMode mode;
  final String status;
  final bool isError;
  final String? location;

  /// Drawn on the phone only; null while there is no session.
  final SessionFigures? session;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;
    final session = mode.isDesktop ? null : this.session;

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
                Text(
                  status,
                  maxLines: 1,
                  style: tokens.typography.bodyS.copyWith(
                    color: isError ? colors.danger : colors.mutedFg,
                  ),
                ),
                if (session != null)
                  Text(
                    session.duration,
                    maxLines: 1,
                    style: tokens.typography.codeS.copyWith(
                      color: colors.accentGreen,
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(
            height: ConnectionStatus.locationHeight * metrics.scale,
            child: Center(
              child:
                  location == null
                      ? null
                      : Text(
                        location!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: tokens.typography.headline.copyWith(
                          color: colors.fg,
                        ),
                      ),
            ),
          ),
          if (!mode.isDesktop)
            SizedBox(
              height: ConnectionStatus.trafficHeight * metrics.scale,
              child:
                  session == null
                      ? null
                      : Row(
                        mainAxisSize: MainAxisSize.min,
                        spacing: metrics.spacingLg,
                        children: [
                          _Traffic(
                            icon: tokens.icons.download,
                            value: session.downloaded,
                          ),
                          _Traffic(
                            icon: tokens.icons.upload,
                            value: session.uploaded,
                          ),
                        ],
                      ),
            ),
        ],
      ),
    );
  }
}

class _Traffic extends StatelessWidget {
  const _Traffic({required this.icon, required this.value});

  final IconData icon;
  final String value;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;

    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: tokens.metrics.spacingXs,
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
