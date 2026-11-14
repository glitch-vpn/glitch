// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/balancer_text.dart';
import '../../../core/layout/shell_mode.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/glitch_tab_strip.dart';
import '../../../core/ui/keyboard_focus.dart';
import '../../../data/repositories/settings_repository.dart';
import '../../../data/vpn/engine_support.dart';
import '../../../i18n/translations.g.dart';
import 'about_tab.dart';
import 'announcement_switches_section.dart';
import 'balancer_strategy_panel.dart';
import 'desktop_setting_rows.dart';
import 'ping_address_panel.dart';
import 'routing_settings_body.dart';
import 'settings_controls.dart';
import 'updates_panel.dart';

enum _Tab { general, connection, routing, about }

/// K13's desktop page: the tab strip over one column. The simple window keeps
/// the column 640 wide and centred under the tabs, the advanced one 792 wide
/// from the left padding, and the advanced window adds Connection.
class DesktopSettings extends StatefulWidget {
  const DesktopSettings({
    required this.preferences,
    this.onCollectDiagnostics,
    super.key,
  });

  final AppPreferences preferences;
  final VoidCallback? onCollectDiagnostics;

  static const simpleColumn = 640.0;
  static const advancedColumn = 792.0;

  @override
  State<DesktopSettings> createState() => _DesktopSettingsState();
}

class _DesktopSettingsState extends State<DesktopSettings> {
  _Tab _selected = _Tab.general;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final labels = context.t.settings;
    final advanced = context.shellMode == ShellMode.desktopAdvanced;
    final icons = tokens.icons;

    final tabs = [
      GlitchTab(
        id: _Tab.general,
        icon: icons.settings,
        label: labels.tab.general,
      ),
      if (advanced)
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
    // Leaving Advanced while Connection is open lands on General.
    final selected =
        tabs.any((tab) => tab.id == _selected) ? _selected : _Tab.general;

    final content = switch (selected) {
      _Tab.general => _GeneralTab(
        preferences: widget.preferences,
        advanced: advanced,
      ),
      _Tab.connection => _ConnectionTab(preferences: widget.preferences),
      _Tab.routing => RoutingSettingsBody(
        onOpenMode: () => setState(() => _selected = _Tab.general),
      ),
      _Tab.about => AboutTab(onCollectDiagnostics: widget.onCollectDiagnostics),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GlitchTabStrip<_Tab>(
          tabs: tabs,
          selected: selected,
          onSelected: (tab) => setState(() => _selected = tab),
        ),
        Expanded(
          child:
              selected == _Tab.routing && advanced
                  // Advanced routing lays out its own columns and scrolls them.
                  ? content
                  : _TabPage(
                    key: ValueKey(selected),
                    // About is the page's own centred column in both windows
                    // (K20, NP7); the other advanced tabs fill from the left.
                    column:
                        advanced && selected != _Tab.about
                            ? DesktopSettings.advancedColumn
                            : DesktopSettings.simpleColumn,
                    centred: !advanced || selected == _Tab.about,
                    child: content,
                  ),
        ),
      ],
    );
  }
}

/// A tab's one column, scrolling inside the body with the page's 24 padding.
class _TabPage extends StatelessWidget {
  const _TabPage({
    required this.column,
    required this.centred,
    required this.child,
    super.key,
  });

  final double column;
  final bool centred;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final metrics = context.tokens.metrics;

    return GlitchRevealKeyboardFocus(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(metrics.spacingLg),
        child: Align(
          alignment: centred ? Alignment.topCenter : Alignment.topLeft,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: column * metrics.scale),
            child: child,
          ),
        ),
      ),
    );
  }
}

class _GeneralTab extends ConsumerWidget {
  const _GeneralTab({required this.preferences, required this.advanced});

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
      children: [
        DesktopSettingRow(
          icon: icons.mode,
          label: labels.mode.title,
          controlAlignment: Alignment.centerRight,
          control: ChoiceValue(
            value: modeName(translations, preferences.desktopAdvanced),
            glyph: icons.expand,
          ),
          onTap:
              () => showModePanel(
                context,
                ref,
                advanced: preferences.desktopAdvanced,
              ),
        ),
        if (advanced) ...[
          DesktopSettingRow(
            icon: icons.engine,
            label: labels.engine.title,
            control: EngineControl(mode: preferences.engineMode),
          ),
          for (final engine in strategyEnginesShown(preferences.engineMode))
            DesktopSettingRow(
              icon: icons.vpnLock,
              label: balancerTitle(engine, translations),
              controlAlignment: Alignment.centerRight,
              control: ChoiceValue(
                value: balancerStrategyText(
                  currentBalancerStrategy(engine, preferences),
                  translations,
                ),
                glyph: icons.expand,
              ),
              onTap:
                  () => showBalancerStrategyPanel(
                    context,
                    ref,
                    engine: engine,
                    current: currentBalancerStrategy(engine, preferences),
                  ),
            ),
        ],
        DesktopSettingRow(
          icon: icons.language,
          label: labels.language.title,
          controlAlignment: Alignment.centerRight,
          control: ChoiceValue(
            value: endonym(translations, locale),
            glyph: icons.expand,
          ),
          onTap: () => showLanguagePanel(context, ref),
        ),
        DesktopSettingRow(
          icon: icons.themeDark,
          label: labels.theme.title,
          control: ThemePicker(selected: preferences.themeVariant),
        ),
        DesktopSettingRow(
          icon: icons.interfaceScale,
          label: labels.scale.title,
          control: ScaleSlider(scale: preferences.interfaceScale),
        ),
        const DesktopAnnouncementSwitches(),
      ],
    );
  }
}

class _ConnectionTab extends ConsumerWidget {
  const _ConnectionTab({required this.preferences});

  final AppPreferences preferences;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final labels = context.t.settings;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DesktopToggleRow(
          label: labels.hwid.title,
          description: labels.hwid.description,
          value: preferences.shareHwid,
          write:
              (repository) => repository.setShareHwid(!preferences.shareHwid),
        ),
        DesktopToggleRow(
          label: labels.disableIpv6.title,
          description: labels.disableIpv6.description,
          value: preferences.disableIpv6,
          write:
              (repository) =>
                  repository.setDisableIpv6(!preferences.disableIpv6),
        ),
        DesktopToggleRow(
          label: labels.disableUdp.title,
          danger: labels.disableUdp.warning,
          value: preferences.disableUdp,
          write:
              (repository) => repository.setDisableUdp(!preferences.disableUdp),
        ),
        DesktopDescribedRow(
          label: labels.tlsFingerprint.title,
          description: labels.tlsFingerprint.description,
          control: TlsFingerprintSelect(preferences: preferences),
        ),
        DesktopDescribedRow(
          label: labels.pingAddress.title,
          description: labels.pingAddress.description,
          control: ChoiceValue(
            value: preferences.effectiveProbeAddress,
            glyph: context.tokens.icons.expand,
            address: true,
          ),
          onTap:
              () => showPingAddressPanel(
                context,
                ref,
                stored: preferences.probeAddress,
              ),
        ),
        DesktopDescribedRow(
          label: labels.updates.title,
          description: labels.updates.description,
          control: ChoiceValue(
            value: updateRouteLabel(context.t, preferences),
            glyph: context.tokens.icons.expand,
          ),
          onTap: () => showUpdatesPanel(context),
        ),
      ],
    );
  }
}
