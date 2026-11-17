// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/layout/tv_layout.dart';
import '../../../../core/theme/glitch_tokens.dart';
import '../../../../core/ui/failure_reporter.dart';
import '../../../../core/ui/glitch_choice_item.dart';
import '../../../../core/ui/glitch_settings_group.dart';
import '../../../../core/ui/tv_focus.dart';
import '../../../../core/ui/tv_screen.dart';
import '../../../../core/ui/tv_settings_rows.dart';
import '../../../../data/data_providers.dart';
import '../../../../i18n/translations.g.dart';
import '../settings_controls.dart';

/// K35's language choice, a screen of its own under Settings: the six names as
/// F18 items, the current one marked and holding the D-pad on arrival. OK
/// applies the language and returns to the row; Back returns with nothing
/// changed.
class TvLanguageScreen extends ConsumerWidget {
  const TvLanguageScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final scale = tokens.metrics.scale;
    final current = TranslationProvider.of(context).locale;
    final report = repositoryFailureReporter(context);
    final repository = ref.read(settingsRepositoryProvider);

    return TvScreen(
      backLabel: context.t.navigation.settings,
      title: context.t.settings.language.title,
      child: TvFocusRoom(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(TvLayout.focusRoom * scale),
          child: GlitchSettingsGroup(
            unclipped: true,
            children: [
              Padding(
                padding: EdgeInsets.all(tokens.metrics.spacing2xs),
                child: Column(
                  spacing: tokens.metrics.spacing2xs,
                  children: [
                    for (final locale in localeOrder)
                      _LanguageItem(
                        label: endonym(context.t, locale),
                        checked: locale == current,
                        onSelect: () async {
                          Navigator.of(context).pop();
                          if (locale == current) return;
                          report(
                            await repository.setLocaleCode(locale.languageCode),
                          );
                        },
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LanguageItem extends StatelessWidget {
  const _LanguageItem({
    required this.label,
    required this.checked,
    required this.onSelect,
  });

  final String label;
  final bool checked;
  final VoidCallback onSelect;

  @override
  Widget build(BuildContext context) => TvFocusBox(
    label: label,
    radius: context.tokens.metrics.roundControl,
    autofocus: checked,
    onSelect: onSelect,
    builder:
        (context, focused) => GlitchChoiceItem(
          label: label,
          checked: checked,
          lifted: focused,
          onTap: onSelect,
        ),
  );
}
