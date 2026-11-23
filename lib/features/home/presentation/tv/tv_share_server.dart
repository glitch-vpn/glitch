// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../../../../core/layout/tv_layout.dart';
import '../../../../core/theme/glitch_tokens.dart';
import '../../../../core/ui/glitch_qr_code.dart';
import '../../../../core/ui/tv_focus.dart';
import '../../../../core/ui/tv_screen.dart';
import '../../../../core/ui/tv_settings_rows.dart';
import '../../../../data/db/app_database.dart';
import '../../../../data/sources/server_share_link.dart';
import '../../../../i18n/translations.g.dart';
import '../share_server.dart';

/// TV58: a server of the user's own, as a code for a phone's camera and its
/// link whole beside it, on a screen under Home. A TV has nowhere to put Copy
/// or the system's share sheet, so nothing here is chosen: the ring is on the
/// way back. A link longer than the screen (an AmneziaWG file) makes the block
/// a reading stop, as TV41 and TV64 are: the ring goes round it and ↓ and ↑
/// scroll it.
Future<void> pushTvShareServer(BuildContext context, SavedServer server) =>
    pushTvScreen<void>(context, (_) => TvShareServer(server: server));

/// The code a phone's camera opens into Add configuration, or null where there
/// is none to draw: the link is not one server's, or it is longer than any code.
String? tvShareCodeOf(SavedServer server) {
  final link = sharedLinkOf(server);
  if (!isOneServerLink(link)) return null;
  final code = serverShareLink(link);

  return GlitchQrCode.fits(code) ? code : null;
}

class TvShareServer extends StatefulWidget {
  const TvShareServer({required this.server, super.key});

  final SavedServer server;

  @override
  State<TvShareServer> createState() => _TvShareServerState();
}

class _TvShareServerState extends State<TvShareServer> {
  final _scroll = ScrollController();
  final _block = FocusNode(
    canRequestFocus: false,
    debugLabel: 'tv share server block',
  );
  var _overflows = false;

  @override
  void initState() {
    super.initState();
    // Registered before the screen's own, which lands the focus on its first
    // stop: the block takes its node before that runs.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) return;
      final overflows = _scroll.position.maxScrollExtent > 0;
      _block.canRequestFocus = overflows;
      if (overflows) setState(() => _overflows = true);
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    _block.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final translations = context.t;
    final scale = tokens.metrics.scale;
    final code = tvShareCodeOf(widget.server);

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
                code == null
                    ? null
                    : Align(
                      alignment: Alignment.topCenter,
                      child: GlitchQrCode(data: code),
                    ),
          ),
          Expanded(
            child: TvFocusBox(
              focusNode: _block,
              enabled: _overflows,
              radius: tokens.metrics.roundCard,
              label: translations.serverSelection.share,
              onKeyEvent: (event) => tvScrollOnArrows(context, _scroll, event),
              builder:
                  (context, focused) => SingleChildScrollView(
                    controller: _scroll,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: tokens.metrics.spacingSm,
                      children: [
                        ShareServerRows(server: widget.server),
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
          ),
        ],
      ),
    );
  }
}
