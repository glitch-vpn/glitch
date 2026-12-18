// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/format/units.dart';
import '../../../core/layout/shell_mode.dart';
import '../../../core/result.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/always_on_vpn_toast.dart';
import '../../../core/ui/glyph_slot.dart';
import '../../../core/ui/permission_screen.dart';
import '../../../data/data_providers.dart' show systemConsentsProvider;
import '../../../data/vpn/autostart_permissions.dart';
import '../../../data/vpn/system_consents.dart';
import '../../../data/vpn/vpn_service.dart';
import '../../../i18n/translations.g.dart';
import '../application/home_notifier.dart';
import '../application/permission_schedule.dart';

/// K45's VPN disclosure, OM6, OB3 and TV129: a screen of its own right before
/// Android's consent. True only for Continue; Not now and Back leave it false.
Future<bool> showVpnDisclosure(BuildContext context) async {
  final consented = await pushPermissionScreen<bool>(
    context,
    (_) => const VpnDisclosureScreen(),
  );
  return consented ?? false;
}

/// What the disclosure's route shows; Continue pops true, the other ways false.
class VpnDisclosureScreen extends StatelessWidget {
  const VpnDisclosureScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final labels = t.onboarding.vpnDisclosure;
    final icons = context.tokens.icons;
    return PermissionScreen(
      icon: icons.vpnLock,
      title: labels.title,
      subtitle: labels.line,
      systemNote: labels.next,
      continueLabel: t.common.kContinue,
      notNowLabel: t.common.notNow,
      onContinue: () => Navigator.of(context).pop(true),
      onNotNow: () => Navigator.of(context).pop(false),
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

/// The disclosure and Android's consent for a start Home has resolved as VPN.
Future<bool> _requestVpnConsent(
  BuildContext context,
  ProviderContainer container,
) async {
  if (!context.mounted) return false;
  final consents = container.read(systemConsentsProvider);
  if (!consents.asksVpnConsent) return true;
  final granted = await container.read(vpnConsentProvider.future);
  final due = vpnDisclosureDue(
    asksConsent: consents.asksVpnConsent,
    granted: granted == true,
  );
  if (!context.mounted) return false;
  if (!due) return true;
  if (!await showVpnDisclosure(context) || !context.mounted) return false;
  switch (await consents.requestVpnConsent()) {
    case VpnConsentAnswer.granted:
      if (!context.mounted) return false;
      // The provider keeps the answer it read before the dialog. The next
      // Connect in this session has to see the grant.
      container.invalidate(vpnConsentProvider);
      return true;
    case VpnConsentAnswer.refused:
      return false;
    case VpnConsentAnswer.closedAtOnce:
      showAlwaysOnElsewhere(context);
      return false;
  }
}

/// Connects the selection, after the VPN disclosure while the system does not
/// report the consent as granted. Null where the disclosure or Android's
/// dialog was declined, so nothing is connected and nothing is reported, and
/// the next Connect shows the disclosure again. The grant is the plugin's
/// read ([vpnConsentProvider]): a revoke, a takeover or another VPN's consent
/// makes it false, and a connect that fails after a grant does not. A read
/// that did not answer counts as not granted. A dialog Android closes at once
/// shows the always-on toast.
Future<Result<void, ConnectFailure>?> connectThroughDisclosure(
  BuildContext context,
  ProviderContainer container, {
  bool replace = false,
}) {
  final home = container.read(homeControllerProvider.notifier);
  return startThroughDisclosure(
    context,
    container,
    (request) =>
        replace
            ? home.reconnect(requestVpnConsent: request)
            : home.connect(requestVpnConsent: request),
  );
}

/// Reconnect actions can outlive their route. The navigator's overlay presents
/// any consent needed by the replacement.
Future<Result<void, ConnectFailure>> reconnectThroughDisclosure(
  NavigatorState? navigator,
) async {
  final context = navigator?.overlay?.context;
  if (context == null || !context.mounted) return const Ok(null);
  final container = ProviderScope.containerOf(context, listen: false);
  return await connectThroughDisclosure(context, container, replace: true) ??
      const Ok(null);
}

Future<Result<void, ConnectFailure>?> startThroughDisclosure(
  BuildContext context,
  ProviderContainer container,
  Future<Result<void, ConnectFailure>> Function(VpnStartConsent) start,
) async {
  final result = await start(() => _requestVpnConsent(context, container));
  if (result case Err(failure: ConsentClosedAtOnce()) when context.mounted) {
    showAlwaysOnElsewhere(context);
    return null;
  }
  if (result case Err(failure: StartCancelled())) return null;
  return result;
}

/// K45's notifications' rationale, OM10 and OM12, at the first Connected; what
/// the schedule says (`notificationRationaleDue`) is shown, and Android's prompt
/// follows Continue.
Future<void> offerNotificationRationale(
  BuildContext context,
  WidgetRef ref,
) async {
  final ask = ref.read(notificationRationaleAskProvider.notifier);
  final due = await ask.due(television: context.shellMode.isTelevision);
  if (due == NotificationRationale.none || !context.mounted) return;

  final continued = await pushPermissionScreen<bool>(
    context,
    (_) =>
        NotificationRationaleScreen(again: due == NotificationRationale.again),
  );
  await ask.answered(due, continued: continued ?? false);
}

/// What the rationale's route shows; [again] is the second ask, whose way out
/// is Don't ask again.
class NotificationRationaleScreen extends StatelessWidget {
  const NotificationRationaleScreen({required this.again, super.key});

  final bool again;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final labels = t.onboarding.notifications;
    return PermissionScreen(
      icon: context.tokens.icons.notifications,
      title: labels.title,
      subtitle: labels.line,
      systemNote: labels.next,
      continueLabel: t.common.kContinue,
      notNowLabel: again ? labels.dontAskAgain : t.common.notNow,
      onContinue: () => Navigator.of(context).pop(true),
      onNotNow: () => Navigator.of(context).pop(false),
      body: const StatusNotificationSample(),
    );
  }
}

/// The tunnel's notification in miniature, so the screen shows what it asks
/// for: the app's mark and name, Connected, the traffic down and up, and
/// Disconnect.
class StatusNotificationSample extends StatelessWidget {
  const StatusNotificationSample({super.key});

  static const downloaded = 13002342;
  static const uploaded = 1153434;

  /// The app's mark in its round plate, as Android draws a notification's icon.
  static const _markPlate = 24.0;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;
    final typography = tokens.typography;
    final icons = tokens.icons;

    return ExcludeSemantics(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surface2,
          borderRadius: BorderRadius.circular(metrics.roundDialog),
        ),
        child: Padding(
          padding: EdgeInsets.all(metrics.spacingMd),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: metrics.spacingXs,
            children: [
              Row(
                spacing: metrics.spacingXs,
                children: [
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: colors.accentBgBlue,
                      shape: BoxShape.circle,
                    ),
                    child: SizedBox.square(
                      dimension: _markPlate * metrics.scale,
                      child: Center(
                        child: GlyphSlot(
                          icon: icons.appMark,
                          size: 12,
                          color: colors.accentBlueFg,
                        ),
                      ),
                    ),
                  ),
                  Text(
                    t.notification.title,
                    style: typography.bodyS.copyWith(color: colors.mutedFg),
                  ),
                ],
              ),
              Text(
                t.notification.connected,
                style: typography.rowTitle.copyWith(color: colors.fg),
              ),
              Row(
                spacing: metrics.spacingSm,
                children: [
                  _Traffic(icon: icons.download, bytes: downloaded),
                  _Traffic(icon: icons.upload, bytes: uploaded),
                ],
              ),
              Text(
                t.notification.disconnectAction,
                style: typography.labelS.copyWith(color: colors.accentBlueFg),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Traffic extends StatelessWidget {
  const _Traffic({required this.icon, required this.bytes});

  final IconData icon;
  final int bytes;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: tokens.metrics.spacing2xs,
      children: [
        GlyphSlot(icon: icon, size: 12, color: tokens.colors.mutedFg),
        Text(
          formatBytes(bytes, context.t.notification.units),
          style: tokens.typography.codeS.copyWith(
            color: tokens.colors.strongMuted,
          ),
        ),
      ],
    );
  }
}
