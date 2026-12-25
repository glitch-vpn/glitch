// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../../i18n/translations.g.dart';
import '../layout/shell_mode.dart';
import '../layout/tv_layout.dart';
import '../theme/glitch_tokens.dart';
import '../utils/open_url.dart';
import 'glitch_button.dart';
import 'glitch_container_route.dart';
import 'glitch_dialog.dart';
import 'glitch_qr_code.dart';
import 'link_address.dart';
import 'own_route.dart';
import 'tv_screen.dart';

/// K48's warning before a link a provider wrote opens: not the app's link, open
/// it at your own risk. [address] is one `isOpenableNoticeAddress` accepted.
///
/// A phone, tablet or desktop asks in F13's dialog and, on Open, hands the
/// address to the system browser through [open]. A television has no browser
/// to count on, so it shows the address as a QR code for a phone and opens
/// nothing: Close, or Back, returns to the page the link stands on, which
/// [televisionBackLabel] names; null is the notification centre.
Future<void> showLinkWarning(
  BuildContext context,
  String address, {
  Future<void> Function(String address) open = openExternalUrl,
  String? televisionBackLabel,
}) async {
  final link = LinkAddress.of(address);
  final mode = context.shellMode;

  if (mode.isTelevision) {
    await pushTvScreen<void>(
      context,
      (_) => TvLinkWarning(
        link: link,
        backLabel: televisionBackLabel ?? context.t.notificationCentre.title,
      ),
    );
    return;
  }

  final translations = context.t;
  final confirmed = await showGlitchDialog(
    context,
    title: translations.linkWarning.title,
    body: translations.linkWarning.line,
    icon: context.tokens.icons.externalLink,
    cancel: translations.common.cancel,
    verb: translations.linkWarning.open,
    tone: GlitchDialogTone.news,
    content: LinkAddressScope(link: link),
    mode: mode,
  );
  if (confirmed) await open(address);
}

/// K48's television screen for a link: the band of K32 with the title as a
/// question, the address's QR code with K34's line under it in the lead column,
/// and in the main column the warning's line, the address and Close. The focus
/// opens on Close; an address that scrolls is a stop above it.
class TvLinkWarning extends StatelessWidget {
  const TvLinkWarning({required this.link, required this.backLabel, super.key});

  final LinkAddress link;

  /// The page Back returns to.
  final String backLabel;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final translations = context.t;
    final scale = metrics.scale;

    return TvScreen(
      backLabel: backLabel,
      title: translations.linkWarning.title,
      main: false,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: TvLayout.gutter * scale,
        children: [
          SizedBox(
            width: TvLayout.leadWidth * scale,
            child: Column(
              spacing: metrics.spacingXs,
              children: [
                GlitchQrCode(
                  data: link.address,
                  side: GlitchQrCode.televisionSide,
                ),
                Text(
                  translations.common.scanWithPhone,
                  textAlign: TextAlign.center,
                  style: tokens.typography.body.copyWith(
                    color: tokens.colors.strongMuted,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: metrics.spacingMd,
              children: [
                Text(
                  translations.linkWarning.line,
                  style: tokens.typography.title.copyWith(
                    color: tokens.colors.fg,
                  ),
                ),
                LinkAddressScope(link: link, remote: true),
                GlitchButton.secondary(
                  label: translations.common.close,
                  autofocus: true,
                  onPressed: () => closeOwnRoute(context),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
