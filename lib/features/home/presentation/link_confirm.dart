// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../../../core/l10n/failure_text.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/badges/protocol_line.dart';
import '../../../core/ui/glitch_field.dart';
import '../../../core/ui/glitch_settings_group.dart';
import '../../../core/utils/secret_clipboard.dart';
import '../../../data/sources/incoming_link.dart';
import '../../../data/sources/parsed_server.dart';
import '../../../i18n/translations.g.dart';
import '../application/add_config_flow.dart';
import 'address_rows.dart';

/// AM10, AS8 and AM16, AS14: what a link from outside would add, described
/// from what it carries and never as the link, which a base64 payload makes
/// unreadable and a key makes secret. The add stepper's Add action stores it;
/// nothing is stored or fetched before.
///
/// On TV (TV85, TV86, TV152–TV156), [showAddressControls] leaves the address
/// masked with no show or copy when false, [showFingerprint] leaves out the
/// TLS fingerprint when false, [serverBlock] gives one server a reading stop,
/// and [serverList] gives each server in a batch its own stop.
class LinkConfirmBody extends StatelessWidget {
  const LinkConfirmBody({
    required this.flow,
    this.showAddressControls = true,
    this.showFingerprint = true,
    this.serverBlock,
    this.serverList,
    super.key,
  });

  final AddConfigFlow flow;
  final bool showAddressControls;
  final bool showFingerprint;

  /// Draws the Server section's [title] and its [rows]; the plain section
  /// without it.
  final Widget Function(String title, List<Widget> rows)? serverBlock;

  /// Draws the batch's count and servers. Without it only the count is shown.
  final Widget Function(String title, List<ParsedServer> servers)? serverList;

  @override
  Widget build(BuildContext context) => switch (flow.confirming) {
    final IncomingSubscription subscription => _SubscriptionConfirm(
      subscription: subscription,
      showControls: showAddressControls,
    ),
    final IncomingServer server => _ServerConfirm(
      flow: flow,
      link: server,
      showFingerprint: showFingerprint,
      serverBlock: serverBlock,
    ),
    final IncomingConfigs configs => _serverList(context, configs),
    null => const SizedBox.shrink(),
  };

  Widget _serverList(BuildContext context, IncomingConfigs configs) {
    final title = context.t.serverSelection.serverCount(n: configs.serverCount);
    return serverList?.call(title, configs.servers) ??
        Text(title, style: context.tokens.typography.body);
  }
}

class _SubscriptionConfirm extends StatefulWidget {
  const _SubscriptionConfirm({
    required this.subscription,
    required this.showControls,
  });

  final IncomingSubscription subscription;
  final bool showControls;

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
        if (widget.showControls)
          SubscriptionAddressRow(
            label: context.t.subscriptionDetails.section.subscription,
            maskedText: subscription.maskedAddress,
            revealedText: _revealed ? subscription.url : null,
            onToggle: () => setState(() => _revealed = !_revealed),
            onCopy: () => copySecret(subscription.url),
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

/// The Server section's rows for one config: its name and protocol, then the
/// address and what the link sets. [name] is drawn in place of the name the
/// config carries, which an edit keeps as the user's own.
List<Widget> serverConfirmRows(
  BuildContext context,
  IncomingServer link, {
  String? name,
}) {
  final tokens = context.tokens;
  final translations = context.t;
  final labels = translations.linkConfirm;
  final details = link.details;
  final settings = [
    (translations.subscriptionDetails.row.address, details.address),
    if (details.serverName case final serverName?) (labels.row.sni, serverName),
    if (details.path case final path?) (labels.row.path, path),
  ];

  return [
    GlitchSettingsValueRow(
      label: labels.row.name,
      child: ProtocolLine.withLeading(
        protocol: link.server.protocol,
        rawLink: link.server.rawLink,
        transport: details.transport,
        marksUnverifiedTls: true,
        leading: Text(
          name ?? details.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: tokens.typography.bodyS.copyWith(color: tokens.colors.fg),
        ),
      ),
    ),
    for (final (label, value) in settings)
      GlitchSettingsValueRow(
        label: label,
        child: AddressValueText(text: value),
      ),
  ];
}

class _ServerConfirm extends StatelessWidget {
  const _ServerConfirm({
    required this.flow,
    required this.link,
    required this.showFingerprint,
    required this.serverBlock,
  });

  final AddConfigFlow flow;
  final IncomingServer link;
  final bool showFingerprint;
  final Widget Function(String title, List<Widget> rows)? serverBlock;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final translations = context.t;
    final labels = translations.linkConfirm;
    final details = link.details;

    final rows = serverConfirmRows(context, link);

    final server =
        serverBlock?.call(labels.section.server, rows) ??
        DetailsSection(title: labels.section.server, rows: rows);
    if (!showFingerprint || !details.setsFingerprint) return server;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: tokens.metrics.spacingLg,
      children: [
        server,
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
