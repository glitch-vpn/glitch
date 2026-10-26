// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart';

import '../../../core/format/deadline.dart';
import '../../../core/format/subscription_usage.dart';
import '../../../core/format/units.dart';
import '../../../core/l10n/balancer_text.dart';
import '../../../core/l10n/failure_text.dart';
import '../../../core/layout/shell_mode.dart';
import '../../../core/result.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/failure_reporter.dart';
import '../../../core/ui/glitch_container_route.dart';
import '../../../core/ui/glitch_dialog.dart';
import '../../../core/ui/glitch_loader.dart';
import '../../../core/ui/glitch_options_menu.dart';
import '../../../core/ui/glitch_toast.dart';
import '../../../core/utils/open_url.dart';
import '../../../core/ui/store_failure_card.dart';
import '../../../core/ui/glitch_search_field.dart';
import '../../../core/ui/subscription_status_bar.dart';
import '../../../data/data_providers.dart';
import '../../../data/db/app_database.dart';
import '../../../data/db/tables.dart';
import '../../../data/repositories/config_repository.dart';
import '../../../data/repositories/subscription_repository.dart';

import '../../../data/vpn/vpn_service.dart';
import '../../../i18n/translations.g.dart';
import '../application/home_notifier.dart';
import '../application/server_choice.dart';
import 'choice_rows.dart';
import 'subscription_summary.dart';

/// A provider whose servers the panel is showing.
typedef ChosenProvider = ({int id, String name});

/// Opens the provider choice: a drawer on the desktop, a sheet on the phone.
/// A provider's row opens its servers in the same container, and a pick of a
/// server closes it. [now] is what the dates are counted from, the moment of
/// the call when left out.
Future<void> showServerSelection(BuildContext context, {DateTime? now}) {
  final chosen = ValueNotifier<ChosenProvider?>(null);
  final moment = now ?? DateTime.now();
  final title = context.t.serverSelection.chooseProvider;

  return showGlitchPanel<void>(
    context,
    mode: context.shellMode,
    rebuildOn: chosen,
    builder: (panelContext) {
      final provider = chosen.value;
      return GlitchPanelContent(
        title: provider?.name ?? title,
        bodyKey: provider?.id,
        onBack: provider == null ? null : () => chosen.value = null,
        body:
            provider == null
                ? ProviderChoiceBody(
                  now: moment,
                  onOpen: (opened) => chosen.value = opened,
                  onPicked: () => closeGlitchPanel(panelContext),
                )
                : ServerChoiceBody(
                  providerId: provider.id,
                  now: moment,
                  onPicked: () => closeGlitchPanel(panelContext),
                ),
      );
    },
  ).whenComplete(chosen.dispose);
}

/// The F13 dialog that guards a delete: nothing is deleted from a menu itself.
Future<bool> _confirmDelete(
  BuildContext context,
  String name, {
  required bool provider,
}) {
  final translations = context.t;

  return showGlitchDialog(
    context,
    title:
        provider
            ? translations.home.confirmDelete.providerTitle
            : translations.home.confirmDelete.serverTitle,
    body: provider ? translations.home.confirmDelete.providerBody : null,
    cancel: translations.common.cancel,
    verb: translations.home.delete,
    icon: context.tokens.icons.delete,
    scope: GlitchDialogScope(name: name),
    mode: context.shellMode,
  );
}

/// Closes the panel on a pick and lets the selection go on behind it: a
/// failure is toasted from the shell, which outlives the panel.
Future<void> _pick(
  BuildContext context,
  WidgetRef ref,
  VoidCallback onPicked,
  Future<Result<void, ConnectFailure>> Function(HomeController controller)
  select,
) async {
  final report = connectFailureReporter(context);
  final controller = ref.read(homeControllerProvider.notifier);
  onPicked();
  report(await select(controller));
}

/// K10: the search across every server, then the providers, the one the user
/// picked from last on top.
class ProviderChoiceBody extends ConsumerStatefulWidget {
  const ProviderChoiceBody({
    required this.now,
    required this.onOpen,
    required this.onPicked,
    super.key,
  });

  final DateTime now;
  final ValueChanged<ChosenProvider> onOpen;
  final VoidCallback onPicked;

  @override
  ConsumerState<ProviderChoiceBody> createState() => _ProviderChoiceBodyState();
}

class _ProviderChoiceBodyState extends ConsumerState<ProviderChoiceBody> {
  String _query = '';
  int? _renamingProviderId;

  void _rename(int? providerId) =>
      setState(() => _renamingProviderId = providerId);

  Future<void> _commitRename(int providerId, String name) async {
    final report = repositoryFailureReporter(context);
    final repository = ref.read(configRepositoryProvider);
    _rename(null);
    report(await repository.renameProvider(providerId, name));
  }

  Future<void> _delete(ConfigProvider provider, String name) async {
    final report = repositoryFailureReporter(context);
    final controller = ref.read(homeControllerProvider.notifier);
    if (!await _confirmDelete(context, name, provider: true)) return;
    report(await controller.deleteProvider(provider.id));
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final translations = context.t;
    final groups = ref.watch(providersByLastUseProvider);

    if (groups case AsyncValue(:final error?)) {
      return StoreFailureCard(error: error);
    }
    final loaded = groups.value;
    if (loaded == null) return const Center(child: GlitchLoader());

    final subscriptions =
        ref.watch(subscriptionsProvider).value ??
        const <int, SubscriptionWithProvider>{};
    final home = ref.watch(homeControllerProvider);
    final serverCount = loaded.fold(
      0,
      (sum, group) => sum + group.servers.length,
    );
    final searching = _query.trim().isNotEmpty;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: tokens.metrics.spacingXs,
      children: [
        GlitchSearchField(
          placeholder: translations.serverSelection.search.all(n: serverCount),
          onChanged: (query) => setState(() => _query = query),
        ),
        if (searching)
          for (final group in loaded)
            for (final server in serversByPing([
              for (final server in group.servers)
                if (serverMatchesQuery(server, _query)) server,
            ]))
              ServerChoiceRow(
                name: server.name,
                protocol: server.protocol,
                transport: server.transport,
                countryCode: server.countryCode,
                pingMilliseconds: server.lastPingMs,
                selected: home.selectedServerId == server.id,
                onTap:
                    () => _pick(
                      context,
                      ref,
                      widget.onPicked,
                      (controller) => controller.selectServer(server.id),
                    ),
              )
        else
          for (final group in loaded)
            _ProviderRow(
              group: group,
              subscription: subscriptions[group.provider.id],
              now: widget.now,
              selected:
                  home.selectedBalancerProviderId == group.provider.id ||
                  group.servers.any(
                    (server) => server.id == home.selectedServerId,
                  ),
              renaming: _renamingProviderId == group.provider.id,
              onOpen: widget.onOpen,
              onRename: () => _rename(group.provider.id),
              onRenamed: (name) => _commitRename(group.provider.id, name),
              onRenameCancelled: () => _rename(null),
              onDelete: (name) => _delete(group.provider, name),
            ),
      ],
    );
  }
}

/// K10's provider row: its menu, its name over the one fact worth knowing and
/// the best ping of its servers.
class _ProviderRow extends StatelessWidget {
  const _ProviderRow({
    required this.group,
    required this.subscription,
    required this.now,
    required this.selected,
    required this.renaming,
    required this.onOpen,
    required this.onRename,
    required this.onRenamed,
    required this.onRenameCancelled,
    required this.onDelete,
  });

  final ProviderWithServers group;
  final SubscriptionWithProvider? subscription;
  final DateTime now;
  final bool selected;
  final bool renaming;
  final ValueChanged<ChosenProvider> onOpen;
  final VoidCallback onRename;
  final ValueChanged<String> onRenamed;
  final VoidCallback onRenameCancelled;
  final ValueChanged<String> onDelete;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final translations = context.t;
    final provider = group.provider;
    final name = providerDisplayName(translations, provider);
    final fact = _fact(translations);

    final account = subscription?.webPageUrl;
    final support = subscription?.supportUrl;
    final menu = [
      if (provider.kind == ProviderKind.manual)
        GlitchMenuItem(
          icon: tokens.icons.rename,
          label: translations.home.rename,
          onSelected: onRename,
        ),
      if (account != null)
        GlitchMenuItem(
          icon: tokens.icons.account,
          label: translations.serverSelection.account,
          onSelected: () => openExternalUrl(account),
        ),
      if (support != null)
        GlitchMenuItem(
          icon: tokens.icons.support,
          label: translations.serverSelection.support,
          onSelected: () => openExternalUrl(support),
        ),
      if (provider.deletable)
        GlitchMenuItem(
          icon: tokens.icons.delete,
          label: translations.home.delete,
          danger: true,
          onSelected: () => onDelete(name),
        ),
    ];

    return ProviderChoiceRow(
      name: name,
      fact: fact.text,
      factColor: deadlineToneColor(tokens.colors, fact.tone),
      pingMilliseconds: bestPingOf(group.servers),
      menuItems: menu,
      selected: selected,
      renaming: renaming,
      onRenamed: onRenamed,
      onRenameCancelled: onRenameCancelled,
      onOpen: () => onOpen((id: provider.id, name: name)),
    );
  }

  /// K10's one fact, in the words and the tone of its rung.
  ({String text, DeadlineTone tone}) _fact(Translations translations) {
    final labels = translations.serverSelection;

    return switch (providerFact(
      expiresAt: subscription?.expiresAt,
      now: now,
      usage: usageOf(subscription),
    )) {
      ProviderTrafficEnded() => (
        text: labels.meta.trafficEnded,
        tone: DeadlineTone.danger,
      ),
      ProviderExpiry(:final deadline) => (
        text: translations.subscription.expiresIn(n: deadline.days),
        tone: deadline.tone,
      ),
      ProviderTraffic(:final usage, :final tone) => (
        text: _traffic(translations, usage),
        tone: switch (tone) {
          UsageTone.nearlySpent => DeadlineTone.warning,
          UsageTone.calm || UsageTone.spent => DeadlineTone.calm,
        },
      ),
      ProviderServerCount() => (
        text: labels.serverCount(n: group.servers.length),
        tone: DeadlineTone.calm,
      ),
    };
  }

  String _traffic(Translations translations, SubscriptionUsage usage) {
    final figures = formatBytesAgainst(
      usage.used,
      usage.total!,
      translations.notification.units,
    );
    return translations.serverSelection.meta.traffic(
      used: figures.used,
      limit: figures.limit,
      unit: figures.unit,
    );
  }
}

/// The name a provider is shown under: the manual group's default name is the
/// words the design draws, and a name the user chose stays theirs.
String providerDisplayName(
  Translations translations,
  ConfigProvider provider,
) =>
    provider.kind == ProviderKind.manual &&
            provider.name == manualProviderDefaultName
        ? translations.serverSelection.myOwnServers
        : provider.name;

/// K11: a provider's subscription summary, the search inside it, then Auto and
/// the servers by ping.
class ServerChoiceBody extends ConsumerStatefulWidget {
  const ServerChoiceBody({
    required this.providerId,
    required this.now,
    required this.onPicked,
    super.key,
  });

  final int providerId;
  final DateTime now;
  final VoidCallback onPicked;

  @override
  ConsumerState<ServerChoiceBody> createState() => _ServerChoiceBodyState();
}

class _ServerChoiceBodyState extends ConsumerState<ServerChoiceBody> {
  String _query = '';
  int? _renamingServerId;

  void _rename(int? serverId) => setState(() => _renamingServerId = serverId);

  Future<void> _commitRename(int serverId, String name) async {
    final report = repositoryFailureReporter(context);
    final repository = ref.read(configRepositoryProvider);
    _rename(null);
    report(await repository.renameServer(serverId, name));
  }

  Future<void> _delete(SavedServer server) async {
    final controller = ref.read(homeControllerProvider.notifier);
    final translations = context.t;
    final toasts = GlitchToastMessenger.maybeOf(context);
    final report = repositoryFailureReporter(context);
    if (!await _confirmDelete(context, server.name, provider: false)) return;

    final result = await controller.deleteServer(server.id);
    switch (result) {
      case Err():
        report(result);
      case Ok(value: final deleted):
        toasts?.show(
          type: GlitchToastType.success,
          title: translations.home.deleteServer.title,
          countdown:
              (seconds) => translations.home.deleteServer.countdown(
                n: seconds,
                name: deleted.name,
              ),
          actionLabel: translations.home.deleteServer.undo,
          onAction: () async => report(await controller.restoreServer(deleted)),
        );
    }
  }

  Future<void> _refresh(int providerId) async {
    final controller = ref.read(homeControllerProvider.notifier);
    final translations = context.t;
    final toasts = GlitchToastMessenger.maybeOf(context);
    final report = repositoryFailureReporter(context);
    final result = await controller.refreshSubscription(providerId);

    report(result);
    if (result case Ok(:final value) when value.isNotEmpty) {
      toasts?.show(
        type: GlitchToastType.warning,
        // The toast cuts its tail, so what matters most comes first: how many
        // entries were refused, then the profile, then as many entries as fit.
        message: [
          if (value.refused.isNotEmpty)
            translations.addConfig.rejected(count: value.refused.length),
          if (value.profileRefused case final profile?)
            profile.localized(translations),
          for (final failure in value.refused)
            translations.addConfig.rejectedEntry(
              entry: failure.entry,
              reason: failure.localized(translations),
            ),
        ].join(' · '),
      );
    }
  }

  Future<void> _measure(int providerId) async {
    final report = repositoryFailureReporter(context);
    final controller = ref.read(homeControllerProvider.notifier);
    report(await controller.measurePings(providerId));
  }

  /// The core reports a different strategy set per engine and rejects a name it
  /// does not know, so the menu is built from what the selected engine accepts
  /// rather than from a list of our own.
  List<GlitchMenuItem> _strategyMenu(ProviderWithServers group) {
    final translations = context.t;
    final available = ref.watch(availableEnginesProvider).value ?? const {};
    final engine = engineForGroup(
      protocols: group.servers.map((server) => server.protocol),
      available: available,
    );
    final strategies = <String?>[
      null,
      if (engine != null) ...balancerStrategiesFor(engine),
    ];

    return [
      for (final strategy in strategies)
        GlitchMenuItem(
          label: balancerStrategyText(strategy, translations),
          checked: group.provider.balancerStrategy == strategy,
          onSelected: () async {
            final report = repositoryFailureReporter(context);
            report(
              await ref
                  .read(configRepositoryProvider)
                  .setBalancerStrategy(group.provider.id, strategy),
            );
          },
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final translations = context.t;
    final groups = ref.watch(configGroupsProvider);

    if (groups case AsyncValue(:final error?)) {
      return StoreFailureCard(error: error);
    }
    final group =
        groups.value
            ?.where((candidate) => candidate.provider.id == widget.providerId)
            .firstOrNull;
    if (group == null) return const Center(child: GlitchLoader());

    final provider = group.provider;
    final name = providerDisplayName(translations, provider);
    final subscription = ref.watch(subscriptionsProvider).value?[provider.id];
    final home = ref.watch(homeControllerProvider);
    final searching = _query.trim().isNotEmpty;
    final servers = serversByPing([
      for (final server in group.servers)
        if (serverMatchesQuery(server, _query)) server,
    ]);
    final mine = provider.kind == ProviderKind.manual;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: tokens.metrics.spacingSm,
      children: [
        if (!mine && subscription != null)
          SubscriptionSummary(
            subscription: subscription,
            now: widget.now,
            refreshing: home.refreshing.contains(provider.id),
            measuring: home.pinging.contains(provider.id),
            onRefresh: () => _refresh(provider.id),
            onMeasurePings: () => _measure(provider.id),
            onOpenAccount: _opener(subscription.webPageUrl),
            onOpenSupport: _opener(subscription.supportUrl),
          ),
        GlitchSearchField(
          placeholder: translations.serverSelection.search.inProvider(
            provider: name,
          ),
          onChanged: (query) => setState(() => _query = query),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: tokens.metrics.spacingXs,
          children: [
            if (!searching && group.servers.length > 1)
              AutoChoiceRow(
                title: translations.serverSelection.auto.title,
                caption: translations.serverSelection.auto.inProvider(
                  provider: name,
                ),
                pingMilliseconds: bestPingOf(group.servers),
                menuItems: _strategyMenu(group),
                selected: home.selectedBalancerProviderId == provider.id,
                onTap:
                    () => _pick(
                      context,
                      ref,
                      widget.onPicked,
                      (controller) => controller.selectBalancer(provider.id),
                    ),
              ),
            for (final server in servers)
              ServerChoiceRow(
                name: server.name,
                protocol: server.protocol,
                transport: server.transport,
                countryCode: server.countryCode,
                pingMilliseconds: server.lastPingMs,
                selected: home.selectedServerId == server.id,
                menuItems: mine ? _serverMenu(server) : const [],
                renaming: _renamingServerId == server.id,
                onRenamed: (renamed) => _commitRename(server.id, renamed),
                onRenameCancelled: () => _rename(null),
                onTap:
                    () => _pick(
                      context,
                      ref,
                      widget.onPicked,
                      (controller) => controller.selectServer(server.id),
                    ),
              ),
          ],
        ),
      ],
    );
  }

  VoidCallback? _opener(String? url) =>
      url == null ? null : () => openExternalUrl(url);

  List<GlitchMenuItem> _serverMenu(SavedServer server) {
    final tokens = context.tokens;
    final translations = context.t;

    return [
      GlitchMenuItem(
        icon: tokens.icons.rename,
        label: translations.home.rename,
        onSelected: () => _rename(server.id),
      ),
      GlitchMenuItem(
        icon: tokens.icons.delete,
        label: translations.home.delete,
        danger: true,
        onSelected: () => _delete(server),
      ),
    ];
  }
}
