// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/l10n/failure_text.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/badges/protocol_line.dart';
import '../../../core/ui/connection_status.dart';
import '../../../core/ui/glitch_button.dart';
import '../../../core/ui/glyph_slot.dart';
import '../../../data/live_session.dart';
import '../../../data/sources/parsed_server.dart';
import '../../../data/vpn/vpn_service.dart';
import '../../../i18n/translations.g.dart';

/// What a live session has to report; the counters are null until its first report.
class SessionDetails {
  const SessionDetails({
    required this.duration,
    required this.downloaded,
    required this.uploaded,
    required this.ipv4,
    required this.ipv6,
    this.protocol,
    this.rawLink,
    this.transport,
  });

  final String? duration;
  final ServerProtocol? protocol;
  final String? rawLink;
  final String? transport;
  final String? downloaded;
  final String? uploaded;
  final ExternalAddress ipv4;
  final ExternalAddress ipv6;
}

/// K5's connection details, the advanced home's right column: where the tunnel
/// is, how long, over what, how much, and the exit addresses with a copy mark.
/// Without a session the title says what the status line under Connect says
/// and every value is «-».
class AdvancedDetails extends StatelessWidget {
  const AdvancedDetails({
    required this.phase,
    required this.title,
    this.reconnecting = false,
    this.session,
    this.killSwitchHolds = false,
    super.key,
  });

  static const cellMinWidth = 152.0;
  static const dotSize = 8.0;
  static const dotOpacity = 0.8;
  static const trafficGlyphSize = 12.0;

  /// The connection's phase, which colours the dot as the status line's word.
  final ConnectionPhase phase;

  /// The node the tunnel is on with a session, else the status line's words.
  final String title;

  /// The link is lost under a running session (K9): the dot is yellow and the
  /// session's values, the last the session knew, are `muted-fg`.
  final bool reconnecting;
  final SessionDetails? session;
  final bool killSwitchHolds;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;
    final translations = context.t;
    final labels = translations.connectionInfo;
    final session = this.session;
    final connected = session != null;

    final dash = _Value.text('-', muted: true);
    _Value valueOf(String? text) =>
        text == null ? dash : _Value.text(text, muted: reconnecting);

    final cells = [
      _Cell(label: labels.duration, value: valueOf(session?.duration)),
      _Cell(
        label: labels.protocol,
        value: switch (session?.protocol) {
          final ServerProtocol protocol => _Value.protocol(
            protocol,
            session!.rawLink,
            session.transport,
            muted: reconnecting,
          ),
          null => dash,
        },
      ),
      _Cell(
        label: labels.downloaded,
        value: valueOf(session?.downloaded),
        underGlyph: connected ? null : tokens.icons.download,
      ),
      _Cell(
        label: labels.uploaded,
        value: valueOf(session?.uploaded),
        underGlyph: connected ? null : tokens.icons.upload,
      ),
      _addressCell(context, labels.ipv4, session?.ipv4, muted: reconnecting),
      _addressCell(context, labels.ipv6, session?.ipv6, muted: reconnecting),
    ];

    final status = Row(
      mainAxisSize: killSwitchHolds ? MainAxisSize.min : MainAxisSize.max,
      spacing: metrics.spacingXs,
      children: [
        Opacity(
          opacity: dotOpacity,
          child: Container(
            width: dotSize * metrics.scale,
            height: dotSize * metrics.scale,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: switch (phase) {
                ConnectionPhase.connected when reconnecting =>
                  colors.accentYellow,
                ConnectionPhase.connected ||
                ConnectionPhase.switching => colors.accentGreen,
                ConnectionPhase.connecting ||
                ConnectionPhase.disconnecting => colors.accentYellow,
                ConnectionPhase.error => colors.danger,
                ConnectionPhase.disconnected => colors.divider,
              },
            ),
          ),
        ),
        Flexible(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: tokens.typography.title.copyWith(color: colors.strongMuted),
          ),
        ),
      ],
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: metrics.spacingLg,
      children: [
        if (killSwitchHolds)
          Wrap(
            spacing: metrics.spacingMd,
            runSpacing: metrics.spacing2xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [status, const KillSwitchStatusLine()],
          )
        else
          status,
        Table(
          defaultColumnWidth: const IntrinsicColumnWidth(),
          defaultVerticalAlignment: TableCellVerticalAlignment.top,
          children: [
            for (var row = 0; row < cells.length; row += 2)
              TableRow(
                children: [
                  for (final (column, cell)
                      in cells.sublist(row, row + 2).indexed)
                    Padding(
                      padding: EdgeInsets.only(
                        right: column == 0 ? metrics.spacingSm : 0,
                        bottom: row + 2 < cells.length ? metrics.spacingSm : 0,
                      ),
                      child: cell,
                    ),
                ],
              ),
          ],
        ),
      ],
    );
  }

  /// The core reports each family on its own, so an address that has not come
  /// says why in words, where the others say «-».
  _Cell _addressCell(
    BuildContext context,
    String label,
    ExternalAddress? address, {
    bool muted = false,
  }) => _Cell(
    label: label,
    copyLabel: context.t.accessibility.copy,
    copyText: switch (address) {
      ExternalAddressReported(:final value) => value,
      _ => null,
    },
    value: switch (address) {
      null => _Value.text('-', muted: true),
      ExternalAddressReported(:final value) => _Value.text(value, muted: muted),
      _ => _Value.note(address.localized(context.t)),
    },
  );
}

class _Cell extends StatelessWidget {
  const _Cell({
    required this.label,
    required this.value,
    this.copyLabel,
    this.copyText,
    this.underGlyph,
  });

  final String label;
  final _Value value;

  /// Where the label carries a copy mark.
  final String? copyLabel;
  final String? copyText;
  final IconData? underGlyph;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;

    return ConstrainedBox(
      constraints: BoxConstraints(
        minWidth: AdvancedDetails.cellMinWidth * metrics.scale,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: metrics.spacingXs,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: metrics.spacingXs,
            children: [
              Text(
                label,
                style: tokens.typography.labelS.copyWith(color: colors.mutedFg),
              ),
              if (copyLabel != null)
                GlitchButton.icon(
                  icon: tokens.icons.copy,
                  semanticLabel: copyLabel!,
                  confirmsCopy: true,
                  onPressed:
                      copyText == null
                          ? null
                          : () =>
                              Clipboard.setData(ClipboardData(text: copyText!)),
                ),
            ],
          ),
          value,
          if (underGlyph != null)
            GlyphSlot(
              icon: underGlyph!,
              size: AdvancedDetails.trafficGlyphSize,
              color: colors.mutedFg,
            ),
        ],
      ),
    );
  }
}

/// A value in the mono face, `fg` while there is one and `muted-fg` for a dash;
/// a protocol in its colour; a note in words.
class _Value extends StatelessWidget {
  const _Value.text(this.text, {this.muted = false})
    : protocol = null,
      rawLink = null,
      transport = null,
      note = false;

  const _Value.protocol(
    ServerProtocol this.protocol,
    this.rawLink,
    this.transport, {
    this.muted = false,
  }) : text = '',
       note = false;

  const _Value.note(this.text)
    : muted = true,
      protocol = null,
      rawLink = null,
      transport = null,
      note = true;

  final String text;
  final bool muted;
  final ServerProtocol? protocol;
  final String? rawLink;
  final String? transport;
  final bool note;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final color = muted ? colors.mutedFg : colors.fg;

    if (note) {
      return Text(
        text,
        maxLines: 1,
        style: tokens.typography.bodyS.copyWith(color: color),
      );
    }
    if (protocol case final protocol?) {
      return ProtocolLine(
        protocol: protocol,
        rawLink: rawLink,
        transport: transport,
        muted: muted,
        style: tokens.typography.code,
      );
    }
    return Text(
      text,
      maxLines: 1,
      style: tokens.typography.code.copyWith(color: color),
    );
  }
}
