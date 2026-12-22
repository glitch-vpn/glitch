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
import '../../../data/data_providers.dart';
import '../../../data/live_session.dart';
import '../../../data/repositories/server_selection.dart';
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

/// Asks for Android's VPN consent through the disclosure, and answers whether
/// it was granted; false at once while the question already stands. Android's
/// OK takes the tunnel from another app that has it, so its dialog is not
/// raised once [stillWanted] is false. One it closes at once shows the
/// always-on toast.
Future<bool> askVpnConsent(
  BuildContext context,
  ProviderContainer container, {
  required bool Function() stillWanted,
}) => container.read(vpnConsentQuestionProvider.notifier).ask(() async {
  if (!await showVpnDisclosure(context) || !stillWanted()) return false;
  switch (await container.read(systemConsentsProvider).requestVpnConsent()) {
    case VpnConsentAnswer.granted:
      // The provider keeps the answer it read before the dialog. It is read
      // again before this press goes on, so that the next one sees the grant.
      await container.refresh(vpnConsentProvider.future);
      return true;
    case VpnConsentAnswer.refused:
      return false;
    case VpnConsentAnswer.closedAtOnce:
      if (context.mounted) showAlwaysOnElsewhere(context);
      return false;
  }
});

/// What a press does; [consentGranted] says that Android granted the consent
/// for this very press.
typedef _ConsentPress =
    Future<Result<void, ConnectFailure>> Function(
      HomeController home, {
      required bool consentGranted,
    });

/// Runs [press] at once, or after the VPN consent where [startsSession] and the
/// press would enter the VPN without it. Whatever runs goes on behind the
/// question, and nothing of the press is done before the answer. Null where
/// nothing is left to report: the question was declined or stood already, or a
/// disconnect or another start came before the answer.
///
/// [refusalAfterWait] is asked once the consent is there: what the press was
/// made on can have gone meanwhile. A failure is the answer, with [press] not
/// run.
///
/// The question stands over the root navigator, so the panel the press was made
/// in can close meanwhile.
Future<Result<void, ConnectFailure>?> _throughDisclosure(
  BuildContext context,
  _ConsentPress press, {
  bool startsSession = true,
  Future<ConnectFailure?> Function(HomeController home)? refusalAfterWait,
}) async {
  final container = ProviderScope.containerOf(context, listen: false);
  final home = container.read(homeControllerProvider.notifier);
  if (!startsSession || !_consentDue(container, home)) {
    return press(home, consentGranted: false);
  }

  final starts = container.read(sessionStartProvider.notifier);
  final generation = starts.generation;
  bool stillWanted() => !starts.cancelledSince(generation);
  final overlay = Navigator.of(context, rootNavigator: true).overlay!;
  final granted = await askVpnConsent(
    overlay.context,
    container,
    stillWanted: stillWanted,
  );
  if (!granted || !stillWanted()) return null;
  final refusal = await refusalAfterWait?.call(home);
  if (!stillWanted()) return null;
  return refusal == null ? press(home, consentGranted: true) : Err(refusal);
}

/// Whether a start needs the VPN consent and does not have it. The grant is the
/// plugin's read ([vpnConsentProvider]): a revoke, a takeover or another VPN's
/// consent makes it false, and a connect that fails after a grant does not. A
/// read that did not answer counts as not granted. A proxy takes no tunnel, and
/// a session that replaces a running VPN has its consent.
bool _consentDue(ProviderContainer container, HomeController home) =>
    container.read(preferencesProvider).value?.sessionProxy == null &&
    vpnDisclosureDue(
      asksConsent: container.read(systemConsentsProvider).asksVpnConsent,
      granted: container.read(vpnConsentProvider).value == true,
    ) &&
    !home.replacesRunningVpn;

/// Puts the session on the current selection again, after the VPN consent where
/// that enters the VPN without it. A toast's action outlives the route it was
/// offered from, so it holds the root [navigator].
Future<Result<void, ConnectFailure>> reconnectThroughDisclosure(
  NavigatorState? navigator,
) async {
  final context = navigator?.overlay?.context;
  if (context == null || !context.mounted) return const Ok(null);
  return await _throughDisclosure(
        context,
        (home, {required consentGranted}) =>
            home.reconnect(consentGranted: consentGranted),
      ) ??
      const Ok(null);
}

/// Picks [selection], after the VPN consent where the pick enters the VPN
/// without it: until the answer the old choice stands and [onPicked], which
/// closes the panel of the pick, is not called. A pick with no server left by
/// then changes nothing and says so.
Future<Result<void, ConnectFailure>?> selectThroughDisclosure(
  BuildContext context,
  WidgetRef ref,
  ServerSelection selection, {
  VoidCallback? onPicked,
}) => _throughDisclosure(
  context,
  startsSession: ref
      .read(homeControllerProvider.notifier)
      .startsSession(selection),
  refusalAfterWait: (home) => home.pickRefusal(selection),
  (home, {required consentGranted}) {
    if (context.mounted) onPicked?.call();
    return switch (selection) {
      SelectedServer(:final serverId, :final pickedFrom) => home.selectServer(
        serverId,
        pickedFrom: pickedFrom,
        consentGranted: consentGranted,
      ),
      SelectedBalancer(:final group) => home.selectGroupAuto(
        group,
        consentGranted: consentGranted,
      ),
      SelectedAllProviders() => home.selectAllProviders(
        consentGranted: consentGranted,
      ),
    };
  },
);

/// Connects the selection, after the VPN consent where it is missing. Null
/// where nothing is left to report, and the next Connect asks again.
Future<Result<void, ConnectFailure>?> connectThroughDisclosure(
  BuildContext context,
  WidgetRef ref,
) async {
  if (ref.read(preferencesProvider).value?.sessionProxy != null) {
    return ref.read(homeControllerProvider.notifier).connectWithoutDisclosure();
  }
  final starts = ref.read(sessionStartProvider.notifier);
  final generation = starts.generation;
  await ref.read(vpnConsentProvider.future);
  if (!context.mounted || starts.cancelledSince(generation)) return null;
  final result = await _throughDisclosure(
    context,
    (home, {required consentGranted}) => home.connect(),
  );
  if (result case Err(failure: ConsentClosedAtOnce()) when context.mounted) {
    showAlwaysOnElsewhere(context);
    return null;
  }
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
