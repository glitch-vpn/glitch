import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme/glitch_theme.dart';
import '../data/data_providers.dart';
import '../i18n/translations.g.dart';
import 'home_shell.dart';

class GlitchApp extends ConsumerWidget {
  const GlitchApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      title: 'Glitch',
      theme: glitchTheme(
        ref.watch(themeVariantProvider),
        scale: ref.watch(interfaceScaleProvider),
      ),
      locale: TranslationProvider.of(context).flutterLocale,
      supportedLocales: AppLocaleUtils.supportedLocales,
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: const HomeShell(),
    );
  }
}
