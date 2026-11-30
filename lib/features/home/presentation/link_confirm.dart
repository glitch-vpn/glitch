// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/l10n/failure_text.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/badges/protocol_line.dart';
import '../../../core/ui/glitch_field.dart';
import '../../../core/ui/glitch_section.dart';
import '../../../core/ui/remote_controls.dart';
import '../../../core/ui/glitch_settings_group.dart';
import '../../../data/sources/incoming_link.dart';
import '../../../i18n/translations.g.dart';
import '../application/add_config_flow.dart';
import 'address_rows.dart';

/// AM10, AS8 and AM16, AS14: what a link from outside would add, described
/// from what it carries and never as the link, which a base64 payload makes
/// unreadable and a key makes secret. The add stepper's Add action stores it;
/// nothing is stored or fetched before.
///
/// Given a [remote], the body is the television's (TV85, TV86): the address of
/// a subscription stays masked, with no show or copy, and a server is its
/// Server block alone, one stop to read, with no TLS fingerprint, which is a
/// general setting there.
class LinkConfirmBody extends StatelessWidget {
  const LinkConfirmBody({required this.flow, this.remote, super.key});

  final AddConfigFlow flow;
  final RemoteControls? remote;

  @override
  Widget build(BuildContext context) => switch (flow.confirming) {
    final IncomingSubscription subscription => _SubscriptionConfirm(
      subscription: subscription,
      remote: remote,
    ),
    final IncomingServer server => _ServerConfirm(
      flow: flow,
      link: server,
      remote: remote,
    ),
    null => const SizedBox.shrink(),
  };
}

class _SubscriptionConfirm extends StatefulWidget {
  const _SubscriptionConfirm({required this.subscription, this.remote});

  final IncomingSubscription subscription;
  final RemoteControls? remote;

  @override
  State<_SubscriptionConfirm> createState() => _SubscriptionConfirmState();
}

class _SubscriptionConfirmState extends State<_SubscriptionConfirm> {
  bool _revealed = false;

  @override
  Widget build(BuildContext context) {
    final subscription = widget.subscription;

    final warning = subscription.warning;

    return ToneAddressGroup(
      tone: warning != null ? GlitchFieldTone.warning : GlitchFieldTone.none,
      message: warning?.localized(context.t),
      rows: [
        if (widget.remote == null)
          SubscriptionAddressRow(
            label: context.t.subscriptionDetails.section.subscription,
            maskedText: subscription.maskedAddress,
            revealedText: _revealed ? subscription.url : null,
            onToggle: () => setState(() => _revealed = !_revealed),
            onCopy:
                () => Clipboard.setData(ClipboardData(text: subscription.url)),
          )
        else
          GlitchSettingsValueRow(
            label: context.t.subscriptionDetails.section.subscription,
            child: AddressValueText(
              text: subscription.maskedAddress,
              oneLine: true,
            ),
          ),
      ],
    );
  }
}

class _ServerConfirm extends StatelessWidget {
  const _ServerConfirm({required this.flow, required this.link, this.remote});

  final AddConfigFlow flow;
  final IncomingServer link;
  final RemoteControls? remote;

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

    final rows = [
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
                rawLink: link.server.rawLink,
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
    ];

    if (remote case final remote?) {
      return GlitchSection(
        title: labels.section.server,
        children: [
          remote.stop(
            label: labels.section.server,
            radius: tokens.metrics.roundCard,
            enabled: true,
            builder:
                (focused) => GlitchSettingsGroup.unclipped(
                  fill: focused ? tokens.colors.surface2 : null,
                  children: rows,
                ),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: tokens.metrics.spacingLg,
      children: [
        DetailsSection(title: labels.section.server, rows: rows),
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
