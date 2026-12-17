// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/shell/play_bar.dart';
import '../../../core/layout/shell_mode.dart';
import '../../../core/launcher_identity.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/glitch_pushed_screen.dart';
import '../../../core/ui/glitch_focus_group.dart';
import '../../../core/ui/glitch_section.dart';
import '../../../core/ui/glitch_settings_group.dart';
import '../../../core/ui/keyboard_focus.dart';
import '../../../data/data_providers.dart';
import '../../../data/repositories/settings_repository.dart';
import '../../../i18n/translations.g.dart';
import '../application/settings_section.dart';
import 'notifications_section.dart';
import 'advanced_routing.dart';
import 'routing_settings_body.dart';
import 'autostart_block.dart';
import 'system_state_rows.dart';
import 'connection_mode_block.dart';
import 'settings_blocks.dart';
import 'about_tab.dart';

/// K13's phone half: the settings home, one scrolling page whose sections are
/// each one F19 block, and Routing as a screen of its own with a ← header. The
/// bottom navigation stays under both.
class PhoneSettings extends ConsumerStatefulWidget {
  const PhoneSettings({
    required this.preferences,
    this.readLauncherIdentity,
    this.selectLauncherIdentity,
    this.onCollectDiagnostics,
    this.onReceiveFromTv,
    super.key,
  });

  final AppPreferences preferences;
  final Future<LauncherIdentity> Function()? readLauncherIdentity;
  final Future<LauncherIdentity> Function(LauncherIdentity)?
  selectLauncherIdentity;

  /// Opens the diagnostics wizard; without it the Support row is not drawn.
  final VoidCallback? onCollectDiagnostics;
  final VoidCallback? onReceiveFromTv;

  @override
  ConsumerState<PhoneSettings> createState() => _PhoneSettingsState();
}

class _PhoneSettingsState extends ConsumerState<PhoneSettings> {
  bool _routingOpen = false;

  /// Opening Routing asks for its section, so a window that widens into the
  /// tablet's layout shows it; leaving it asks for the first again. The phone
  /// has no section of its own to come back to, so a window that narrows lands
  /// on the settings home whatever the tablet had open.
  void _setRoutingOpen(bool open) {
    ref
        .read(requestedSettingsSectionProvider.notifier)
        .request(open ? SettingsSection.routing : SettingsSection.interface);
    setState(() => _routingOpen = open);
  }

  @override
  Widget build(BuildContext context) {
    // Routing is a screen of its own on the phone. A request for another
    // section, such as the update window's link asking for Connection, leaves
    // it: the found row is on the settings home, under nothing.
    ref.listen(requestedSettingsSectionProvider, (previous, next) {
      if (!_routingOpen || next == SettingsSection.routing) return;
      setState(() => _routingOpen = false);
    });

    return PopScope(
      canPop: !_routingOpen,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _setRoutingOpen(false);
      },
      child:
          _routingOpen
              ? _RoutingScreen(onBack: () => _setRoutingOpen(false))
              : _Home(
                preferences: widget.preferences,
                readLauncherIdentity: widget.readLauncherIdentity,
                selectLauncherIdentity: widget.selectLauncherIdentity,
                onCollectDiagnostics: widget.onCollectDiagnostics,
                onReceiveFromTv: widget.onReceiveFromTv,
                onOpenRouting: () => _setRoutingOpen(true),
              ),
    );
  }
}

/// A page's scroll, with the floating navigation's room under its last section.
class _PageScroll extends StatelessWidget {
  const _PageScroll({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final metrics = context.tokens.metrics;

    return GlitchRevealKeyboardFocus(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          metrics.spacingMd,
          metrics.spacingMd,
          metrics.spacingMd,
          BottomBarPlayScope.clearanceOf(context),
        ),
        child: child,
      ),
    );
  }
}

class _Home extends ConsumerWidget {
  const _Home({
    required this.preferences,
    required this.onOpenRouting,
    this.readLauncherIdentity,
    this.selectLauncherIdentity,
    this.onCollectDiagnostics,
    this.onReceiveFromTv,
  });

  final AppPreferences preferences;
  final VoidCallback onOpenRouting;
  final Future<LauncherIdentity> Function()? readLauncherIdentity;
  final Future<LauncherIdentity> Function(LauncherIdentity)?
  selectLauncherIdentity;
  final VoidCallback? onCollectDiagnostics;
  final VoidCallback? onReceiveFromTv;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final translations = context.t;
    final labels = translations.settings;
    final icons = tokens.icons;

    return _PageScroll(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: tokens.metrics.spacingLg,
        children: [
          Text(
            labels.title,
            style: tokens.typography.display.copyWith(color: tokens.colors.fg),
          ),
          GlitchSection(
            title: labels.tab.general,
            children: [GeneralBlock(advanced: preferences.desktopAdvanced)],
          ),
          GlitchSection(
            title: labels.interfaceSection,
            children: [
              InterfaceBlock(
                preferences: preferences,
                readLauncherIdentity: readLauncherIdentity,
                selectLauncherIdentity: selectLauncherIdentity,
              ),
            ],
          ),
          ...notificationsSection(context, ref),
          GlitchFocusGroup(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: tokens.metrics.spacingLg,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: tokens.metrics.spacingSm,
                  children: [
                    GlitchSectionTitle(labels.connectionSection),
                    if (ref
                        .watch(systemConsentsProvider)
                        .offersStatusNotification)
                      const SystemStateRows(),
                    if (context.shellMode == ShellMode.mobile)
                      const ConnectionModeBlock(),
                    const AutostartBlock(),
                  ],
                ),
                ConnectionBlock(preferences: preferences),
              ],
            ),
          ),
          GlitchSettingsGroup(
            children: [
              GlitchSettingsRow(
                icon: icons.routing,
                label: labels.routing.title,
                trail: GlitchRowTrail.link,
                onTap: onOpenRouting,
              ),
            ],
          ),
          GlitchSection(
            title: labels.aboutSection,
            children: [
              AboutTab(
                onCollectDiagnostics: onCollectDiagnostics,
                onReceiveFromTv: onReceiveFromTv,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// K21: Routing as a pushed screen over the settings home.
class _RoutingScreen extends ConsumerWidget {
  const _RoutingScreen({required this.onBack});

  /// Leaving the screen lands on the home, where the Mode row is.
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final advanced = ref.watch(
      preferencesProvider.select((value) => value.value?.desktopAdvanced),
    );
    final body = RoutingSettingsBody(onOpenMode: onBack);
    final metrics = context.tokens.metrics;
    return GlitchPushedScreen(
      title: context.t.settings.routing.title,
      onBack: onBack,
      body:
          advanced == true
              ? RoutingPageInset(
                padding: EdgeInsets.fromLTRB(
                  metrics.spacingMd,
                  metrics.spacingMd,
                  metrics.spacingMd,
                  BottomBarPlayScope.clearanceOf(context),
                ),
                child: body,
              )
              : _PageScroll(child: body),
    );
  }
}
