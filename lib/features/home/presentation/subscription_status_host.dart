// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/format/deadline.dart';
import '../../../core/format/units.dart';
import '../../../core/l10n/failure_text.dart';
import '../../../core/l10n/subscription_text.dart';
import '../../../core/layout/shell_mode.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/connect_button.dart';
import '../../../core/ui/subscription_status_bar.dart';
import '../../../data/repositories/active_connection.dart';
import '../../../data/vpn/vpn_service.dart';
import '../../../i18n/translations.g.dart';
import '../application/home_notifier.dart';
import '../application/server_choice.dart';
import '../application/subscription_status.dart';

/// K4's status of the subscription in use, in the form [mode] draws. Draws
/// nothing while no subscription exists. The desktop form leads with the live
/// session and opens its Details over the content above it.
class SubscriptionStatusHost extends ConsumerStatefulWidget {
  const SubscriptionStatusHost({required this.mode, super.key});

  final ShellMode mode;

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
    final subscription = ref.watch(statusBarSubscriptionProvider);
    if (subscription == null) return const SizedBox.shrink();

    final now = ref.watch(statusBarMomentProvider);
    final usage = usageOf(subscription);
    final desktop = widget.mode.isDesktop;

    final deadline =
        desktop
            ? barDeadline(
              expiresAt: subscription.expiresAt,
              resetsAt: subscription.refillAt,
              now: now,
              usage: usage,
            )
            : noteDeadline(
              expiresAt: subscription.expiresAt,
              resetsAt: subscription.refillAt,
              now: now,
              usage: usage,
            );

    final status = SubscriptionStatus(
      providerName: subscription.providerName,
      usage: usage,
      deadline: deadline,
      stateLine: subscription.state.line(context.t.subscription),
    );

    if (!desktop) {
      return SubscriptionStatusBar(mode: widget.mode, status: status);
    }

    final connected =
        ref.watch(connectionPhaseProvider) == ConnectionPhase.connected;
    final stats = connected ? ref.watch(vpnStatsProvider).value : null;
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
                  sessionDuration:
                      stats == null ? null : formatDuration(stats.durationMs),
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
    final stats = connected ? ref.watch(vpnStatsProvider).value : null;
    final addresses =
        connected ? ref.watch(externalAddressesControllerProvider) : null;

    final (protocol, transport) = switch (ref.watch(liveConnectionProvider)) {
      LiveSavedServer(:final server) when connected => (
        server.protocol,
        server.transport,
      ),
      LiveUnsavedServer(:final protocol) when connected => (protocol, null),
      _ => (null, null),
    };

    VoidCallback? copyOf(ExternalAddress? address) => switch (address) {
      ExternalAddressReported(:final value) =>
        () => Clipboard.setData(ClipboardData(text: value)),
      ExternalAddressPending() ||
      ExternalAddressUnsupported() ||
      ExternalAddressDisabled() ||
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
