// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/net/device_link/link_direction.dart';
import '../data/sources/deep_link_schemes.dart';
import '../data/sources/incoming_link.dart';
import '../features/home/application/config_sender.dart';
import '../features/home/application/device_link_steps.dart';
import '../features/home/application/qr_scan_flow.dart';
import '../features/home/application/qr_scanner.dart';
import '../features/home/application/send_to_tv_flow.dart';
import '../features/home/presentation/add_config_panel.dart';
import '../features/settings/presentation/routing_import_panel.dart';
import 'first_run/first_run_import_launch.dart';
import 'incoming_link_router.dart';
import 'os_link_source.dart';
import 'receive_from_tv/receive_from_tv_flow.dart';
import 'receive_from_tv/receive_from_tv_panel.dart';
import 'receive_from_tv/receiving_link_opener.dart';

/// Where the app opens what it is handed to read: a link the OS delivers, and
/// what the «Scan QR code» sheet reads, which it serves through [QrScanHost].
/// Both go through the same reader and `openIncomingLink`, and what is shown is
/// shown before anything is stored. Only `glitchvpn://` is answered from the OS;
/// `happ://` and `incy://` stay paste-only. A link arriving while the add
/// stepper is idle shows its confirmation there, not in a second stepper. A TV's
/// code opens at once when it was scanned and waits for Connect when it came
/// from outside.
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
  late final QrScanHost _scanHost;

  @override
  void initState() {
    super.initState();
    _routingHandler = ref.read(routingLinkHandlerProvider)
      ..open = (json) => openRoutingLink(context, ref, json);
    _scanHost = ref.read(qrScanHostProvider);
    _serveScanner();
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
    final incoming = await widget.readLink(link);
    if (!mounted) return;
    // The first run leaves its add step out once an import is under way.
    switch (incoming) {
      case IncomingImport() || IncomingConfigs():
        ref.read(firstRunImportLaunchProvider.notifier).mark();
      case IncomingRoutingProfile() ||
          IncomingDeviceLink() ||
          IncomingRefused():
        break;
    }
    await openIncomingLink(context, ref, incoming);
  }

  /// What the «Scan QR code» sheet reads and opens goes the way a link from
  /// outside does; only a TV's code connects at once.
  void _serveScanner() {
    final host = _scanHost;
    host.read = (text) {
      final own = ownSchemeLinkFrom(text);
      return own != null ? widget.readLink(own) : readScannedImport(text);
    };
    host.open = (incoming, {required connectNow}) async {
      if (!mounted) return;
      await openIncomingLink(context, ref, incoming, connectNow: connectNow);
    };
    host.newStep = (direction) {
      switch (direction) {
        case LinkDirection.toListener:
          return ref
                  .read(openAddConfigProvider)
                  .sendToTvFromOptions
                  ?.newStep() ??
              SendToTvFlow(
                open: ref.read(configSenderOpenerProvider),
                scanner: ref.read(qrScannerProvider),
                scanHost: _scanHost,
              );
        case LinkDirection.fromListener:
          return ReceiveFromTvFlow(
            open: ref.read(receivingLinkOpenerProvider),
            scanner: ref.read(qrScannerProvider),
            scanHost: _scanHost,
          );
      }
    };
    host.handOver = (step) async {
      if (!mounted) {
        endUnshownStep(step);
        return;
      }
      switch (step) {
        case final SendToTvFlow sendToTv:
          final fromOptions =
              ref.read(openAddConfigProvider).sendToTvFromOptions;
          if (fromOptions != null) {
            fromOptions.adopt(sendToTv);
          } else {
            await showAddConfig(context, ref, connectedSendToTv: sendToTv);
          }
        case final ReceiveFromTvFlow receiving:
          await showReceiveFromTv(context, flow: receiving);
      }
    };
  }

  @override
  void dispose() {
    _routingHandler.open = null;
    _scanHost
      ..read = null
      ..open = null
      ..newStep = null
      ..handOver = null;
    unawaited(_subscription?.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
