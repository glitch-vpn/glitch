// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/layout/shell_mode.dart';
import '../../../core/result.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/l10n/failure_text.dart';
import '../../../core/ui/failure_reporter.dart';
import '../../../core/ui/glitch_button.dart';
import '../../../core/ui/glitch_container_route.dart';
import '../../../core/ui/glitch_field.dart';
import '../../../core/ui/glitch_section.dart';
import '../../../core/ui/glitch_settings_group.dart';
import '../../../core/ui/own_route.dart';
import '../../../core/utils/secret_clipboard.dart';
import '../../../data/data_providers.dart';
import '../../../data/net/subscription_move.dart';
import '../../../data/repositories/subscription_repository.dart';
import '../../../i18n/translations.g.dart';
import 'address_rows.dart';
import 'server_actions.dart';

/// AS18, AP13, AM21; AS20, AP15, AM23 for a move that arrived over http; and,
/// for a local address, AS19, AP14, AM22: a provider's
/// `new-url` or `new-domain` put to the user over the home. Move stores the new
/// address and fetches from it; every other way out keeps the current one, and
/// this target is not asked about again until the provider names another.
Future<void> showSubscriptionMove(
  BuildContext context,
  WidgetRef ref,
  MoveOffer offer,
) async {
  // The projections come from an auto-disposed stream: hold it while it is read.
  final hold = ref.listenManual(subscriptionsProvider, (_, _) {});
  final Map<int, SubscriptionWithProvider> subscriptions;
  try {
    subscriptions = await ref.read(subscriptionsProvider.future);
  } finally {
    hold.close();
  }
  if (!context.mounted) return;

  final subscription = subscriptions[offer.providerId];
  final offers = ref.read(moveOffersProvider);
  if (subscription == null) {
    offers.resolve(offer.providerId);
    return;
  }

  final translations = context.t;
  final labels = translations.subscriptionMove;
  final report = repositoryFailureReporter(context);
  var moving = false;

  await showGlitchPanel<void>(
    context,
    mode: context.shellMode,
    builder: (panelContext) {
      final tokens = panelContext.tokens;
      return GlitchPanelContent(
        title: labels.title,
        icon: tokens.icons.vpnLock,
        focusesField: false,
        body: SubscriptionMoveBody(
          providerId: offer.providerId,
          providerName: subscription.providerName,
          proposal: offer.proposal,
        ),
        footer: Padding(
          padding: EdgeInsets.only(top: tokens.metrics.spacingSm),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: tokens.metrics.spacingXs,
            children: [
              if (!offer.proposal.refused)
                GlitchButton.secondary(
                  label: labels.move,
                  icon: tokens.icons.moveAddress,
                  block: true,
                  onPressed: () {
                    moving = true;
                    closeOwnRoute(panelContext);
                  },
                ),
              GlitchButton.secondary(
                label: labels.keep,
                icon: tokens.icons.check,
                block: true,
                onPressed: () => closeOwnRoute(panelContext),
              ),
            ],
          ),
        ),
      );
    },
  );

  if (!moving) {
    offers.keep(offer.providerId);
    return;
  }

  // A later response may have named another address while the panel was open;
  // only the one the user was shown is applied.
  final shown = offers.pendingFor(offer.providerId);
  if (shown == null || shown.target != offer.proposal.target) {
    offers.resolve(offer.providerId);
    return;
  }

  final repository = ref.read(subscriptionRepositoryProvider);
  final applied = await ref
      .read(refreshSchedulerProvider)
      .changeAddress(
        offer.providerId,
        () => repository.applyMove(offer.providerId, shown),
      );
  offers.resolve(offer.providerId);
  report(applied);
  if (applied case Ok() when context.mounted) {
    await refreshProvider(context, ref, offer.providerId);
  }
}

/// The content of the move confirmation: who asks, and the current and the new
/// address, each masked past its host with show and copy. Only [proposal]'s
/// target and the stored address are read to reveal or copy, and only on the
/// user's tap.
class SubscriptionMoveBody extends ConsumerStatefulWidget {
  const SubscriptionMoveBody({
    required this.providerId,
    required this.providerName,
    required this.proposal,
    super.key,
  });

  final int providerId;
  final String providerName;
  final MoveProposal proposal;

  @override
  ConsumerState<SubscriptionMoveBody> createState() =>
      _SubscriptionMoveBodyState();
}

class _SubscriptionMoveBodyState extends ConsumerState<SubscriptionMoveBody> {
  bool _revealedProposed = false;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final translations = context.t;
    final labels = translations.subscriptionMove;
    final proposal = widget.proposal;

    final (tone, message) = switch (proposal) {
      MoveProposal(refused: true) => (GlitchFieldTone.error, labels.refused),
      MoveProposal(arrivedOverHttp: true) => (
        GlitchFieldTone.warning,
        labels.insecureOffer,
      ),
      MoveProposal(:final warning?) => (
        GlitchFieldTone.warning,
        warning.localized(translations),
      ),
      _ => (GlitchFieldTone.none, null),
    };

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: tokens.metrics.spacingLg,
      children: [
        DetailsSection(
          title: translations.connectionInfo.provider,
          rows: [
            GlitchSettingsValueRow(
              label: translations.linkConfirm.row.name,
              child: Text(
                widget.providerName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: tokens.typography.bodyS.copyWith(
                  color: tokens.colors.fg,
                ),
              ),
            ),
          ],
        ),
        GlitchSection(
          title: translations.subscriptionDetails.row.address,
          children: [
            ToneAddressGroup(
              tone: tone,
              message: message,
              rows: [
                StoredAddressRow(
                  providerId: widget.providerId,
                  label: labels.row.current,
                  maskedText: proposal.maskedCurrent,
                ),
                SubscriptionAddressRow(
                  label: labels.row.proposed,
                  maskedText: proposal.maskedTarget,
                  revealedText: _revealedProposed ? proposal.target : null,
                  onToggle:
                      () => setState(
                        () => _revealedProposed = !_revealedProposed,
                      ),
                  onCopy: () => copySecret(proposal.target),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}
