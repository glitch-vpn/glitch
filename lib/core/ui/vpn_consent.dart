// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/connect_cause.dart';
import '../../data/vpn/vpn_service.dart';
import '../../data/data_providers.dart';
import '../../data/vpn/autostart_permissions.dart';
import '../../data/vpn/system_consents.dart';
import '../../data/vpn/vpn_consent_question.dart';
import '../../i18n/translations.g.dart';
import '../theme/glitch_tokens.dart';
import 'always_on_vpn_toast.dart';
import 'own_route.dart';
import 'permission_screen.dart';

/// Where the VPN question is raised from, which the disclosure's words and the
/// television's way back follow.
enum VpnConsentAsker { connect, vpnAccessRow, killSwitchRow }

/// K45's VPN disclosure, OM6, OB3, TV129 and OM21: a screen of its own right
/// before Android's consent. True only for Continue; Not now and Back leave it
/// false.
Future<bool> showVpnDisclosure(
  BuildContext context, {
  VpnConsentAsker asker = VpnConsentAsker.connect,
}) async {
  final consented = await pushPermissionScreen<bool>(
    context,
    (_) => VpnDisclosureScreen(asker: asker),
  );
  return consented ?? false;
}

/// What the disclosure's route shows; Continue pops true, the other ways false.
class VpnDisclosureScreen extends StatelessWidget {
  const VpnDisclosureScreen({this.asker = VpnConsentAsker.connect, super.key});

  final VpnConsentAsker asker;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final labels = t.onboarding.vpnDisclosure;
    final icons = context.tokens.icons;
    final fromKillSwitch = asker == VpnConsentAsker.killSwitchRow;
    return PermissionScreen(
      icon: icons.vpnLock,
      title: labels.title,
      subtitle: fromKillSwitch ? labels.killSwitchLine : labels.line,
      systemNote: fromKillSwitch ? labels.killSwitchNext : labels.next,
      tvBackLabel:
          asker == VpnConsentAsker.connect
              ? t.navigation.home
              : t.navigation.settings,
      continueLabel: t.common.kContinue,
      notNowLabel: t.common.notNow,
      onContinue: () => closeOwnRoute(context, true),
      onNotNow: () => closeOwnRoute(context, false),
      body: PermissionFacts(
        facts: [
          PermissionFact(
            icon: icons.routing,
            title: labels.routeTitle,
            description: labels.routeDescription,
          ),
          PermissionFact(
            icon: icons.shieldLock,
            title: labels.telemetryTitle,
            description: labels.telemetryDescription,
          ),
        ],
      ),
    );
  }
}

/// Asks for Android's VPN consent through the disclosure, and answers whether
/// it was granted; false at once while the question already stands. Android's
/// OK takes the tunnel from another app that has it, so its dialog is not
/// raised once [stillWanted] is false. A connect it refused, or that Android
/// closed at once, is Home's to tell; elsewhere the latter shows the always-on
/// toast.
Future<bool> askVpnConsent(
  BuildContext context,
  ProviderContainer container, {
  required bool Function() stillWanted,
  VpnConsentAsker asker = VpnConsentAsker.connect,
}) => container.read(vpnConsentQuestionProvider.notifier).ask(() async {
  if (!await showVpnDisclosure(context, asker: asker) || !stillWanted()) {
    return false;
  }
  // The consent can arrive while a row's screen stands.
  if (asker != VpnConsentAsker.connect && await _isGranted(container)) {
    return true;
  }
  final standing = container.read(standingConnectFailureProvider.notifier);
  switch (await container.read(systemConsentsProvider).requestVpnConsent()) {
    case VpnConsentAnswer.granted:
      // The provider keeps the answer it read before the dialog. It is read
      // again before the caller goes on, so that the next one sees the grant.
      // Android's answer is the grant, whatever the read says.
      await _isGranted(container);
      return true;
    case VpnConsentAnswer.refused:
      if (asker == VpnConsentAsker.connect) {
        standing.tell(const VpnPermissionDenied());
      }
      return false;
    case VpnConsentAnswer.closedAtOnce:
      final toldByHome =
          asker == VpnConsentAsker.connect &&
          standing.tell(const ConsentClosedAtOnce());
      if (!toldByHome && context.mounted) showAlwaysOnElsewhere(context);
      return false;
  }
});

/// Whether the consent is held, as the system answers now: the provider's kept
/// answer may be unread or old. A read that fails counts as not held.
Future<bool> _isGranted(ProviderContainer container) => container
    .refresh(vpnConsentProvider.future)
    .then((granted) => granted == true, onError: (Object _) => false);

/// Answers for a row of Settings, where no press stands behind the question:
/// true at once where the consent is held, and [askVpnConsent] otherwise. The
/// screen stands over the root navigator, so the panel of the row can close
/// meanwhile.
Future<bool> askVpnConsentFromSettings(
  BuildContext context,
  VpnConsentAsker asker,
) async {
  final overlay = Navigator.of(context, rootNavigator: true).overlay!;
  final container = ProviderScope.containerOf(context, listen: false);
  if (await _isGranted(container)) return true;
  if (!overlay.mounted) return false;
  return askVpnConsent(
    overlay.context,
    container,
    stillWanted: () => true,
    asker: asker,
  );
}
