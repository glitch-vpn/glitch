// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../../../data/sources/parsed_server.dart';
import '../../theme/glitch_colors.dart';
import '../../theme/glitch_tokens.dart';

/// K8's protocol colour, the protocol word's in a protocol line.
Color protocolAccent(GlitchColors colors, ServerProtocol protocol) =>
    switch (protocol) {
      ServerProtocol.vless => colors.accentBlue,
      ServerProtocol.hysteria2 => colors.accentGreen,
      ServerProtocol.wireguard => colors.accentPink,
      ServerProtocol.amneziaWg => colors.accentYellow,
      ServerProtocol.shadowsocks ||
      ServerProtocol.trojan ||
      ServerProtocol.vmess ||
      ServerProtocol.tuic ||
      ServerProtocol.anytls => colors.strongMuted,
    };

/// K8's protocol line, `vless xhttp`: the protocol in its colour, one space,
/// and the transport in `muted-fg`. No fill and no separator glyph.
class ProtocolLine extends StatelessWidget {
  const ProtocolLine({required this.protocol, this.transport, super.key});

  final ServerProtocol protocol;
  final String? transport;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;

    return Text.rich(
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      TextSpan(
        style: tokens.typography.codeS.copyWith(
          color: protocolAccent(colors, protocol),
        ),
        children: [
          TextSpan(text: protocol.label),
          if (transport case final transport?)
            TextSpan(
              text: ' $transport',
              style: TextStyle(color: colors.mutedFg),
            ),
        ],
      ),
    );
  }
}
