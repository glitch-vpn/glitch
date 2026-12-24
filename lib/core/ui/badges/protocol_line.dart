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
  ServerProtocol.hysteria ||
  ServerProtocol.hysteria2 ||
  ServerProtocol.tuic => colors.accentGreenFg,
  ServerProtocol.wireguard || ServerProtocol.amneziaWg => colors.warningFg,
  ServerProtocol.http when isTlsProxy => colors.accentBlueFg,
  ServerProtocol.shadowsocks ||
  ServerProtocol.shadowsocksR ||
  ServerProtocol.mieru ||
  ServerProtocol.socks ||
  ServerProtocol.http => colors.strongMuted,
};

/// K8's protocol line, `vless reality xhttp`: the protocol and its link's TLS
/// layer in the protocol's colour, the transport in `muted-fg`.
///
/// A cleartext link carries the unencrypted mark after the line. An `https://`
/// proxy reads `https` and carries no mark. A line from the core's report alone
/// has no [rawLink] and reads `http` with the mark.
/// A link that turns the certificate check off carries [TlsUnverifiedMark] in
/// the same slot where [marksUnverifiedTls]: in the confirmation before a
/// server is added and in a server's details, never in a list.
/// [compact] is the advanced table's Protocol column, where the word does not
/// fit in every locale: the glyph alone, the word in its tooltip.
class ProtocolLine extends StatelessWidget {
  const ProtocolLine({
    required this.protocol,
    this.rawLink,
    this.transport,
    this.compact = false,
    this.muted = false,
    this.marksUnverifiedTls = false,
    this.style,
    super.key,
  }) : leading = null;

  const ProtocolLine.withLeading({
    required this.protocol,
    required Widget this.leading,
    this.rawLink,
    this.transport,
    this.marksUnverifiedTls = false,
    super.key,
  }) : compact = false,
       muted = false,
       style = null;

  final ServerProtocol protocol;
  final String? rawLink;
  final String? transport;
  final bool compact;

  final bool marksUnverifiedTls;

  /// A name on the same line, which yields its width to the protocol.
  final Widget? leading;

  /// What the name keeps where [marksUnverifiedTls]: the width K8's longest
  /// marked line leaves it on a 390 phone. The transport yields instead.
  static const markedNameMinWidth = 52.0;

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
    final read = link == null ? null : _protectionOf(protocol, link);
    final isTlsProxy = read?.isTlsProxy ?? false;
    final security = read?.security;
    final displayedTransport = switch ((link, transport)) {
      (String(), 'splithttp') => 'xhttp',
      (String(), 'raw') => 'tcp',
      _ => transport,
    };
    final isUnencrypted =
        read?.isUnencrypted ??
        (protocol == ServerProtocol.socks || protocol == ServerProtocol.http);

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
          if (security != null) TextSpan(text: ' $security'),
          if (displayedTransport != null)
            TextSpan(
              text: ' $displayedTransport',
              style: TextStyle(color: colors.mutedFg),
            ),
        ],
      ),
    );
    final gap = tokens.metrics.spacingXs;
    final mark =
        isUnencrypted
            ? UnencryptedMark(compact: compact)
            : marksUnverifiedTls && (read?.skipsCertificateCheck ?? false)
            ? const TlsUnverifiedMark()
            : null;
    final badge =
        mark == null
            ? line
            : Row(
              mainAxisSize: MainAxisSize.min,
              spacing: gap,
              children: [Flexible(child: line), mark],
            );
    final name = leading;
    if (name == null) return badge;
    final reserved =
        marksUnverifiedTls ? markedNameMinWidth * tokens.metrics.scale : 0.0;
    return LayoutBuilder(
      builder:
          (context, constraints) => Row(
            spacing: gap,
            children: [
              Flexible(child: name),
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: (constraints.maxWidth - gap - reserved).clamp(
                    0.0,
                    double.infinity,
                  ),
                ),
                child: badge,
              ),
            ],
          ),
    );
  }
}

/// K8's mark of a server that sends traffic in the clear: its word in
/// `warning-fg` after `warning` in `warning-mark`. [compact] draws the glyph
/// alone, with the word as its tooltip.
class UnencryptedMark extends StatelessWidget {
  const UnencryptedMark({this.compact = false, super.key});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colors = context.tokens.colors;
    return _ServerMark(
      word: context.t.serverSelection.unencrypted,
      glyphColor: colors.warningMark,
      wordColor: colors.warningFg,
      compact: compact,
    );
  }
}

/// K8's mark of a server whose link turns the certificate check off, quiet in
/// `muted-fg`: many honest servers have a certificate of their own making.
class TlsUnverifiedMark extends StatelessWidget {
  const TlsUnverifiedMark({super.key});

  @override
  Widget build(BuildContext context) {
    final muted = context.tokens.colors.mutedFg;
    return _ServerMark(
      word: context.t.serverSelection.tlsUnverified,
      glyphColor: muted,
      wordColor: muted,
    );
  }
}

/// `warning` 12 and, 4 after it, the word in `body-s`. It does not shrink.
class _ServerMark extends StatelessWidget {
  const _ServerMark({
    required this.word,
    required this.glyphColor,
    required this.wordColor,
    this.compact = false,
  });

  final String word;
  final Color glyphColor;
  final Color wordColor;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final glyph = GlyphSlot(
      icon: tokens.icons.warning,
      size: 12,
      color: glyphColor,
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
          style: tokens.typography.bodyS.copyWith(color: wordColor),
        ),
      ],
    );
  }
}

/// What a link says about its TLS layer, kept per protocol and link: a row
/// builds again whenever its list does, and reading the link walks its query.
class _LinkRead {
  const _LinkRead({
    required this.isTlsProxy,
    required this.security,
    required this.isUnencrypted,
    required this.skipsCertificateCheck,
  });

  final bool isTlsProxy;
  final String? security;
  final bool isUnencrypted;
  final bool skipsCertificateCheck;
}

/// Readings of links on screen. A link carries the server's credentials, so
/// a subscription that was deleted does not leave every link it ever drew
/// in the process: only the newest readings stay.
const _linkReadLimit = 128;

final _linkReads = <(ServerProtocol, String), _LinkRead>{};

@visibleForTesting
int get protocolLinkReadCount => _linkReads.length;

@visibleForTesting
void clearProtocolLinkReads() => _linkReads.clear();

_LinkRead _protectionOf(ServerProtocol protocol, String rawLink) {
  final key = (protocol, rawLink);
  final cached = _linkReads.remove(key);
  if (cached != null) {
    _linkReads[key] = cached;
    return cached;
  }
  final protection = proxyLinkProtection(protocol, rawLink);
  final read = _LinkRead(
    isTlsProxy: protocol == ServerProtocol.http && !protection.isUnencrypted,
    security: protection.security,
    isUnencrypted: protection.isUnencrypted,
    skipsCertificateCheck: skipsCertificateCheck(protocol, rawLink),
  );
  _linkReads[key] = read;
  while (_linkReads.length > _linkReadLimit) {
    _linkReads.remove(_linkReads.keys.first);
  }
  return read;
}
