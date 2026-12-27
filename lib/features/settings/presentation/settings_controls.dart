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
import '../../../core/ui/glitch_settings_group.dart';
import '../../../core/ui/glitch_select.dart';
import '../../../core/ui/glitch_surface.dart';
import '../../../core/ui/glyph_slot.dart';
import '../../../core/ui/own_route.dart';
import '../../../core/ui/selectable_button_semantics.dart';
import '../../../core/ui/surface_stroke.dart';
import '../../../data/data_providers.dart';
import '../../../data/repositories/repository_failure.dart';
import '../../../data/repositories/settings_repository.dart';
import '../../../data/vpn/engine_support.dart';
import '../../../i18n/translations.g.dart';
import 'asked_choice.dart';
import 'rule_labels.dart';
import '../../../core/ui/standard_choice_row.dart';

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
        final result = await ref
            .read(settingsRepositoryProvider)
            .setEngineMode(value);
        report(result);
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
  final repository = ref.read(settingsRepositoryProvider);
  final report = repositoryFailureReporter(context);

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
                    closeOwnRoute(panel);
                    if (value == current) return;
                    report(await repository.setEngineMode(value));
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
        semanticLabel: context.t.settings.tlsFingerprint.title,
        value: tlsFingerprintInForce(
          preferences.engineMode,
          preferences.tlsFingerprint,
        ),
        options: tlsFingerprintOptions(preferences.engineMode, context.t),
        onChanged: (name) async {
          final report = repositoryFailureReporter(context);
          report(
            await ref.read(settingsRepositoryProvider).setTlsFingerprint(name),
          );
        },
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
  final repository = ref.read(settingsRepositoryProvider);
  final report = repositoryFailureReporter(context);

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
                    closeOwnRoute(panel);
                    if (option.value == current) return;
                    report(await repository.setTlsFingerprint(option.value));
                  },
                ),
            ],
          ),
        ),
  );
}

/// The order the design lists the languages in: endonyms, not the code order.
const localeOrder = <AppLocale>[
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
              for (final locale in localeOrder)
                GlitchChoiceItem(
                  label: endonym(panel.t, locale),
                  checked: locale == current,
                  onTap: () async {
                    closeOwnRoute(panel);
                    if (locale == current) return;
                    report(await repository.setLocaleCode(locale.languageCode));
                  },
                ),
            ],
          ),
        ),
  );
}

/// Applies [variant]: dark is the theme mode alone, a light one also names its
/// palette.
Future<Result<void, RepositoryFailure>> selectThemeVariant(
  SettingsRepository repository,
  ThemeVariant variant,
) =>
    variant == ThemeVariant.dark
        ? repository.setThemeMode(AppThemeMode.dark)
        : repository.setLightTheme(variant.palette);

/// K14's App theme row. The desktop's swatches are the row's control. A touch
/// shell has no tooltip, so there the row names the theme in force under its
/// label, and the swatches stand under it until the column is wide enough to
/// hold them at the row's end.
class ThemeRow extends StatelessWidget {
  const ThemeRow({required this.selected, super.key});

  static const _swatchesAtRowEndWidth = 500.0;

  final ThemeVariant selected;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final label = context.t.settings.theme.title;
    final picker = ThemePicker(selected: selected);

    if (context.shellMode.isDesktopScope) {
      return GlitchSettingsRow(
        icon: tokens.icons.themeDark,
        label: label,
        control: picker,
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final atRowEnd =
            constraints.maxWidth >=
            _swatchesAtRowEndWidth * tokens.metrics.scale;
        return GlitchSettingsRow(
          icon: tokens.icons.themeDark,
          label: label,
          value: ThemePicker.name(context.t, selected),
          control: atRowEnd ? picker : null,
          child: atRowEnd ? null : picker,
        );
      },
    );
  }
}

/// K14's theme swatches: four, `--control` tall, each its own colour with no
/// ring at rest; the one in use is ringed `accent-green`, the one under the
/// pointer `fg`.
class ThemePicker extends ConsumerStatefulWidget {
  const ThemePicker({required this.selected, super.key});

  final ThemeVariant selected;

  static const variants = <ThemeVariant>[
    ThemeVariant.dark,
    ThemeVariant.lightNeutral,
    ThemeVariant.lightRose,
    ThemeVariant.lightCyan,
  ];

  static const _glyphSize = 16.0;

  static Color swatch(ThemeVariant variant) => switch (variant) {
    ThemeVariant.dark => GlitchColors.themeSwatchDark,
    ThemeVariant.lightNeutral => GlitchColors.themeSwatchLight,
    ThemeVariant.lightRose => GlitchColors.themeSwatchRose,
    ThemeVariant.lightCyan => GlitchColors.themeSwatchCyan,
  };

  static String name(Translations translations, ThemeVariant variant) =>
      switch (variant) {
        ThemeVariant.dark => translations.settings.theme.dark,
        ThemeVariant.lightNeutral => translations.settings.theme.lightNeutral,
        ThemeVariant.lightRose => translations.settings.theme.lightRose,
        ThemeVariant.lightCyan => translations.settings.theme.lightCyan,
      };

  @override
  ConsumerState<ThemePicker> createState() => _ThemePickerState();
}

class _ThemePickerState extends ConsumerState<ThemePicker>
    with AskedChoice<ThemeVariant, ThemePicker> {
  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final translations = context.t;
    shown(widget.selected);

    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: tokens.metrics.spacingSm,
      runSpacing: tokens.metrics.spacingSm,
      children: [
        for (final variant in ThemePicker.variants)
          _ThemeSwatch(
            name: ThemePicker.name(translations, variant),
            fill: ThemePicker.swatch(variant),
            glyph:
                variant.isDark
                    ? tokens.icons.themeDark
                    : tokens.icons.themeLight,
            glyphColor:
                variant.isDark
                    ? GlitchColors.themeSwatchLight
                    : GlitchColors.themeSwatchDark,
            selected: variant == widget.selected,
            onTap:
                () => ask(
                  variant,
                  inForce: widget.selected,
                  write:
                      () => selectThemeVariant(
                        ref.read(settingsRepositoryProvider),
                        variant,
                      ),
                ),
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
      excludeFromSemantics: true,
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
                                  ? colors.accentGreenFg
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

/// The four interface scales, in the order every control lists them.
const interfaceScaleStops = <double>[0.75, 1, 1.25, 1.5];

String interfaceScaleName(double stop) => switch (stop) {
  0.75 => '0.75',
  1 => '1',
  1.25 => '1.25',
  _ => '1.5',
};

double nearestInterfaceScale(double scale) => interfaceScaleStops.reduce(
  (best, stop) => (stop - scale).abs() < (best - scale).abs() ? stop : best,
);

/// K14's desktop Interface scale: a select at the row's end whose list closes
/// before the app takes the new scale, so nothing reflows under the pointer.
class ScaleSelect extends ConsumerWidget {
  const ScaleSelect({required this.scale, super.key});

  static const width = 160.0;

  final double scale;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SizedBox(
      width: width * context.tokens.metrics.scale,
      child: GlitchSelect<double>(
        semanticLabel: context.t.settings.scale.title,
        value: nearestInterfaceScale(scale),
        options: [
          for (final stop in interfaceScaleStops)
            (value: stop, label: interfaceScaleName(stop)),
        ],
        applyAfterClose: true,
        onChanged: (stop) async {
          final report = repositoryFailureReporter(context);
          report(
            await ref.read(settingsRepositoryProvider).setInterfaceScale(stop),
          );
        },
      ),
    );
  }
}

/// NM57, NM58: the four scales as choice rows, each led by «Aa» at the row
/// title's size at that scale, so they can be told apart before a pick. A pick
/// closes the sheet and only then reaches the setting, so the app rescales once
/// nothing is under the finger; the scale in force only closes.
Future<void> showScalePanel(
  BuildContext context,
  WidgetRef ref, {
  required double current,
}) {
  double? picked;
  final repository = ref.read(settingsRepositoryProvider);
  final report = repositoryFailureReporter(context);

  return showGlitchSheet<void>(
    context,
    onGone: () async {
      final stop = picked;
      if (stop != null) report(await repository.setInterfaceScale(stop));
    },
    builder:
        (panel) => GlitchPanelContent(
          title: panel.t.settings.scale.title,
          icon: panel.tokens.icons.interfaceScale,
          body: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: panel.tokens.metrics.listGap,
            children: [
              for (final stop in interfaceScaleStops)
                StandardChoiceRow(
                  label: interfaceScaleName(stop),
                  selected: stop == current,
                  lead: _ScaleSample(stop: stop),
                  onTap: () {
                    if (stop != current) picked = stop;
                    closeOwnRoute(panel);
                  },
                ),
            ],
          ),
        ),
  );
}

class _ScaleSample extends StatelessWidget {
  const _ScaleSample({required this.stop});

  final double stop;

  static const _sample = 'Aa';

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final style = tokens.typography.rowTitle;

    return Text(
      _sample,
      maxLines: 1,
      softWrap: false,
      overflow: TextOverflow.visible,
      // The row title's size at [stop], whatever scale the app is drawn at.
      style: style.copyWith(
        fontSize: style.fontSize! / tokens.metrics.scale * stop,
        color: tokens.colors.fg,
      ),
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
