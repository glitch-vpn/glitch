// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart' show SelectionArea;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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
import '../../../data/net/no_servers.dart';
import '../../../data/repositories/subscription_repository.dart';
import '../../../data/vpn/windows_kill_switch.dart';
import '../../../i18n/translations.g.dart';
import '../application/no_servers_step.dart';
import 'paste_subscription_link.dart';
import 'provider_words_card.dart';
import 'server_actions.dart';

/// How a subscription with no servers stands now.
@immutable
class EmptySubscriptionStatus {
  const EmptySubscriptionStatus({
    required this.subscription,
    required this.fetching,
    required this.killSwitchHolds,
    required this.now,
  });

  final SubscriptionWithProvider subscription;
  final bool fetching;

  /// Nothing is fetched, which goes before any reason of the subscription's.
  final bool killSwitchHolds;

  /// When it was read, so that no time already past is told as the next.
  final DateTime now;

  NoServers? get noServers => killSwitchHolds ? null : subscription.noServers;

  bool get loading => fetching && !killSwitchHolds;

  bool get saysOffline =>
      !loading && noServers?.reason == NoServersReason.offline;

  /// What stops it, the kill switch before any reason of its own. No reason is
  /// known until a try since the app started has answered, and once the person
  /// has deleted the last of its servers.
  NoServersWords why(Translations t) => switch (noServers) {
    final noServers? => noServersWords(
      t,
      noServers,
      subscription: subscription,
      now: now,
    ),
    null when killSwitchHolds => (
      title: t.subscription.noServers.killSwitch,
      detail: null,
    ),
    null => (title: t.home.empty.title, detail: null),
  };

  /// What it says of itself: that it loads, or [why] it does not.
  NoServersWords words(Translations t) =>
      loading ? (title: t.addConfig.fetching, detail: null) : why(t);

  /// [words]' title in a row that would hold the count of its servers.
  String inCountPlace(Translations t) =>
      loading || killSwitchHolds
          ? words(t).title
          : noServersInCountPlace(
            t,
            noServers,
            subscription: subscription,
            now: now,
          );

  /// When it was last tried and is tried next, or that it is being tried.
  String? triedText(Translations t) {
    if (loading) return t.subscription.updating;
    final last = subscription.lastTryAt?.toLocal();
    if (last == null) return null;
    final next = noServers?.nextTryAt;
    return next == null || next.isBefore(now)
        ? t.subscription.triedAt(time: formatTime(last))
        : t.subscription.triedAtNext(
          time: formatTime(last),
          next: formatTime(next.toLocal()),
        );
  }
}

/// Null until the row of [providerId] has been read.
EmptySubscriptionStatus? watchEmptySubscription(WidgetRef ref, int providerId) {
  final subscription = ref.watch(
    subscriptionsProvider.select((rows) => rows.value?[providerId]),
  );
  if (subscription == null) return null;
  return EmptySubscriptionStatus(
    subscription: subscription,
    fetching: ref.watch(
      fetchingSubscriptionsProvider.select(
        (fetching) => fetching.contains(providerId),
      ),
    ),
    killSwitchHolds: ref.watch(windowsKillSwitchHoldsProvider),
    now: ref.watch(currentMomentProvider),
  );
}

/// Why a subscription has no servers, and the step from there (K3): the fact,
/// what the provider said, the step that works and Update beside it. While a
/// fetch runs, whoever asked for it, the button shows it and nothing moves.
///
/// Under the kill switch there is no button: every fetch would be refused.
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

  Future<void> _update() => refreshProvider(
    context,
    ref,
    widget.providerId,
    toastsFetchFailure: false,
  );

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
    final loading = status.loading || _pasting;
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
    final action = CauseButton(switch (step) {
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
          if (!status.killSwitchHolds)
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
