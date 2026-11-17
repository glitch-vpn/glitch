// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnEngine;

import '../../../core/l10n/balancer_text.dart';
import '../../../core/l10n/provider_name.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/choice_rows.dart';
import '../../../core/ui/glitch_loader.dart';
import '../../../core/ui/glitch_search_field.dart';
import '../../../data/data_providers.dart';
import '../../../data/db/app_database.dart';
import '../../../data/repositories/active_connection.dart';
import '../../../data/repositories/server_group.dart';
import '../../../data/repositories/server_selection.dart';
import '../../../data/server_choice.dart';
import '../../../data/server_display_name.dart';
import '../../../data/vpn/engine_support.dart';
import '../../../i18n/translations.g.dart';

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
    super.key,
  });

  final ServerSelection? current;

  /// Auto across providers is a choice for the view of what applies; a route
  /// names a server, a provider's Auto or a chain, never every provider.
  final bool allowsAllProviders;

  /// Whether a provider's row may be picked as a whole, which a chain's hop
  /// may not.
  final bool allowsProviderAuto;
  final ValueChanged<ServerSelection> onPicked;
  final ValueChanged<ConfigProvider> onOpen;

  @override
  ConsumerState<ProviderPickBody> createState() => ProviderPickBodyState();
}

class ProviderPickBodyState extends ConsumerState<ProviderPickBody> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final t = context.t;
    final providers = ref.watch(configGroupsProvider).value;
    if (providers == null) return const Center(child: GlitchLoader());

    final preferences = ref.watch(preferencesProvider).value;
    final available =
        ref.watch(availableEnginesProvider).value ?? const <VpnEngine>{};
    final servers = [for (final entry in providers) ...entry.servers];
    final current = widget.current;
    final searching = _query.trim().isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: tokens.metrics.spacingSm,
      children: [
        GlitchSearchField(
          placeholder: t.serverSelection.search.all,
          onChanged: (query) => setState(() => _query = query),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: tokens.metrics.listGap,
          children: [
            if (searching)
              for (final server in serversByPing([
                for (final server in servers)
                  if (serverMatchesQuery(server, _query)) server,
              ]))
                serverPickRow(server, current, widget.onPicked)
            else ...[
              if (widget.allowsAllProviders && servers.length > 1)
                AutoChoiceRow(
                  title: t.serverSelection.auto.title,
                  caption: t.serverSelection.auto.strategyAllProviders(
                    strategy: autoStrategyText(
                      t,
                      preferences,
                      autoPoolEngine(
                        servers,
                        preferences?.engineMode ?? EngineMode.auto,
                        available: available,
                      ),
                    ),
                  ),
                  pingMilliseconds: bestPingOf(servers),
                  leadWidth: ChoiceRow.trailingSlot,
                  selected: current is SelectedAllProviders,
                  onTap: () => widget.onPicked(const SelectedAllProviders()),
                ),
              for (final entry in providers)
                ProviderChoiceRow(
                  name: providerDisplayName(t, entry.provider),
                  fact: t.serverSelection.serverCount(n: entry.servers.length),
                  pingMilliseconds: bestPingOf(entry.servers),
                  menuItems: const [],
                  selected: switch (current) {
                    SelectedBalancer(
                      group: ProviderGroupKey(:final providerId),
                    ) =>
                      providerId == entry.provider.id,
                    SelectedServer(:final serverId) => entry.servers.any(
                      (server) => server.id == serverId,
                    ),
                    _ => false,
                  },
                  onOpen: () => widget.onOpen(entry.provider),
                ),
            ],
          ],
        ),
      ],
    );
  }
}

/// One server of a pick, as the home's list draws it.
Widget serverPickRow(
  SavedServer server,
  ServerSelection? current,
  ValueChanged<ServerSelection> onPicked,
) => ServerChoiceRow(
  name: serverDisplayName(server),
  protocol: server.protocol,
  rawLink: server.rawLink,
  transport: server.transport,
  countryCode: server.countryCode,
  pingMilliseconds: server.lastPingMs,
  selected: current is SelectedServer && current.serverId == server.id,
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
    super.key,
  });

  final bool allowsProviderAuto;

  final int providerId;
  final ServerSelection? current;
  final ValueChanged<ServerSelection> onPicked;

  @override
  ConsumerState<ServerPickBody> createState() => ServerPickBodyState();
}

class ServerPickBodyState extends ConsumerState<ServerPickBody> {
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
    if (entry == null) return const Center(child: GlitchLoader());

    final preferences = ref.watch(preferencesProvider).value;
    final available =
        ref.watch(availableEnginesProvider).value ?? const <VpnEngine>{};
    final name = providerDisplayName(t, entry.provider);
    final current = widget.current;
    final searching = _query.trim().isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: tokens.metrics.spacingSm,
      children: [
        GlitchSearchField(
          placeholder: t.serverSelection.search.inProvider(provider: name),
          onChanged: (query) => setState(() => _query = query),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: tokens.metrics.listGap,
          children: [
            if (widget.allowsProviderAuto &&
                !searching &&
                entry.servers.length > 1)
              AutoChoiceRow(
                title: t.serverSelection.auto.title,
                caption: t.serverSelection.auto.strategyInProvider(
                  strategy: autoStrategyText(
                    t,
                    preferences,
                    autoPoolEngine(
                      entry.servers,
                      preferences?.engineMode ?? EngineMode.auto,
                      available: available,
                    ),
                  ),
                  provider: name,
                ),
                pingMilliseconds: bestPingOf(entry.servers),
                selected:
                    current is SelectedBalancer &&
                    current.group == ProviderGroupKey(entry.provider.id),
                onTap:
                    () => widget.onPicked(
                      SelectedBalancer.ofProvider(entry.provider.id),
                    ),
              ),
            for (final server in serversByPing([
              for (final server in entry.servers)
                if (!searching || serverMatchesQuery(server, _query)) server,
            ]))
              serverPickRow(server, current, widget.onPicked),
          ],
        ),
      ],
    );
  }
}
