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
import '../../../../core/ui/tv_more_below.dart';
import '../../../../core/ui/tv_screen.dart';
import '../../../../core/ui/tv_settings_rows.dart';
import '../../../../data/data_providers.dart';
import '../../../../data/vpn/engine_support.dart';
import '../../../../i18n/translations.g.dart';
import '../settings_controls.dart';

/// K35's choice of one setting's value, a screen of its own under Settings: the
/// values as F18 items, the current one marked and holding the D-pad on arrival.
/// OK applies the value and returns to the row; Back returns with nothing
/// changed. A list longer than the column runs under its foot into a fade.
class TvChoiceListScreen<T> extends StatefulWidget {
  const TvChoiceListScreen({
    required this.title,
    required this.options,
    required this.current,
    required this.onChoose,
    super.key,
  });

  final String title;
  final List<({T value, String label})> options;
  final T current;

  /// Called after the screen has closed, with a value other than [current].
  final Future<void> Function(T value) onChoose;

  @override
  State<TvChoiceListScreen<T>> createState() => _TvChoiceListScreenState<T>();
}

class _TvChoiceListScreenState<T> extends State<TvChoiceListScreen<T>> {
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final scale = tokens.metrics.scale;
    final room = TvLayout.focusRoom * scale;
    final fade = TvLayout.moreBelowFade * scale;

    return TvScreen(
      backLabel: context.t.navigation.settings,
      title: widget.title,
      child: TvFocusRoom(
        // The fade stands at the foot of the room's box, as the design's does.
        child: Stack(
          children: [
            SingleChildScrollView(
              controller: _scroll,
              padding: EdgeInsets.all(room).copyWith(bottom: room + fade),
              child: GlitchSettingsGroup.unclipped(
                children: [
                  Padding(
                    padding: EdgeInsets.all(tokens.metrics.spacing2xs),
                    child: Column(
                      spacing: tokens.metrics.spacing2xs,
                      children: [
                        for (final option in widget.options)
                          _ChoiceItem(
                            label: option.label,
                            checked: option.value == widget.current,
                            clearBelow: fade + room,
                            onSelect: () async {
                              Navigator.of(context).pop();
                              if (option.value == widget.current) return;
                              await widget.onChoose(option.value);
                            },
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            TvMoreBelow(scroll: _scroll),
          ],
        ),
      ),
    );
  }
}

class _ChoiceItem extends StatelessWidget {
  const _ChoiceItem({
    required this.label,
    required this.checked,
    required this.clearBelow,
    required this.onSelect,
  });

  final String label;
  final bool checked;

  /// The fade and the ring's room under the last item, kept clear once an item
  /// is reached.
  final double clearBelow;
  final VoidCallback onSelect;

  @override
  Widget build(BuildContext context) => TvFocusBox(
    label: label,
    radius: context.tokens.metrics.roundControl,
    autofocus: checked,
    clearBelow: clearBelow,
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

/// The six languages by their own names; the language in force is the one the
/// app is drawn in.
class TvLanguageScreen extends ConsumerWidget {
  const TvLanguageScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final report = repositoryFailureReporter(context);
    final repository = ref.read(settingsRepositoryProvider);

    return TvChoiceListScreen<AppLocale>(
      title: context.t.settings.language.title,
      options: [
        for (final locale in localeOrder)
          (value: locale, label: endonym(context.t, locale)),
      ],
      current: TranslationProvider.of(context).locale,
      onChoose:
          (locale) async =>
              report(await repository.setLocaleCode(locale.languageCode)),
    );
  }
}

/// TV66: «From the server», then the names the engine setting offers.
class TvTlsFingerprintScreen extends ConsumerWidget {
  const TvTlsFingerprintScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final preferences = ref.watch(preferencesProvider).value;
    final report = repositoryFailureReporter(context);
    final repository = ref.read(settingsRepositoryProvider);
    final mode = preferences?.engineMode ?? EngineMode.auto;

    return TvChoiceListScreen<String?>(
      title: context.t.settings.tlsFingerprint.title,
      options: tlsFingerprintOptions(mode, context.t),
      current: tlsFingerprintInForce(mode, preferences?.tlsFingerprint),
      onChoose:
          (name) async => report(await repository.setTlsFingerprint(name)),
    );
  }
}
