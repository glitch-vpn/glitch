// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnEngine;

import '../../../app/shell/bottom_bar.dart';
import '../../../core/layout/shell_mode.dart';
import '../../../core/result.dart';
import '../../../core/l10n/balancer_text.dart';
import '../../../core/theme/glitch_colors.dart';
import '../../../core/theme/glitch_metrics.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/theme/theme_variant.dart';
import '../../../core/ui/failure_reporter.dart';
import '../../../core/ui/glitch_expandable_card.dart';
import '../../../core/ui/glitch_loader.dart';
import '../../../core/ui/glitch_section.dart';
import '../../../core/ui/glitch_select.dart';
import '../../../core/ui/glitch_surface.dart';
import '../../../core/ui/keyboard_focus.dart';
import '../../../core/ui/glitch_toggle.dart';
import '../../../core/ui/glitch_tap_target.dart';
import '../../../core/ui/glyph_slot.dart';
import '../../../core/ui/selectable_button_semantics.dart';
import '../../../core/ui/surface_stroke.dart';
import '../../../core/ui/store_failure_card.dart';
import '../../../data/data_providers.dart';
import '../../../data/repositories/repository_failure.dart';
import '../../../data/repositories/settings_repository.dart';
import '../../../data/vpn/engine_support.dart';
import '../../../i18n/translations.g.dart';
import 'dns_card_body.dart';
import 'routing_card_body.dart';

/// The language row and the phone's strategy row draw their chevron a touch
/// larger than the expandable cards do — 16 rather than
/// [GlitchMetrics.chevronGlyphSize] — inside the shared
/// [GlitchExpandableCard.trailingBox].
const _chevronSize = 16.0;

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  /// The single column stops widening past this on the desktop shells; the
  /// phone's fills its width instead.
  static const maxContentWidth = 520.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final preferences = ref.watch(preferencesProvider);

    final body = switch (preferences) {
      // A stream that fails before its first value leaves the provider loading
      // with the error attached, which reads here as the error case.
      AsyncValue(:final error?) => Padding(
        padding: EdgeInsets.all(context.tokens.metrics.spacingMd),
        child: StoreFailureCard(error: error),
      ),
      AsyncValue(:final value?) => _SettingsList(preferences: value),
      _ => const Center(child: GlitchLoader()),
    };

    return Material(type: MaterialType.transparency, child: body);
  }
}

class _SettingsList extends StatelessWidget {
  const _SettingsList({required this.preferences});

  final AppPreferences preferences;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final translations = context.t;
    final labels = translations.settings;
    final mobile = context.shellMode == ShellMode.mobile;

    final list = _RevealKeyboardFocus(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          tokens.metrics.spacingMd,
          tokens.metrics.spacingMd,
          tokens.metrics.spacingMd,
          mobile
              ? GlitchBottomBar.clearance * tokens.metrics.scale
              : tokens.metrics.spacingMd,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              labels.title,
              style: tokens.typography.display.copyWith(
                color: tokens.colors.fg,
              ),
            ),
            SizedBox(height: tokens.metrics.spacingMd),
            GlitchSection(
              title: labels.interfaceSection,
              children: [
                _LanguageDropdown(localeCode: preferences.localeCode),
                _ThemeSelector(selected: preferences.themeVariant),
                _ScaleSlider(scale: preferences.interfaceScale),
              ],
            ),
            SizedBox(height: tokens.metrics.spacingMd),
            GlitchSection(
              title: labels.connectionSection,
              children: [
                // The simple desktop has no engine control, so it draws none: the
                // strategy chosen elsewhere applies.
                if (!mobile && context.shellMode != ShellMode.desktopSimple)
                  for (final engine in strategyEnginesShown(
                    preferences.engineMode,
                  ))
                    _BalancerStrategy(engine: engine, preferences: preferences),
                _ToggleCard(
                  icon: tokens.icons.shareHwid,
                  title: labels.hwid.title,
                  subtitle: labels.hwid.description,
                  value: preferences.shareHwid,
                  write: (repo) => repo.setShareHwid(!preferences.shareHwid),
                ),
                GlitchExpandableCard(
                  icon: tokens.icons.routing,
                  title: labels.routing.title,
                  child: const RoutingCardBody(),
                ),
                GlitchExpandableCard(
                  icon: tokens.icons.dns,
                  title: labels.dns.title,
                  child: const DnsCardBody(),
                ),
                _ToggleCard(
                  icon: tokens.icons.disableIpv6,
                  title: labels.disableIpv6.title,
                  value: preferences.disableIpv6,
                  write:
                      (repo) => repo.setDisableIpv6(!preferences.disableIpv6),
                ),
                _ToggleCard(
                  icon: tokens.icons.disableUdp,
                  title: labels.disableUdp.title,
                  subtitle: labels.disableUdp.warning,
                  subtitleColor: tokens.colors.danger,
                  subtitleGap: tokens.metrics.spacing2xs,
                  value: preferences.disableUdp,
                  write: (repo) => repo.setDisableUdp(!preferences.disableUdp),
                ),
                if (mobile)
                  for (final engine in strategyEnginesShown(
                    preferences.engineMode,
                  ))
                    _BalancerStrategy(engine: engine, preferences: preferences),
              ],
            ),
          ],
        ),
      ),
    );

    if (mobile) return list;

    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth:
              (SettingsScreen.maxContentWidth + tokens.metrics.spacingMd * 2) *
              tokens.metrics.scale,
        ),
        child: list,
      ),
    );
  }
}

/// Scrolls the control Tab reaches into view when focus enters the list from
/// outside it, or wraps round to its first control. Flutter's traversal only
/// scrolls a stop that lies past the end of the viewport, so a stop above it
/// would take focus with no ring on screen.
class _RevealKeyboardFocus extends StatelessWidget {
  const _RevealKeyboardFocus({required this.child});

  final Widget child;

  void _reveal(bool hasFocus) {
    if (!hasFocus || !GlitchFocusVisibility.instance.visible) return;
    final target = FocusManager.instance.primaryFocus?.context;
    if (target == null) return;
    Scrollable.ensureVisible(
      target,
      alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtStart,
    );
  }

  @override
  Widget build(BuildContext context) => Focus(
    canRequestFocus: false,
    skipTraversal: true,
    onFocusChange: _reveal,
    child: child,
  );
}

/// The bordered surface every setting sits on. Decorative when [onTap] is null —
/// a scale slider or a theme grid carries its own targets — and the whole tap
/// otherwise, for a card that toggles or navigates as one.
class _SurfaceCard extends StatelessWidget {
  const _SurfaceCard({required this.child, this.onTap});

  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final scale = tokens.metrics.scale;

    return GlitchSurface(
      calm: colors.surface,
      onTap: onTap,
      decoration:
          (fill, state) => BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(tokens.metrics.roundCard),
            border: Border.all(
              color: surfaceStroke(colors, state),
              width: scale,
            ),
          ),
      child: Padding(
        padding: EdgeInsets.all(tokens.metrics.spacingSm),
        child: child,
      ),
    );
  }
}

class _CardHeader extends StatelessWidget {
  const _CardHeader({required this.icon, required this.title});

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;

    return Row(
      children: [
        GlyphSlot(
          icon: icon,
          size: GlitchExpandableCard.leadingGlyphSize,
          box: GlitchExpandableCard.leadingBox,
          color: tokens.colors.fg,
        ),
        SizedBox(width: tokens.metrics.spacingSm),
        Expanded(
          child: Text(
            title,
            overflow: TextOverflow.ellipsis,
            style: tokens.typography.title.copyWith(color: tokens.colors.fg),
          ),
        ),
      ],
    );
  }
}

/// The single-row card: an icon, a title with an optional subtitle, and one
/// trailing control that stays [Expanded]-free so a narrow column never clips
/// it.
class _SettingRow extends StatelessWidget {
  const _SettingRow({
    required this.icon,
    required this.title,
    required this.trailing,
    this.subtitle,
    this.subtitleColor,
    this.subtitleGap,
  });

  final IconData icon;
  final String title;
  final Widget trailing;
  final String? subtitle;
  final Color? subtitleColor;

  /// Already-scaled gap between title and subtitle; null keeps `spacing-xs`.
  final double? subtitleGap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;

    return Row(
      children: [
        Expanded(
          child: Row(
            children: [
              GlyphSlot(
                icon: icon,
                size: GlitchExpandableCard.leadingGlyphSize,
                box: GlitchExpandableCard.leadingBox,
                color: colors.fg,
              ),
              SizedBox(width: tokens.metrics.spacingSm),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: tokens.typography.label.copyWith(color: colors.fg),
                    ),
                    if (subtitle case final subtitle?) ...[
                      SizedBox(height: subtitleGap ?? tokens.metrics.spacingXs),
                      Text(
                        subtitle,
                        style: tokens.typography.bodyS.copyWith(
                          color: subtitleColor ?? colors.mutedFg,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
        SizedBox(width: tokens.metrics.spacingSm),
        trailing,
      ],
    );
  }
}

class _ToggleCard extends ConsumerWidget {
  const _ToggleCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.write,
    this.subtitle,
    this.subtitleColor,
    this.subtitleGap,
  });

  final IconData icon;
  final String title;
  final bool value;
  final Future<Result<void, RepositoryFailure>> Function(SettingsRepository)
  write;
  final String? subtitle;
  final Color? subtitleColor;
  final double? subtitleGap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return _SurfaceCard(
      onTap: () async {
        final report = repositoryFailureReporter(context);
        report(await write(ref.read(settingsRepositoryProvider)));
      },
      child: _SettingRow(
        icon: icon,
        title: title,
        subtitle: subtitle,
        subtitleColor: subtitleColor,
        subtitleGap: subtitleGap,
        trailing: GlitchToggle(value: value),
      ),
    );
  }
}

/// The balancer strategy of one engine's Autos, listing what that engine
/// accepts. The phone, which has no engine control, opens the list in place as
/// the language does; the advanced desktop draws a select in the row.
class _BalancerStrategy extends ConsumerWidget {
  const _BalancerStrategy({required this.engine, required this.preferences});

  final VpnEngine engine;
  final AppPreferences preferences;

  /// NP1 draws the select 360 wide beside a label on one line; the card is 520
  /// at most, so the select gives up the width the longest title needs.
  static const selectWidth = 230.0;

  Future<void> _choose(
    BuildContext context,
    WidgetRef ref,
    String? strategy,
  ) async {
    final report = repositoryFailureReporter(context);
    final repository = ref.read(settingsRepositoryProvider);
    report(await switch (engine) {
      VpnEngine.mihomo => repository.setMihomoBalancerStrategy(strategy),
      VpnEngine.xray ||
      VpnEngine.awg => repository.setXrayBalancerStrategy(strategy),
    });
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final translations = context.t;
    final current = balancerStrategyInForce(
      engine,
      storedBalancerStrategy(
        engine,
        xray: preferences.xrayBalancerStrategy,
        mihomo: preferences.mihomoBalancerStrategy,
      ),
    );
    final title = switch (engine) {
      VpnEngine.mihomo => translations.balancer.mihomoTitle,
      VpnEngine.xray || VpnEngine.awg => translations.balancer.xrayTitle,
    };
    final options = [
      for (final strategy in balancerStrategyChoices(engine))
        (value: strategy, label: balancerStrategyText(strategy, translations)),
    ];

    if (context.shellMode != ShellMode.mobile) {
      return _SurfaceCard(
        child: _SettingRow(
          icon: tokens.icons.vpnLock,
          title: title,
          trailing: SizedBox(
            width: selectWidth * tokens.metrics.scale,
            child: GlitchSelect<String?>(
              value: current,
              options: options,
              onChanged: (strategy) => _choose(context, ref, strategy),
            ),
          ),
        ),
      );
    }

    return _InPlaceChoice<String?>(
      header:
          (context, expanded) => _SettingRow(
            icon: tokens.icons.vpnLock,
            title: title,
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  balancerStrategyText(current, translations),
                  style: tokens.typography.body.copyWith(color: colors.mutedFg),
                ),
                GlyphSlot(
                  icon:
                      expanded
                          ? tokens.icons.chevronUp
                          : tokens.icons.chevronDown,
                  size: _chevronSize,
                  box: GlitchExpandableCard.trailingBox,
                  color: colors.fg,
                ),
              ],
            ),
          ),
      options: options,
      current: current,
      onChosen: (strategy) => _choose(context, ref, strategy),
    );
  }
}

/// A settings card that opens in place into a list of choices, the current one
/// marked: [header] draws the row, collapsed or expanded, and a choice is
/// written by [onChosen] before the list closes.
class _InPlaceChoice<T> extends StatefulWidget {
  const _InPlaceChoice({
    required this.header,
    required this.options,
    required this.current,
    required this.onChosen,
  });

  final Widget Function(BuildContext context, bool expanded) header;
  final List<({T value, String label})> options;
  final T current;
  final Future<void> Function(T value) onChosen;

  @override
  State<_InPlaceChoice<T>> createState() => _InPlaceChoiceState<T>();
}

class _InPlaceChoiceState<T> extends State<_InPlaceChoice<T>> {
  bool _expanded = false;

  Future<void> _choose(T value) async {
    await widget.onChosen(value);
    if (mounted) setState(() => _expanded = false);
  }

  @override
  Widget build(BuildContext context) {
    if (!_expanded) {
      return _SurfaceCard(
        onTap: () => setState(() => _expanded = true),
        child: widget.header(context, false),
      );
    }

    final gap = context.tokens.metrics.spacingSm;
    return _SurfaceCard(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GlitchSurfaceTarget(
            onTap: () => setState(() => _expanded = false),
            child: widget.header(context, true),
          ),
          for (final option in widget.options) ...[
            SizedBox(height: gap),
            _ChoiceBullet(
              label: option.label,
              selected: option.value == widget.current,
              onTap: () => _choose(option.value),
            ),
          ],
        ],
      ),
    );
  }
}

/// The four theme previews. Each swatch paints the theme it stands for, with its
/// glyph in the opposite swatch so it reads in every theme.
class _ThemeSelector extends ConsumerWidget {
  const _ThemeSelector({required this.selected});

  final ThemeVariant selected;

  static const _variants = <ThemeVariant>[
    ThemeVariant.dark,
    ThemeVariant.lightNeutral,
    ThemeVariant.lightRose,
    ThemeVariant.lightCyan,
  ];

  static Color _swatch(ThemeVariant variant) => switch (variant) {
    ThemeVariant.dark => GlitchColors.themeSwatchDark,
    ThemeVariant.lightNeutral => GlitchColors.themeSwatchLight,
    ThemeVariant.lightRose => GlitchColors.themeSwatchRose,
    ThemeVariant.lightCyan => GlitchColors.themeSwatchCyan,
  };

  Future<void> _select(
    BuildContext context,
    WidgetRef ref,
    ThemeVariant variant,
  ) async {
    final report = repositoryFailureReporter(context);
    final repo = ref.read(settingsRepositoryProvider);
    if (variant == ThemeVariant.dark) {
      report(await repo.setThemeMode(AppThemeMode.dark));
      return;
    }
    final palette = switch (variant) {
      ThemeVariant.lightRose => LightPalette.rose,
      ThemeVariant.lightCyan => LightPalette.cyan,
      _ => LightPalette.neutral,
    };
    final result = await repo.setLightPalette(palette);
    if (result case Err()) {
      report(result);
      return;
    }
    report(await repo.setThemeMode(AppThemeMode.light));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;

    return _SurfaceCard(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _CardHeader(
            icon: tokens.icons.themeDark,
            title: context.t.settings.theme.title,
          ),
          SizedBox(height: tokens.metrics.spacingLg),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (final variant in _variants)
                _ThemeSwatch(
                  fill: _swatch(variant),
                  glyph:
                      variant.isDark
                          ? tokens.icons.themeDark
                          : tokens.icons.themeLight,
                  glyphColor:
                      variant.isDark
                          ? GlitchColors.themeSwatchLight
                          : GlitchColors.themeSwatchDark,
                  selected: variant == selected,
                  onTap: () => _select(context, ref, variant),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ThemeSwatch extends StatelessWidget {
  const _ThemeSwatch({
    required this.fill,
    required this.glyph,
    required this.glyphColor,
    required this.selected,
    required this.onTap,
  });

  static const size = 48.0;
  static const glyphSize = 24.0;

  final Color fill;
  final IconData glyph;
  final Color glyphColor;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final scale = tokens.metrics.scale;

    return GlitchSurface(
      // A swatch samples a fixed palette, so its fill never climbs the ladder;
      // the border carries hover, press and selection instead: K14 rings the
      // selected swatch green and the hovered one fg.
      calm: fill,
      hovered: fill,
      pressed: fill,
      onTap: onTap,
      decoration:
          (fillColor, state) => BoxDecoration(
            color: fillColor,
            borderRadius: BorderRadius.circular(tokens.metrics.roundControl),
            border: Border.all(
              color:
                  selected
                      ? colors.accentGreen
                      : state == GlitchSurfaceState.hovered
                      ? colors.fg
                      : surfaceStroke(colors, state),
              width: scale,
            ),
          ),
      child: SizedBox(
        width: size * scale,
        height: size * scale,
        child: Center(
          child: Icon(
            glyph,
            size: tokens.metrics.icon(glyphSize),
            color: glyphColor,
          ),
        ),
      ),
    );
  }
}

/// A four-stop scale picker over the design's gradient rail. Each stop is drawn
/// as a mark on the track — the selected one filled in its zone colour, the rest
/// a `bg` disc ringed in that zone's colour — with the selected value called out
/// in green below. The marks and labels are painted geometry; taps land on the
/// invisible full-height columns overlaid across the whole control, so a finger
/// hits a stop anywhere along its quarter of the rail rather than only on the
/// mark. `interface-scale-setting` (`2748:29064`).
class _ScaleSlider extends ConsumerWidget {
  const _ScaleSlider({required this.scale});

  final double scale;

  static const stops = <double>[0.75, 1, 1.25, 1.5];
  static const _labels = <String>['0.75', '1', '1.25', '1.5'];

  /// The mark diameters ramp with the scale each stop sets — the mock draws them
  /// growing left to right, the largest of which is the drawn band height.
  static const _dotSizes = <double>[12, 14, 16, 18];
  static const _trackHeight = 4.0;
  static const _railHeight = 18.0;

  int get _selected {
    var best = 0;
    for (var i = 1; i < stops.length; i++) {
      if ((stops[i] - scale).abs() < (stops[best] - scale).abs()) best = i;
    }
    return best;
  }

  Future<void> _select(BuildContext context, WidgetRef ref, int index) async {
    final report = repositoryFailureReporter(context);
    report(
      await ref
          .read(settingsRepositoryProvider)
          .setInterfaceScale(stops[index]),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metricScale = tokens.metrics.scale;
    final selected = _selected;

    final dotColors = <Color>[
      colors.accentBlue,
      colors.accentGreen,
      colors.accentYellow,
      colors.accentPink,
    ];
    final inset = tokens.metrics.spacingSm;

    return _SurfaceCard(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _CardHeader(
            icon: tokens.icons.interfaceScale,
            title: context.t.settings.scale.title,
          ),
          SizedBox(height: tokens.metrics.spacingLg),
          Stack(
            children: [
              IgnorePointer(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: inset),
                      child: SizedBox(
                        height: _railHeight * metricScale,
                        child: Stack(
                          children: [
                            Positioned(
                              left: 0,
                              right: 0,
                              top:
                                  (_railHeight - _trackHeight) /
                                  2 *
                                  metricScale,
                              height: _trackHeight * metricScale,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(
                                    tokens.metrics.roundPill,
                                  ),
                                  gradient: LinearGradient(
                                    colors: dotColors,
                                    stops: const [0, 0.5, 0.75, 1],
                                  ),
                                ),
                              ),
                            ),
                            Positioned.fill(
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  for (var i = 0; i < stops.length; i++)
                                    Container(
                                      width: _dotSizes[i] * metricScale,
                                      height: _dotSizes[i] * metricScale,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color:
                                            i == selected
                                                ? dotColors[i]
                                                : colors.bg,
                                        border: Border.all(
                                          color: dotColors[i],
                                          width: metricScale,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: tokens.metrics.spacingLg),
                    // The tiles over these values are the named buttons.
                    ExcludeSemantics(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          for (var i = 0; i < _labels.length; i++)
                            Text(
                              _labels[i],
                              style: tokens.typography.code.copyWith(
                                color:
                                    i == selected
                                        ? colors.accentGreen
                                        : colors.fg,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Positioned.fill(
                child: Row(
                  children: [
                    for (var i = 0; i < stops.length; i++)
                      Expanded(
                        child: SelectableButtonSemantics(
                          label: _labels[i],
                          selected: i == selected,
                          child: GlitchTapTarget(
                            onTap: () => _select(context, ref, i),
                            child: const SizedBox.expand(),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// The order the mock lists the languages in — endonyms, not the code order.
const _localeOrder = <AppLocale>[
  AppLocale.ru,
  AppLocale.en,
  AppLocale.de,
  AppLocale.es,
  AppLocale.tr,
  AppLocale.zh,
];

String _endonym(BuildContext context, AppLocale locale) {
  final names = context.t.settings.language;
  return switch (locale) {
    AppLocale.en => names.en,
    AppLocale.de => names.de,
    AppLocale.es => names.es,
    AppLocale.ru => names.ru,
    AppLocale.tr => names.tr,
    AppLocale.zh => names.zh,
  };
}

class _LanguageDropdown extends ConsumerWidget {
  const _LanguageDropdown({required this.localeCode});

  /// Read to keep the widget rebuilding with the stored preference, though the
  /// active locale is what the list marks — the two agree once the app applies
  /// a stored code at startup.
  final String? localeCode;

  static const langIconSize = 18.0;

  Future<void> _select(
    BuildContext context,
    WidgetRef ref,
    AppLocale locale,
  ) async {
    final report = repositoryFailureReporter(context);
    report(
      await ref
          .read(settingsRepositoryProvider)
          .setLocaleCode(locale.languageCode),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final current = TranslationProvider.of(context).locale;

    return _InPlaceChoice<AppLocale>(
      header:
          (context, expanded) => _LanguageHeader(
            title: context.t.settings.language.title,
            endonym: _endonym(context, current),
            chevron:
                expanded ? tokens.icons.chevronUp : tokens.icons.chevronDown,
          ),
      options: [
        for (final locale in _localeOrder)
          (value: locale, label: _endonym(context, locale)),
      ],
      current: current,
      onChosen: (locale) => _select(context, ref, locale),
    );
  }
}

class _LanguageHeader extends StatelessWidget {
  const _LanguageHeader({
    required this.title,
    required this.endonym,
    required this.chevron,
  });

  final String title;
  final String endonym;
  final IconData chevron;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;

    return Row(
      children: [
        Expanded(
          child: Row(
            children: [
              GlyphSlot(
                icon: tokens.icons.language,
                size: _LanguageDropdown.langIconSize,
                box: GlitchExpandableCard.leadingBox,
                color: colors.fg,
              ),
              SizedBox(width: tokens.metrics.spacingSm),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: tokens.typography.title.copyWith(color: colors.fg),
                    ),
                    SizedBox(height: tokens.metrics.spacing2xs),
                    Text(
                      endonym,
                      style: tokens.typography.bodyS.copyWith(
                        color: colors.mutedFg,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        SizedBox(width: tokens.metrics.spacingSm),
        GlyphSlot(
          icon: chevron,
          size: _chevronSize,
          box: GlitchExpandableCard.trailingBox,
          color: colors.fg,
        ),
      ],
    );
  }
}

class _ChoiceBullet extends StatelessWidget {
  const _ChoiceBullet({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;

    return GlitchSurface(
      calm: selected ? colors.accentBgGreen : colors.surface2,
      // The selected fill sits off the ladder, so it names its own rungs — it
      // simply stays put, the mark being the accent tint itself.
      hovered: selected ? colors.accentBgGreen : null,
      pressed: selected ? colors.accentBgGreen : null,
      onTap: onTap,
      decoration:
          (fill, _) => BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(tokens.metrics.roundCard),
          ),
      child: Padding(
        padding: EdgeInsets.all(tokens.metrics.spacingSm),
        child: Text(
          label,
          style: tokens.typography.label.copyWith(color: colors.fg),
        ),
      ),
    );
  }
}
