// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/format/units.dart';
import '../../../core/l10n/failure_text.dart';
import '../../../core/l10n/provider_name.dart';
import '../../../core/l10n/subscription_text.dart';
import '../../../core/layout/shell_mode.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/failure_reporter.dart';
import '../../../core/ui/geo_files_note.dart';
import '../../../core/ui/subscription_status_bar.dart';
import '../../../data/data_providers.dart';
import '../../../data/repositories/active_connection.dart';
import '../../../data/repositories/server_group.dart';
import '../../../data/repositories/subscription_repository.dart';
import '../../../data/vpn/vpn_service.dart';
import '../../../data/vpn/windows_kill_switch.dart';
import '../../../i18n/translations.g.dart';
import '../../../data/live_session.dart';
import '../../settings/application/held_routing_change.dart';
import '../../settings/application/routing_reconnect.dart';
import '../application/every_server_search.dart';
import '../application/home_notifier.dart';
import '../application/link_lost.dart';
import '../application/provider_geo_files.dart';
import '../application/subscription_status.dart';
import 'open_provider_tile.dart';
import 'server_actions.dart';

SubscriptionWithProvider? _watchSubscription(WidgetRef ref, ShellMode mode) =>
    ref.watch(
      statusBarSubscriptionProvider(beforeNodeIsNamed: mode.isDesktopScope),
    );

/// What K4 draws of the status bar's subscription in the form of [mode]'s
/// deadline slot; null when no subscription speaks.
SubscriptionStatus? watchSubscriptionStatus(
  WidgetRef ref,
  BuildContext context,
  ShellMode mode,
) {
  final subscription = _watchSubscription(ref, mode);
  if (subscription == null) return null;
  return statusOf(
    subscription,
    context.t.subscription,
    ref.watch(statusBarMomentProvider),
    mode.isDesktopScope ? DeadlineSlot.bar : DeadlineSlot.note,
  );
}

/// The same action as the notice, while the running session still lacks
/// the routing a connect would take.
GeoFilesNote? watchReconnectNote(
  WidgetRef ref,
  BuildContext context, {
  int? providerId,
}) {
  final scope = ref.watch(heldRoutingChangeProvider);
  if (scope == null ||
      providerId != null && scope.soleProviderId != providerId) {
    return null;
  }
  return GeoFilesNote.reconnect(
    onReconnect: () async {
      final report = connectFailureReporter(context);
      report(await ref.read(routingReconnectProvider)());
    },
  );
}

/// K4's note of the geo files a connect on the choice would lack, with Refresh;
/// null when they are there. [namesUnderPool] leads it with the name of the
/// provider they are for where the choice is a pool, for a place that names none.
GeoFilesNote? watchGeoFilesInUse(
  WidgetRef ref,
  BuildContext context, {
  bool namesUnderPool = false,
}) {
  final inUse = ref.watch(geoFilesInUseProvider);
  if (inUse == null) return watchReconnectNote(ref, context);
  return geoFilesInUseNote(
    ref,
    context,
    inUse,
    namesProvider: namesUnderPool && inUse.pooled,
    offersRefresh: true,
  );
}

/// K4's note of [inUse]. [namesProvider] leads it with the provider's name where
/// every file is that provider's, and [offersRefresh] offers Refresh: of the
/// provider's subscription where a file is its own, else of the files alone.
/// While the kill switch holds with no VPN there is none: it could only ask to
/// connect first, and Connect fetches them.
GeoFilesNote geoFilesInUseNote(
  WidgetRef ref,
  BuildContext context,
  GeoFilesInUse inUse, {
  required bool namesProvider,
  required bool offersRefresh,
}) {
  final (:provider, pooled: _, :ofProvider, :ofOwn, :wait) = inUse;
  return GeoFilesNote(
    wait: wait,
    providerName:
        namesProvider && !ofOwn && provider != null
            ? providerDisplayName(context.t, provider)
            : null,
    onRefresh: switch (provider) {
      _ when !offersRefresh || ref.watch(windowsKillSwitchHoldsProvider) =>
        null,
      final provider? when ofProvider =>
        () => refreshProvider(context, ref, provider.id),
      _ => () => refreshOwnGeoFiles(context, ref),
    },
  );
}

/// Whether the head open on Home with Play carries the note: every head does
/// but another subscription's, and none stands over the results of a search.
bool _openHeadCarriesNote(WidgetRef ref) {
  if (ref.watch(everyServerSearchProvider).trim().isNotEmpty) return false;
  final inUse = ref.watch(geoFilesInUseProvider);
  final opened = ref.watch(openProviderTileProvider);
  final home = HomeState(
    selection: ref.watch(
      homeControllerProvider.select((home) => home.selection),
    ),
  );
  final groups = ref.watch(serverGroupsProvider()).value ?? const [];
  final open = opened ?? groups.where(home.choiceIsIn).firstOrNull?.key;
  final openProviderId = open is ProviderGroupKey ? open.providerId : null;
  if (inUse == null) {
    final pending = ref.watch(heldRoutingChangeProvider);
    return pending != null &&
        (openProviderId == pending.soleProviderId ||
            ref.watch(subscriptionsProvider).value?[openProviderId] == null);
  }
  return (openProviderId == inUse.provider?.id ||
      ref.watch(subscriptionsProvider).value?[openProviderId] == null);
}

/// K4's status of the subscription in use, in the form [mode] draws, with the
/// note of its geo files. Draws nothing while no subscription exists. The desktop form leads with the live
/// session and opens its Details over the content above it.
class SubscriptionStatusHost extends ConsumerStatefulWidget {
  const SubscriptionStatusHost({
    required this.mode,
    this.underProviderHead = false,
    super.key,
  });

  final ShellMode mode;

  /// The page over the bar is Home with Play, whose open provider says the note
  /// in its own head: the bar says it while another provider is open or a
  /// search is.
  final bool underProviderHead;

  @override
  ConsumerState<SubscriptionStatusHost> createState() =>
      _SubscriptionStatusHostState();
}

class _SubscriptionStatusHostState
    extends ConsumerState<SubscriptionStatusHost> {
  bool _detailsOpen = false;
  final _detailsController = OverlayPortalController();
  final _barLink = LayerLink();

  void _toggleDetails() {
    setState(() => _detailsOpen = !_detailsOpen);
    _detailsOpen ? _detailsController.show() : _detailsController.hide();
  }

  @override
  Widget build(BuildContext context) {
    final status = watchSubscriptionStatus(ref, context, widget.mode);
    if (status == null) return const SizedBox.shrink();

    // Under a pool the bar speaks for the live node's provider, and the note may
    // speak of files of the one the next connect takes its rules from.
    final inUse = ref.watch(geoFilesInUseProvider);
    final speaksOfAnotherProvider =
        inUse != null &&
        inUse.ofProvider &&
        inUse.provider?.id != _watchSubscription(ref, widget.mode)?.providerId;
    final geoFiles =
        speaksOfAnotherProvider ||
                widget.underProviderHead && _openHeadCarriesNote(ref)
            ? null
            : watchGeoFilesInUse(ref, context);
    if (!widget.mode.isDesktopScope) {
      return SubscriptionStatusBar(
        mode: widget.mode,
        status: status,
        geoFiles: geoFiles,
      );
    }

    final connected = ref.watch(reportedConnectedProvider);
    final stats = connected ? ref.watch(reportedStatsProvider) : null;
    final height = SubscriptionStatusBar.height * context.tokens.metrics.scale;

    // Details floats above the bar, outside the bar's own box, where a Stack
    // would not hit-test it: its copy controls live in the overlay, anchored to
    // the bar.
    return LayoutBuilder(
      builder:
          (context, constraints) => SizedBox(
            height: height,
            child: CompositedTransformTarget(
              link: _barLink,
              child: OverlayPortal(
                controller: _detailsController,
                // The overlay hands its children tight constraints, which Align
                // loosens so the panel is as tall as its content.
                overlayChildBuilder:
                    (_) => Align(
                      alignment: Alignment.topLeft,
                      child: CompositedTransformFollower(
                        link: _barLink,
                        targetAnchor: Alignment.topLeft,
                        followerAnchor: Alignment.bottomLeft,
                        child: SizedBox(
                          width: constraints.maxWidth,
                          child: _Details(connected: connected),
                        ),
                      ),
                    ),
                child: SubscriptionStatusBar(
                  mode: widget.mode,
                  status: status,
                  geoFiles: geoFiles,
                  sessionDuration:
                      stats == null ? null : formatDuration(stats.durationMs),
                  sessionHeld: ref.watch(linkLostProvider),
                  detailsOpen: _detailsOpen,
                  onToggleDetails: _toggleDetails,
                ),
              ),
            ),
          ),
    );
  }
}

/// The addresses, protocol and traffic of the live session, which exist only
/// while one runs.
class _Details extends ConsumerWidget {
  const _Details({required this.connected});

  final bool connected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final translations = context.t;
    final units = translations.notification.units;
    final stats = connected ? ref.watch(reportedStatsProvider) : null;
    final addresses =
        connected ? ref.watch(externalAddressesControllerProvider) : null;

    final (protocol, rawLink, transport) = switch (ref.watch(
      liveConnectionProvider,
    )) {
      LiveSavedServer(:final server) when connected => (
        server.protocol,
        server.rawLink,
        server.transport,
      ),
      LiveUnsavedServer(:final protocol) when connected => (
        protocol,
        null,
        null,
      ),
      _ => (null, null, null),
    };

    VoidCallback? copyOf(ExternalAddress? address) => switch (address) {
      ExternalAddressReported(:final value) =>
        () => Clipboard.setData(ClipboardData(text: value)),
      ExternalAddressPending() ||
      ExternalAddressDisabled() ||
      ExternalAddressAbsent() ||
      ExternalAddressFailed() ||
      null => null,
    };

    return SubscriptionStatusDetails(
      onCopyIpv4: copyOf(addresses?.ipv4),
      onCopyIpv6: copyOf(addresses?.ipv6),
      ipv4:
          addresses?.ipv4.localized(translations) ??
          SubscriptionStatusDetails.none,
      ipv6:
          addresses?.ipv6.localized(translations) ??
          SubscriptionStatusDetails.none,
      protocol: protocol,
      rawLink: rawLink,
      transport: transport,
      downloaded:
          stats == null
              ? SubscriptionStatusDetails.none
              : formatBytes(stats.downloadBytes, units),
      uploaded:
          stats == null
              ? SubscriptionStatusDetails.none
              : formatBytes(stats.uploadBytes, units),
    );
  }
}
