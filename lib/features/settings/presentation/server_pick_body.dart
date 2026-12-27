// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/provider_name.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/choice_rows.dart';
import '../../../core/ui/glitch_lazy_sliver.dart';
import '../../../core/ui/glitch_loader.dart';
import '../../../core/ui/glitch_search_field.dart';
import '../../../core/ui/row_order_move.dart';
import '../../../data/data_providers.dart';
import '../../../data/db/app_database.dart';
import '../../../data/repositories/server_group.dart';
import '../../../data/repositories/server_selection.dart';
import '../../../data/server_choice.dart';
import '../../../data/server_display_name.dart';
import '../../../i18n/translations.g.dart';
import '../../home/presentation/held_page_head.dart' show keepsOrder;

/// K10 as the home draws it, without what the home does with a pick: the search
/// across every server, Auto across providers, then the providers. A pick only
/// says which server the caller reads.
class ProviderPickBody extends ConsumerStatefulWidget {
  const ProviderPickBody({
    required this.current,
    required this.onPicked,
    required this.onOpen,
    this.allowsAllProviders = true,
    this.allowsProviderAuto = true,
    this.serversInOtherPlaces = const {},
    super.key,
  });

  final ServerSelection? current;

  /// Auto across providers is a choice for the view of what applies; a route
  /// names a server, a provider's Auto or a chain, never every provider.
  final bool allowsAllProviders;

  /// Whether a provider's row may be picked as a whole, which a chain's hop
  /// may not.
  final bool allowsProviderAuto;

  /// The servers that stand in the other places of the chain being put
  /// together: each is listed and cannot be picked.
  final Set<int> serversInOtherPlaces;
  final ValueChanged<ServerSelection> onPicked;
  final ValueChanged<ConfigProvider> onOpen;

  @override
  ConsumerState<ProviderPickBody> createState() => ProviderPickBodyState();
}

class ProviderPickBodyState extends ConsumerState<ProviderPickBody>
    with _RankedServers {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final t = context.t;
    final providers = ref.watch(listedProvidersProvider);
    if (providers == null) {
      return const SliverToBoxAdapter(child: Center(child: GlitchLoader()));
    }

    _sync(providers, () => [for (final entry in providers) ...entry.servers]);
    final current = widget.current;
    final words = queryWords(_query);
    final searching = words.isNotEmpty;
    final matches =
        searching ? _matching(_query, words) : const <SavedServer>[];

    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: GlitchSearchField(
            placeholder: t.serverSelection.search.all,
            onChanged: (query) => setState(() => _query = query),
          ),
        ),
        SliverPadding(
          padding: EdgeInsets.only(top: tokens.metrics.spacingSm),
          sliver:
              searching
                  ? GlitchLazySliver(
                    itemCount: matches.length,
                    gap: tokens.metrics.listGap,
                    itemExtent: serverRowExtent(context),
                    itemKey: (index) => ValueKey(matches[index].id),
                    ground: tokens.colors.surface,
                    isChosen:
                        (index) =>
                            current is SelectedServer &&
                            current.serverId == matches[index].id,
                    itemBuilder:
                        (context, index) => serverPickRow(
                          matches[index],
                          current,
                          widget.onPicked,
                          t,
                          serversInOtherPlaces: widget.serversInOtherPlaces,
                        ),
                  )
                  : SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: tokens.metrics.listGap,
                      children: [
                        if (widget.allowsAllProviders && _sorted.length > 1)
                          AutoChoiceRow(
                            title: t.serverSelection.auto.title,
                            pingMilliseconds: _bestPing,
                            leadWidth: ChoiceRow.trailingSlot,
                            selected: current is SelectedAllProviders,
                            onTap:
                                () => widget.onPicked(
                                  const SelectedAllProviders(),
                                ),
                          ),
                        for (final entry in providers)
                          ProviderChoiceRow(
                            name: providerDisplayName(t, entry.provider),
                            fact: ChoiceCaption(
                              text: t.serverSelection.serverCount(
                                n: entry.servers.length,
                              ),
                            ),
                            pingMilliseconds: bestPingOf(entry.servers),
                            menuItems: const [],
                            selected: switch (current) {
                              SelectedBalancer(
                                group: ProviderGroupKey(:final providerId),
                              ) =>
                                providerId == entry.provider.id,
                              SelectedServer(:final serverId) => entry.servers
                                  .any((server) => server.id == serverId),
                              _ => false,
                            },
                            onOpen: () => widget.onOpen(entry.provider),
                          ),
                      ],
                    ),
                  ),
        ),
      ],
    );
  }
}

/// One server of a pick, as the home's list draws it. A server in one of
/// [serversInOtherPlaces] of a chain cannot be picked, and its row says so.
Widget serverPickRow(
  SavedServer server,
  ServerSelection? current,
  ValueChanged<ServerSelection> onPicked,
  Translations t, {
  required Set<int> serversInOtherPlaces,
}) => ServerChoiceRow(
  key: ValueKey(server.id),
  name: serverDisplayName(server),
  protocol: server.protocol,
  rawLink: server.rawLink,
  transport: server.transport,
  countryCode: server.countryCode,
  serverId: server.id,
  pingMilliseconds: server.lastPingMs,
  selected: current is SelectedServer && current.serverId == server.id,
  unavailable:
      serversInOtherPlaces.contains(server.id)
          ? t.settings.routing.route.inChain
          : null,
  onTap: () => onPicked(SelectedServer(server.id)),
);

/// K11 as the home draws it: the search inside the provider, its Auto, then its
/// servers by ping.
class ServerPickBody extends ConsumerStatefulWidget {
  const ServerPickBody({
    required this.providerId,
    required this.current,
    required this.onPicked,
    this.allowsProviderAuto = true,
    this.serversInOtherPlaces = const {},
    super.key,
  });

  final bool allowsProviderAuto;

  /// As [ProviderPickBody.serversInOtherPlaces].
  final Set<int> serversInOtherPlaces;

  final int providerId;
  final ServerSelection? current;
  final ValueChanged<ServerSelection> onPicked;

  @override
  ConsumerState<ServerPickBody> createState() => ServerPickBodyState();
}

class ServerPickBodyState extends ConsumerState<ServerPickBody>
    with _RankedServers {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final t = context.t;
    final providers = ref.watch(configGroupsProvider).value;
    final entry =
        providers
            ?.where((entry) => entry.provider.id == widget.providerId)
            .firstOrNull;
    if (entry == null) {
      return const SliverToBoxAdapter(child: Center(child: GlitchLoader()));
    }

    _sync(entry.servers, () => entry.servers);
    final name = providerDisplayName(t, entry.provider);
    final current = widget.current;
    final words = queryWords(_query);
    final searching = words.isNotEmpty;
    final visible = _matching(_query, words);
    final showAuto =
        widget.allowsProviderAuto && !searching && entry.servers.length > 1;

    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: GlitchSearchField(
            placeholder: t.serverSelection.search.inProvider(provider: name),
            onChanged: (query) => setState(() => _query = query),
          ),
        ),
        SliverPadding(
          padding: EdgeInsets.only(top: tokens.metrics.spacingSm),
          sliver: SliverMainAxisGroup(
            slivers: [
              if (showAuto)
                SliverToBoxAdapter(
                  child: AutoChoiceRow(
                    title: t.serverSelection.auto.title,
                    pingMilliseconds: _bestPing,
                    selected:
                        current is SelectedBalancer &&
                        current.group == ProviderGroupKey(entry.provider.id),
                    onTap:
                        () => widget.onPicked(
                          SelectedBalancer.ofProvider(entry.provider.id),
                        ),
                  ),
                ),
              SliverPadding(
                padding: EdgeInsets.only(
                  top: showAuto ? tokens.metrics.listGap : 0,
                ),
                sliver: GlitchLazySliver(
                  itemCount: visible.length,
                  gap: tokens.metrics.listGap,
                  itemExtent: serverRowExtent(context),
                  itemKey: (index) => ValueKey(visible[index].id),
                  ground: tokens.colors.surface,
                  isChosen:
                      (index) =>
                          current is SelectedServer &&
                          current.serverId == visible[index].id,
                  itemBuilder:
                      (context, index) => serverPickRow(
                        visible[index],
                        current,
                        widget.onPicked,
                        t,
                        serversInOtherPlaces: widget.serversInOtherPlaces,
                      ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// A pick list's servers in ping order, and the ones a query keeps. Each is
/// worked out once, until the servers or the query change.
mixin _RankedServers<T extends ConsumerStatefulWidget> on ConsumerState<T>
    implements RowOrderOwner {
  @override
  final rowOrderClock = RowOrderClock();

  @override
  void dispose() {
    rowOrderClock.dispose();
    super.dispose();
  }

  Object? _source;
  List<SavedServer> _sorted = const [];
  int? _bestPing;
  String? _matchedQuery;
  List<SavedServer> _matches = const [];

  void _sync(Object source, List<SavedServer> Function() servers) {
    if (identical(source, _source)) return;
    _source = source;
    final ranked = serversByPing(servers());
    if (_sorted.isNotEmpty &&
        !keepsOrder(
          [for (final server in _sorted) server.id],
          [for (final server in ranked) server.id],
        )) {
      rowOrderClock.begin(moves: false);
    }
    _sorted = ranked;
    _bestPing = bestPingOf(ranked);
    _matchedQuery = null;
  }

  List<SavedServer> _matching(String query, List<String> words) {
    if (query != _matchedQuery) {
      _matchedQuery = query;
      _matches =
          words.isEmpty
              ? _sorted
              : [
                for (final server in _sorted)
                  if (serverMatchesQuery(server, words)) server,
              ];
    }
    return _matches;
  }
}
