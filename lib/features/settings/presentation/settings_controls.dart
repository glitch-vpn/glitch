// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnEngine;

import '../../../core/l10n/balancer_text.dart';
import '../../../core/layout/shell_mode.dart';
import '../../../core/result.dart';
import '../../../core/theme/glitch_colors.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/theme/theme_variant.dart';
import '../../../core/ui/failure_reporter.dart';
import '../../../core/ui/glitch_choice_item.dart';
import '../../../core/ui/glitch_container_route.dart';
import '../../../core/ui/glitch_segmented.dart';
import '../../../core/ui/glitch_select.dart';
import '../../../core/ui/glitch_surface.dart';
import '../../../core/ui/glitch_tap_target.dart';
import '../../../core/ui/glyph_slot.dart';
import '../../../core/ui/selectable_button_semantics.dart';
import '../../../core/ui/surface_stroke.dart';
import '../../../data/data_providers.dart';
import '../../../data/repositories/settings_repository.dart';
import '../../../data/vpn/engine_support.dart';
import '../../../i18n/translations.g.dart';
import 'rule_labels.dart';
import 'standard_routing_rows.dart';

/// K14's Mode: Standard or Advanced, written by a pick in [showModePanel]. The
/// desktop shell follows it; the phone's Routing, DNS and CONNECTION rows take
/// their depth from it. It writes the mode alone: what Advanced set, a pinned
/// engine included, stays in force in Standard.
Future<void> chooseMode(
  BuildContext context,
  WidgetRef ref,
  bool advanced,
) async {
  final report = repositoryFailureReporter(context);
  report(
    await ref.read(settingsRepositoryProvider).setDesktopAdvanced(advanced),
  );
}

String modeName(Translations translations, bool advanced) =>
    advanced
        ? translations.settings.mode.advanced
        : translations.settings.mode.standard;

/// NM34, NS9 and NP24: the two modes as choice rows with what each shows, in a
/// sheet on the phone and a drawer on the desktop. A pick applies the mode and
/// closes; the current one only closes.
Future<void> showModePanel(
  BuildContext context,
  WidgetRef ref, {
  required bool advanced,
}) {
  return showGlitchPanel<void>(
    context,
    mode: context.shellMode,
    builder: (panel) {
      final labels = panel.t.settings.mode;

      Widget choice(bool value) => StandardChoiceRow(
        label: modeName(panel.t, value),
        description:
            value ? labels.description.advanced : labels.description.standard,
        selected: value == advanced,
        onTap: () async {
          closeGlitchPanel(panel);
          if (value == advanced) return;
          await chooseMode(context, ref, value);
        },
      );

      return GlitchPanelContent(
        title: labels.title,
        icon: panel.tokens.icons.mode,
        body: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: panel.tokens.metrics.listGap,
          children: [choice(false), choice(true)],
        ),
      );
    },
  );
}

/// K14's Engine: Auto or one pinned engine, written without validation; the
/// choice is checked at connect. An engine the binary does not link is dimmed
/// and inert, and nothing is dimmed while the linked set is still being read.
class EngineControl extends ConsumerWidget {
  const EngineControl({required this.mode, super.key});

  final EngineMode mode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final linked = ref.watch(availableEnginesProvider).value;
    final labels = context.t.settings.engine;

    bool missing(VpnEngine engine) =>
        linked != null && !linked.contains(engine);

    return GlitchSegmented<EngineMode>(
      options: [
        GlitchSegment(value: EngineMode.auto, label: labels.auto),
        GlitchSegment(
          value: EngineMode.xray,
          label: engineName(VpnEngine.xray).toUpperCase(),
          disabled: missing(VpnEngine.xray),
        ),
        GlitchSegment(
          value: EngineMode.mihomo,
          label: engineName(VpnEngine.mihomo).toUpperCase(),
          disabled: missing(VpnEngine.mihomo),
        ),
      ],
      selected: mode,
      onSelected: (value) async {
        final report = repositoryFailureReporter(context);
        report(await ref.read(settingsRepositoryProvider).setEngineMode(value));
      },
    );
  }
}

String engineModeName(Translations translations, EngineMode mode) =>
    switch (mode) {
      EngineMode.auto => translations.serverSelection.auto.title,
      EngineMode.xray => engineName(VpnEngine.xray),
      EngineMode.mihomo => engineName(VpnEngine.mihomo),
    };

/// NM36: Auto and the engines as choice rows in a sheet. An engine the binary
/// does not link is dimmed, inert and says so; nothing is dimmed while the
/// linked set is still being read. A pick writes through the setter the
/// desktop's [EngineControl] uses and closes; the current one only closes.
Future<void> showEnginePanel(
  BuildContext context,
  WidgetRef ref, {
  required EngineMode current,
}) {
  return showGlitchPanel<void>(
    context,
    mode: context.shellMode,
    builder:
        (panel) => GlitchPanelContent(
          title: panel.t.settings.engine.title,
          icon: panel.tokens.icons.engine,
          body: Consumer(
            builder: (_, panelRef, _) {
              final linked = panelRef.watch(availableEnginesProvider).value;

              Widget choice(EngineMode value) {
                final engine = engineFor(value);
                final missing =
                    engine != null &&
                    linked != null &&
                    !linked.contains(engine);
                return StandardChoiceRow(
                  label: engineModeName(panel.t, value),
                  selected: value == current,
                  enabled: !missing,
                  hint: missing ? panel.t.settings.engine.unavailable : null,
                  onTap: () async {
                    closeGlitchPanel(panel);
                    if (value == current) return;
                    final report = repositoryFailureReporter(context);
                    report(
                      await ref
                          .read(settingsRepositoryProvider)
                          .setEngineMode(value),
                    );
                  },
                );
              }

              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: panel.tokens.metrics.listGap,
                children: [
                  for (final value in EngineMode.values) choice(value),
                ],
              );
            },
          ),
        ),
  );
}

/// The balancer strategy of one engine's pools, as a select: the desktop's.
class BalancerStrategySelect extends ConsumerWidget {
  const BalancerStrategySelect({
    required this.engine,
    required this.preferences,
    super.key,
  });

  final VpnEngine engine;
  final AppPreferences preferences;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final translations = context.t;

    return GlitchSelect<String?>(
      value: currentBalancerStrategy(engine, preferences),
      options: balancerStrategyOptions(engine, translations),
      onChanged:
          (strategy) => chooseBalancerStrategy(context, ref, engine, strategy),
    );
  }
}

String? currentBalancerStrategy(VpnEngine engine, AppPreferences preferences) =>
    balancerStrategyInForce(
      engine,
      storedBalancerStrategy(
        engine,
        xray: preferences.xrayBalancerStrategy,
        mihomo: preferences.mihomoBalancerStrategy,
      ),
    );

List<({String? value, String label})> balancerStrategyOptions(
  VpnEngine engine,
  Translations translations,
) => [
  for (final strategy in balancerStrategyChoices(engine))
    (value: strategy, label: balancerStrategyText(strategy, translations)),
];

String balancerTitle(VpnEngine engine, Translations translations) =>
    switch (engine) {
      VpnEngine.mihomo => translations.balancer.mihomoTitle,
      VpnEngine.xray => translations.balancer.xrayTitle,
    };

Future<void> chooseBalancerStrategy(
  BuildContext context,
  WidgetRef ref,
  VpnEngine engine,
  String? strategy,
) async {
  final report = repositoryFailureReporter(context);
  final repository = ref.read(settingsRepositoryProvider);
  report(await switch (engine) {
    VpnEngine.mihomo => repository.setMihomoBalancerStrategy(strategy),
    VpnEngine.xray => repository.setXrayBalancerStrategy(strategy),
  });
}

/// K15's TLS fingerprint select, the desktop's: «From the server» first, then
/// the names the engine setting offers. Under Auto only the names both engines
/// list are there, so the choice holds whichever engine connects.
class TlsFingerprintSelect extends ConsumerWidget {
  const TlsFingerprintSelect({required this.preferences, super.key});

  static const width = 200.0;

  final AppPreferences preferences;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SizedBox(
      width: width * context.tokens.metrics.scale,
      child: GlitchSelect<String?>(
        value: tlsFingerprintInForce(
          preferences.engineMode,
          preferences.tlsFingerprint,
        ),
        options: tlsFingerprintOptions(preferences.engineMode, context.t),
        onChanged: (name) => chooseTlsFingerprint(context, ref, name),
      ),
    );
  }
}

List<({String? value, String label})> tlsFingerprintOptions(
  EngineMode mode,
  Translations translations,
) => [
  (value: null, label: translations.settings.tlsFingerprint.fromServer),
  for (final name in tlsFingerprintChoices(mode)) (value: name, label: name),
];

Future<void> chooseTlsFingerprint(
  BuildContext context,
  WidgetRef ref,
  String? name,
) async {
  final report = repositoryFailureReporter(context);
  report(await ref.read(settingsRepositoryProvider).setTlsFingerprint(name));
}

/// NM28: the names as F18 items in a sheet, since the list is too long to open
/// in place. Choosing applies it and closes.
Future<void> showTlsFingerprintPanel(
  BuildContext context,
  WidgetRef ref,
  AppPreferences preferences,
) {
  final current = tlsFingerprintInForce(
    preferences.engineMode,
    preferences.tlsFingerprint,
  );

  return showGlitchPanel<void>(
    context,
    mode: context.shellMode,
    builder:
        (panel) => GlitchPanelContent(
          title: panel.t.settings.tlsFingerprint.title,
          icon: panel.tokens.icons.shieldLock,
          body: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final option in tlsFingerprintOptions(
                preferences.engineMode,
                panel.t,
              ))
                GlitchChoiceItem(
                  label: option.label,
                  checked: option.value == current,
                  onTap: () async {
                    closeGlitchPanel(panel);
                    if (option.value == current) return;
                    await chooseTlsFingerprint(context, ref, option.value);
                  },
                ),
            ],
          ),
        ),
  );
}

/// The order the design lists the languages in: endonyms, not the code order.
const _localeOrder = <AppLocale>[
  AppLocale.ru,
  AppLocale.en,
  AppLocale.de,
  AppLocale.es,
  AppLocale.tr,
  AppLocale.zh,
];

String endonym(Translations translations, AppLocale locale) {
  final names = translations.settings.language;
  return switch (locale) {
    AppLocale.en => names.en,
    AppLocale.de => names.de,
    AppLocale.es => names.es,
    AppLocale.ru => names.ru,
    AppLocale.tr => names.tr,
    AppLocale.zh => names.zh,
  };
}

/// NM27, NS8 and NP18: the languages as F18 items in a sheet on the phone and
/// a drawer on the desktop. Choosing applies it and closes; choosing the
/// current one only closes.
Future<void> showLanguagePanel(BuildContext context, WidgetRef ref) {
  final current = TranslationProvider.of(context).locale;
  final repository = ref.read(settingsRepositoryProvider);
  final report = repositoryFailureReporter(context);

  return showGlitchPanel<void>(
    context,
    mode: context.shellMode,
    builder:
        (panel) => GlitchPanelContent(
          title: panel.t.settings.language.title,
          icon: panel.tokens.icons.language,
          body: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final locale in _localeOrder)
                GlitchChoiceItem(
                  label: endonym(panel.t, locale),
                  checked: locale == current,
                  onTap: () async {
                    closeGlitchPanel(panel);
                    if (locale == current) return;
                    report(await repository.setLocaleCode(locale.languageCode));
                  },
                ),
            ],
          ),
        ),
  );
}

/// K14's theme swatches: four, `--control` tall, each its own colour with no
/// ring at rest; the one in use is ringed `accent-green`, the one under the
/// pointer `fg`. [spread] shares the row's width between them, as the phone's
/// tall row does.
class ThemePicker extends ConsumerWidget {
  const ThemePicker({required this.selected, this.spread = false, super.key});

  final ThemeVariant selected;
  final bool spread;

  static const _variants = <ThemeVariant>[
    ThemeVariant.dark,
    ThemeVariant.lightNeutral,
    ThemeVariant.lightRose,
    ThemeVariant.lightCyan,
  ];

  static const _glyphSize = 16.0;

  static Color _swatch(ThemeVariant variant) => switch (variant) {
    ThemeVariant.dark => GlitchColors.themeSwatchDark,
    ThemeVariant.lightNeutral => GlitchColors.themeSwatchLight,
    ThemeVariant.lightRose => GlitchColors.themeSwatchRose,
    ThemeVariant.lightCyan => GlitchColors.themeSwatchCyan,
  };

  static String _name(Translations translations, ThemeVariant variant) =>
      switch (variant) {
        ThemeVariant.dark => translations.settings.theme.dark,
        ThemeVariant.lightNeutral => translations.settings.theme.lightNeutral,
        ThemeVariant.lightRose => translations.settings.theme.lightRose,
        ThemeVariant.lightCyan => translations.settings.theme.lightCyan,
      };

  Future<void> _select(
    BuildContext context,
    WidgetRef ref,
    ThemeVariant variant,
  ) async {
    final report = repositoryFailureReporter(context);
    final repository = ref.read(settingsRepositoryProvider);
    if (variant == ThemeVariant.dark) {
      report(await repository.setThemeMode(AppThemeMode.dark));
      return;
    }
    final palette = switch (variant) {
      ThemeVariant.lightRose => LightPalette.rose,
      ThemeVariant.lightCyan => LightPalette.cyan,
      _ => LightPalette.neutral,
    };
    final result = await repository.setLightPalette(palette);
    if (result case Err()) {
      report(result);
      return;
    }
    report(await repository.setThemeMode(AppThemeMode.light));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final translations = context.t;

    return Wrap(
      alignment: spread ? WrapAlignment.spaceBetween : WrapAlignment.start,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: tokens.metrics.spacingSm,
      runSpacing: tokens.metrics.spacingSm,
      children: [
        for (final variant in _variants)
          _ThemeSwatch(
            name: _name(translations, variant),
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
    );
  }
}

class _ThemeSwatch extends StatelessWidget {
  const _ThemeSwatch({
    required this.name,
    required this.fill,
    required this.glyph,
    required this.glyphColor,
    required this.selected,
    required this.onTap,
  });

  final String name;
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

    return Tooltip(
      message: name,
      child: SelectableButtonSemantics(
        label: name,
        selected: selected,
        onTap: onTap,
        child: GlitchSurface(
          // A swatch samples a fixed palette, so its fill never climbs the
          // ladder; the ring carries hover, press and selection, none at rest.
          calm: fill,
          hovered: fill,
          pressed: fill,
          onTap: onTap,
          decoration:
              (fillColor, state) => BoxDecoration(
                color: fillColor,
                borderRadius: BorderRadius.circular(
                  tokens.metrics.roundControl,
                ),
                border:
                    selected || state != GlitchSurfaceState.calm
                        ? Border.all(
                          color:
                              selected
                                  ? colors.accentGreen
                                  : state == GlitchSurfaceState.hovered
                                  ? colors.fg
                                  : surfaceStroke(colors, state),
                          width: scale,
                        )
                        : null,
              ),
          child: SizedBox.square(
            dimension: tokens.metrics.control,
            child: Center(
              child: Icon(
                glyph,
                size: tokens.metrics.icon(ThemePicker._glyphSize),
                color: glyphColor,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// K14's interface scale: a 4 track in the four accents with a stop at each
/// scale, growing 12 to 18, the selected one filled `accent-green` at 14 with its
/// value in `accent-green` under it. The painted marks and values are inert;
/// taps land on four full-height columns over the whole control, so a finger
/// hits a stop anywhere in its quarter of the rail.
class ScaleSlider extends ConsumerWidget {
  const ScaleSlider({required this.scale, super.key});

  final double scale;

  static const stops = <double>[0.75, 1, 1.25, 1.5];
  static const _labels = <String>['0.75', '1', '1.25', '1.5'];
  static const _dotSizes = <double>[12, 14, 16, 18];
  static const _selectedDotSize = 14.0;
  static const _inset = 12.0;
  static const _height = 52.0;
  static const _trackTop = 10.0;
  static const _trackHeight = 4.0;
  static const _trackCentre = 12.0;
  static const _labelTop = 32.0;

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
    final accents = <Color>[
      colors.accentBlue,
      colors.accentGreen,
      colors.accentYellow,
      colors.accentPink,
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final inset = _inset * metricScale;
        double centre(int i) =>
            inset + i / (stops.length - 1) * (width - 2 * inset);

        return SizedBox(
          width: width,
          height: _height * metricScale,
          child: Stack(
            // A value under the first or last stop is wider than the inset
            // beside it and hangs over the row's padding.
            clipBehavior: Clip.none,
            children: [
              // The painted marks and values are not what a reader sees: the
              // tiles over them are the named buttons.
              ExcludeSemantics(
                child: IgnorePointer(
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned(
                        left: inset,
                        right: inset,
                        top: _trackTop * metricScale,
                        height: _trackHeight * metricScale,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(
                              tokens.metrics.roundPill,
                            ),
                            gradient: LinearGradient(
                              colors: accents,
                              stops: const [0, 0.5, 0.75, 1],
                            ),
                          ),
                        ),
                      ),
                      for (var i = 0; i < stops.length; i++) ...[
                        Builder(
                          builder: (context) {
                            final on = i == selected;
                            final size =
                                (on ? _selectedDotSize : _dotSizes[i]) *
                                metricScale;
                            return Positioned(
                              left: centre(i) - size / 2,
                              top: _trackCentre * metricScale - size / 2,
                              width: size,
                              height: size,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: on ? colors.accentGreen : colors.bg,
                                  border: Border.all(
                                    color: on ? colors.accentGreen : accents[i],
                                    width: metricScale,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                        Positioned(
                          left: centre(i) - 24 * metricScale,
                          width: 48 * metricScale,
                          top: _labelTop * metricScale,
                          child: Text(
                            _labels[i],
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            style: tokens.typography.code.copyWith(
                              color:
                                  i == selected
                                      ? colors.accentGreen
                                      : colors.fg,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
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
        );
      },
    );
  }
}

/// The glyph and value a row that opens a choice draws at its right.
class ChoiceValue extends StatelessWidget {
  const ChoiceValue({
    required this.value,
    required this.glyph,
    this.address = false,
    super.key,
  });

  final String value;
  final IconData glyph;

  /// The value is an address: `code-s`, wrapping and never cut.
  final bool address;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final style = address ? tokens.typography.codeS : tokens.typography.body;

    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: tokens.metrics.spacingXs,
      children: [
        Flexible(
          child: Text(
            value,
            style: style.copyWith(color: tokens.colors.mutedFg),
          ),
        ),
        GlyphSlot(icon: glyph, size: 12, color: tokens.colors.mutedFg),
      ],
    );
  }
}
