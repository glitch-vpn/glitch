// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/layout/shell_mode.dart';
import '../../../core/ui/glitch_toast.dart';
import '../../../data/data_providers.dart';
import '../../../data/vpn/autostart_permissions.dart';
import '../../../i18n/translations.g.dart';
import '../../settings/application/battery_offer.dart';

/// OM16: once, on the next open after a tunnel the system killed. A reboot,
/// an update, a force-stop and a crash are not that, and a television has no
/// battery page to open. A desktop asks for none.
class StoppedTunnelNotice extends ConsumerStatefulWidget {
  const StoppedTunnelNotice({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<StoppedTunnelNotice> createState() =>
      _StoppedTunnelNoticeState();
}

class _StoppedTunnelNoticeState extends ConsumerState<StoppedTunnelNotice> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_offer());
    });
  }

  Future<void> _offer() async {
    if (!mounted || context.shellMode.isTelevision) return;
    if (!ref.read(systemConsentsProvider).offersStatusNotification) return;
    try {
      final stopped =
          await ref.read(activeConnectionProvider).systemStoppedTheTunnel;
      if (!stopped || !mounted) return;
      final battery = await ref.read(batteryStateProvider.future);
      final xiaomi = await ref.read(xiaomiAutostartProvider.future);
      if (!mounted) return;
      final offer = batteryOfferFor(state: battery, xiaomi: xiaomi != null);
      if (offer == BatteryOffer.none) return;
      final labels = context.t;
      GlitchToastMessenger.maybeOf(context)?.show(
        type: GlitchToastType.warning,
        title: labels.batteryRequest.stoppedBySystem,
        actionLabel: labels.settings.autostart.batteryUsage.title,
        onAction: () => unawaited(openBatteryOffer(ref, offer)),
      );
    } on Object {
      // A launch that cannot read the session has nothing to say about it.
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
