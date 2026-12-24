// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/format/notice_markup.dart';
import '../../../../core/l10n/no_servers_text.dart';
import '../../../../core/theme/glitch_tokens.dart';
import '../../../../core/time/clock.dart';
import '../../../../core/ui/cause_notice.dart';
import '../../../../core/ui/glitch_button.dart';
import '../../../../core/ui/tv_focus.dart';
import '../../../../data/data_providers.dart';
import '../../../../data/repositories/subscription_repository.dart';
import '../../../../i18n/translations.g.dart';
import '../../application/no_servers_step.dart';
import '../provider_words_card.dart';
import 'tv_focus_hub.dart';

/// Whether the subscription [providerId] is being asked for its servers, by the
/// person or by the app.
bool watchFetchOf(WidgetRef ref, int providerId) =>
    ref.watch(fetchingSubscriptionsProvider).contains(providerId);

/// The body of a subscription with no servers on the television's Home (TV191 to
/// TV193): why, what the provider said, and Delete and Update side by side.
/// While the servers are on their way Delete leaves, and the room of what stood
/// under the title is kept, so nothing moves.
class TvNoServersBody extends ConsumerWidget {
  const TvNoServersBody({
    required this.providerId,
    required this.subscription,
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

  /// Null until the subscription's row is read.
  final SubscriptionWithProvider? subscription;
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
    final fetching = watchFetchOf(ref, providerId);
    final noServers = subscription?.noServers;
    final words =
        noServers == null
            ? (title: t.addConfig.fetching, detail: null)
            : noServersWords(
              t,
              noServers,
              subscription: subscription,
              now: ref.watch(currentMomentProvider),
            );
    final providerText = noServers?.providerText;
    final supportAddress =
        noServers == null
            ? null
            : supportAddressFor(noServers.reason, subscription);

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
              child: SingleChildScrollView(
                child: CauseAnnouncement(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    spacing: metrics.spacingSm,
                    children: [
                      CauseTitle(
                        fetching ? t.addConfig.fetching : words.title,
                        centred: true,
                      ),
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
                        heldWhileFetching(
                          ProviderWordsCard(
                            // No link: the D-pad has no way to one here.
                            words:
                                providerText == null
                                    ? null
                                    : Text(
                                      plainNoticeText(providerText),
                                      style: tokens.typography.body.copyWith(
                                        color: colors.fg,
                                      ),
                                    ),
                            fill: colors.surface,
                            supportAddress: supportAddress,
                          ),
                        ),
                    ],
                  ),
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
