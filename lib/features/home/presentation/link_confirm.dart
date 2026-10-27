// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/badges/protocol_line.dart';
import '../../../core/ui/glitch_settings_group.dart';
import '../../../data/sources/incoming_link.dart';
import '../../../i18n/translations.g.dart';
import '../application/add_config_flow.dart';
import 'address_rows.dart';

/// AM10, AS8 and AM16, AS14: what a link from outside would add, described
/// from what it carries and never as the link, which a base64 payload makes
/// unreadable and a key makes secret. The add stepper's Add action stores it;
/// nothing is stored or fetched before.
class LinkConfirmBody extends StatelessWidget {
  const LinkConfirmBody({required this.flow, super.key});

  final AddConfigFlow flow;

  @override
  Widget build(BuildContext context) => switch (flow.confirming) {
    final IncomingSubscription subscription => _SubscriptionConfirm(
      subscription: subscription,
    ),
    final IncomingServer server => _ServerConfirm(flow: flow, link: server),
    null => const SizedBox.shrink(),
  };
}

class _SubscriptionConfirm extends StatefulWidget {
  const _SubscriptionConfirm({required this.subscription});

  final IncomingSubscription subscription;

  @override
  State<_SubscriptionConfirm> createState() => _SubscriptionConfirmState();
}

class _SubscriptionConfirmState extends State<_SubscriptionConfirm> {
  bool _revealed = false;

  @override
  Widget build(BuildContext context) {
    final subscription = widget.subscription;
    final tokens = context.tokens;
    final yellow = tokens.colors.accentYellow;

    final block = GlitchSettingsGroup(
      ring: subscription.insecure ? yellow : null,
      children: [
        SubscriptionAddressRow(
          label: context.t.subscriptionDetails.section.subscription,
          maskedText: subscription.maskedAddress,
          revealedText: _revealed ? subscription.url : null,
          onToggle: () => setState(() => _revealed = !_revealed),
          onCopy:
              () => Clipboard.setData(ClipboardData(text: subscription.url)),
        ),
      ],
    );
    if (!subscription.insecure) return block;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: tokens.metrics.spacing2xs,
      children: [
        block,
        Text(
          context.t.addConfig.insecureLink,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: tokens.typography.bodyS.copyWith(color: yellow),
        ),
      ],
    );
  }
}

class _ServerConfirm extends StatelessWidget {
  const _ServerConfirm({required this.flow, required this.link});

  final AddConfigFlow flow;
  final IncomingServer link;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final translations = context.t;
    final labels = translations.linkConfirm;
    final details = link.details;

    final settings = [
      (translations.subscriptionDetails.row.address, details.address),
      if (details.security case final security?)
        (labels.row.security, security),
      if (details.serverName case final serverName?)
        (labels.row.sni, serverName),
      if (details.path case final path?) (labels.row.path, path),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: tokens.metrics.spacingLg,
      children: [
        DetailsSection(
          title: labels.section.server,
          rows: [
            GlitchSettingsValueRow(
              label: labels.row.name,
              child: Row(
                spacing: tokens.metrics.spacingXs,
                children: [
                  Flexible(
                    flex: 2,
                    child: Text(
                      details.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: tokens.typography.bodyS.copyWith(
                        color: tokens.colors.fg,
                      ),
                    ),
                  ),
                  Flexible(
                    child: ProtocolLine(
                      protocol: link.server.protocol,
                      transport: details.transport,
                    ),
                  ),
                ],
              ),
            ),
            for (final (label, value) in settings)
              GlitchSettingsValueRow(
                label: label,
                child: AddressValueText(text: value),
              ),
          ],
        ),
        if (details.setsFingerprint)
          DetailsSection(
            title: translations.subscriptionDetails.section.connection,
            rows: [
              TlsFingerprintRow(
                value: flow.fingerprintChoice,
                names: flow.fingerprintChoices,
                alsoOffered: details.fingerprint,
                onChanged: flow.chooseFingerprint,
              ),
            ],
          ),
      ],
    );
  }
}

/// The servers a link from outside carried, one row each by name, protocol line
/// and host, under the field that says how many. Only the ones in view are
/// built; none of their keys is among what is drawn.
class HeldServersList extends StatelessWidget {
  const HeldServersList({required this.servers, super.key});

  static const _rowHeight = 56.0;
  static const _rowsBeforeScrolling = 6;

  final List<IncomingServerEntry> servers;

  @override
  Widget build(BuildContext context) {
    final metrics = context.tokens.metrics;
    final extent = _rowHeight * metrics.scale + metrics.spacingXs;

    return SizedBox(
      height: min(servers.length, _rowsBeforeScrolling) * extent,
      child: ListView.builder(
        primary: false,
        itemExtent: extent,
        itemCount: servers.length,
        itemBuilder:
            (context, index) => Padding(
              padding: EdgeInsets.only(bottom: metrics.spacingXs),
              child: _HeldServerRow(entry: servers[index]),
            ),
      ),
    );
  }
}

class _HeldServerRow extends StatelessWidget {
  const _HeldServerRow({required this.entry});

  final IncomingServerEntry entry;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(metrics.roundCard),
        border: Border.all(color: colors.border, width: metrics.scale),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: metrics.spacingSm,
          vertical: metrics.spacingXs,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              entry.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: tokens.typography.label.copyWith(color: colors.fg),
            ),
            Row(
              spacing: metrics.spacingXs,
              children: [
                Flexible(
                  child: ProtocolLine(
                    protocol: entry.protocol,
                    transport: entry.transport,
                  ),
                ),
                Expanded(
                  child: Text(
                    entry.address,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: tokens.typography.codeS.copyWith(
                      color: colors.mutedFg,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
