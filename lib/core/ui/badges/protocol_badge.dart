// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../../../data/sources/parsed_server.dart';
import '../../theme/glitch_tokens.dart';

class ProtocolBadge extends StatelessWidget {
  const ProtocolBadge({
    required this.protocol,
    this.transport,
    this.dimmed = false,
    super.key,
  });

  static const height = 15.0;

  // The design insets the label by 4 and rounds the box by 4, both below the
  // smallest spacing and round tokens there are.
  static const inset = 4.0;
  static const radius = 4.0;

  final ServerProtocol protocol;
  final String? transport;
  final bool dimmed;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;

    // Shadowsocks and Trojan have no colour in the design; a neutral keeps them
    // from borrowing another protocol's meaning.
    final (color, background) = switch (protocol) {
      ServerProtocol.vless => (colors.accentBlue, colors.accentBgBlue),
      ServerProtocol.hysteria2 => (colors.accentGreen, colors.accentBgGreen),
      ServerProtocol.wireguard => (colors.accentPink, colors.accentBgPink),
      ServerProtocol.amneziaWg => (colors.accentYellow, colors.accentBgYellow),
      ServerProtocol.shadowsocks ||
      ServerProtocol.trojan => (colors.strongMuted, colors.surface3),
    };

    final style = tokens.typography.badgeCode.copyWith(
      color: dimmed ? colors.mutedFg : color,
    );

    final scale = tokens.metrics.scale;

    return Container(
      height: height * scale,
      padding: EdgeInsets.symmetric(horizontal: inset * scale),
      decoration: BoxDecoration(
        color: dimmed ? colors.surface3 : background,
        borderRadius: BorderRadius.circular(radius * scale),
      ),
      // `Center` sizes to the text rather than to the slot the parent offers,
      // which is what keeps the badge hugging its label inside a flexible row.
      child: Center(
        widthFactor: 1,
        child: Text.rich(
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          TextSpan(
            style: style,
            children: [
              TextSpan(text: protocol.label),
              if (transport != null) ...[
                TextSpan(text: ' • ', style: TextStyle(color: colors.mutedFg)),
                TextSpan(text: transport),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
