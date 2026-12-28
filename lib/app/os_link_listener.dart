// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/ui/glitch_toast.dart';
import '../data/net/device_link/link_direction.dart';
import '../data/sources/deep_link_schemes.dart';
import '../data/sources/incoming_link.dart';
import '../features/home/application/config_sender.dart';
import '../features/home/application/device_link_steps.dart';
import '../features/home/application/qr_scan_flow.dart';
import '../features/home/application/qr_scanner.dart';
import '../features/home/application/send_to_tv_flow.dart';
import '../features/home/presentation/add_config_panel.dart';
import '../features/settings/presentation/kill_switch_on_dialog.dart'
    show killSwitchQuestionProvider;
import '../features/settings/presentation/routing_import_panel.dart';
import '../i18n/translations.g.dart';
import 'incoming_link_router.dart';
import 'os_link_source.dart';
import 'receive_from_tv/receive_from_tv_flow.dart';
import 'receive_from_tv/receive_from_tv_panel.dart';
import 'receive_from_tv/receiving_link_opener.dart';

/// Where the app opens what it is handed to read: a link the OS delivers, and
/// what the «Scan QR code» sheet reads, which it serves through [QrScanHost].
/// Both go through the same reader and `openIncomingLink`, and what is shown is
/// shown before anything is stored. Only `glitch://` is answered from the OS;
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

  bool _reading = false;

  /// The last link that came while another was being read.
  String? _latest;

  /// The last link that came while the Kill switch's question stood.
  IncomingLink? _awaitsKillSwitch;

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

    unawaited(_read(link));
  }

  /// One link is read at a time, and of those that come meanwhile only the last
  /// is read after it, so a page that sends many starts one worker.
  Future<void> _read(String link) async {
    _latest = link;
    if (_reading) return;
    _reading = true;
    try {
      for (var next = _latest; next != null; next = _latest) {
        _latest = null;
        final incoming = await widget.readLink(next);
        if (!mounted) return;
        unawaited(_open(incoming));
      }
    } finally {
      _reading = false;
    }
  }

  /// Closing the Kill switch's question would turn it off, so a link waits for
  /// its answer. The last of those that wait, or null for the others.
  Future<IncomingLink?> _pastKillSwitchQuestion(IncomingLink incoming) async {
    final answer = ref.read(killSwitchQuestionProvider).answer;
    if (answer == null) return incoming;
    _awaitsKillSwitch = incoming;
    await answer;
    return mounted && identical(_awaitsKillSwitch, incoming) ? incoming : null;
  }

  Future<void> _open(IncomingLink link) async {
    final incoming = await _pastKillSwitchQuestion(link);
    if (incoming == null || !mounted) return;
    final opened = await openIncomingLink(context, ref, incoming);
    if (opened || !mounted) return;
    // The toast holds the one link left out last, for as long as it stands.
    GlitchToastMessenger.maybeOf(context)?.show(
      type: GlitchToastType.warning,
      message: openLinkQuestion(context, ref),
      actionLabel: context.t.linkWarning.open,
      onAction: () => unawaited(_openInstead(incoming)),
      topic: leftOutLinkTopic,
      fromOutside: true,
    );
  }

  Future<void> _openInstead(IncomingLink link) async {
    if (!mounted) return;
    final incoming = await _pastKillSwitchQuestion(link);
    if (incoming == null || !mounted) return;
    if (!await giveUpWorkBegun(context, ref) || !mounted) return;
    await _open(incoming);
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
