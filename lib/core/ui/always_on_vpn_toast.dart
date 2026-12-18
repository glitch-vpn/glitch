// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/data_providers.dart';
import '../../data/vpn/system_consents.dart';
import '../../i18n/translations.g.dart';
import '../layout/shell_mode.dart';
import 'glitch_toast.dart';

/// OM14. Another app is always-on, so Android closes the consent before
/// drawing it. A plain refusal shows nothing. A television has no VPN
/// settings page to open.
void showAlwaysOnElsewhere(BuildContext context) {
  if (!context.mounted || context.shellMode.isTelevision) return;
  final container = ProviderScope.containerOf(context, listen: false);
  if (!container.read(systemConsentsProvider).asksVpnConsent) return;
  final labels = context.t.vpnConsent;
  GlitchToastMessenger.maybeOf(context)?.show(
    type: GlitchToastType.warning,
    title: labels.alwaysOnElsewhere,
    actionLabel: labels.vpnSettings,
    onAction: () => container.read(systemKillSwitchProvider).openSettings(),
  );
}

/// What a consent request shows. Granted and refused show nothing here:
/// granted is the row's own read, and a refusal is a Cancel.
void showVpnConsentAnswer(BuildContext context, VpnConsentAnswer answer) {
  switch (answer) {
    case VpnConsentAnswer.closedAtOnce:
      showAlwaysOnElsewhere(context);
    case VpnConsentAnswer.granted:
    case VpnConsentAnswer.refused:
      return;
  }
}

/// The VPN-access row's grant: the system's dialog, then [showVpnConsentAnswer].
Future<void> grantVpnAccess(BuildContext context, WidgetRef ref) async {
  final answer = await ref.read(systemConsentsProvider).requestVpnConsent();
  if (!context.mounted) return;
  showVpnConsentAnswer(context, answer);
}
