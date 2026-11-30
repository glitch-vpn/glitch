// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/shell/bottom_bar.dart';
import '../../../core/launcher_identity.dart';
import '../../../core/l10n/balancer_text.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/glitch_pushed_screen.dart';
import '../../../core/ui/glitch_section.dart';
import '../../../core/ui/glitch_settings_group.dart';
import '../../../core/ui/keyboard_focus.dart';
import '../../../data/data_providers.dart';
import '../../../data/repositories/settings_repository.dart';
import '../../../data/vpn/engine_support.dart';
import '../../../i18n/translations.g.dart';
import 'about_tab.dart';
import 'announcement_switches_section.dart';
import 'kill_switch_row.dart';
import 'ping_address_panel.dart';
import 'reduce_motion_row.dart';
import 'routing_settings_body.dart';
import 'setting_toggle_row.dart';
import 'balancer_strategy_panel.dart';
import 'settings_controls.dart';
import 'settings_mimic.dart';
import 'updates_panel.dart';

/// K13's phone half: the settings home, one scrolling page whose sections are
/// each one F19 block, and Routing as a screen of its own with a ← header. The
/// bottom navigation stays under both.
class PhoneSettings extends StatefulWidget {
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
  State<PhoneSettings> createState() => _PhoneSettingsState();
}

class _PhoneSettingsState extends State<PhoneSettings> {
  bool _routingOpen = false;

  void _setRoutingOpen(bool open) => setState(() => _routingOpen = open);

  @override
  Widget build(BuildContext context) {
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
          GlitchBottomBar.clearance * metrics.scale,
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
    final locale = TranslationProvider.of(context).locale;
    final versions = ref.watch(coreVersionsProvider).value;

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
            title: labels.interfaceSection,
            children: [
              GlitchSettingsGroup(
                children: [
                  GlitchSettingsRow(
                    icon: icons.mode,
                    label: labels.mode.title,
                    value: modeName(translations, preferences.desktopAdvanced),
                    trail: GlitchRowTrail.link,
                    onTap:
                        () => showModePanel(
                          context,
                          ref,
                          advanced: preferences.desktopAdvanced,
                        ),
                  ),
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
                    child: ThemePicker(
                      selected: preferences.themeVariant,
                      spread: true,
                    ),
                  ),
                  GlitchSettingsRow(
                    icon: icons.interfaceScale,
                    label: labels.scale.title,
                    child: ScaleSlider(scale: preferences.interfaceScale),
                  ),
                  const ReduceMotionRow(),
                  if (readLauncherIdentity != null &&
                      selectLauncherIdentity != null)
                    SettingsMimic(
                      readIdentity: readLauncherIdentity!,
                      selectIdentity: selectLauncherIdentity!,
                    ),
                ],
              ),
            ],
          ),
          ...announcementSwitchesSection(ref),
          GlitchSection(
            title: labels.connectionSection,
            children: [
              GlitchSettingsGroup(
                children: [
                  const KillSwitchRow(),
                  // Advanced's settings keep their values in Standard (B-0368).
                  if (preferences.desktopAdvanced) ...[
                    SettingToggleRow(
                      icon: icons.shareHwid,
                      label: labels.hwid.title,
                      description: labels.hwid.description,
                      value: preferences.shareHwid,
                      write:
                          (repository) =>
                              repository.setShareHwid(!preferences.shareHwid),
                    ),
                    SettingToggleRow(
                      icon: icons.disableIpv6,
                      label: labels.disableIpv6.title,
                      description: labels.disableIpv6.description,
                      value: preferences.disableIpv6,
                      write:
                          (repository) => repository.setDisableIpv6(
                            !preferences.disableIpv6,
                          ),
                    ),
                    SettingToggleRow(
                      icon: icons.disableUdp,
                      label: labels.disableUdp.title,
                      description: labels.disableUdp.warning,
                      descriptionColor: tokens.colors.dangerFg,
                      value: preferences.disableUdp,
                      write:
                          (repository) =>
                              repository.setDisableUdp(!preferences.disableUdp),
                    ),
                    GlitchSettingsRow(
                      icon: icons.engine,
                      label: labels.engine.title,
                      value: engineModeName(
                        translations,
                        preferences.engineMode,
                      ),
                      trail: GlitchRowTrail.link,
                      onTap:
                          () => showEnginePanel(
                            context,
                            ref,
                            current: preferences.engineMode,
                          ),
                    ),
                    for (final engine in strategyEnginesShown(
                      preferences.engineMode,
                    ))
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
                              current: currentBalancerStrategy(
                                engine,
                                preferences,
                              ),
                            ),
                      ),
                    GlitchSettingsRow(
                      icon: icons.shieldLock,
                      label: labels.tlsFingerprint.title,
                      value:
                          tlsFingerprintInForce(
                            preferences.engineMode,
                            preferences.tlsFingerprint,
                          ) ??
                          labels.tlsFingerprint.fromServer,
                      trail: GlitchRowTrail.link,
                      onTap:
                          () => showTlsFingerprintPanel(
                            context,
                            ref,
                            preferences,
                          ),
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
                  ],
                  SettingToggleRow(
                    // K15 draws this row with the glyph of Info (`mobiledata_arrows`).
                    icon: icons.info,
                    label: labels.backgroundWifiOnly,
                    value: preferences.backgroundWifiOnly,
                    write:
                        (repository) => repository.setBackgroundWifiOnly(
                          !preferences.backgroundWifiOnly,
                        ),
                  ),
                  if (preferences.desktopAdvanced)
                    GlitchSettingsRow(
                      icon: icons.download,
                      label: labels.updates.title,
                      value: updateRouteLabel(translations, preferences),
                      trail: GlitchRowTrail.link,
                      onTap: () => showUpdatesPanel(context),
                    ),
                ],
              ),
            ],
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
              AboutVersions(
                versions: aboutVersionEntries(
                  appVersion: ref.watch(appVersionProvider),
                  coreName: labels.about.core,
                  versions: versions,
                ),
              ),
            ],
          ),
          if (onCollectDiagnostics case final collect?)
            SupportGroup(
              onCollectDiagnostics: hasServersToCheck(ref) ? collect : null,
            ),
          if (onReceiveFromTv case final receive?)
            ReceiveFromTvGroup(onOpen: receive),
          const LicencesGroup(),
        ],
      ),
    );
  }
}

/// K21: Routing as a pushed screen over the settings home.
class _RoutingScreen extends StatelessWidget {
  const _RoutingScreen({required this.onBack});

  /// Leaving the screen lands on the home, where the Mode row is.
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return GlitchPushedScreen(
      title: context.t.settings.routing.title,
      onBack: onBack,
      body: _PageScroll(child: RoutingSettingsBody(onOpenMode: onBack)),
    );
  }
}
