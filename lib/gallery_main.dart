// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import 'core/l10n/plural_resolvers.dart';
import 'core/layout/shell_mode.dart';
import 'core/theme/glitch_theme.dart';
import 'core/theme/glitch_tokens.dart';
import 'core/theme/theme_variant.dart';
import 'core/ui/connect_button.dart';
import 'core/ui/connection_info_panel.dart';
import 'core/ui/glitch_button.dart';
import 'core/ui/glitch_sheet.dart';
import 'core/ui/glitch_toast.dart';
import 'core/ui/empty_state.dart';
import 'features/home/presentation/choice_rows.dart';
import 'data/sources/parsed_server.dart';
import 'gallery/fake_data.dart';
import 'gallery/fake_screens.dart';
import 'i18n/translations.g.dart';

/// A second entry point that renders the design system on fake data. It must
/// never import `data/` beyond pure value types or the plugin, because that is
/// what keeps it buildable for the web, where it can be driven and compared
/// against Figma in a real browser.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await applyPluralResolvers();
  await LocaleSettings.useDeviceLocale();
  runApp(TranslationProvider(child: const GalleryApp()));
}

class GalleryApp extends StatefulWidget {
  const GalleryApp({super.key});

  @override
  State<GalleryApp> createState() => _GalleryAppState();
}

class _GalleryAppState extends State<GalleryApp> {
  late ThemeVariant _variant = _variantFromUrl();
  late double _scale = _scaleFromUrl();
  late FakeScreen? _screen = FakeScreen.bySlug(
    Uri.base.queryParameters['screen'],
  );

  /// Driving the gallery from the URL keeps it scriptable: a browser automating
  /// CanvasKit has no DOM to click, but it can navigate.
  static ThemeVariant _variantFromUrl() {
    final name = Uri.base.queryParameters['theme'];
    return ThemeVariant.values.firstWhere(
      (v) => v.name == name,
      orElse: () => ThemeVariant.dark,
    );
  }

  static double _scaleFromUrl() =>
      double.tryParse(
        Uri.base.queryParameters['scale'] ?? '',
      )?.clamp(0.8, 1.6) ??
      1;

  @override
  Widget build(BuildContext context) {
    // The components page draws one control at a time and has no shell of its
    // own; a screen states its own mode inside its frame.
    return ShellModeScope(
      mode: ShellMode.mobile,
      child: MaterialApp(
        title: 'Glitch gallery',
        debugShowCheckedModeBanner: false,
        theme: glitchTheme(_variant, scale: _scale),
        builder: (context, navigator) => GlitchToastLayer(child: navigator!),
        home: _GalleryHome(
          variant: _variant,
          scale: _scale,
          screen: _screen,
          onVariant: (v) => setState(() => _variant = v),
          onScale: (s) => setState(() => _scale = s),
          onScreen: (s) => setState(() => _screen = s),
        ),
      ),
    );
  }
}

class _GalleryHome extends StatelessWidget {
  const _GalleryHome({
    required this.variant,
    required this.scale,
    required this.screen,
    required this.onVariant,
    required this.onScale,
    required this.onScreen,
  });

  final ThemeVariant variant;
  final double scale;
  final FakeScreen? screen;
  final ValueChanged<ThemeVariant> onVariant;
  final ValueChanged<double> onScale;
  final ValueChanged<FakeScreen?> onScreen;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final stage = screen;

    return Scaffold(
      backgroundColor: tokens.colors.bg,
      body: SafeArea(
        child: Column(
          children: [
            _Controls(
              variant: variant,
              scale: scale,
              screen: screen,
              onVariant: onVariant,
              onScale: onScale,
              onScreen: onScreen,
            ),
            Expanded(
              child:
                  stage == null
                      ? const _Components()
                      : _ScreenStage(screen: stage),
            ),
          ],
        ),
      ),
    );
  }
}

/// Screens render inside a box of the Figma frame's size so a screenshot can be
/// laid over the design without rescaling.
class _ScreenStage extends StatelessWidget {
  const _ScreenStage({required this.screen});

  final FakeScreen screen;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: SingleChildScrollView(
        padding: EdgeInsets.all(tokens.metrics.spacingMd),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.only(bottom: tokens.metrics.spacingXs),
              child: Text(
                '${screen.slug} · ${screen.mode.frame.width.toInt()}x'
                '${screen.mode.frame.height.toInt()}',
                style: tokens.typography.bodyS.copyWith(
                  color: tokens.colors.mutedFg,
                ),
              ),
            ),
            DecoratedBox(
              key: Key('stage-${screen.slug}'),
              decoration: BoxDecoration(
                border: Border.all(color: tokens.colors.divider),
              ),
              child: FakeScreenFrame(screen: screen),
            ),
          ],
        ),
      ),
    );
  }
}

class _Components extends StatelessWidget {
  const _Components();

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final info = context.t.connectionInfo;

    return SingleChildScrollView(
      padding: EdgeInsets.all(tokens.metrics.spacingMd),
      child: Wrap(
        spacing: tokens.metrics.spacingLg,
        runSpacing: tokens.metrics.spacingLg,
        children: [
          _Case(
            label: 'connect · ${context.shellMode.name}',
            width: 400,
            child: Column(
              children: [
                for (final phase in ConnectionPhase.values)
                  Padding(
                    padding: EdgeInsets.only(bottom: tokens.metrics.spacingLg),
                    child: ConnectButton(
                      phase: phase,
                      label:
                          phase == ConnectionPhase.connected
                              ? context.t.connect.disconnect
                              : context.t.connect.connect,
                      mascotSeed: 11,
                      animate: phase == ConnectionPhase.connected,
                      selectedServer: const SelectedServerLabel(
                        name: 'Amsterdam 1',
                        countryCode: 'nl',
                      ),
                      onPressed: () {},
                    ),
                  ),
              ],
            ),
          ),
          _Case(
            label: 'provider choice',
            width: 393,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: tokens.metrics.spacingXs,
              children: [
                ProviderChoiceRow(
                  name: 'Glitch VPN',
                  fact: context.t.serverSelection.meta.traffic(
                    used: '17',
                    limit: '20',
                    unit: context.t.notification.units.gigabytes,
                  ),
                  factColor: tokens.colors.accentYellow,
                  pingMilliseconds: 87,
                  menuItems: galleryGroupMenu(context),
                  selected: true,
                  onOpen: () {},
                ),
                ProviderChoiceRow(
                  name: context.t.serverSelection.myOwnServers,
                  fact: context.t.serverSelection.serverCount(n: 30),
                  pingMilliseconds: null,
                  menuItems: galleryGroupMenu(context),
                  onOpen: () {},
                ),
              ],
            ),
          ),
          _Case(
            label: 'server choice',
            width: 393,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: tokens.metrics.spacingXs,
              children: [
                AutoChoiceRow(
                  title: context.t.serverSelection.auto.title,
                  caption: context.t.serverSelection.auto.inProvider(
                    provider: 'Glitch VPN',
                  ),
                  pingMilliseconds: 87,
                  menuItems: galleryBalancerMenu(context),
                  onTap: () {},
                ),
                ServerChoiceRow(
                  name: 'Amsterdam 1',
                  protocol: ServerProtocol.vless,
                  transport: 'xhttp',
                  countryCode: 'nl',
                  pingMilliseconds: 87,
                  selected: true,
                  onTap: () {},
                ),
                ServerChoiceRow(
                  name: 'Gobzugog',
                  protocol: ServerProtocol.amneziaWg,
                  countryCode: 'pl',
                  pingMilliseconds: null,
                  menuItems: galleryServerMenu(context),
                  onTap: () {},
                ),
              ],
            ),
          ),
          _Case(
            label: 'empty state',
            width: 393,
            child: EmptyState(
              title: context.t.home.empty.title,
              description: context.t.home.empty.description,
              actionLabel: context.t.home.empty.action,
              mode: ShellMode.mobile,
              onAction: () {},
            ),
          ),
          _Case(
            label: 'connection info',
            width: 340,
            child: Column(
              spacing: tokens.metrics.spacingSm,
              children: [
                ConnectionInfoPanel(
                  status: info.state.connected,
                  emptyMessage: info.notSelected,
                  entries: const [],
                  expanded: false,
                  onToggle: () {},
                ),
                ConnectionInfoPanel(
                  status: info.state.connected,
                  emptyMessage: info.notSelected,
                  expanded: true,
                  onToggle: () {},
                  entries: [
                    ConnectionInfoValue(info.provider, 'Glitch VPN'),
                    ConnectionInfoName(info.serverName, 'Amsterdam 1'),
                    ConnectionInfoCountry(info.country, 'Netherlands', 'nl'),
                    ConnectionInfoProtocol(
                      info.protocol,
                      ServerProtocol.vless,
                      'xhttp',
                    ),
                    ConnectionInfoValue(info.ipv4, '194.71.126..255'),
                    ConnectionInfoValue(info.ipv6, '2001:db8:381:76cb::'),
                    ConnectionInfoValue(info.downloaded, '4.2 MB'),
                    ConnectionInfoValue(info.uploaded, '429.1 KB'),
                    ConnectionInfoValue(info.duration, '23m 58s'),
                  ],
                ),
                ConnectionInfoPanel(
                  status: info.state.disconnected,
                  emptyMessage: info.notSelected,
                  expanded: true,
                  onToggle: () {},
                  entries: [
                    ConnectionInfoValue(info.provider, 'Glitch VPN'),
                    ConnectionInfoName(info.serverName, 'Amsterdam 1'),
                    ConnectionInfoCountry(info.country, 'Netherlands', 'nl'),
                    ConnectionInfoProtocol(
                      info.protocol,
                      ServerProtocol.vless,
                      'xhttp',
                    ),
                  ],
                ),
                ConnectionInfoPanel(
                  status: info.state.disconnected,
                  emptyMessage: info.notSelected,
                  entries: const [],
                  expanded: true,
                  onToggle: () {},
                ),
              ],
            ),
          ),
          _Case(
            label: 'buttons',
            width: 340,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: tokens.metrics.spacingMd,
              children: [
                GlitchButton.primary(
                  label: context.t.addConfig.submit,
                  onPressed: () {},
                ),
                GlitchButton.primary(
                  label: context.t.addConfig.submit,
                  icon: tokens.icons.add,
                  onPressed: () {},
                ),
                GlitchButton.primary(
                  label: context.t.addConfig.submit,
                  onPressed: null,
                ),
                GlitchButton.primary(
                  label: context.t.addConfig.submit,
                  loading: true,
                  onPressed: () {},
                ),
                GlitchButton.secondary(
                  label: context.t.addConfig.submit,
                  size: GlitchButtonSize.compact,
                  onPressed: () {},
                ),
                Row(
                  spacing: tokens.metrics.spacingSm,
                  children: [
                    GlitchButton.secondaryIcon(
                      icon: tokens.icons.paste,
                      semanticLabel: context.t.accessibility.paste,
                      onPressed: () {},
                    ),
                    GlitchButton.icon(
                      icon: tokens.icons.copy,
                      semanticLabel: context.t.accessibility.paste,
                      confirmsCopy: true,
                      onPressed: () {},
                    ),
                  ],
                ),
              ],
            ),
          ),
          _Case(
            label: 'add configuration',
            width: 440,
            height: 700,
            child: GlitchSheet(
              title: context.t.addConfig.title,
              icon: context.tokens.icons.vpnLock,
              body: const GalleryAddStepper(),
            ),
          ),
        ],
      ),
    );
  }
}

class _Controls extends StatelessWidget {
  const _Controls({
    required this.variant,
    required this.scale,
    required this.screen,
    required this.onVariant,
    required this.onScale,
    required this.onScreen,
  });

  final ThemeVariant variant;
  final double scale;
  final FakeScreen? screen;
  final ValueChanged<ThemeVariant> onVariant;
  final ValueChanged<double> onScale;
  final ValueChanged<FakeScreen?> onScreen;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;

    return Container(
      padding: EdgeInsets.all(tokens.metrics.spacingSm),
      color: tokens.colors.surface,
      child: Wrap(
        spacing: tokens.metrics.spacingXs,
        runSpacing: tokens.metrics.spacingXs,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          for (final value in ThemeVariant.values)
            ChoiceChip(
              key: Key('variant-${value.name}'),
              label: Text(value.name),
              selected: variant == value,
              onSelected: (_) => onVariant(value),
            ),
          ChoiceChip(
            key: const Key('screen-components'),
            label: const Text('components'),
            selected: screen == null,
            onSelected: (_) => onScreen(null),
          ),
          for (final value in FakeScreen.values)
            ChoiceChip(
              key: Key('screen-${value.slug}'),
              label: Text(value.slug),
              selected: screen == value,
              onSelected: (_) => onScreen(value),
            ),
          Text('scale ${scale.toStringAsFixed(2)}'),
          SizedBox(
            width: 160,
            child: Slider(
              key: const Key('scale'),
              value: scale,
              min: 0.8,
              max: 1.6,
              onChanged: onScale,
            ),
          ),
        ],
      ),
    );
  }
}

class _Case extends StatelessWidget {
  const _Case({
    required this.label,
    required this.width,
    required this.child,
    this.height,
  });

  final String label;
  final double width;
  final double? height;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;

    return SizedBox(
      width: width,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.only(bottom: tokens.metrics.spacingXs),
            child: Text(
              label,
              style: tokens.typography.bodyS.copyWith(
                color: tokens.colors.mutedFg,
              ),
            ),
          ),
          SizedBox(height: height, child: child),
        ],
      ),
    );
  }
}
