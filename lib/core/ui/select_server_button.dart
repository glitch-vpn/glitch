// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../../i18n/translations.g.dart';
import '../layout/shell_mode.dart';
import '../theme/glitch_metrics.dart';
import '../theme/glitch_tokens.dart';
import 'badges/ping_badge.dart';
import 'badges/server_ping_badge.dart';
import 'country_flag.dart';
import 'glitch_button.dart';
import 'glitch_surface.dart';
import 'glyph_slot.dart';

/// F5's select-server button: the server in the title role over its provider,
/// the ping in its own slot, and the way into the choice. On the desktop that
/// is an F1 secondary «Change» and the card itself is still; on the phone the
/// whole card is the target and ends in a chevron. The card is a `surface` fill
/// and no ring.
class SelectServerButton extends StatelessWidget {
  const SelectServerButton({
    required this.mode,
    required this.title,
    required this.onPressed,
    this.countryCode,
    this.provider,
    this.autoPicked = false,
    this.balancing = false,
    this.serverId,
    this.pingMilliseconds,
    this.showsPing = true,
    this.plate = false,
    super.key,
  });

  static const height = 56.0;

  /// The widest the button is drawn; a wider column leaves it centred.
  static const maxWidth = 361.0;
  static const chevronSlot = 32.0;
  static const autoMarkSize = 12.0;
  // Also `AutoChoiceRow.leadGlyphSize`: the same glyph in the same slot.
  static const balancingMarkSize = 16.0;

  final ShellMode mode;
  final String title;
  final VoidCallback onPressed;
  final String? countryCode;

  /// Null while no server is chosen, which leaves the second line out.
  final String? provider;

  /// Auto chose the server: `vpn_lock` stands before the provider.
  final bool autoPicked;

  /// The button names a balancer rather than a node: no flag exists for a
  /// pool, so `vpn_lock` stands in the flag's slot.
  final bool balancing;

  /// The server whose ping this button draws. Null when the ping is a pool's
  /// best, which stays the store's number during a run.
  final int? serverId;
  final int? pingMilliseconds;

  /// False while no server is chosen, since there is nothing to measure.
  final bool showsPing;

  /// The button stands inside a `surface` container, as in What applies, so it
  /// is a `surface2` plate rather than a `surface` card.
  final bool plate;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;
    final desktopScope = mode.isDesktopScope;

    BoxDecoration decoration(Color fill, GlitchSurfaceState _) => BoxDecoration(
      color: fill,
      borderRadius: BorderRadius.circular(metrics.roundCard),
    );

    final content = ConstrainedBox(
      constraints: BoxConstraints(minHeight: height * metrics.scale),
      child: Padding(
        padding: EdgeInsets.symmetric(
          vertical: metrics.spacingXs,
          horizontal: metrics.spacingSm,
        ),
        child: Row(
          spacing: metrics.spacingSm,
          children: [
            if (balancing)
              GlyphSlot(
                icon: tokens.icons.vpnLock,
                size: balancingMarkSize,
                box: CountryFlag.cardWidth,
                color: colors.fg,
              )
            else
              CountryFlag.card(countryCode: countryCode),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ExcludeSemantics(
                    excluding: !desktopScope,
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: tokens.typography.title.copyWith(color: colors.fg),
                    ),
                  ),
                  if (provider case final provider?)
                    Row(
                      spacing: metrics.spacing2xs,
                      children: [
                        if (autoPicked)
                          GlyphSlot(
                            icon: tokens.icons.vpnLock,
                            size: autoMarkSize,
                            color: colors.mutedFg,
                          ),
                        Expanded(
                          child: Text(
                            provider,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: tokens.typography.bodyS.copyWith(
                              color: colors.mutedFg,
                            ),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
            if (showsPing)
              switch (serverId) {
                final int id? => ServerPingBadge(
                  serverId: id,
                  storedMilliseconds: pingMilliseconds,
                ),
                null => PingBadge(milliseconds: pingMilliseconds),
              },
            if (desktopScope)
              GlitchButton.secondary(
                label: context.t.serverSelection.change,
                onPressed: onPressed,
              )
            else
              GlyphSlot(
                icon: tokens.icons.expand,
                size: GlitchMetrics.chevronGlyphSize,
                box: chevronSlot,
                color: colors.mutedFg,
              ),
          ],
        ),
      ),
    );

    if (desktopScope) {
      return Material(
        type: MaterialType.transparency,
        child: DecoratedBox(
          decoration: decoration(
            plate ? colors.surface2 : colors.surface,
            GlitchSurfaceState.calm,
          ),
          child: content,
        ),
      );
    }
    return GlitchSurface(
      calm: plate ? colors.surface2 : colors.surface,
      decoration: decoration,
      semanticLabel: title,
      onTap: onPressed,
      child: content,
    );
  }
}
