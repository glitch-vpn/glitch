// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnEngine;

import '../../../app/shell/bottom_bar.dart';
import '../../../core/launcher_identity.dart';
import '../../../core/l10n/balancer_text.dart';
import '../../../core/result.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/failure_reporter.dart';
import '../../../core/ui/glitch_choice_item.dart';
import '../../../core/ui/glitch_pushed_screen.dart';
import '../../../core/ui/glitch_section.dart';
import '../../../core/ui/glitch_settings_group.dart';
import '../../../core/ui/glitch_toggle.dart';
import '../../../core/ui/keyboard_focus.dart';
import '../../../data/data_providers.dart';
import '../../../data/repositories/repository_failure.dart';
import '../../../data/repositories/settings_repository.dart';
import '../../../data/vpn/engine_support.dart';
import '../../../i18n/translations.g.dart';
import '../application/announcement_switches.dart';
import 'about_tab.dart';
import 'announcement_switches_section.dart';
import 'kill_switch_row.dart';
import 'ping_address_panel.dart';
import 'routing_settings_body.dart';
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
    super.key,
  });

  final AppPreferences preferences;
  final Future<LauncherIdentity> Function()? readLauncherIdentity;
  final Future<LauncherIdentity> Function(LauncherIdentity)?
  selectLauncherIdentity;

  /// Opens the diagnostics wizard; without it the Support row is not drawn.
  final VoidCallback? onCollectDiagnostics;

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
  });

  final AppPreferences preferences;
  final VoidCallback onOpenRouting;
  final Future<LauncherIdentity> Function()? readLauncherIdentity;
  final Future<LauncherIdentity> Function(LauncherIdentity)?
  selectLauncherIdentity;
  final VoidCallback? onCollectDiagnostics;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final translations = context.t;
    final labels = translations.settings;
    final icons = tokens.icons;
    final locale = TranslationProvider.of(context).locale;
    final versions = ref.watch(coreVersionsProvider).value;

    Widget toggle({
      required IconData icon,
      required String title,
      required bool value,
      required Future<Result<void, RepositoryFailure>> Function(
        SettingsRepository,
      )
      write,
      String? description,
      Color? descriptionColor,
    }) => GlitchSettingsRow(
      icon: icon,
      label: title,
      description: description,
      descriptionColor: descriptionColor,
      control: GlitchRowToggle(value: value),
      onTap: () async {
        final report = repositoryFailureReporter(context);
        report(await write(ref.read(settingsRepositoryProvider)));
      },
    );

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
          // The column's spacing would still count an empty section.
          if (ref.watch(announcementSwitchesProvider).isNotEmpty)
            const PhoneAnnouncementSwitches(),
          GlitchSection(
            title: labels.connectionSection,
            children: [
              GlitchSettingsGroup(
                children: [
                  const KillSwitchRow(),
                  // Advanced's settings keep their values in Standard (B-0368).
                  if (preferences.desktopAdvanced) ...[
                    toggle(
                      icon: icons.shareHwid,
                      title: labels.hwid.title,
                      description: labels.hwid.description,
                      value: preferences.shareHwid,
                      write:
                          (repository) =>
                              repository.setShareHwid(!preferences.shareHwid),
                    ),
                    toggle(
                      icon: icons.disableIpv6,
                      title: labels.disableIpv6.title,
                      description: labels.disableIpv6.description,
                      value: preferences.disableIpv6,
                      write:
                          (repository) => repository.setDisableIpv6(
                            !preferences.disableIpv6,
                          ),
                    ),
                    toggle(
                      icon: icons.disableUdp,
                      title: labels.disableUdp.title,
                      description: labels.disableUdp.warning,
                      descriptionColor: tokens.colors.danger,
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
                      _StrategyRow(engine: engine, preferences: preferences),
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
                  toggle(
                    // K15 draws this row with the glyph of Info (`mobiledata_arrows`).
                    icon: icons.info,
                    title: labels.backgroundWifiOnly,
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
            PhoneSupportGroup(
              onCollectDiagnostics: hasServersToCheck(ref) ? collect : null,
            ),
        ],
      ),
    );
  }
}

/// K14's balancer strategy of one engine: the value at the right and ⌄,
/// opening in place under the label as F18 items with the current one checked.
class _StrategyRow extends ConsumerStatefulWidget {
  const _StrategyRow({required this.engine, required this.preferences});

  final VpnEngine engine;
  final AppPreferences preferences;

  @override
  ConsumerState<_StrategyRow> createState() => _StrategyRowState();
}

class _StrategyRowState extends ConsumerState<_StrategyRow> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final translations = context.t;
    final icons = context.tokens.icons;
    final current = currentBalancerStrategy(widget.engine, widget.preferences);

    return GlitchSettingsRow(
      icon: icons.vpnLock,
      label: balancerTitle(widget.engine, translations),
      value: balancerStrategyText(current, translations),
      trail: _open ? GlitchRowTrail.expanded : GlitchRowTrail.collapsed,
      onTap: () => setState(() => _open = !_open),
      child:
          _open
              ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final option in balancerStrategyOptions(
                    widget.engine,
                    translations,
                  ))
                    GlitchChoiceItem(
                      label: option.label,
                      checked: option.value == current,
                      onTap: () async {
                        await chooseBalancerStrategy(
                          context,
                          ref,
                          widget.engine,
                          option.value,
                        );
                        if (mounted) setState(() => _open = false);
                      },
                    ),
                ],
              )
              : null,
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
