// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart' show DateUtils, SelectionArea;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/open_kill_switch_setting.dart';
import '../../../core/l10n/no_servers_text.dart';
import '../../../core/layout/shell_mode.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/time/clock.dart';
import '../../../core/ui/cause_notice.dart';
import '../../../core/ui/glitch_button.dart';
import '../../../core/ui/link_address.dart';
import '../../../core/ui/link_warning.dart';
import '../../../core/ui/notice_text.dart';
import '../../../core/utils/open_url.dart';
import '../../../core/utils/timestamp_format.dart';
import '../../../data/data_providers.dart';
import '../../../data/net/fetch_leave.dart';
import '../../../data/net/no_servers.dart';
import '../../../data/repositories/subscription_repository.dart';
import '../../../data/vpn/windows_kill_switch.dart';
import '../../../i18n/translations.g.dart';
import '../application/let_through_offer.dart';
import '../application/no_servers_step.dart';
import 'held_download.dart';
import 'paste_subscription_link.dart';
import 'provider_words_card.dart';
import 'server_actions.dart';

/// How a subscription with no servers stands now.
@immutable
class EmptySubscriptionStatus {
  const EmptySubscriptionStatus({
    required this.subscription,
    required this.fetching,
    required this.held,
    required this.today,
    required SaidOfNoServers? said,
  }) : _said = said;

  final SubscriptionWithProvider subscription;
  final bool fetching;
  final DateTime today;

  /// What the kill switch leaves to do. It goes before a reason of the
  /// subscription's, but for that of a download the person let through; null
  /// where it holds nothing.
  final HeldDownload? held;

  final SaidOfNoServers? _said;

  NoServers? get noServers => held == null ? subscription.noServers : null;

  bool get saysOffline =>
      !fetching && noServers?.reason == NoServersReason.offline;

  /// What stops it, the kill switch before any reason of its own. No reason is
  /// known until a try since the app started has answered, and once the person
  /// has deleted the last of its servers.
  NoServersWords why(Translations t) => switch (held) {
    final held? => (title: held.title, detail: held.detail),
    null => _said?.why ?? (title: t.home.empty.title, detail: null),
  };

  /// [why]'s title among the subscriptions K4 sums up. Null where no reason is
  /// known, for an answer that only lists none, and with no internet, which Home
  /// says once for all of them.
  String? inSummary(Translations t) => switch ((held, _said?.reason)) {
    (_?, _) => why(t).title,
    (null, null || NoServersReason.empty || NoServersReason.offline) => null,
    _ => why(t).title,
  };

  /// What it says of itself: that it loads, or [why] it does not.
  NoServersWords words(Translations t) =>
      fetching ? (title: t.addConfig.fetching, detail: null) : why(t);

  /// [words]' title in a row that would hold the count of its servers.
  String inCountPlace(Translations t) =>
      fetching || held != null
          ? words(t).title
          : _said?.inCountPlace ?? t.serverSelection.serverCount(n: 0);

  /// When it was last tried and is tried next, or that it is being tried.
  String? triedText(Translations t) {
    if (fetching) return t.subscription.updating;
    final last = subscription.lastTryAt;
    if (last == null) return null;
    final next = held == null ? _said?.nextTryAt : null;
    return next == null
        ? t.subscription.triedAt(time: _tryTime(last))
        : t.subscription.triedAtNext(
          time: _tryTime(last),
          next: _tryTime(next),
        );
  }

  String _tryTime(DateTime moment) {
    final local = inDeviceZone(moment);
    return DateUtils.isSameDay(local, today)
        ? formatTime(local)
        : '${formatTime(local)} ${formatDayAndMonth(local)}';
  }
}

/// What the time changes of [EmptySubscriptionStatus.noServers]: a plan ends, a
/// date the traffic comes back passes, and so does [nextTryAt], which is null
/// then, so that no time already past is told as the next.
typedef SaidOfNoServers =
    ({
      NoServersReason reason,
      NoServersWords why,
      String inCountPlace,
      DateTime? nextTryAt,
    });

SaidOfNoServers _saidOf(
  Translations t,
  NoServers noServers,
  SubscriptionWithProvider subscription,
  DateTime now,
) => (
  reason: noServers.reasonAt(now),
  why: noServersWords(t, noServers, subscription: subscription, now: now),
  inCountPlace: noServersInCountPlace(
    t,
    noServers,
    subscription: subscription,
    now: now,
  ),
  nextTryAt: switch (noServers.nextTryAt) {
    final next? when !next.isBefore(now) => next,
    _ => null,
  },
);

/// Null until the row of [providerId] has been read.
EmptySubscriptionStatus? watchEmptySubscription(WidgetRef ref, int providerId) {
  final subscription = ref.watch(
    subscriptionsProvider.select((rows) => rows.value?[providerId]),
  );
  if (subscription == null) return null;
  final holds = ref.watch(windowsDownloadsHeldProvider);
  final offered = ref.watch(letThroughOfferedProvider);
  final noServers = subscription.noServers;
  final t = ref.context.t;
  final (today, said) = watchDated(
    ref,
    [
      subscription.lastTryAt,
      noServers?.expiresAt,
      noServers?.refillAt,
      noServers?.nextTryAt,
    ],
    (now) => (
      DateUtils.dateOnly(now.toLocal()),
      noServers == null ? null : _saidOf(t, noServers, subscription, now),
    ),
  );
  return EmptySubscriptionStatus(
    subscription: subscription,
    today: today,
    said: said,
    fetching: ref.watch(
      fetchingSubscriptionsProvider.select(
        (fetching) => fetching.contains(providerId),
      ),
    ),
    held:
        holds && !(noServers?.letThrough ?? false)
            ? heldDownload(
              t,
              origin: letThroughOriginOf(
                Uri(
                  scheme: subscription.subscriptionScheme,
                  host: subscription.subscriptionHost,
                  port: subscription.subscriptionPort,
                ).toString(),
              ),
              held: true,
              offered: offered,
              holds: holds,
              again: t.serverSelection.update,
            )
            : null,
  );
}

/// The press of [EmptySubscriptionStatus.held]'s button. What the kill switch
/// still has to say after an update is a toast.
void pressHeldUpdate(
  BuildContext context,
  WidgetRef ref,
  int providerId,
  HeldDownload held,
) {
  if (held.opensSetting) {
    openKillSwitchSetting(
      ProviderScope.containerOf(context, listen: false),
      Navigator.of(context),
    );
    return;
  }
  unawaited(refreshProvider(context, providerId, toastsFetchFailure: false));
}

/// Why a subscription has no servers, and the step from there (K3): the fact,
/// what the provider said, the step that works and Update beside it. While a
/// fetch runs, whoever asked for it, the button shows it and nothing moves.
///
/// Under the kill switch the words and the one button are [HeldDownload]'s, and
/// nothing is fetched before a press.
class NoServersNotice extends ConsumerStatefulWidget {
  const NoServersNotice({
    required this.providerId,
    this.onPanel = false,
    super.key,
  });

  static const phoneWidth = 300.0;
  static const wideWidth = 340.0;

  final int providerId;

  /// Drawn on a sheet or a drawer, whose own fill is `surface`.
  final bool onPanel;

  @override
  ConsumerState<NoServersNotice> createState() => _NoServersNoticeState();
}

class _NoServersNoticeState extends ConsumerState<NoServersNotice> {
  late final AppLifecycleListener _lifecycle;

  Future<bool>? _providerPage;
  final _unopenedPages = <String>{};
  bool _pasting = false;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () {
        if (_providerPage case final page?) unawaited(_returnFromPage(page));
      },
    );
  }

  @override
  void didUpdateWidget(NoServersNotice oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.providerId == widget.providerId) return;
    _providerPage = null;
    _unopenedPages.clear();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _update() =>
      refreshProvider(context, widget.providerId, toastsFetchFailure: false);

  Future<void> _openPage(String address) async {
    final page = openExternalUrl(address);
    _providerPage = page;
    if (await page || !mounted || _providerPage != page) return;
    setState(() {
      _providerPage = null;
      _unopenedPages.add(address);
    });
  }

  Future<void> _returnFromPage(Future<bool> page) async {
    if (!await page || !mounted || _providerPage != page) return;
    _providerPage = null;
    // Nobody pressed for it, so it asks nothing.
    if (ref.read(letThroughOfferedProvider)) return;
    await _update();
  }

  Future<void> _pasteLink() async {
    setState(() => _pasting = true);
    try {
      await pasteSubscriptionLink(context, ref, widget.providerId);
    } finally {
      if (mounted) setState(() => _pasting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final status = watchEmptySubscription(ref, widget.providerId);
    if (status == null) return const SizedBox.shrink();

    final t = context.t;
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final mode = context.shellMode;
    final noServers = status.noServers;
    final loading = status.fetching || _pasting;
    // Read while it loads too: their room is kept.
    final words = status.why(t);
    final providerText = noServers?.providerText;
    final step =
        noServers == null
            ? const FetchAgain()
            : noServersStepFor(
              noServers.reason,
              status.subscription,
              unopened: _unopenedPages,
            );

    Widget heldWhileLoading(Widget child) => Visibility(
      visible: !loading,
      maintainSize: true,
      maintainAnimation: true,
      maintainState: true,
      child: child,
    );

    final update = t.serverSelection.update;
    final block = !mode.isWide;
    final held = status.held;
    final action = CauseButton(switch (step) {
      _ when held != null => CauseAction(
        label: held.button,
        onPressed: () => pressHeldUpdate(context, ref, widget.providerId, held),
        loading: loading,
      ),
      FetchAgain() => CauseAction(
        label: update,
        onPressed: () => unawaited(_update()),
        loading: loading,
      ),
      PasteAnotherLink() => CauseAction(
        label: t.subscription.pasteLink,
        onPressed: () => unawaited(_pasteLink()),
        loading: loading,
      ),
      OpenProviderPage(:final page, :final address) => CauseAction(
        label: switch (page) {
          ProviderPage.account => t.serverSelection.account,
          ProviderPage.renew => t.serverSelection.renew,
          ProviderPage.support => t.serverSelection.support,
        },
        onPressed: () => unawaited(_openPage(address)),
        loading: loading,
      ),
    }, block: block);
    final beside =
        step is FetchAgain
            ? null
            : heldWhileLoading(
              GlitchButton.secondary(
                label: update,
                block: block,
                onPressed: () => unawaited(_update()),
              ),
            );

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth:
            (block ? NoServersNotice.phoneWidth : NoServersNotice.wideWidth) *
            metrics.scale,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing:
            mode == ShellMode.desktopAdvanced
                ? metrics.spacingMd
                : metrics.spacingLg,
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: metrics.spacingSm,
            children: [
              CauseAnnouncement(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: metrics.spacingSm,
                  children: [
                    CauseTitle(
                      loading ? t.addConfig.fetching : words.title,
                      centred: true,
                    ),
                    if (words.detail case final detail?)
                      heldWhileLoading(
                        Text(
                          detail,
                          textAlign: TextAlign.center,
                          style: tokens.typography.body.copyWith(
                            color: tokens.colors.strongMuted,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              if (providerText != null)
                heldWhileLoading(
                  ProviderWordsCard(
                    words: NoticeText(
                      providerText,
                      color: tokens.colors.fg,
                      onOpenLink:
                          (address) => showLinkWarning(
                            context,
                            address,
                            open: _openPage,
                          ),
                    ),
                    fill:
                        widget.onPanel
                            ? tokens.colors.surface2
                            : tokens.colors.surface,
                  ),
                ),
              for (final address in _unopenedPages)
                Semantics(
                  liveRegion: true,
                  child: SelectionArea(
                    child: LinkAddressScope(link: LinkAddress.of(address)),
                  ),
                ),
            ],
          ),
          block
              ? Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: metrics.spacingSm,
                children: [action, if (beside != null) beside],
              )
              : Wrap(
                alignment: WrapAlignment.center,
                spacing: metrics.spacingSm,
                runSpacing: metrics.spacingSm,
                children: [if (beside != null) beside, action],
              ),
        ],
      ),
    );
  }
}
