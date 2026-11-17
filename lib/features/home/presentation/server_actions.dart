// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/server_display_name.dart';
import '../../../core/l10n/failure_text.dart';
import '../../../core/layout/shell_mode.dart';
import '../../../core/result.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/failure_reporter.dart';
import '../../../core/ui/glitch_container_route.dart';
import '../../../core/ui/glitch_dialog.dart';
import '../../../core/ui/glitch_options_menu.dart';
import '../../../core/ui/glitch_toast.dart';
import '../../../core/utils/open_url.dart';
import '../../../data/data_providers.dart';
import '../../../data/db/app_database.dart';
import '../../../data/db/tables.dart';
import '../../../data/repositories/subscription_repository.dart';
import '../../../i18n/translations.g.dart';
import '../application/home_notifier.dart';

/// What the menus of a provider and of a server do, shared by the picker's rows
/// (K10, K11) and the advanced servers table (K12): each reads what it needs
/// before its first await, so a menu that closes its own row does not leave it
/// reading a dead context.

/// The F13 dialog that guards a delete: nothing is deleted from a menu itself.
Future<bool> confirmDelete(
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

Future<void> renameProvider(
  BuildContext context,
  WidgetRef ref,
  int providerId,
  String name,
) async {
  final report = repositoryFailureReporter(context);
  final repository = ref.read(configRepositoryProvider);
  report(await repository.renameProvider(providerId, name));
}

Future<void> renameServer(
  BuildContext context,
  WidgetRef ref,
  int serverId,
  String name,
) async {
  final report = repositoryFailureReporter(context);
  final repository = ref.read(configRepositoryProvider);
  report(await repository.renameServer(serverId, name));
}

/// The pulse of K11's head and of K12's group header.
Future<void> measureProviderPings(
  BuildContext context,
  WidgetRef ref,
  int providerId,
) async {
  final report = repositoryFailureReporter(context);
  final controller = ref.read(homeControllerProvider.notifier);
  report(await controller.measurePings(providerId));
}

Future<void> deleteProvider(
  BuildContext context,
  WidgetRef ref,
  ConfigProvider provider,
  String name,
) async {
  final report = repositoryFailureReporter(context);
  final controller = ref.read(homeControllerProvider.notifier);
  if (!await confirmDelete(context, name, provider: true)) return;
  report(await controller.deleteProvider(provider.id));
}

/// A deleted server can be brought back from the toast for a few seconds.
Future<void> deleteServer(
  BuildContext context,
  WidgetRef ref,
  SavedServer server,
) async {
  final controller = ref.read(homeControllerProvider.notifier);
  final translations = context.t;
  final toasts = GlitchToastMessenger.maybeOf(context);
  final report = repositoryFailureReporter(context);
  final name = serverDisplayName(server);
  if (!await confirmDelete(context, name, provider: false)) return;

  final result = await controller.deleteServer(server.id);
  switch (result) {
    case Err():
      report(result);
    case Ok(value: final deleted):
      toasts?.show(
        type: GlitchToastType.success,
        message: translations.home.deleteServer.message,
        actionLabel: translations.home.deleteServer.undo,
        onAction: () async => report(await controller.restoreServer(deleted)),
      );
  }
}

Future<void> refreshProvider(
  BuildContext context,
  WidgetRef ref,
  int providerId,
) async {
  final controller = ref.read(homeControllerProvider.notifier);
  final translations = context.t;
  final toasts = GlitchToastMessenger.maybeOf(context);
  final report = repositoryFailureReporter(context);
  final result = await controller.refreshSubscription(providerId);

  report(result);
  if (result case Ok(:final value) when value.fetchFailed) {
    toasts?.show(
      type: GlitchToastType.error,
      message: translations.serverSelection.updateAllFailed(n: 1),
    );
  }
  if (result case Ok(:final value) when value.isNotEmpty) {
    toasts?.show(
      type: GlitchToastType.warning,
      // The toast cuts its tail, so what matters most comes first: how many
      // entries were refused, then the profile, then as many entries as fit.
      message: [
        if (value.refused.isNotEmpty)
          translations.addConfig.rejected(count: value.refused.length),
        if (value.routingRefused case final profile?)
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

/// The reset of the lists' head and the pull of the phone's lists. Only the
/// number of subscriptions that could not be updated is said, and only when
/// there is one; what a provider refused of its entries is said by that
/// provider's own refresh.
Future<void> refreshEverySubscription(
  BuildContext context,
  HomeController controller,
) async {
  final translations = context.t;
  final toasts = GlitchToastMessenger.maybeOf(context);
  final report = repositoryFailureReporter(context);
  final result = await controller.refreshEverySubscription();

  switch (result) {
    case Err():
      report(result);
    case Ok(value: final failed) when failed > 0:
      toasts?.show(
        type: GlitchToastType.error,
        message: translations.serverSelection.updateAllFailed(n: failed),
      );
    case Ok():
      break;
  }
}

/// The pulse of the lists' head: every provider's servers, measured in turn.
Future<void> measureEveryProviderPings(
  BuildContext context,
  HomeController controller,
) async {
  final report = repositoryFailureReporter(context);
  report(await controller.measureEveryProviderPings());
}

/// F18's menu of a provider: Rename for the user's own group, Account and
/// Support where the subscription gave a link, Details for a subscription, and
/// Delete, always last.
List<GlitchMenuItem> providerMenu(
  BuildContext context, {
  required ConfigProvider provider,
  required SubscriptionWithProvider? subscription,
  required String name,
  required VoidCallback onRename,
  required VoidCallback onDelete,
  required VoidCallback onDetails,
}) {
  final tokens = context.tokens;
  final translations = context.t;
  final account = subscription?.webPageUrl;
  final support = subscription?.supportUrl;

  return [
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
    if (provider.kind == ProviderKind.subscription)
      GlitchMenuItem(
        icon: tokens.icons.details,
        label: translations.serverSelection.details,
        onSelected: onDetails,
      ),
    if (provider.deletable)
      GlitchMenuItem(
        icon: tokens.icons.delete,
        label: translations.home.delete,
        danger: true,
        onSelected: onDelete,
      ),
  ];
}

/// [onUnmarking] runs first when the server is a favourite, so a list that
/// keeps an unstarred row can note it before the store answers.
Future<void> toggleServerFavourite(
  BuildContext context,
  WidgetRef ref,
  SavedServer server, {
  VoidCallback? onUnmarking,
}) async {
  if (server.favourite) onUnmarking?.call();
  final report = repositoryFailureReporter(context);
  report(
    await ref.read(configRepositoryProvider).toggleServerFavourite(server.id),
  );
}

/// «Check ping»: one server's own latency. The row shows the loader in its
/// ping slot while it runs, and the list is not re-sorted.
Future<void> measureServerPing(
  BuildContext context,
  WidgetRef ref,
  SavedServer server,
) async {
  final report = repositoryFailureReporter(context);
  final controller = ref.read(homeControllerProvider.notifier);
  report(await controller.measureServerPing(server));
}

/// Pings [servers] one after another, so the core is never asked for two runs
/// at once, and stops at the first failure to store a result.
Future<void> measureServersOneByOne(
  BuildContext context,
  WidgetRef ref,
  List<SavedServer> servers,
) async {
  final report = repositoryFailureReporter(context);
  final controller = ref.read(homeControllerProvider.notifier);
  for (final server in servers) {
    if (!context.mounted) return;
    final result = await controller.measureServerPing(server);
    report(result);
    if (result case Err()) return;
  }
}

/// A list that pings its favourites one server at a time keeps [pingingFavourites]
/// true for the whole run, so the head's loader does not blink between two.
mixin FavouritesPing<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  bool pingingFavourites = false;

  /// The loader of a favourites head: the whole run, or any one server's ping.
  bool measuringFavourites(HomeState home, List<SavedServer> servers) =>
      pingingFavourites ||
      servers.any((server) => home.pingingServers.contains(server.id));

  Future<void> pingFavourites(List<SavedServer> servers) async {
    setState(() => pingingFavourites = true);
    try {
      await measureServersOneByOne(context, ref, servers);
    } finally {
      if (mounted) setState(() => pingingFavourites = false);
    }
  }
}

/// F18's menu of a server: the favourite in words and «Check ping», then, for a
/// server the user pasted, Rename, Share and Delete. A server of a provider
/// passes none of the three.
List<GlitchMenuItem> serverMenu(
  BuildContext context, {
  required bool favourite,
  required VoidCallback onToggleFavourite,
  required VoidCallback onCheckPing,
  VoidCallback? onRename,
  VoidCallback? onShare,
  VoidCallback? onDelete,
}) {
  final tokens = context.tokens;
  final translations = context.t;

  return [
    GlitchMenuItem(
      icon: favourite ? tokens.icons.favourite : tokens.icons.favouriteOutline,
      label:
          favourite
              ? translations.serverSelection.serverMenu.removeFavourite
              : translations.serverSelection.serverMenu.addFavourite,
      onSelected: onToggleFavourite,
    ),
    GlitchMenuItem(
      icon: tokens.icons.measurePing,
      label: translations.serverSelection.serverMenu.checkPing,
      onSelected: onCheckPing,
    ),
    if (onRename != null)
      GlitchMenuItem(
        icon: tokens.icons.rename,
        label: translations.home.rename,
        onSelected: onRename,
      ),
    if (onShare != null)
      GlitchMenuItem(
        icon: tokens.icons.share,
        label: translations.serverSelection.share,
        onSelected: onShare,
      ),
    if (onDelete != null)
      GlitchMenuItem(
        icon: tokens.icons.delete,
        label: translations.home.delete,
        danger: true,
        onSelected: onDelete,
      ),
  ];
}
