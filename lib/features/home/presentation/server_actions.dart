// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/open_kill_switch_setting.dart';
import '../../../data/server_display_name.dart';
import '../../../core/l10n/failure_text.dart';
import '../../../core/layout/shell_mode.dart';
import '../../../core/result.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/app_icons.dart';
import '../../../core/ui/failure_reporter.dart';
import '../../../core/ui/glitch_container_route.dart';
import '../../../core/ui/glitch_dialog.dart';
import '../../../core/ui/glitch_options_menu.dart';
import '../../../core/ui/glitch_toast.dart';
import '../../../core/utils/open_url.dart';
import '../../../core/utils/untrusted_input.dart';
import '../../../data/data_providers.dart';
import '../../../data/db/app_database.dart';
import '../../../data/db/tables.dart';
import '../../../data/live_session.dart';
import '../../../data/net/fetch_leave.dart';
import '../../../data/repositories/repository_failure.dart';
import '../../../data/repositories/server_group.dart';
import '../../../data/repositories/subscription_repository.dart';
import '../../../data/vpn/windows_kill_switch.dart';
import '../../../i18n/translations.g.dart';
import '../application/home_notifier.dart';
import '../application/kill_switch_step.dart';
import '../application/let_through_offer.dart';
import '../application/subscription_updates.dart';
import 'kill_switch_words.dart';

/// What the menus of a provider and of a server do, shared by the picker's rows
/// (K10, K11) and the advanced servers table (K12): each reads what it needs
/// before its first await, so a menu that closes its own row does not leave it
/// reading a dead context.

/// The session confirming a delete ends, as the question words it.
enum SessionEnd { vpn, vpnUnderKillSwitch, proxy }

SessionEnd _sessionEnd(WidgetRef ref) {
  if (ref.read(statusModeProvider) != ConnectionMode.vpn) {
    return SessionEnd.proxy;
  }
  final blocksAfter =
      defaultTargetPlatform == TargetPlatform.windows &&
      ref.read(windowsKillSwitchProvider).on;
  return blocksAfter ? SessionEnd.vpnUnderKillSwitch : SessionEnd.vpn;
}

/// The F13 dialog that guards a delete: nothing is deleted from a menu itself.
/// With [ends] the body says what confirming does to the connection.
Future<bool> confirmDelete(
  BuildContext context,
  String name, {
  required bool provider,
  SessionEnd? ends,
}) {
  final translations = context.t;
  final words = translations.home.confirmDelete;

  return showGlitchDialog(
    context,
    title:
        provider
            ? translations.home.confirmDelete.providerTitle
            : translations.home.confirmDelete.serverTitle,
    body: switch ((provider, ends)) {
      (true, null) => words.providerBody,
      (true, SessionEnd.vpn) => words.providerInUseBody,
      (true, SessionEnd.vpnUnderKillSwitch) =>
        words.providerInUseKillSwitchBody,
      (true, SessionEnd.proxy) => words.providerInUseProxyBody,
      (false, null) => null,
      (false, SessionEnd.vpn) => words.serverInUseBody,
      (false, SessionEnd.vpnUnderKillSwitch) => words.serverInUseKillSwitchBody,
      (false, SessionEnd.proxy) => words.serverInUseProxyBody,
    },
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

/// Ends the session ahead of deleting what it stands on. A stop that fails
/// leaves the session on record, and the delete is then refused and told.
Future<void> _endSessionForDelete(HomeController controller) async {
  try {
    await controller.disconnect();
  } on Object catch (error) {
    debugPrint('Disconnect before delete failed: ${error.runtimeType}');
  }
}

/// Asks, then deletes, ending the session first where it runs through the
/// provider; answers whether the provider went.
Future<bool> deleteProvider(
  BuildContext context,
  WidgetRef ref,
  ConfigProvider provider,
  String name,
) async {
  final report = repositoryFailureReporter(context);
  final controller = ref.read(homeControllerProvider.notifier);
  final container = ProviderScope.containerOf(context, listen: false);
  bool inUse() =>
      container
          .read(serverGroupsProvider())
          .value
          ?.where((group) => group.provider?.id == provider.id)
          .expand((group) => group.servers)
          .any(container.read(activeConnectionProvider).carries) ??
      false;
  final ends = inUse() ? _sessionEnd(ref) : null;
  if (!await confirmDelete(context, name, provider: true, ends: ends)) {
    return false;
  }
  if (inUse()) await _endSessionForDelete(controller);
  final result = await controller.deleteProvider(provider.id);
  report(result);
  return switch (result) {
    Ok() => true,
    Err() => false,
  };
}

/// Asks, then deletes, ending the session first where it runs through the
/// server; answers whether the server went. With [undoable] a
/// deleted server can be brought back from the toast for a few seconds; the
/// television, which has no toast to reach, passes false.
Future<bool> deleteServer(
  BuildContext context,
  WidgetRef ref,
  SavedServer server, {
  bool undoable = true,
}) async {
  final controller = ref.read(homeControllerProvider.notifier);
  final translations = context.t;
  final toasts = GlitchToastMessenger.maybeOf(context);
  final report = repositoryFailureReporter(context);
  final undo = ref.read(serverUndoProvider.notifier);
  final name = serverDisplayName(server);
  final active = ref.read(activeConnectionProvider);
  final ends = active.carries(server) ? _sessionEnd(ref) : null;
  if (!await confirmDelete(context, name, provider: false, ends: ends)) {
    return false;
  }
  if (active.carries(server)) await _endSessionForDelete(controller);

  final release = undoable && toasts != null ? undo.hold() : null;
  final result = await controller.deleteServer(server.id);
  switch (result) {
    case Err():
      release?.call();
      report(result);
      return false;
    case Ok(value: final deleted):
      if (undoable) {
        toasts?.show(
          type: GlitchToastType.success,
          message: translations.home.deleteServer.message,
          actionLabel: translations.home.deleteServer.undo,
          onDiscard: release,
          onAction: () async {
            try {
              final restored = await controller.restoreServer(deleted);
              report(restored);
              if (restored case Ok()) await undo.untilListed(deleted);
            } finally {
              release?.call();
            }
          },
        );
      }
      return true;
  }
}

/// Fetches the geo files the user's own rules wait for, or says why not.
void refreshOwnGeoFiles(BuildContext context, WidgetRef ref) =>
    repositoryFailureReporter(context)(
      ref.read(homeControllerProvider.notifier).refreshOwnGeoFiles(),
    );

/// Updates one subscription and answers whether its address could not be
/// reached. [letThrough] is the person's leave to pass the kill switch once.
/// What went wrong is a toast unless it is [saidInPlace]; where the kill switch
/// holds the download, that toast carries the add stepper's words and button.
Future<bool> refreshProvider(
  BuildContext context,
  WidgetRef ref,
  int providerId, {
  FetchLeave? letThrough,
  bool saidInPlace = false,
  VoidCallback? onUpdated,
}) => _UpdateReport.of(
  context,
  onUpdated: onUpdated,
).update(providerId, letThrough: letThrough, saidInPlace: saidInPlace);

/// Updates subscriptions and says what came of it. It reads the tree once, so a
/// toast's button works after the place that asked is gone.
class _UpdateReport {
  _UpdateReport.of(BuildContext context, {this.onUpdated})
    : _container = ProviderScope.containerOf(context, listen: false),
      _navigator = Navigator.of(context),
      _translations = context.t,
      _icons = context.tokens.icons,
      _toasts = GlitchToastMessenger.maybeOf(context),
      _report = repositoryFailureReporter(context);

  final ProviderContainer _container;
  final NavigatorState _navigator;
  final Translations _translations;
  final AppIcons _icons;
  final GlitchToastMessenger? _toasts;
  final FailureReport<RepositoryFailure> _report;

  /// Runs once the servers have come, by a press on a toast of this update too.
  final VoidCallback? onUpdated;

  Future<bool> update(
    int providerId, {
    FetchLeave? letThrough,
    bool saidInPlace = false,
  }) async {
    final updates = _container.read(subscriptionUpdatesProvider.notifier);
    final result =
        letThrough == null
            ? await updates.update(providerId)
            : await updates.letThrough(providerId, letThrough);

    switch (result) {
      case Err(failure: KillSwitchHolding()):
        if (!saidInPlace) await killSwitchHeld(providerId);
        return false;
      case Err():
        _report(result);
        return false;
      case Ok(:final value):
        if (value.fetchFailed && !saidInPlace) {
          await _fetchFailed(providerId, value);
        }
        if (value.isNotEmpty) _entriesRefused(value);
        if (!value.fetchFailed) onUpdated?.call();
        return value.fetchFailed;
    }
  }

  Future<void> _fetchFailed(int providerId, RefreshRefusals value) async {
    if (value.letThroughEnd != null || value.unanswered) {
      final heldUpdate = await readUpdatePastKillSwitch(
        _container,
        providerId,
        unanswered: value.unanswered,
      );
      if (heldUpdate != null) return _killSwitch(providerId, heldUpdate);
    }
    _toasts?.show(
      type: GlitchToastType.error,
      message: _translations.serverSelection.updateAllFailed(n: 1),
    );
  }

  void _entriesRefused(RefreshRefusals value) => _toasts?.show(
    type: GlitchToastType.warning,
    // The toast is cut at its last line, so what matters most comes first.
    message: [
      if (value.refused.isNotEmpty)
        _translations.addConfig.rejected(count: value.refused.length),
      if (value.routingRefused case final profile?)
        profile.localized(_translations),
      for (final failure in value.refused.take(GlitchToast.maxLines))
        _translations.addConfig.rejectedEntry(
          entry: displayedText(
            clippedToLength(failure.entry, maximum: maximumDisplayedText),
          ),
          reason: failure.localized(_translations),
        ),
    ].take(GlitchToast.maxLines).join('\n'),
  );

  /// The kill switch refused an update of [providerId], or of several, where it
  /// is null: one press lets one download through, so there it leads to the
  /// switch.
  Future<void> killSwitchHeld(int? providerId) async {
    final heldUpdate =
        providerId == null
            ? (step: const DownloadHeld(), leave: null)
            : await readUpdatePastKillSwitch(_container, providerId);
    if (heldUpdate != null) _killSwitch(providerId, heldUpdate);
  }

  void _killSwitch(int? providerId, UpdatePastKillSwitch heldUpdate) {
    final words = killSwitchWords(_translations, heldUpdate.step);
    if (words == null) return;
    void updateAgain({FetchLeave? leave}) {
      if (providerId != null) {
        unawaited(update(providerId, letThrough: leave));
      }
    }

    final button = killSwitchButton(
      _translations,
      _icons,
      heldUpdate.step,
      // The block can be gone by the press: the update is then an ordinary one.
      onLetThrough: () {
        final offered = _container.read(
          letThroughOfferedProvider(afterFailedFetch: true),
        );
        updateAgain(leave: offered ? heldUpdate.leave : null);
      },
      onTryAgain: updateAgain,
      onOpenSetting: () => openKillSwitchSetting(_container, _navigator),
    );
    _toasts?.dismissTopic(_killSwitchTopic);
    _toasts?.show(
      type: GlitchToastType.warning,
      topic: _killSwitchTopic,
      message: [words.title, words.detail].nonNulls.join('\n'),
      actionLabel: button.label,
      onAction: button.onPressed,
    );
  }

  static const _killSwitchTopic = 'kill-switch-update';
}

/// The reset of the lists' head and the pull of the phone's lists. Only the
/// number of subscriptions that could not be updated is said, and only when
/// there is one; what a provider refused of its entries is said by that
/// provider's own refresh. The kill switch lets one download past at a press, so
/// that is offered where there is one subscription.
Future<void> refreshEverySubscription(
  BuildContext context,
  HomeController controller,
) async {
  final translations = context.t;
  final toasts = GlitchToastMessenger.maybeOf(context);
  final report = repositoryFailureReporter(context);
  final update = _UpdateReport.of(context);
  final container = ProviderScope.containerOf(context, listen: false);
  final result = await controller.refreshEverySubscription();

  switch (result) {
    case Err(failure: KillSwitchHolding()):
      final held = container.read(subscriptionsProvider).value?.keys;
      await update.killSwitchHeld(held?.length == 1 ? held!.single : null);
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
/// Support where [subscription] gave a link, Details and Send to TV for a
/// subscription, and Delete, always last. An item whose callback is null is
/// left out, and a caller with no browser passes no [subscription].
List<GlitchMenuItem> providerMenu(
  BuildContext context, {
  required ConfigProvider provider,
  required SubscriptionWithProvider? subscription,
  VoidCallback? onRename,
  VoidCallback? onDelete,
  VoidCallback? onDetails,
  VoidCallback? onSendToTv,
}) {
  final tokens = context.tokens;
  final translations = context.t;
  final account = subscription?.webPageUrl;
  final support = subscription?.supportUrl;

  return [
    if (provider.kind == ProviderKind.manual && onRename != null)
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
    if (provider.kind == ProviderKind.subscription && onDetails != null)
      GlitchMenuItem(
        icon: tokens.icons.details,
        label: translations.serverSelection.details,
        onSelected: onDetails,
      ),
    if (provider.kind == ProviderKind.subscription && onSendToTv != null)
      _sendToTvItem(context, onSendToTv),
    if (provider.deletable && onDelete != null)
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

Future<void> measureGroupPings(
  BuildContext context,
  WidgetRef ref,
  GroupKey group,
) async {
  final report = repositoryFailureReporter(context);
  final controller = ref.read(homeControllerProvider.notifier);
  report(await controller.measureGroupPings(group));
}

/// F18's menu of a server: the favourite in words and «Check ping», then, for a
/// server the user pasted, Rename, Edit config, Share, Send to TV and Delete.
/// A server of a provider passes none of those.
List<GlitchMenuItem> serverMenu(
  BuildContext context, {
  required bool favourite,
  required VoidCallback onToggleFavourite,
  required VoidCallback onCheckPing,
  VoidCallback? onRename,
  VoidCallback? onEditConfig,
  VoidCallback? onShare,
  VoidCallback? onSendToTv,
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
    ..._ownServerItems(
      context,
      onRename: onRename,
      onEditConfig: onEditConfig,
      onShare: onShare,
      onSendToTv: onSendToTv,
      onDelete: onDelete,
    ),
  ];
}

/// The menu of a server of the user's own on a row that already carries the
/// star and the ping button: Rename, Edit config, Share and Delete, for a
/// shell that cannot send to a TV.
List<GlitchMenuItem> ownServerMenu(
  BuildContext context, {
  required VoidCallback onRename,
  required VoidCallback onEditConfig,
  required VoidCallback onShare,
  required VoidCallback onDelete,
}) => _ownServerItems(
  context,
  onRename: onRename,
  onEditConfig: onEditConfig,
  onShare: onShare,
  onDelete: onDelete,
);

List<GlitchMenuItem> _ownServerItems(
  BuildContext context, {
  VoidCallback? onRename,
  VoidCallback? onEditConfig,
  VoidCallback? onShare,
  VoidCallback? onSendToTv,
  VoidCallback? onDelete,
}) {
  final tokens = context.tokens;
  final translations = context.t;

  return [
    if (onRename != null)
      GlitchMenuItem(
        icon: tokens.icons.rename,
        label: translations.home.rename,
        onSelected: onRename,
      ),
    if (onEditConfig != null)
      GlitchMenuItem(
        icon: tokens.icons.editConfig,
        label: translations.serverSelection.serverMenu.editConfig,
        onSelected: onEditConfig,
      ),
    if (onShare != null)
      GlitchMenuItem(
        icon: tokens.icons.share,
        label: translations.serverSelection.share,
        onSelected: onShare,
      ),
    if (onSendToTv != null) _sendToTvItem(context, onSendToTv),
    if (onDelete != null)
      GlitchMenuItem(
        icon: tokens.icons.delete,
        label: translations.home.delete,
        danger: true,
        onSelected: onDelete,
      ),
  ];
}

GlitchMenuItem _sendToTvItem(BuildContext context, VoidCallback onSelected) =>
    GlitchMenuItem(
      icon: context.tokens.icons.sendToTv,
      label: context.t.deviceLink.sendToTv,
      onSelected: onSelected,
    );
