// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/open_kill_switch_setting.dart';
import '../../../core/l10n/failure_text.dart';
import '../../../core/l10n/update_route_text.dart';
import '../../../core/layout/shell_mode.dart';
import '../../../core/result.dart';
import '../../../core/theme/glitch_tokens.dart';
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
import '../../../data/net/response_policy.dart';
import '../../../data/repositories/repository_failure.dart';
import '../../../data/repositories/server_group.dart';
import '../../../data/repositories/subscription_repository.dart';
import '../../../data/server_display_name.dart';
import '../../../data/vpn/windows_kill_switch.dart';
import '../../../i18n/translations.g.dart';
import '../../notifications/application/notices.dart';
import '../../notifications/presentation/notice_toast.dart';
import '../application/home_notifier.dart';
import '../application/let_through_offer.dart';
import 'held_download.dart';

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
/// reached. [toastsFetchFailure] false leaves that toast to the caller, which
/// says it in its own place. [letThrough] is the person's leave to pass the kill
/// switch once; where the kill switch is why nothing came, the toast is
/// [HeldDownload]'s in every place.
Future<bool> refreshProvider(
  BuildContext context,
  int providerId, {
  FetchLeave? letThrough,
  bool toastsFetchFailure = true,
  VoidCallback? onUpdated,
}) {
  final container = ProviderScope.containerOf(context, listen: false);
  final translations = context.t;
  final toasts = GlitchToastMessenger.maybeOf(context);
  final report = repositoryFailureReporter(context);
  final showHeld = _heldToast(context);
  final subscriptions = container.read(subscriptionsProvider).value;

  Future<bool> update(FetchLeave? leave) async {
    final result = await container
        .read(homeControllerProvider.notifier)
        .refreshSubscription(providerId, letThrough: leave);
    final (:refused, :failed, :unanswered) = switch (result) {
      Err(failure: KillSwitchHolding()) => (
        refused: true,
        failed: false,
        unanswered: false,
      ),
      Err() => (refused: false, failed: false, unanswered: false),
      Ok(:final value) => (
        refused: false,
        failed: value.fetchFailed,
        unanswered: value.unanswered,
      ),
    };
    // A provider that refused has answered: leave to ask it changes nothing.
    final held =
        refused || unanswered || leave?.end != null
            ? await readHeldUpdate(
              container,
              translations,
              providerId,
              refused: refused,
              last: leave,
            )
            : null;
    if (held != null) {
      showHeld(held, onAgain: (leave) => unawaited(update(leave)));
      return false;
    }
    report(result);
    if (result case Ok(:final value)) {
      toastRefusals(
        toasts,
        translations,
        value,
        container: container,
        subscriptions: subscriptions,
        failed: failed && toastsFetchFailure ? 1 : 0,
      );
      if (!failed) onUpdated?.call();
    }
    return failed;
  }

  return update(letThrough);
}

/// Shows what the kill switch holds with its one button. A press that asks
/// again gives the leave it asks with, null where nothing holds by then.
void Function(HeldDownload held, {ValueChanged<FetchLeave?>? onAgain})
_heldToast(BuildContext context) {
  final container = ProviderScope.containerOf(context, listen: false);
  final navigator = Navigator.of(context);
  final toasts = GlitchToastMessenger.maybeOf(context);
  const topic = 'kill-switch-update';
  return (held, {onAgain}) {
    toasts?.dismissTopic(topic);
    toasts?.show(
      type: GlitchToastType.warning,
      topic: topic,
      message: [held.title, held.detail].nonNulls.join('\n'),
      actionLabel: held.button,
      onAction: () {
        if (held.opensSetting) {
          openKillSwitchSetting(container, navigator);
          return;
        }
        final origins = held.origins;
        onAgain?.call(
          origins != null && container.read(letThroughOfferedProvider)
              ? FetchLeave(origins)
              : null,
        );
      },
    );
  };
}

/// Says what an update refused, when it refused anything, after how many
/// subscriptions [failed]: a second toast would take the place of the first.
void toastRefusals(
  GlitchToastMessenger? toasts,
  Translations translations,
  RefreshRefusals refusals, {
  ProviderContainer? container,
  required Map<int, SubscriptionWithProvider>? subscriptions,
  int failed = 0,
}) {
  for (final entry in refusals.fetches.entries) {
    if (entry.value == null) {
      toasts?.dismissTopic(updateFailureTopic(entry.key));
    }
  }
  final failedFetch =
      failed == 1
          ? refusals.fetches.entries
              .where((entry) => entry.value != null)
              .singleOrNull
          : null;
  final topic =
      failedFetch == null ? null : updateFailureTopic(failedFetch.key);
  var showCount = failed > 1 || (failed == 1 && !refusals.createdRefusalNotice);
  if (failedFetch
      case MapEntry(key: final id, value: FetchFailure(status: final status?))
      when showCount &&
          container != null &&
          SubscriptionRepository.isDefinitiveRefusal(status)) {
    final notice =
        container
            .read(noticeItemsProvider)
            .value
            ?.where(
              (item) =>
                  item.providerId == id &&
                  item.kind == NoticeKind.updateRefused &&
                  item.withdrawnAt == null,
            )
            .firstOrNull;
    if (notice != null) {
      container.read(noticeArrivalsProvider).add([notice]);
      showCount = false;
    } else if (subscriptions?[id] case final subscription?) {
      if (topic != null) toasts?.dismissTopic(topic);
      toasts?.show(
        topic: topic,
        type: GlitchToastType.error,
        title: displayedText(subscription.providerName),
        message: translations.notificationCentre.kind.refused.text,
      );
      showCount = false;
    }
  }
  if (refusals.isEmpty && !showCount) return;
  String namesOf(Iterable<int> ids) => {
    for (final id in ids)
      if (subscriptions?[id] case final subscription?)
        displayedText(subscription.providerName),
  }.join(', ');
  final unreadNames = namesOf(refusals.refusedProviderIds);
  final failedNames = namesOf([
    for (final entry in refusals.fetches.entries)
      if (entry.value != null) entry.key,
  ]);
  toasts?.show(
    topic: showCount && refusals.isEmpty ? topic : null,
    type: showCount ? GlitchToastType.error : GlitchToastType.warning,
    // The toast is cut at its last line, so what matters most comes first.
    message: [
      if (showCount) ...[
        if (unreadNames.isNotEmpty && failedNames.isNotEmpty) failedNames,
        translations.serverSelection.updateAllFailed(n: failed),
        if (chosenUpdateRouteLabel(translations, refusals.chosenRoute)
            case final route?)
          '${translations.settings.updates.title} · $route',
      ],
      if (unreadNames.isNotEmpty) unreadNames,
      if (refusals.refused.isNotEmpty)
        translations.addConfig.rejected(count: refusals.refused.length),
      if (refusals.routingRefused case final profile?)
        profile.localized(translations),
      for (final failure in refusals.refused
          .where((failure) => failure.hasEntryName)
          .take(GlitchToast.maxLines))
        translations.addConfig.rejectedEntry(
          entry: failure.entry,
          reason: failure.localized(translations),
        ),
    ].take(GlitchToast.maxLines).join('\n'),
  );
}

/// The reset of the lists' head and the pull of the phone's lists. The number of
/// subscriptions that could not be updated is said when there is one, and what
/// the answers refused as after an update of one. The Windows kill switch lets
/// one download past at a press, so the only subscription there is updated as
/// from its own button, which offers that, and over several the toast leads to
/// the switch.
Future<void> refreshEverySubscription(
  BuildContext context,
  HomeController controller,
) async {
  final translations = context.t;
  final toasts = GlitchToastMessenger.maybeOf(context);
  final report = repositoryFailureReporter(context);
  final container = ProviderScope.containerOf(context, listen: false);
  final subscriptions = container.read(subscriptionsProvider).value;
  final stored = subscriptions?.keys ?? const [];
  if (defaultTargetPlatform == TargetPlatform.windows && stored.length == 1) {
    await refreshProvider(context, stored.single);
    return;
  }
  final showHeld = _heldToast(context);
  final result = await controller.refreshEverySubscription();

  switch (result) {
    case Err(failure: KillSwitchHolding()):
      showHeld(
        heldDownload(
          translations,
          origin: null,
          held: true,
          offered: false,
          holds: true,
        )!,
      );
    case Err():
      report(result);
    case Ok(value: (:final failed, :final refusals)):
      toastRefusals(
        toasts,
        translations,
        refusals,
        container: container,
        subscriptions: subscriptions,
        failed: failed,
      );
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
