// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../../../../core/layout/tv_layout.dart';
import '../../../../core/theme/glitch_tokens.dart';
import '../../../../core/ui/badges/protocol_line.dart';
import '../../../../core/ui/glitch_qr_code.dart';
import '../../../../core/ui/glitch_settings_group.dart';
import '../../../../core/ui/tv_screen.dart';
import '../../../../data/db/app_database.dart';
import '../../../../data/server_display_name.dart';
import '../../../../data/sources/link_parser.dart' show isRawWireguardConfig;
import '../../../../data/sources/server_share_link.dart';
import '../../../../i18n/translations.g.dart';
import '../share_server.dart';

/// TV58: a server of the user's own, as a code for a phone's camera and its
/// link whole beside it, on a screen under Home. A TV has nowhere to put Copy
/// or the system's share sheet, so nothing here is chosen: the ring is on the
/// way back.
Future<void> pushTvShareServer(BuildContext context, SavedServer server) =>
    pushTvScreen<void>(context, (_) => TvShareServer(server: server));

/// The code a phone's camera opens into Add configuration, or null where there
/// is none to draw: the link is not one server's, or it is longer than any code.
String? tvShareCodeOf(SavedServer server) {
  final String code;
  try {
    code = serverShareLink(sharedLinkOf(server));
  } on ArgumentError {
    return null;
  }
  return GlitchQrCode.fits(code) ? code : null;
}

class TvShareServer extends StatelessWidget {
  const TvShareServer({required this.server, super.key});

  final SavedServer server;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final translations = context.t;
    final scale = tokens.metrics.scale;
    final code = tvShareCodeOf(server);
    final isConfig = isRawWireguardConfig(server.rawLink);

    return TvScreen(
      backLabel: translations.navigation.home,
      title: translations.serverSelection.share,
      main: false,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: TvLayout.gutter * scale,
        children: [
          // Held without a code too, so the link stands where it does with one.
          SizedBox(
            width: TvLayout.leadWidth * scale,
            child:
                code == null ? null : Center(child: GlitchQrCode(data: code)),
          ),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: tokens.metrics.spacingSm,
                children: [
                  GlitchSettingsGroup(
                    children: [
                      GlitchSettingsValueRow(
                        label: translations.serverSelection.shareRows.server,
                        child: Row(
                          spacing: tokens.metrics.spacingXs,
                          children: [
                            Flexible(
                              child: Text(
                                serverDisplayName(server),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: tokens.typography.bodyS.copyWith(
                                  color: tokens.colors.fg,
                                ),
                              ),
                            ),
                            ProtocolLine(
                              protocol: server.protocol,
                              rawLink: server.rawLink,
                              transport: server.transport,
                            ),
                          ],
                        ),
                      ),
                      GlitchSettingsValueRow(
                        label:
                            isConfig
                                ? translations.serverSelection.shareRows.config
                                : translations.serverSelection.shareRows.link,
                        child: Text(
                          sharedLinkOf(server),
                          style: tokens.typography.codeS.copyWith(
                            color: tokens.colors.fg,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (code != null)
                    Text(
                      translations.deviceLink.scanWithCamera,
                      style: tokens.typography.bodyS.copyWith(
                        color: tokens.colors.mutedFg,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
