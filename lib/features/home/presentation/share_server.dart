// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/server_display_name.dart';
import '../../../core/layout/shell_mode.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/badges/protocol_line.dart';
import '../../../core/ui/glitch_button.dart';
import '../../../core/ui/glitch_container_route.dart';
import '../../../core/ui/glitch_qr_code.dart';
import '../../../core/ui/glitch_settings_group.dart';
import '../../../core/ui/text_sharer.dart';
import '../../../data/db/app_database.dart';
import '../../../data/sources/link_label.dart';
import '../../../data/sources/link_parser.dart' show isRawWireguardConfig;
import '../../../i18n/translations.g.dart';

/// Opens K29 in a container of its own, without ←: a drawer on the desktop, a
/// sheet on the phone. The picker shows the same body in its own container.
Future<void> showShareServer(BuildContext context, SavedServer server) =>
    showGlitchPanel<void>(
      context,
      mode: context.shellMode,
      builder:
          (_) => GlitchPanelContent(
            title: context.t.serverSelection.share,
            focusesField: false,
            body: ShareServerBody(server: server),
          ),
    );

/// The link a server is shared as: the server's own link relabelled with its
/// name, or the file whole for one added from a WireGuard or AmneziaWG file,
/// which is stored as that file, lines and all, and has no name to carry.
String sharedLinkOf(SavedServer server) =>
    isRawWireguardConfig(server.rawLink)
        ? server.rawLink
        : relabelLink(
          server.rawLink,
          server.name,
          countryCode: server.countryCode,
        );

/// K29: the QR code of a server of the user's own, centred, and under it one
/// F19 block — the server by name and protocol, and its link in full with copy
/// and the system's share sheet. The link holds the server's key: it is drawn
/// here and leaves the device only by these two buttons, and is never logged.
class ShareServerBody extends ConsumerWidget {
  const ShareServerBody({required this.server, super.key});

  final SavedServer server;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final translations = context.t;
    final link = sharedLinkOf(server);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: tokens.metrics.spacingLg,
      children: [
        Center(child: GlitchQrCode(data: link)),
        ShareServerRows(
          server: server,
          linkActions: [
            GlitchButton.icon(
              icon: tokens.icons.copy,
              semanticLabel: translations.accessibility.copy,
              confirmsCopy: true,
              onPressed: () => Clipboard.setData(ClipboardData(text: link)),
            ),
            GlitchButton.icon(
              icon: tokens.icons.share,
              semanticLabel: translations.accessibility.share,
              onPressed: () => ref.read(textSharerProvider)(link),
            ),
          ],
        ),
      ],
    );
  }
}

/// The F19 block of a shared server: the server by name and protocol, and its
/// link in full, with [linkActions] at the end of the link's label line.
class ShareServerRows extends StatelessWidget {
  const ShareServerRows({
    required this.server,
    this.linkActions = const [],
    super.key,
  });

  final SavedServer server;
  final List<Widget> linkActions;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final translations = context.t;
    final isConfig = isRawWireguardConfig(server.rawLink);

    return GlitchSettingsGroup(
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
          actions: linkActions,
          child: Text(
            sharedLinkOf(server),
            style: tokens.typography.codeS.copyWith(color: tokens.colors.fg),
          ),
        ),
      ],
    );
  }
}
