import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/desktop_window.dart';
import 'app/glitch_app.dart';
import 'core/l10n/plural_resolvers.dart';
import 'i18n/translations.g.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await applyPluralResolvers();
  await LocaleSettings.useDeviceLocale();
  await showDesktopWindow();

  runApp(ProviderScope(child: TranslationProvider(child: const GlitchApp())));
}
