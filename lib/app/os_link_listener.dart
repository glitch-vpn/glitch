// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/layout/shell_mode.dart';
import '../core/ui/glitch_toast.dart';
import '../core/ui/tv_remote_controls.dart';
import '../data/net/device_link/link_direction.dart';
import '../data/net/device_link/link_invitation.dart';
import '../data/sources/deep_link_schemes.dart';
import '../data/sources/incoming_link.dart';
import '../features/home/application/device_link_steps.dart';
import '../features/home/presentation/add_config_panel.dart';
import '../features/settings/presentation/routing_import_panel.dart';
import '../i18n/translations.g.dart';
import 'os_link_source.dart';
import 'receive_from_tv/receive_from_tv_panel.dart';

/// The one way a link from outside gets in: whatever the OS hands over is read
/// as what it carries and shown before anything is stored. Only `glitchvpn://`
/// is answered; `happ://` and `incy://` stay paste-only. A link arriving while
/// the add stepper is idle shows its confirmation there, not in a second
/// stepper.
class OsLinkListener extends ConsumerStatefulWidget {
  const OsLinkListener({
    required this.child,
    this.readLink = readIncomingLink,
    super.key,
  });

  final Widget child;

  /// Reads a delivered link; a test hands one that does not spawn a worker.
  final Future<IncomingLink> Function(String link) readLink;

  @override
  ConsumerState<OsLinkListener> createState() => _OsLinkListenerState();
}

class _OsLinkListenerState extends ConsumerState<OsLinkListener> {
  StreamSubscription<String>? _subscription;
  late final RoutingLinkHandler _routingHandler;

  @override
  void initState() {
    super.initState();
    _routingHandler = ref.read(routingLinkHandlerProvider)
      ..open = (json) => openRoutingLink(context, ref, json);
    final source = ref.read(osLinkSourceProvider);
    _subscription = source.links.listen(_deliver);
    unawaited(
      source.takeInitialLink().then((link) {
        if (mounted && link != null) _deliver(link);
      }),
    );
  }

  void _deliver(String raw) {
    final link = ownSchemeLinkFrom(raw);
    if (link == null) return;

    unawaited(_open(link));
  }

  Future<void> _open(String link) async {
    final toasts = GlitchToastMessenger.maybeOf(context);
    final translations = context.t;

    final incoming = await widget.readLink(link);
    if (!mounted) return;

    final remote =
        context.shellMode.isTelevision ? const TvRemoteControls() : null;

    switch (incoming) {
      case final IncomingImport link:
        await showAddConfig(context, ref, incoming: link, remote: remote);
      case final IncomingConfigs servers:
        await showAddConfig(
          context,
          ref,
          incomingServers: servers,
          remote: remote,
        );
      case IncomingRoutingProfile(:final json):
        await openRoutingLink(context, ref, json);
      case IncomingDeviceLink(:final invitation):
        // Only fills Send to TV or Receive from TV. Any app or web page can
        // fire this link, so nothing connects until the person has seen the
        // address, port and direction and taps. The television is always the
        // listener and has no Send to TV, so it answers neither direction.
        if (context.shellMode.isTelevision) break;
        await _openDeviceLink(invitation);
      case IncomingRefused(:final reason):
        toasts?.show(
          type: GlitchToastType.warning,
          message: switch (reason) {
            IncomingRefusal.unreadable =>
              translations.configImport.malformedLink,
            IncomingRefusal.encrypted =>
              translations.addConfig.cryptUnsupported,
          },
        );
    }
  }

  Future<void> _openDeviceLink(LinkInvitation invitation) async {
    final addFlow = ref.read(openAddConfigProvider).flow;
    final sendToTv =
        addFlow == null || addFlow.isDisposed ? null : addFlow.sendToTv;
    final receiveFlow = ref.read(openReceiveFromTvProvider).flow;
    final route = routeDeviceLink(invitation.direction, [
      if (sendToTv != null) sendToTv,
      if (receiveFlow != null) receiveFlow,
    ]);

    switch (route) {
      case DeviceLinkIgnored():
        return;
      case DeviceLinkFillsStep(:final step):
        step.fillFromLink(invitation);
      case DeviceLinkOpensStep():
        switch (invitation.direction) {
          case LinkDirection.toListener:
            await showAddConfig(context, ref, sendToTvInvitation: invitation);
          case LinkDirection.fromListener:
            await showReceiveFromTv(context, invitation: invitation);
        }
    }
  }

  @override
  void dispose() {
    _routingHandler.open = null;
    unawaited(_subscription?.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
