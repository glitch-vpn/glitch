// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart';

import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/glitch_settings_group.dart';
import '../../../data/data_providers.dart';
import '../../../data/vpn/autostart_permissions.dart';
import '../../../data/vpn/system_consents.dart';
import '../../../i18n/translations.g.dart';
import '../application/battery_offer.dart';
import 'autostart_needs.dart';

/// OM18, OB5 and OM19: what Android holds, at the head of Settings › Connection.
/// Each row opens the system page that changes it. The value turns warning
/// while Start automatically needs that permission.
class SystemStateRows extends ConsumerStatefulWidget {
  const SystemStateRows({super.key});

  @override
  ConsumerState<SystemStateRows> createState() => _SystemStateRowsState();
}

class _SystemStateRowsState extends ConsumerState<SystemStateRows>
    with WidgetsBindingObserver {
  Map<NoticeChannel, ChannelSound>? _channels;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_readChannels());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) unawaited(_readChannels());
  }

  Future<void> _readChannels() async {
    final sounds = await ref.read(systemConsentsProvider).channelSounds();
    if (mounted) setState(() => _channels = sounds);
  }

  @override
  Widget build(BuildContext context) {
    final preferences = ref.watch(preferencesProvider).value;
    if (preferences == null) return const SizedBox.shrink();
    final start = preferences.startWithSystem;
    final t = context.t;
    final icons = context.tokens.icons;
    final warning = context.tokens.colors.warningFg;
    final rows = <Widget>[];

    final notifications = ShownPermission.from(
      ref.watch(notificationPermissionProvider),
    );
    if (_channels != null && !notifications.pending) {
      final channel = _channels![NoticeChannel.vpnStatus];
      final allowed = notifications.failed ? null : notifications.value;
      final state = _vpnStatus(t, channel, allowed);
      rows.add(
        _row(
          icon: icons.notifications,
          label: t.notification.channel,
          state: state,
          warning: warning,
          warn: start && !state.granted,
          onTap:
              () => unawaited(
                ref
                    .read(systemConsentsProvider)
                    .openChannelSettings(NoticeChannel.vpnStatus),
              ),
        ),
      );
    }

    final battery = ShownPermission.from(ref.watch(batteryStateProvider));
    if (!battery.pending) {
      final held = battery.failed ? null : battery.value;
      final state = batteryUsageState(t, held);
      rows.add(
        _row(
          icon: icons.battery,
          label: t.settings.autostart.batteryUsage.title,
          state: state,
          warning: warning,
          warn: start && !state.granted,
          onTap:
              () => unawaited(
                openBatteryOffer(
                  ref,
                  held == VpnBatteryState.optimized
                      ? BatteryOffer.exemption
                      : BatteryOffer.page,
                ),
              ),
        ),
      );
    }

    final xiaomi = ShownPermission.from(ref.watch(xiaomiAutostartProvider));
    if (!xiaomi.pending && (xiaomi.failed || xiaomi.value != null)) {
      final state = xiaomiAutostartState(
        t,
        xiaomi.failed ? XiaomiAutostart.unknown : xiaomi.value!,
      );
      rows.add(
        _row(
          icon: icons.xiaomiAutostart,
          label: t.settings.autostart.xiaomiAutostart,
          state: state,
          warning: warning,
          warn: start && !state.granted,
          onTap: () => unawaited(ref.read(openXiaomiAutostartProvider)()),
        ),
      );
    }

    if (rows.isEmpty) return const SizedBox.shrink();
    return GlitchSettingsGroup(children: rows);
  }
}

/// On while notifications are enabled for the app and, once the channel
/// exists, it is not blocked. Before the channel exists the app-level
/// setting is the whole answer. A read that did not answer stays unreadable.
AutostartState _vpnStatus(
  Translations t,
  ChannelSound? channel,
  bool? allowed,
) {
  final words = t.settings.autostart;
  if (allowed == null) return (text: words.unreadable, granted: false);
  final on = allowed && channel != ChannelSound.off;
  return (text: on ? words.on : words.off, granted: on);
}

GlitchSettingsRow _row({
  required IconData icon,
  required String label,
  required AutostartState state,
  required Color warning,
  required bool warn,
  required VoidCallback onTap,
}) {
  return GlitchSettingsRow(
    icon: icon,
    label: label,
    description: state.text,
    descriptionColor: warn ? warning : null,
    trail: GlitchRowTrail.external,
    onTap: onTap,
  );
}
