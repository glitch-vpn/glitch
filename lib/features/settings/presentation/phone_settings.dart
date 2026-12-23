// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/shell/play_bar.dart';
import '../../../core/launcher_identity.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/glitch_focus_group.dart';
import '../../../core/ui/glitch_pushed_screen.dart';
import '../../../core/ui/glitch_section.dart';
import '../../../core/ui/glitch_settings_group.dart';
import '../../../core/ui/keyboard_focus.dart';
import '../../../data/data_providers.dart';
import '../../../data/repositories/settings_repository.dart';
import '../../../i18n/translations.g.dart';
import '../application/settings_section.dart';
import 'about_tab.dart';
import 'advanced_routing.dart';
import 'autostart_block.dart';
import 'connection_mode_block.dart';
import 'notifications_section.dart';
import 'routing_settings_body.dart';
import 'settings_blocks.dart';
import 'settings_section_row.dart';
import 'system_state_rows.dart';

/// K13's list and K21's pushed sections share the shell's bottom bar.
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
  static const _sections = [
    SettingsSection.interface,
    SettingsSection.notifications,
    SettingsSection.connection,
    SettingsSection.routing,
  ];

  final _links = {
    for (final section in _sections)
      section: FocusNode(debugLabel: 'Settings ${section.name}'),
  };
  final _advanced = FocusNode(debugLabel: 'Advanced settings');

  @override
  void dispose() {
    for (final node in _links.values) {
      node.dispose();
    }
    _advanced.dispose();
    super.dispose();
  }

  void _returnTo(FocusNode target) {
    ref.read(requestedSettingsSectionProvider.notifier).request(null);
    // Wait for the list to restore its saved scroll offset.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final row = target.context;
      if (row == null || !row.mounted) return;
      target.requestFocus();
      bringScrollTargetIntoView(row);
    });
  }

  @override
  Widget build(BuildContext context) {
    final section = ref.watch(requestedSettingsSectionProvider);
    final preferences = widget.preferences;

    final body = switch (section) {
      SettingsSection.interface => InterfaceBlock(
        preferences: preferences,
        readLauncherIdentity: widget.readLauncherIdentity,
        selectLauncherIdentity: widget.selectLauncherIdentity,
      ),
      SettingsSection.notifications => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: context.tokens.metrics.spacingLg,
        children: notificationsSection(context, ref),
      ),
      SettingsSection.connection => GlitchFocusGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: context.tokens.metrics.spacingLg,
          children: [
            if (ref.watch(systemConsentsProvider).offersStatusNotification)
              const SystemStateRows(includeVpnStatus: false),
            const ConnectionModeBlock(),
            const AutostartBlock(),
            ConnectionBlock(preferences: preferences),
          ],
        ),
      ),
      SettingsSection.routing => RoutingSettingsBody(
        onOpenMode: () => _returnTo(_advanced),
      ),
      SettingsSection.about || null => null,
    };
    if (section == null || body == null) return _home(context);
    void back() => _returnTo(_links[section]!);

    final advancedRouting =
        section == SettingsSection.routing && preferences.desktopAdvanced;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) back();
      },
      child: GlitchPushedScreen(
        title: settingsSectionLabel(context.t, section),
        onBack: back,
        body:
            advancedRouting
                ? RoutingPageInset(padding: _padding(context), child: body)
                : _scroll(context, section, body),
      ),
    );
  }

  EdgeInsets _padding(BuildContext context) {
    final inset = context.tokens.metrics.spacingMd;
    return EdgeInsets.fromLTRB(
      inset,
      inset,
      inset,
      BottomBarPlayScope.clearanceOf(context),
    );
  }

  Widget _scroll(
    BuildContext context,
    SettingsSection? section,
    Widget child,
  ) => GlitchRevealKeyboardFocus(
    child: SingleChildScrollView(
      key:
          section == null
              ? const PageStorageKey('settings-home')
              : ValueKey(section),
      padding: _padding(context),
      child: child,
    ),
  );

  Widget _home(BuildContext context) {
    final open = ref.read(requestedSettingsSectionProvider.notifier).request;
    final tokens = context.tokens;
    final labels = context.t.settings;
    return _scroll(
      context,
      null,
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: tokens.metrics.spacingLg,
        children: [
          Text(
            labels.title,
            style: tokens.typography.display.copyWith(color: tokens.colors.fg),
          ),
          GlitchSection(
            title: labels.tab.general,
            children: [
              GeneralBlock(
                advanced: widget.preferences.desktopAdvanced,
                advancedFocus: _advanced,
              ),
            ],
          ),
          GlitchSettingsGroup(
            children: [
              for (final section in _sections)
                GlitchSettingsRow(
                  focusNode: _links[section],
                  icon: settingsSectionIcon(tokens.icons, section),
                  label: settingsSectionLabel(context.t, section),
                  trail: GlitchRowTrail.link,
                  onTap: () => open(section),
                ),
            ],
          ),
          GlitchSection(
            title: labels.aboutSection,
            children: [
              AboutTab(
                onCollectDiagnostics: widget.onCollectDiagnostics,
                onReceiveFromTv: widget.onReceiveFromTv,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
