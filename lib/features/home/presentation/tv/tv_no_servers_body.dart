// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/format/notice_markup.dart';
import '../../../../core/theme/glitch_tokens.dart';
import '../../../../core/ui/cause_notice.dart';
import '../../../../core/ui/glitch_button.dart';
import '../../../../core/ui/measure_line_width.dart';
import '../../../../core/ui/tv_focus.dart';
import '../../../../i18n/translations.g.dart';
import '../../application/no_servers_step.dart';
import '../no_servers_notice.dart';
import '../provider_words_card.dart';
import 'tv_focus_hub.dart';

/// The body of a subscription with no servers on the television's Home (TV191 to
/// TV193): why, what the provider said, and Delete and Update side by side.
/// While the servers are on their way Delete leaves, and the room of what stood
/// under the title is kept, so nothing moves.
///
/// Nothing here scrolls, since the D-pad stops only on the buttons: the
/// provider's words give way, and the support address and the buttons stay.
class TvNoServersBody extends ConsumerWidget {
  const TvNoServersBody({
    required this.providerId,
    required this.hub,
    required this.onKeyEvent,
    required this.onUpdate,
    required this.onDelete,
    super.key,
  });

  static const updateSpot = TvSpot(TvZone.fetchServers);
  static const deleteSpot = TvSpot(TvZone.deleteSubscription);

  /// `cards/K3-empty-state.jsx` `WaitingState`: the text's measure and the least
  /// the two buttons take.
  static const _width = 340.0;
  static const _updateWidth = 120.0;
  static const _deleteWidth = 88.0;

  /// Longer words than this take the pane's whole width: in [_width] they would
  /// leave the buttons no room.
  static const _narrowWordsLength = 160;

  final int providerId;

  final TvFocusHub hub;
  final KeyEventResult Function(TvSpot spot, KeyEvent event) onKeyEvent;
  final VoidCallback onUpdate;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;
    final t = context.t;
    final status = watchEmptySubscription(ref, providerId);
    if (status == null) return const SizedBox.shrink();

    final fetching = status.fetching;
    final noServers = status.noServers;
    final words = status.why(t);
    final providerText = switch (noServers?.providerText) {
      final text? => noticeWithoutBreaks(plainNoticeText(text)),
      null => null,
    };
    final supportAddress =
        noServers == null
            ? null
            : supportAddressFor(noServers.reason, status.subscription);

    Widget heldWhileFetching(Widget child) => Visibility(
      visible: !fetching,
      maintainSize: true,
      maintainAnimation: true,
      maintainState: true,
      child: child,
    );

    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth:
              (providerText?.length ?? 0) > _narrowWordsLength
                  ? double.infinity
                  : _width * metrics.scale,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: metrics.spacingMd,
          children: [
            Flexible(
              child: CauseAnnouncement(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  spacing: metrics.spacingSm,
                  children: [
                    CauseTitle(status.words(t).title, centred: true),
                    if (words.detail case final detail?)
                      heldWhileFetching(
                        Text(
                          detail,
                          textAlign: TextAlign.center,
                          style: tokens.typography.body.copyWith(
                            color: colors.strongMuted,
                          ),
                        ),
                      ),
                    if (providerText != null || supportAddress != null)
                      Flexible(
                        child: heldWhileFetching(
                          ProviderWordsCard(
                            // No link: the D-pad has no way to one here.
                            words:
                                providerText == null
                                    ? null
                                    : _WordsInRoom(providerText),
                            fill: colors.surface,
                            supportAddress: supportAddress,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: metrics.spacingSm,
              children: [
                if (!fetching)
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      minWidth: _deleteWidth * metrics.scale,
                    ),
                    child: TvKeyRelay(
                      onKeyEvent: (event) => onKeyEvent(deleteSpot, event),
                      child: GlitchButton.secondary(
                        label: t.home.delete,
                        focusNode: hub.node(deleteSpot),
                        onPressed: onDelete,
                      ),
                    ),
                  ),
                ConstrainedBox(
                  key: const ValueKey('update'),
                  constraints: BoxConstraints(
                    minWidth: _updateWidth * metrics.scale,
                  ),
                  child: CauseButton(
                    CauseAction(
                      label: t.serverSelection.update,
                      onPressed: onUpdate,
                      loading: fetching,
                    ),
                    focusNode: hub.node(updateSpot),
                    onKeyEvent: (event) => onKeyEvent(updateSpot, event),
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

/// [text] in as many whole lines as its height takes, ending in an ellipsis
/// where that is not all of it.
class _WordsInRoom extends StatelessWidget {
  const _WordsInRoom(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final style = tokens.typography.body;
    final lineHeight = lineHeightOf(context, style);

    return LayoutBuilder(
      builder:
          (context, constraints) => Text(
            text,
            maxLines: math.max(1, (constraints.maxHeight / lineHeight).floor()),
            overflow: TextOverflow.ellipsis,
            style: style.copyWith(color: tokens.colors.fg),
          ),
    );
  }
}
