// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/ui/glitch_toast.dart';
import '../../../data/data_providers.dart';
import '../../../data/vpn/process_end.dart';
import '../../../i18n/translations.g.dart';

/// OM15 and TV166: once, when another VPN app took the tunnel. While the
/// app is in the background the toast waits for the next open. A desktop
/// has no such takeover.
class TakenTunnelNotice extends ConsumerStatefulWidget {
  const TakenTunnelNotice({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<TakenTunnelNotice> createState() => _TakenTunnelNoticeState();
}

class _TakenTunnelNoticeState extends ConsumerState<TakenTunnelNotice>
    with WidgetsBindingObserver {
  StreamSubscription<void>? _signals;
  var _showing = false;
  var _queued = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _signals = tunnelTakenSignals.listen((_) {
      unawaited(_showIfDue());
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_showIfDue());
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_signals?.cancel());
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) unawaited(_showIfDue());
  }

  Future<void> _showIfDue() async {
    if (_showing) {
      _queued = true;
      return;
    }
    _showing = true;
    try {
      do {
        _queued = false;
        await _showOnce();
      } while (_queued && mounted);
    } finally {
      _showing = false;
    }
  }

  Future<void> _showOnce() async {
    if (!mounted) return;
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    if (lifecycle != null && lifecycle != AppLifecycleState.resumed) return;
    if (!ref.read(systemConsentsProvider).asksVpnConsent) return;
    final due = await takeTunnelTaken();
    if (!due || !mounted) return;
    GlitchToastMessenger.maybeOf(
      context,
    )?.show(type: GlitchToastType.warning, title: context.t.vpnConsent.taken);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
