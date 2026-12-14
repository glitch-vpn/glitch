// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/l10n/country_names.dart';
import 'package:glitch/core/theme/glitch_colors.dart';
import 'package:glitch/core/theme/glitch_theme.dart';
import 'package:glitch/core/theme/theme_variant.dart';
import 'package:glitch/features/home/presentation/country_server_list.dart';
import 'package:glitch/features/home/presentation/tablet/tablet_home.dart';
import 'package:glitch/features/home/presentation/tablet/tablet_shelf.dart';

import '../../../support/pump_screen.dart';
import '../../../support/tablet_harness.dart';
import '../../../support/tv_harness.dart';

void main() {
  setUpAll(() async {
    await loadAppFonts();
    await preloadFlags(const ['nl', 'de', 'fi', 'gb']);
  });

  testWidgets(
    'a theme, a scale or a language rebuilds the shelf and the list',
    (tester) async {
      final key = GlobalKey<_AppearanceState>();
      await pumpHomeOver(
        tester,
        root: betweenTabletBars(tabletShell(page: _Appearance(key: key))),
        mode: ShellMode.tablet,
      );
      await pumpFrames(tester);

      final dark = _shelfMetaColor(tester);
      expect(dark, GlitchColors.of(ThemeVariant.dark).mutedFg);
      expect(_layoutScale(tester), 1);
      expect(find.text('NETHERLANDS'), findsWidgets);

      key.currentState!.apply(variant: ThemeVariant.lightNeutral);
      await tester.pump();
      await pumpFrames(tester);

      final light = GlitchColors.of(ThemeVariant.lightNeutral).mutedFg;
      expect(_shelfMetaColor(tester), light);
      expect(light, isNot(dark));

      key.currentState!.apply(scale: 1.5);
      await tester.pump();
      await pumpFrames(tester);

      expect(_layoutScale(tester), 1.5);
      expect(_shelfMetaColor(tester), light);

      final russian = countryName('nl', const Locale('ru')).toUpperCase();
      key.currentState!.apply(locale: const Locale('ru'));
      await tester.pump();
      await pumpFrames(tester);

      expect(find.text(russian), findsWidgets);
      expect(find.text('NETHERLANDS'), findsNothing);
      expect(_layoutScale(tester), 1.5);
      expect(_shelfMetaColor(tester), light);
    },
  );
}

Color _shelfMetaColor(WidgetTester tester) {
  final text = tester.widget<Text>(
    find.descendant(
      of: find.byType(TabletShelf),
      matching: find.text('All providers'),
    ),
  );
  return text.style!.color!;
}

double _layoutScale(WidgetTester tester) =>
    tester
        .widget<CountryServerList>(find.byType(CountryServerList))
        .layout
        .scale;

class _Appearance extends StatefulWidget {
  const _Appearance({super.key});

  @override
  State<_Appearance> createState() => _AppearanceState();
}

class _AppearanceState extends State<_Appearance> {
  ThemeVariant variant = ThemeVariant.dark;
  double scale = 1;
  Locale? locale;

  void apply({ThemeVariant? variant, double? scale, Locale? locale}) {
    setState(() {
      if (variant != null) this.variant = variant;
      if (scale != null) this.scale = scale;
      if (locale != null) this.locale = locale;
    });
  }

  @override
  Widget build(BuildContext context) {
    final mode = ShellMode.tablet;
    Widget page = TabletHome(onAddConfig: () {}, animate: false);
    final shown = locale;
    if (shown != null) {
      page = Localizations(
        locale: shown,
        delegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        child: page,
      );
    }
    return Theme(
      data: glitchTheme(
        variant,
        scale: mode.scaleFor(scale),
        density: mode.density,
      ),
      child: page,
    );
  }
}
