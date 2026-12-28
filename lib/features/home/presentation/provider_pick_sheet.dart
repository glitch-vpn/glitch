// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/provider_name.dart';
import '../../../core/layout/shell_mode.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/choice_rows.dart';
import '../../../core/ui/glitch_container_route.dart';
import '../../../core/ui/glitch_lazy_sliver.dart';
import '../../../core/ui/glitch_loader.dart';
import '../../../core/ui/glitch_search_field.dart';
import '../../../core/ui/own_route.dart';
import '../../../core/ui/store_failure_card.dart';
import '../../../data/data_providers.dart';
import '../../../data/db/app_database.dart';
import '../../../data/repositories/server_group.dart';
import '../../../i18n/translations.g.dart';
import '../application/home_notifier.dart';
import 'country_server_list.dart';
import 'held_server_order.dart';
import 'open_provider_tile.dart';
import 'provider_servers.dart';
import 'server_selection_panel.dart';

/// K42's «Choose a provider» sheet on the phone: Auto across every provider,
/// Favourites and each provider as K10's choice rows, over a search across
/// every server. A tap on a provider shows it on the page and closes the sheet;
/// a tap on a found server picks it, shows its provider and closes it.
Future<void> showProviderPick(BuildContext context, {VoidCallback? onPicked}) =>
    showGlitchPanel<void>(
      context,
      mode: context.shellMode,
      builder:
          (panelContext) => GlitchPanelContent.slivers(
            title: panelContext.t.serverSelection.chooseProvider,
            focusesField: false,
            slivers: [
              ProviderPickBody(
                onPicked: () {
                  if (context.mounted) onPicked?.call();
                  closeOwnRoute(panelContext);
                },
              ),
            ],
          ),
    );

class ProviderPickBody extends ConsumerStatefulWidget {
  const ProviderPickBody({required this.onPicked, super.key});

  final VoidCallback onPicked;

  @override
  ConsumerState<ProviderPickBody> createState() => _ProviderPickBodyState();
}

class _ProviderPickBodyState extends ConsumerState<ProviderPickBody>
    with HeldServerOrder<ProviderPickBody> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final translations = context.t;
    final open = ref.watch(openProviderTileProvider);
    final stored = ref.watch(
      serverGroupsProvider(
        byLastUse: true,
        open: open is GroupKey ? open : null,
      ),
    );

    if (stored case AsyncValue(:final error?)) {
      return SliverToBoxAdapter(child: StoreFailureCard(error: error));
    }
    final loaded = stored.value;
    if (loaded == null) {
      return const SliverToBoxAdapter(child: Center(child: GlitchLoader()));
    }

    final (:tiles, :openId, subscriptions: _) = watchShelf(
      context,
      ref,
      loaded,
      menuOf: (_, _, _) => null,
    );
    final searching = _query.trim().isNotEmpty;

    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: GlitchSearchField(
            placeholder: translations.serverSelection.search.all,
            onChanged:
                (query) => setState(() {
                  _query = query;
                  rankAnew();
                }),
          ),
        ),
        SliverPadding(
          padding: EdgeInsets.only(top: tokens.metrics.spacingSm),
          sliver:
              searching
                  ? _Results(
                    groups: loaded,
                    query: _query,
                    rankedByPing: rankedByPing,
                    onPicked: (group) {
                      ref
                          .read(openProviderTileProvider.notifier)
                          .open(group.key);
                      widget.onPicked();
                    },
                  )
                  : SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: tokens.metrics.listGap,
                      children: [
                        for (final tile in tiles)
                          Consumer(
                            builder:
                                (context, ref, _) => RadioChoiceRow.provider(
                                  name: tile.name,
                                  fact: tile.watchFact(ref),
                                  picked: tile.id == openId,
                                  onPicked: () {
                                    ref
                                        .read(openProviderTileProvider.notifier)
                                        .open(tile.id);
                                    widget.onPicked();
                                  },
                                ),
                          ),
                      ],
                    ),
                  ),
        ),
      ],
    );
  }
}

/// The servers of every provider that match the query, by ping, each country
/// under its head and each row naming its provider where the protocol stands.
class _Results extends ConsumerWidget {
  const _Results({
    required this.groups,
    required this.query,
    required this.rankedByPing,
    required this.onPicked,
  });

  final List<ServerGroup> groups;
  final String query;
  final RankedByPing rankedByPing;
  final ValueChanged<ServerGroup> onPicked;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final translations = context.t;
    final (:ranked, :groupOf) = serversMatchingEverywhere(
      groups,
      query,
      rankedByPing,
    );
    if (ranked.isEmpty) {
      return const SliverToBoxAdapter(child: NoSearchMatches());
    }

    final lines = <_ResultLine>[
      for (final country in countriesOf(
        ranked,
        Localizations.localeOf(context),
      )) ...[
        if (country.code.isNotEmpty) _CountryLine(country),
        for (final server in country.servers) _ServerLine(server),
      ],
    ];

    final headHeight = CountryHead.heightIn(context);
    final serverExtent = serverRowExtent(context);
    return GlitchLazySliver(
      itemCount: lines.length,
      gap: tokens.metrics.listGap,
      itemExtentAt:
          (index) => switch (lines[index]) {
            _CountryLine() => headHeight,
            _ServerLine() => serverExtent,
          },
      itemKey:
          (index) => switch (lines[index]) {
            _ServerLine(:final server) => ValueKey(server.id),
            _CountryLine(:final country) => ValueKey(country.code),
          },
      ground: tokens.colors.surface,
      isChosen:
          (index) => switch (lines[index]) {
            _ServerLine(:final server) => ref
                .read(homeControllerProvider)
                .choosesServerIn(groupOf[server.id]!.key, server.id),
            _CountryLine() => null,
          },
      itemBuilder: (context, index) {
        final line = lines[index];
        return switch (line) {
          _CountryLine(:final country) => CountryHead(
            country: country,
            background: tokens.colors.surface,
          ),
          _ServerLine(:final server) => ServerChoiceTile(
            key: ValueKey(server.id),
            server: server,
            groupKey: groupOf[server.id]!.key,
            own: false,
            providerName: providerDisplayName(
              translations,
              groupOf[server.id]!.provider!,
            ),
            onPicked: () => onPicked(groupOf[server.id]!),
          ),
        };
      },
    );
  }
}

sealed class _ResultLine {}

class _CountryLine extends _ResultLine {
  _CountryLine(this.country);

  final CountryServers country;
}

class _ServerLine extends _ResultLine {
  _ServerLine(this.server);

  final SavedServer server;
}
