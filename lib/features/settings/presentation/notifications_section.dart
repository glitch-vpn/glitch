// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/layout/shell_mode.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/failure_reporter.dart';
import '../../../core/ui/glitch_container_route.dart';
import '../../../core/ui/glitch_section.dart';
import '../../../core/ui/glitch_settings_group.dart';
import '../../../core/ui/glitch_toggle.dart';
import '../../../data/data_providers.dart';
import '../../../data/updates/app_update_checker.dart';
import '../../../data/vpn/autostart_permissions.dart';
import '../../../data/vpn/system_consents.dart';
import '../../../i18n/translations.g.dart';
import '../application/announcement_switches.dart';
import 'autostart_needs.dart';
import 'setting_toggle_row.dart';
import 'system_state_rows.dart';

/// Writes the opposite of [provider]'s switch.
Future<void> toggleAnnouncement(
  BuildContext context,
  WidgetRef ref,
  AnnouncementSwitch provider,
) async {
  final report = repositoryFailureReporter(context);
  report(
    await ref
        .read(subscriptionRepositoryProvider)
        .setAnnounceEnabled(provider.providerId, enabled: !provider.enabled),
  );
}

/// Writes the opposite of All providers.
Future<void> toggleAllAnnouncements(BuildContext context, WidgetRef ref) async {
  final report = repositoryFailureReporter(context);
  final summary = ref.read(announcementsSummaryProvider);
  report(
    await ref
        .read(settingsRepositoryProvider)
        .setAnnouncementsEnabled(!summary.allProviders),
  );
}

/// The Announcements row's value: «13 of 15 on», or Off while All providers is.
String announcementsValue(Translations t, AnnouncementsSummary summary) =>
    summary.allProviders
        ? t.settings.notifications.announcementsOn(
          on: summary.on,
          total: summary.total,
        )
        : t.settings.notifications.off;

/// K46's Notifications section (UM9, US9) as children of a column: the app's
/// notices, then on Android the system's side of them.
List<Widget> notificationsSection(BuildContext context, WidgetRef ref) => [
  if (context.shellMode == ShellMode.mobile)
    const NotificationsBlock()
  else
    GlitchSection(
      title: context.t.notificationCentre.title,
      children: const [NotificationsBlock()],
    ),
  if (ref.watch(systemConsentsProvider).offersStatusNotification)
    GlitchSection(
      title: context.t.settings.notifications.systemSection,
      children: const [SystemNotificationsBlock()],
    ),
];

/// One F19 block: App updates and Test versions as switches, and Announcements
/// as a row whose value opens the providers' list. Each row carries the glyph of its notice in
/// the centre.
class NotificationsBlock extends ConsumerWidget {
  const NotificationsBlock({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final icons = context.tokens.icons;
    final preferences = ref.watch(preferencesProvider).value;
    final appUpdates = preferences?.appUpdateChecks ?? true;
    final testVersions = offersTestVersions(
      chosen: preferences?.testVersions,
      running: ref.watch(appVersionProvider),
    );
    final summary = ref.watch(announcementsSummaryProvider);

    return GlitchSettingsGroup(
      children: [
        SettingToggleRow(
          icon: icons.download,
          label: t.notification.channelUpdates,
          value: appUpdates,
          write: (repository) => repository.setAppUpdateChecks(!appUpdates),
        ),
        SettingToggleRow(
          icon: icons.download,
          label: t.settings.notifications.testVersions,
          value: testVersions,
          write: (repository) => repository.setTestVersions(!testVersions),
        ),
        if (summary.total > 0)
          GlitchSettingsRow(
            icon: icons.notifications,
            label: t.settings.announcementsSection,
            value: announcementsValue(t, summary),
            trail: GlitchRowTrail.link,
            onTap: () => showAnnouncementsPanel(context),
          ),
      ],
    );
  }
}

/// UM14's sheet on the phone and US10's drawer on the desktop: All providers,
/// then a switch for each provider.
Future<void> showAnnouncementsPanel(BuildContext context) =>
    showGlitchPanel<void>(
      context,
      mode: context.shellMode,
      builder:
          (panel) => GlitchPanelContent(
            title: panel.t.settings.announcementsSection,
            icon: panel.tokens.icons.notifications,
            body: const AnnouncementSwitches(),
          ),
    );

/// All providers in a block of its own over the providers' switches. Off, the
/// providers' rows stand at 0.4 and keep their positions.
class AnnouncementSwitches extends ConsumerWidget {
  const AnnouncementSwitches({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final providers = ref.watch(announcementSwitchesProvider);
    final all = ref.watch(announcementsSummaryProvider).allProviders;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: context.tokens.metrics.spacingLg,
      children: [
        GlitchSettingsGroup(
          children: [
            GlitchSettingsRow(
              label: context.t.serverSelection.auto.allProviders,
              control: GlitchRowToggle(value: all),
              onTap: () => toggleAllAnnouncements(context, ref),
            ),
          ],
        ),
        GlitchSettingsGroup(
          children: [
            for (final provider in providers)
              GlitchSettingsRow(
                key: ValueKey(provider.providerId),
                label: provider.providerName,
                enabled: all,
                control: GlitchRowToggle(value: provider.enabled),
                onTap: () => toggleAnnouncement(context, ref, provider),
              ),
          ],
        ),
      ],
    );
  }
}

/// A row for each of the app's three Android channels, valued as the system
/// holds it, which a tap opens the page of. The value is read again whenever
/// the app returns from there.
class SystemNotificationsBlock extends ConsumerStatefulWidget {
  const SystemNotificationsBlock({super.key});

  @override
  ConsumerState<SystemNotificationsBlock> createState() =>
      _SystemNotificationsBlockState();
}

class _SystemNotificationsBlockState
    extends ConsumerState<SystemNotificationsBlock>
    with WidgetsBindingObserver {
  Map<NoticeChannel, ChannelSound> _sounds = const {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_read());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) unawaited(_read());
  }

  Future<void> _read() async {
    final sounds = await ref.read(systemConsentsProvider).channelSounds();
    if (mounted) setState(() => _sounds = sounds);
  }

  String? _value(Translations t, NoticeChannel channel) =>
      switch (_sounds[channel]) {
        null => null,
        ChannelSound.sound => t.settings.notifications.sound,
        ChannelSound.silent => t.settings.notifications.silent,
        ChannelSound.off => t.settings.notifications.off,
      };

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final icons = context.tokens.icons;
    final consents = ref.watch(systemConsentsProvider);

    GlitchSettingsRow row(NoticeChannel channel, IconData icon, String label) =>
        GlitchSettingsRow(
          icon: icon,
          label: label,
          value: _value(t, channel),
          trail: GlitchRowTrail.external,
          onTap: () => consents.openChannelSettings(channel),
        );

    final permission =
        context.shellMode == ShellMode.mobile
            ? ShownPermission.from(ref.watch(notificationPermissionProvider))
            : null;
    const status = NoticeChannel.vpnStatus;
    return GlitchSettingsGroup(
      children: [
        if (permission != null && !permission.pending)
          vpnStatusRow(
            context,
            ref,
            permission,
            _sounds[status],
            icon: icons.vpnLock,
            sound: _value(t, status),
          )
        else
          row(status, icons.vpnLock, t.notification.channel),
        row(
          NoticeChannel.announcements,
          icons.notifications,
          t.notification.channelAnnouncements,
        ),
        row(
          NoticeChannel.appUpdates,
          icons.download,
          t.notification.channelUpdates,
        ),
      ],
    );
  }
}
