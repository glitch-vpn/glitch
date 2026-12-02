// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../../../data/sources/parsed_server.dart';
import '../../../data/sources/share_link_server.dart';
import '../../../i18n/translations.g.dart';
import '../../theme/glitch_colors.dart';
import '../../theme/glitch_tokens.dart';
import '../glyph_slot.dart';

/// K8's protocol colour, the protocol word's in a protocol line: by transport
/// family, TLS-based blue (an `https://` proxy included, [isTlsProxy]), QUIC-based
/// green, WireGuard-based yellow.
Color protocolAccent(
  GlitchColors colors,
  ServerProtocol protocol, {
  bool isTlsProxy = false,
}) => switch (protocol) {
  ServerProtocol.vless ||
  ServerProtocol.vmess ||
  ServerProtocol.trojan ||
  ServerProtocol.anytls => colors.accentBlueFg,
  ServerProtocol.hysteria2 || ServerProtocol.tuic => colors.accentGreenFg,
  ServerProtocol.wireguard || ServerProtocol.amneziaWg => colors.warningFg,
  ServerProtocol.http when isTlsProxy => colors.accentBlueFg,
  ServerProtocol.shadowsocks ||
  ServerProtocol.socks ||
  ServerProtocol.http => colors.strongMuted,
};

/// K8's protocol line, `vless xhttp`: the protocol in its colour, one space,
/// and the transport in `muted-fg`. No fill and no separator glyph.
///
/// A socks or plain http proxy carries the unencrypted mark in a slot of its
/// own after the line (K8 `UnencryptedMark`); an `https://` proxy reads `https`
/// and carries none. [rawLink] tells the two http schemes apart; a line drawn
/// from the core's report alone has no link and reads `http` with the mark.
/// [compact] is the advanced table's Protocol column, where the word does not
/// fit in every locale: the glyph alone, the word in its tooltip.
class ProtocolLine extends StatelessWidget {
  const ProtocolLine({
    required this.protocol,
    this.rawLink,
    this.transport,
    this.compact = false,
    this.muted = false,
    this.style,
    super.key,
  });

  final ServerProtocol protocol;
  final String? rawLink;
  final String? transport;
  final bool compact;

  /// The protocol word in `muted-fg` instead of its colour: a session's last
  /// known values while the link is lost (K5).
  final bool muted;

  /// The text role of the line; `code-s` when null.
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final link = rawLink;
    final isTlsProxy = link != null && isTlsProxyLink(protocol, link);
    final isUnencrypted =
        link == null
            ? protocol == ServerProtocol.socks ||
                protocol == ServerProtocol.http
            : isUnencryptedProxyLink(protocol, link);

    final line = Text.rich(
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      TextSpan(
        style: (style ?? tokens.typography.codeS).copyWith(
          color:
              muted
                  ? colors.mutedFg
                  : protocolAccent(colors, protocol, isTlsProxy: isTlsProxy),
        ),
        children: [
          TextSpan(text: isTlsProxy ? 'https' : protocol.label),
          if (transport case final transport?)
            TextSpan(
              text: ' $transport',
              style: TextStyle(color: colors.mutedFg),
            ),
        ],
      ),
    );
    if (!isUnencrypted) return line;

    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: tokens.metrics.spacingXs,
      children: [Flexible(child: line), UnencryptedMark(compact: compact)],
    );
  }
}

/// K8's mark of a server that sends its login and every destination in the
/// clear: `warning` 12 in `accent-yellow` and, 4 after it, the word in
/// `body-s` in `warning-fg`. It does not shrink. [compact] draws the glyph
/// alone, with the word as its tooltip.
class UnencryptedMark extends StatelessWidget {
  const UnencryptedMark({this.compact = false, super.key});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final word = context.t.serverSelection.unencrypted;
    final glyph = GlyphSlot(
      icon: tokens.icons.warning,
      size: 12,
      color: tokens.colors.warningMark,
    );

    if (compact) {
      return Tooltip(message: word, child: glyph);
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: tokens.metrics.spacing2xs,
      children: [
        glyph,
        Text(
          word,
          maxLines: 1,
          softWrap: false,
          style: tokens.typography.bodyS.copyWith(
            color: tokens.colors.warningFg,
          ),
        ),
      ],
    );
  }
}
