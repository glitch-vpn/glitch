// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/glitch_tokens.dart';
import '../../../../core/ui/glitch_loader.dart';
import '../../../../core/ui/store_failure_card.dart';
import '../../../../data/data_providers.dart';
import 'tv_settings_main.dart';

/// Settings on the television (K35): the section's rows, in the body slot
/// beside the lead column's sections.
class TvSettingsScreen extends ConsumerWidget {
  const TvSettingsScreen({this.onCollectDiagnostics, super.key});

  /// Opens the diagnostics wizard; without it About has no Support row.
  final VoidCallback? onCollectDiagnostics;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final preferences = ref.watch(preferencesProvider);

    final body = switch (preferences) {
      AsyncValue(:final error?) => Padding(
        padding: EdgeInsets.all(context.tokens.metrics.spacingMd),
        child: StoreFailureCard(error: error),
      ),
      AsyncValue(:final value?) => TvSettingsMain(
        preferences: value,
        onCollectDiagnostics: onCollectDiagnostics,
      ),
      _ => const Center(child: GlitchLoader()),
    };

    return Material(type: MaterialType.transparency, child: body);
  }
}
