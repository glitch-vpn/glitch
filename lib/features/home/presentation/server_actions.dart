// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/open_kill_switch_setting.dart';
import '../../../core/format/notice_markup.dart';
import '../../../core/l10n/failure_text.dart';
import '../../../core/l10n/no_servers_text.dart';
import '../../../core/l10n/update_route_text.dart';
import '../../../core/layout/shell_mode.dart';
import '../../../core/result.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/failure_reporter.dart';
import '../../../core/ui/glitch_container_route.dart';
import '../../../core/ui/glitch_content_warning.dart';
import '../../../core/ui/glitch_dialog.dart';
import '../../../core/ui/glitch_options_menu.dart';
import '../../../core/ui/glitch_toast.dart';
import '../../../core/utils/open_url.dart';
import '../../../data/connect_cause.dart';
import '../../../data/data_providers.dart';
import '../../../data/db/app_database.dart';
import '../../../data/db/tables.dart';
import '../../../data/live_session.dart';
import '../../../data/net/fetch_leave.dart';
import '../../../data/repositories/notice_repository.dart';
import '../../../data/repositories/repository_failure.dart';
import '../../../data/repositories/server_group.dart';
import '../../../data/repositories/store_failure.dart';
import '../../../data/repositories/subscription_repository.dart';
import '../../../data/server_display_name.dart';
import '../../../data/vpn/windows_kill_switch.dart';
import '../../../i18n/translations.g.dart';
import '../../notifications/application/notices.dart';
import '../../notifications/presentation/notice_toast.dart';
import '../application/home_notifier.dart';
import '../application/subscription_status.dart';
import '../application/let_through_offer.dart';
import 'bypass_question.dart';
import 'held_download.dart';
import 'provider_words_card.dart';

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
void refreshOwnGeoFiles(BuildContext context, WidgetRef ref) => unawaited(
  ref
      .read(homeControllerProvider.notifier)
      .refreshOwnGeoFiles()
      .then(repositoryFailureReporter(context)),
);

/// Updates one subscription and answers whether its address could not be
/// reached. [toastsFetchFailure] false leaves that toast to the caller, which
/// says it in its own place. Behind the kill switch the subscription's own
/// servers are tried first; where none brings the update it asks, and once more
/// where the provider leads to another address over plain `http`; Cancel ends it
/// without a word. Where the kill switch is why nothing came, the toast is
/// [HeldDownload]'s in every place.
Future<bool> refreshProvider(
  BuildContext context,
  int providerId, {
  bool toastsFetchFailure = true,
  VoidCallback? onUpdated,
}) {
  final container = ProviderScope.containerOf(context, listen: false);
  final translations = context.t;
  final navigator = Navigator.of(context);
  final report = repositoryFailureReporter(context);
  final showHeld = _heldToast(context);
  final question = BypassKillSwitch(context);
  final subscriptions = container.read(subscriptionsProvider).value;

  late final Future<bool> Function({FetchLeave? last}) ask;

  bool tell(RefreshRefusals value) {
    if (value.skipped) return false;
    toastRefusals(
      navigator,
      {value.providerId ?? providerId: value},
      container: container,
      subscriptions: subscriptions,
      toastsFetchFailure: toastsFetchFailure,
    );
    if (!value.fetchFailed) onUpdated?.call();
    return value.fetchFailed;
  }

  Future<bool> update(FetchLeave? leave) async {
    final result = await container
        .read(homeControllerProvider.notifier)
        .refreshSubscription(providerId, letThrough: leave);
    if (leave?.end is NeedsOrigin) return ask(last: leave);
    final refused = switch (result) {
      Err(failure: KillSwitchHolding()) => true,
      _ => false,
    };
    final held =
        refused || leave?.end != null
            ? await readHeldUpdate(
              container,
              translations,
              providerId,
              last: leave,
            )
            : null;
    if (held != null) {
      showHeld(
        held,
        onAgain: (leave) => unawaited(leave == null ? ask() : update(leave)),
      );
      return false;
    }
    report(result);
    return switch (result) {
      Ok(:final value) => tell(value),
      Err() => false,
    };
  }

  ask = ({last}) async {
    if (defaultTargetPlatform != TargetPlatform.windows) return update(null);
    if (container
        .read(homeControllerProvider)
        .refreshing
        .contains(providerId)) {
      return false;
    }
    if (last == null) {
      final brought = await container
          .read(homeControllerProvider.notifier)
          .refreshWithoutAsking({providerId});
      if (brought.values.firstOrNull case final value?) return tell(value);
    }
    final String url;
    try {
      // The store itself: a new address can be there before the lists have it.
      url = await container
          .read(subscriptionRepositoryProvider)
          .subscriptionUrl(providerId);
    } on StoreFailure {
      // The update itself says what is wrong with the store.
      return update(null);
    }
    final answer = await question.askToUpdate(
      url,
      name: subscriptions?[providerId]?.providerName ?? Uri.parse(url).host,
      last: last,
    );
    return answer.isCancelled ? false : update(answer.leave);
  };

  return ask();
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
        onAgain?.call(
          container.read(letThroughOfferedProvider) ? held.leave() : null,
        );
      },
    );
  };
}

({String line, String tooltip}) refusalPreview(String text) {
  final words = plainNoticeText(text);
  return (line: noticeWithoutBreaks(words), tooltip: words);
}

/// What a page says of the last update of [providerId] where it failed. A plan
/// that lapsed is an update that came: the provider's figures tell it.
/// [onHome] leaves the lack of internet to Home's own line.
Widget? watchUpdateWarning(
  BuildContext context,
  WidgetRef ref,
  int providerId, {
  required bool onHome,
}) {
  final subscription = ref.watch(
    subscriptionsProvider.select((rows) => rows.value?[providerId]),
  );
  if (subscription == null) return null;
  switch (subscription.state) {
    case SubscriptionState.ok || SubscriptionState.paymentRequired:
      return null;
    case SubscriptionState.transient
        when subscription.noServers?.refusalReason != RefusalReason.tooLarge &&
            ref.watch(deviceOfflineProvider):
      return onHome
          ? null
          : GlitchContentWarning(text: context.t.common.noInternet);
    case SubscriptionState.transient ||
        SubscriptionState.rejected ||
        SubscriptionState.ended:
      break;
  }
  final line =
      watchStatus(ref, subscription, context.t.subscription, null).stateLine;
  if (line == null) return null;
  final warning = GlitchContentWarning(text: line);
  final text = subscription.refusalText;
  if (text == null) return warning;
  final mode = context.shellMode;
  if (onHome && mode.isWide) {
    final words = refusalPreview(text);
    final preview = GlitchContentWarning(
      text: line,
      detail: words.line,
      onTap:
          mode.isTelevision
              ? null
              : () => showGlitchPanel<void>(
                context,
                mode: mode,
                builder:
                    (_) => GlitchPanelContent(
                      title: line,
                      body: RefusalCard(text: text),
                    ),
              ),
    );
    return mode == ShellMode.desktopSimple
        ? Tooltip(
          message: words.tooltip,
          excludeFromSemantics: true,
          child: preview,
        )
        : preview;
  }
  return Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: context.tokens.metrics.spacingXs,
    children: [warning, RefusalCard(text: text, inHead: onHome)],
  );
}

/// A notice already on its way to the screen speaks for its provider. One of
/// [subscriptions] that is gone by now is left out.
void toastRefusals(
  NavigatorState navigator,
  EveryRefresh answers, {
  required ProviderContainer container,
  required Map<int, SubscriptionWithProvider>? subscriptions,
  bool toastsFetchFailure = true,
}) {
  if (!navigator.mounted) return;
  final toasts = GlitchToastMessenger.maybeOf(navigator.context);
  if (toasts == null) return;
  final present = container.read(subscriptionsProvider).value;
  if (subscriptions != null && present != null) {
    answers = {
      for (final MapEntry(:key, :value) in answers.entries)
        if (present.containsKey(key) || !subscriptions.containsKey(key))
          key: value,
    };
  }
  final repeated = {
    for (final MapEntry(:key, :value) in answers.entries)
      if (value.definitive && !value.createdRefusalNotice && toastsFetchFailure)
        key,
  };
  final notices = [
    if (repeated.isNotEmpty)
      for (final item
          in container.read(noticeItemsProvider).value ?? const <NoticeItem>[])
        if (item.kind == NoticeKind.updateRefused &&
            item.withdrawnAt == null &&
            repeated.remove(item.providerId))
          // The list can still be the one from before this answer.
          item.withRefusalReason(answers[item.providerId]!.refusalReason),
  ];
  if (notices.isNotEmpty) container.read(noticeArrivalsProvider).add(notices);

  final offlineOnHome =
      answers.values.any((answer) => answer.offline) &&
      !navigator.canPop() &&
      !container.read(homeCollectingProvider) &&
      container.read(connectCauseProvider) is NoNetwork;
  final report = <int, RefreshRefusals>{};
  for (final MapEntry(:key, :value) in answers.entries) {
    toasts.dismissTopic(updateEntriesTopic(key));
    if (!value.createdRefusalNotice) {
      toasts.dismissTopic(updateFailureTopic(key));
    }
    if (value.offline && offlineOnHome) continue;
    if (value.isNotEmpty ||
        (toastsFetchFailure &&
            value.fetchFailed &&
            (!value.definitive || repeated.contains(key)))) {
      report[key] = value;
    }
  }
  toasts.showReport(
    report.entries,
    topicOf:
        (entry) =>
            entry.value.fetchFailed
                ? updateFailureTopic(entry.key)
                : updateEntriesTopic(entry.key),
    describe:
        (entries) => _updateReport(
          navigator.context,
          Map.fromEntries(entries),
          present ?? subscriptions,
        ),
  );
}

ToastContent _updateReport(
  BuildContext context,
  EveryRefresh report,
  Map<int, SubscriptionWithProvider>? subscriptions,
) {
  final translations = context.t;
  final oversized = [
    for (final MapEntry(:key, :value) in report.entries)
      if (value.refusalReason == RefusalReason.tooLarge) key,
  ];
  final failed = {
    for (final MapEntry(:key, :value) in report.entries)
      if (value.fetchFailed &&
          !value.offline &&
          value.refusalReason != RefusalReason.tooLarge)
        key: value,
  };
  final offline = report.values.any((answer) => answer.offline);
  final refused = report.values.expand((answer) => answer.refused);
  final profile =
      report.values.map((answer) => answer.routingRefused).nonNulls.firstOrNull;
  final route =
      offline
          ? null
          : failed.values
              .map((answer) => answer.chosenRoute)
              .toSet()
              .singleOrNull;
  final dismissed =
      oversized.isEmpty &&
      failed.length == 1 &&
      failed.values.single.definitive &&
      refused.isEmpty &&
      profile == null &&
      !offline;
  final leadsToInsecure =
      failed.length == 1 &&
      failed.values.single.refusalReason == RefusalReason.insecureRedirect;
  final failure =
      failed.isEmpty
          ? null
          : dismissed || leadsToInsecure
          ? refusedUpdateText(translations, failed.values.single.refusalReason)
          : translations.serverSelection.updateAllFailed(n: failed.length);
  final rejected =
      refused.isEmpty
          ? null
          : translations.addConfig.rejected(count: refused.length);
  final routing = profile?.localized(translations);
  final tooLarge =
      oversized.isEmpty ? null : translations.subscription.noServers.tooLarge;
  final summary =
      [
        if (offline) translations.common.noInternet,
        tooLarge,
        failure,
        rejected,
        routing,
      ].nonNulls;
  String namesOf(Iterable<int> ids, Iterable<String> reserved) =>
      toastProviderNames(context, [
        for (final id in ids)
          if (subscriptions?[id] case final subscription?)
            subscription.providerName,
      ], reserved: reserved.join('\n'));
  final unreadable = [
    for (final MapEntry(:key, :value) in report.entries)
      if (value.isNotEmpty) key,
  ];
  final oversizedNames = namesOf(oversized, summary);
  final names = namesOf(failed.keys, [
    if (oversizedNames.isNotEmpty) oversizedNames,
    ...summary,
    if (unreadable.isNotEmpty && failed.isNotEmpty) '',
  ]);
  final unread = namesOf(unreadable, [
    ...summary,
    if (oversizedNames.isNotEmpty) oversizedNames,
    if (names.isNotEmpty) names,
  ]);
  return ToastContent(
    type:
        offline || failed.isNotEmpty || oversized.isNotEmpty
            ? GlitchToastType.error
            : GlitchToastType.warning,
    title: dismissed && names.isNotEmpty ? names : null,
    message: [
      if (offline) translations.common.noInternet,
      if (oversizedNames.isNotEmpty) oversizedNames,
      if (tooLarge != null) tooLarge,
      if (names.isNotEmpty) names,
      if (failure != null) failure,
      if (unread.isNotEmpty && unread != names) unread,
      if (rejected != null) rejected,
      if (routing != null) routing,
      if (chosenUpdateRouteLabel(translations, route) case final label?)
        '${translations.settings.updates.title} · $label',
      for (final failure in refused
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
/// the answers refused as after an update of one. Behind the Windows kill switch
/// one question covers all that their own servers did not bring; the only subscription there is asked about by
/// its name, as from its own button. One that nothing can let past the switch
/// counts as not updated.
Future<void> refreshEverySubscription(
  BuildContext context,
  HomeController controller,
) async {
  final translations = context.t;
  final navigator = Navigator.of(context);
  final page = ModalRoute.of(context);
  final report = repositoryFailureReporter(context);
  final container = ProviderScope.containerOf(context, listen: false);
  final subscriptions = container.read(subscriptionsProvider).value;
  final stored = subscriptions?.keys ?? const [];
  if (defaultTargetPlatform == TargetPlatform.windows && stored.length == 1) {
    await refreshProvider(context, stored.single);
    return;
  }
  final showHeld = _heldToast(context);
  final question = BypassKillSwitch(context);

  Future<void> update() async {
    Map<int, FetchLeave>? leaves;
    EveryRefresh brought = const {};
    var left = stored;
    if (defaultTargetPlatform == TargetPlatform.windows) {
      brought = await controller.refreshWithoutAsking({...stored});
      if (brought.isNotEmpty) {
        toastRefusals(
          navigator,
          brought,
          container: container,
          subscriptions: subscriptions,
        );
        left = [
          for (final id in stored)
            if (!brought.containsKey(id)) id,
        ];
        if (left.isEmpty) return;
      }
      final repository = container.read(subscriptionRepositoryProvider);
      final urls = <int, String>{};
      for (final id in left) {
        try {
          urls[id] = await repository.subscriptionUrl(id);
        } on StoreFailure {
          // Deleted meanwhile, or the update itself says what is wrong.
        }
      }
      final answer = await question.askToUpdateAll(urls);
      if (answer.isCancelled) return;
      leaves = answer.leaves;
    }
    final result = await controller.refreshEverySubscription(
      letThrough: leaves,
      except: {...brought.keys},
      stillWanted: () => page?.isActive ?? true,
    );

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
      case Ok(:final value):
        toastRefusals(
          navigator,
          value,
          container: container,
          subscriptions: subscriptions,
        );
        final unserved = leaves?.values.where(
          (leave) => leave.end is NoServiceAnswer,
        );
        if (unserved == null || unserved.isEmpty) return;
        showHeld(
          heldDownload(
            translations,
            origin: null,
            held: true,
            offered: container.read(letThroughOfferedProvider),
            holds: container.read(windowsDownloadsHeldProvider),
            last: unserved.first,
          )!,
          onAgain: (_) => unawaited(update()),
        );
    }
  }

  await update();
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
