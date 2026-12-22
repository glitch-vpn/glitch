// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/glitch_settings_group.dart';
import '../../../core/ui/vpn_consent.dart';
import '../../../data/data_providers.dart';
import '../../../i18n/translations.g.dart';

/// The phone's kill switch row: Android holds traffic without a VPN only
/// through its own always-on setting, so the row reports that setting and a
/// tap opens the system's VPN settings, after the VPN consent where it is
/// missing, since that page lists only the apps that hold it. It reads the setting again whenever
/// the app returns from there; where the system does not say, no value shows.
class KillSwitchRow extends ConsumerStatefulWidget {
  const KillSwitchRow({super.key});

  @override
  ConsumerState<KillSwitchRow> createState() => _KillSwitchRowState();
}

class _KillSwitchRowState extends ConsumerState<KillSwitchRow>
    with WidgetsBindingObserver {
  bool? _on;
  StreamSubscription<void>? _tunnelChanges;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _read();
    _tunnelChanges = ref.read(systemKillSwitchProvider).onTunnelChanged.listen((
      _,
    ) {
      _read();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _tunnelChanges?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _read();
  }

  Future<void> _read() async {
    final on = await ref.read(systemKillSwitchProvider).isOn();
    if (mounted) setState(() => _on = on);
  }

  Future<void> _openSystemSettings() async {
    final systemKillSwitch = ref.read(systemKillSwitchProvider);
    if (ref.read(systemConsentsProvider).asksVpnConsent &&
        !await askVpnConsentFromSettings(
          context,
          VpnConsentAsker.killSwitchRow,
        )) {
      return;
    }
    await systemKillSwitch.openSettings();
  }

  @override
  Widget build(BuildContext context) {
    final labels = context.t.settings.killSwitch;
    final on = _on;
    return GlitchSettingsRow(
      icon: context.tokens.icons.blocked,
      label: labels.title,
      description: labels.description,
      value:
          on == null
              ? null
              : on
              ? labels.on
              : labels.off,
      trail: GlitchRowTrail.external,
      onTap: _openSystemSettings,
    );
  }
}
