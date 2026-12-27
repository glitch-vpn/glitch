// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/shell/play_bar.dart';
import '../../../core/layout/tablet_layout.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/choice_rows.dart';
import 'back_to_top.dart';
import 'held_server_order.dart';
import 'play_status_head.dart';
import 'provider_list_area.dart';
import 'provider_servers.dart';

/// K42's Home on a tablet held upright (LB1): across the window's width inside
/// the tablet's side insets, at touch density. The status, the open provider's
/// head with the provider chosen in it through the sheet, all its facts and
/// Update and Ping all in words, the search inside the provider, Auto across
/// the width, and under it the countries as a column beside the servers. The
/// head, the search and Auto stand; the column and the list scroll each on its
/// own, under the bar with Play, which is centred.
class PlayHomePortrait extends ConsumerWidget {
  const PlayHomePortrait({
    required this.model,
    required this.handlers,
    required this.query,
    required this.onSearch,
    required this.rankedByPing,
    required this.pickOpen,
    required this.onPick,
    super.key,
  });

  final ProviderServersModel model;
  final ProviderServersHandlers handlers;

  /// The text of the search inside the open provider.
  final String query;
  final ValueChanged<String> onSearch;

  /// The page's held order of a list's servers.
  final RankedByPing rankedByPing;
  final bool pickOpen;
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final tablet = TabletLayout.of(context);
    final group = model.openGroup;
    final searching = query.trim().isNotEmpty;
    final found =
        searching && group != null
            ? serversMatchingIn(group, query, rankedByPing)
            : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PlayStatusHead(
          offlineSaidOnPage: watchOfflineSaidOnPage(ref, model),
          padding: EdgeInsets.symmetric(
            horizontal: tablet.side,
            vertical: metrics.spacingSm,
          ),
        ),
        Expanded(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              tablet.side,
              metrics.spacing2xs,
              tablet.side,
              0,
            ),
            child: FocusTraversalGroup(
              policy: OrderedTraversalPolicy(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: metrics.listGap,
                children: [
                  FocusTraversalOrder(
                    order: ServerListFocusOrder.head,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: metrics.spacingSm,
                      children: [
                        ProviderTopBlock(
                          model: model,
                          handlers: handlers,
                          query: query,
                          onSearch: onSearch,
                          onPick: onPick,
                          pickOpen: pickOpen,
                          actions: PaneActions.labelled,
                        ),
                        if (!searching && providerOffersAuto(model))
                          ProviderAutoRow(
                            model: model,
                            handlers: handlers,
                            trailingWidth: ServerChoiceRow.touchActionsWidth(
                              metrics,
                            ),
                          ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: ProviderListArea(
                      model: model,
                      handlers: handlers,
                      countryWidth:
                          TabletLayout.countriesRegular * metrics.scale,
                      bottomRoom: BottomBarPlayScope.clearanceOf(context),
                      backToTopBottom: BackToTop.overBottomBar(
                        context,
                        gap: metrics.spacingLg,
                      ),
                      found: found,
                      query: query,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
