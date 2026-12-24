// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/no_servers_text.dart';
import '../../../core/layout/shell_mode.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/time/clock.dart';
import '../../../core/ui/cause_notice.dart';
import '../../../core/ui/glitch_button.dart';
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
import 'server_actions.dart';

/// How a subscription with no servers stands now.
@immutable
class EmptySubscriptionStatus {
  const EmptySubscriptionStatus({
    required this.subscription,
    required this.fetching,
    required this.killSwitchHolds,
  });

  final SubscriptionWithProvider subscription;
  final bool fetching;

  /// Nothing is fetched, which goes before any reason of the subscription's.
  final bool killSwitchHolds;

  NoServers? get noServers => killSwitchHolds ? null : subscription.noServers;

  /// Also before the first try since the app started has answered.
  bool get loading =>
      !killSwitchHolds && (fetching || subscription.noServers == null);

  bool get saysOffline => noServers?.reason == NoServersReason.offline;

  /// When it was last tried and is tried next, or that it is being tried.
  String? triedText(Translations t, DateTime now) {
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
  );
}

/// What [status] says of itself: that it loads, or what stops it.
NoServersWords noServersNoticeWords(
  Translations t,
  WidgetRef ref,
  EmptySubscriptionStatus status,
) => switch (status.noServers) {
  _ when status.loading => (title: t.addConfig.fetching, detail: null),
  null => (title: t.subscription.noServers.killSwitch, detail: null),
  final noServers => noServersWords(
    t,
    noServers,
    subscription: status.subscription,
    now: ref.watch(currentMomentProvider),
  ),
};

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

  static const wideWidth = 340.0;

  final int providerId;

  /// Drawn on a sheet or a drawer, whose own fill is `surface`.
  final bool onPanel;

  @override
  ConsumerState<NoServersNotice> createState() => _NoServersNoticeState();
}

class _NoServersNoticeState extends ConsumerState<NoServersNotice> {
  late final AppLifecycleListener _lifecycle;

  /// The person is on the provider's page. What they settle there is why they
  /// went, so their return asks again.
  bool _onProviderPage = false;
  bool _pasting = false;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () {
        if (!_onProviderPage) return;
        _onProviderPage = false;
        unawaited(_update());
      },
    );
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

  Future<void> _openPage(String address) {
    _onProviderPage = true;
    return openExternalUrl(address);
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
    final words = switch (noServers) {
      final noServers? => noServersWords(
        t,
        noServers,
        subscription: status.subscription,
        now: ref.watch(currentMomentProvider),
      ),
      null => (title: t.subscription.noServers.killSwitch, detail: null),
    };
    final providerText = noServers?.providerText;
    final step =
        noServers == null
            ? const FetchAgain()
            : noServersStepFor(noServers.reason, status.subscription);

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
            (block ? CauseNotice.textWidth : NoServersNotice.wideWidth) *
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
                  _ProviderWords(
                    providerText,
                    onPanel: widget.onPanel,
                    onOpenPage: _openPage,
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

/// What the provider said with its answer, in a card, its links live.
class _ProviderWords extends StatelessWidget {
  const _ProviderWords(
    this.text, {
    required this.onPanel,
    required this.onOpenPage,
  });

  final String text;
  final bool onPanel;
  final Future<void> Function(String address) onOpenPage;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: onPanel ? colors.surface2 : colors.surface,
        borderRadius: BorderRadius.circular(metrics.roundCard),
      ),
      child: Padding(
        padding: EdgeInsets.all(metrics.spacingSm),
        child: NoticeText(
          text,
          color: colors.fg,
          onOpenLink:
              (address) => showLinkWarning(context, address, open: onOpenPage),
        ),
      ),
    );
  }
}
