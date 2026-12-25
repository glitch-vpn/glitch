// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/home_style.dart';
import '../../../app/open_kill_switch_setting.dart';
import '../../../app/reduce_motion.dart';
import '../../../app/windows_tray_settings.dart';
import '../../../core/l10n/balancer_text.dart';
import '../../../core/l10n/update_route_text.dart';
import '../../../core/layout/settings_column.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/result.dart';
import '../../../core/ui/failure_reporter.dart';
import '../../../core/ui/glitch_leaving_row.dart';
import '../../../core/ui/glitch_settings_group.dart';
import '../../../core/ui/glitch_tab_strip.dart';
import '../../../core/ui/glitch_toast.dart';
import '../../../core/ui/glitch_toggle.dart';
import '../../../core/ui/keyboard_focus.dart';
import '../../../data/db/tables.dart' show ConnectionMode;
import '../../../data/repositories/settings_repository.dart';
import '../../../data/vpn/engine_support.dart';
import '../../../data/vpn/windows_kill_switch.dart';
import '../../../i18n/translations.g.dart';
import 'about_tab.dart';
import 'autostart_block.dart';
import 'notifications_section.dart';
import 'balancer_strategy_panel.dart';
import '../application/connection_mode_focus.dart';
import '../application/kill_switch_row_focus.dart';
import '../application/settings_section.dart';
import 'connection_mode_block.dart';
import 'hwid_rows.dart';
import 'windows_kill_switch_row.dart';
import 'ping_address_panel.dart';
import 'home_style_rows.dart';
import 'settings_blocks.dart' show AdvancedSettingsRow;
import 'reduce_motion_row.dart';
import 'routing_settings_body.dart';
import 'setting_toggle_row.dart';
import 'settings_controls.dart';
import 'updates_panel.dart';

enum _Tab { general, connection, routing, about }

/// K13's desktop page: the tab strip over one 656 column at the page's left
/// padding, in either desktop shell, each section one F19 block.
class DesktopSettings extends ConsumerStatefulWidget {
  const DesktopSettings({
    required this.preferences,
    this.onCollectDiagnostics,
    this.onReceiveFromTv,
    super.key,
  });

  final AppPreferences preferences;
  final VoidCallback? onCollectDiagnostics;
  final VoidCallback? onReceiveFromTv;

  @override
  ConsumerState<DesktopSettings> createState() => _DesktopSettingsState();
}

class _DesktopSettingsState extends ConsumerState<DesktopSettings> {
  _Tab _selected = _Tab.general;
  final _notifications = GlobalKey();

  void _open(_Tab tab) =>
      ref.read(requestedSettingsSectionProvider.notifier).request(switch (tab) {
        _Tab.general => SettingsSection.interface,
        _Tab.connection => SettingsSection.connection,
        _Tab.routing => SettingsSection.routing,
        _Tab.about => SettingsSection.about,
      });

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final labels = context.t.settings;
    final advanced = widget.preferences.desktopAdvanced;
    final icons = tokens.icons;
    final requested = ref.watch(requestedSettingsSectionProvider);
    final open = _selected;
    _selected = switch (requested) {
      null => _selected,
      SettingsSection.interface ||
      SettingsSection.notifications => _Tab.general,
      SettingsSection.connection => _Tab.connection,
      SettingsSection.routing => _Tab.routing,
      SettingsSection.about => _Tab.about,
    };
    // «Notification settings» asks for the section General ends with.
    if (requested == SettingsSection.notifications) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _open(_Tab.general);
        if (_notifications.currentContext case final section?) {
          Scrollable.ensureVisible(section);
        }
      });
    }

    // Connection holds the mode in both depths. The kill switch's row, where
    // the service is installed, is what a launch toast asks to show.
    final killSwitch = ref.watch(windowsKillSwitchProvider);
    // A proxy mode does not offer the switch, and its row stands only while the
    // switch is on and has to be turned off.
    final killSwitchShown =
        killSwitch.shown &&
        (widget.preferences.connectionMode == ConnectionMode.vpn ||
            killSwitch.on);
    // Show on the launch toast asks for Connection. The row takes the request
    // when it is in the tree, focus or none. When the row is absent the page
    // takes it and leaves the open tab.
    if (ref.watch(killSwitchRowFocusProvider) != 0) {
      if (killSwitchShown) {
        _selected = _Tab.connection;
      } else {
        _selected = open;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          if (ref.read(killSwitchRowFocusProvider) == 0) return;
          ref.read(killSwitchRowFocusProvider.notifier).clear();
          _open(open);
        });
      }
    }

    final tabs = [
      GlitchTab(
        id: _Tab.general,
        icon: icons.settings,
        label: labels.tab.general,
      ),
      GlitchTab(
        id: _Tab.connection,
        icon: icons.info,
        label: labels.tab.connection,
      ),
      GlitchTab(
        id: _Tab.routing,
        icon: icons.routing,
        label: labels.routing.title,
      ),
      GlitchTab(id: _Tab.about, icon: icons.details, label: labels.tab.about),
    ];

    final content = switch (_selected) {
      _Tab.general => _GeneralTab(
        preferences: widget.preferences,
        advanced: advanced,
        notificationsKey: _notifications,
      ),
      _Tab.connection => _ConnectionTab(
        preferences: widget.preferences,
        advanced: advanced,
        windowsKillSwitchOn: killSwitch.on,
        windowsKillSwitchShown: killSwitchShown,
      ),
      _Tab.routing => RoutingSettingsBody(
        onOpenMode: () => _open(_Tab.general),
      ),
      _Tab.about => AboutTab(
        onCollectDiagnostics: widget.onCollectDiagnostics,
        onReceiveFromTv: widget.onReceiveFromTv,
      ),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GlitchTabStrip<_Tab>(
          standsClear: true,
          tabs: tabs,
          selected: _selected,
          onSelected: _open,
        ),
        Expanded(
          child:
              _selected == _Tab.routing && advanced
                  // Advanced routing lays out its own columns and scrolls them.
                  ? content
                  : _TabPage(key: ValueKey(_selected), child: content),
        ),
      ],
    );
  }
}

/// A tab's one column, scrolling inside the body 24 under the tab strip and 16
/// from the panel's sides (K2).
class _TabPage extends StatelessWidget {
  const _TabPage({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final metrics = context.tokens.metrics;

    return GlitchRevealKeyboardFocus(
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: metrics.spacingMd,
          vertical: metrics.spacingLg,
        ),
        child: Align(
          alignment: Alignment.topLeft,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: settingsColumnWidth * metrics.scale,
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

class _GeneralTab extends ConsumerWidget {
  const _GeneralTab({
    required this.preferences,
    required this.advanced,
    required this.notificationsKey,
  });

  final Key notificationsKey;

  final AppPreferences preferences;
  final bool advanced;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final translations = context.t;
    final labels = translations.settings;
    final icons = tokens.icons;
    final locale = TranslationProvider.of(context).locale;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: tokens.metrics.spacingLg,
      children: [
        GlitchSettingsGroup(
          children: [
            AdvancedSettingsRow(advanced: preferences.desktopAdvanced),
            if (advanced) ...[
              GlitchSettingsRow(
                icon: icons.engine,
                label: labels.engine.title,
                control: EngineControl(mode: preferences.engineMode),
              ),
              for (final engine in strategyEnginesShown(preferences.engineMode))
                GlitchSettingsRow(
                  icon: icons.vpnLock,
                  label: balancerTitle(engine, translations),
                  value: balancerStrategyText(
                    currentBalancerStrategy(engine, preferences),
                    translations,
                  ),
                  trail: GlitchRowTrail.link,
                  onTap:
                      () => showBalancerStrategyPanel(
                        context,
                        ref,
                        engine: engine,
                        current: currentBalancerStrategy(engine, preferences),
                      ),
                ),
            ],
          ],
        ),
        GlitchSettingsGroup(
          children: homeStyleRows(ref.watch(homeStyleProvider)),
        ),
        GlitchSettingsGroup(
          children: [
            GlitchSettingsRow(
              icon: icons.language,
              label: labels.language.title,
              value: endonym(translations, locale),
              trail: GlitchRowTrail.link,
              onTap: () => showLanguagePanel(context, ref),
            ),
            GlitchSettingsRow(
              icon: icons.themeDark,
              label: labels.theme.title,
              control: ThemePicker(selected: preferences.themeVariant),
            ),
            GlitchSettingsRow(
              icon: icons.interfaceScale,
              label: labels.scale.title,
              excludeLabelSemantics: true,
              control: ScaleSelect(scale: preferences.interfaceScale),
            ),
            const ReduceMotionRow(),
          ],
        ),
        if (supportsWindowsTray)
          _WindowAndTraySettings(connectOnLaunch: preferences.connectOnLaunch),
        KeyedSubtree(
          key: notificationsKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: tokens.metrics.spacingLg,
            children: notificationsSection(context, ref),
          ),
        ),
      ],
    );
  }
}

/// NS22's separate block in Windows Settings › General.
class _WindowAndTraySettings extends ConsumerWidget {
  const _WindowAndTraySettings({required this.connectOnLaunch});

  final bool connectOnLaunch;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stored = ref.watch(windowsTrayPreferencesProvider).value;
    final settings = stored ?? defaultWindowsTraySettings;
    final labels = context.t.settings;
    final icons = context.tokens.icons;
    return GlitchSettingsGroup(
      children: [
        for (final (setting, icon, label, value) in [
          (
            WindowsTraySwitch.minimizeOnClose,
            icons.download,
            labels.minimizeToTrayOnClose,
            settings.minimizeOnClose,
          ),
          (
            WindowsTraySwitch.launchAtSignIn,
            icons.power,
            labels.launchAtSignIn,
            settings.launchAtSignIn,
          ),
        ])
          GlitchSettingsRow(
            icon: icon,
            label: label,
            control: GlitchRowToggle(value: value),
            onTap:
                stored == null
                    ? null
                    : () async {
                      final container = ProviderScope.containerOf(context);
                      final navigator = Navigator.of(context);
                      final turningLaunchOff =
                          setting == WindowsTraySwitch.launchAtSignIn && value;
                      final killSwitchOn =
                          ref.read(windowsKillSwitchProvider).on;
                      final report = repositoryFailureReporter(context);
                      final result = await ref
                          .read(windowsTrayPreferencesProvider.notifier)
                          .set(setting, !value);
                      report(result);
                      if (!turningLaunchOff ||
                          !killSwitchOn ||
                          !context.mounted) {
                        return;
                      }
                      if (result case Err()) return;
                      final messenger = GlitchToastMessenger.maybeOf(context);
                      final warning =
                          context.t.settings.killSwitch.launchOff.title;
                      messenger?.show(
                        type: GlitchToastType.warning,
                        message: warning,
                        actionLabel: context.t.common.show,
                        onAction:
                            () => openKillSwitchSetting(container, navigator),
                      );
                    },
          ),
        ConnectOnLaunchRow(enabled: connectOnLaunch),
      ],
    );
  }
}

class _ConnectionTab extends ConsumerWidget {
  const _ConnectionTab({
    required this.preferences,
    required this.advanced,
    required this.windowsKillSwitchOn,
    required this.windowsKillSwitchShown,
  });

  final AppPreferences preferences;
  final bool advanced;
  final bool windowsKillSwitchOn;
  final bool windowsKillSwitchShown;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final labels = context.t.settings;
    final icons = tokens.icons;

    final mode = ConnectionModeBlock(windowsKillSwitchOn: windowsKillSwitchOn);
    final still = ref.watch(reduceMotionProvider);
    void focusMode() =>
        ref.read(connectionModeFocusProvider.notifier).request();
    if (!advanced) {
      return GlitchLeavingRow(
        shown: windowsKillSwitchShown,
        still: still,
        onFocusLost: focusMode,
        row: Padding(
          padding: EdgeInsets.only(top: tokens.metrics.spacingLg),
          child: const GlitchSettingsGroup(
            children: [WindowsKillSwitchRow(simple: true)],
          ),
        ),
        builder:
            (context, killSwitch) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [mode, if (killSwitch != null) killSwitch],
            ),
      );
    }

    List<Widget> connectionRows() => [
      HwidRow(shared: preferences.shareHwid, hwid: preferences.hwid),
      SettingToggleRow(
        icon: icons.disableIpv6,
        label: labels.disableIpv6.title,
        // A proxy leaves the IPv6 of the programs outside it alone.
        description:
            preferences.connectionMode == ConnectionMode.vpn
                ? labels.disableIpv6.description
                : null,
        value: preferences.disableIpv6,
        write:
            (repository) => repository.setDisableIpv6(!preferences.disableIpv6),
      ),
      SettingToggleRow(
        icon: icons.disableUdp,
        label: labels.disableUdp.title,
        description: labels.disableUdp.warning,
        descriptionColor: tokens.colors.dangerFg,
        value: preferences.disableUdp,
        write:
            (repository) => repository.setDisableUdp(!preferences.disableUdp),
      ),
      GlitchSettingsRow(
        icon: icons.shieldLock,
        label: labels.tlsFingerprint.title,
        excludeLabelSemantics: true,
        description: labels.tlsFingerprint.description,
        control: TlsFingerprintSelect(preferences: preferences),
      ),
      GlitchSettingsRow(
        icon: icons.measurePing,
        label: labels.pingAddress.title,
        value: preferences.effectiveProbeAddress,
        address: true,
        description: labels.pingAddress.description,
        trail: GlitchRowTrail.link,
        onTap:
            () => showPingAddressPanel(
              context,
              ref,
              stored: preferences.probeAddress,
            ),
      ),
      GlitchSettingsRow(
        icon: icons.download,
        label: labels.updates.title,
        value: updateRouteLabel(context.t, preferences),
        description: labels.updates.description,
        trail: GlitchRowTrail.link,
        onTap: () => showUpdatesPanel(context),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: tokens.metrics.spacingLg,
      children: [
        mode,
        GlitchLeavingRow(
          shown: windowsKillSwitchShown,
          still: still,
          onFocusLost: focusMode,
          row: const WindowsKillSwitchRow(simple: false),
          builder:
              (context, killSwitch) => GlitchSettingsGroup(
                children: [
                  if (killSwitch != null) killSwitch,
                  ...connectionRows(),
                ],
              ),
        ),
      ],
    );
  }
}
