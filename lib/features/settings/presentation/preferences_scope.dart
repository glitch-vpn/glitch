// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/glitch_loader.dart';
import '../../../core/ui/store_failure_card.dart';
import '../../../data/data_providers.dart';
import '../../../data/repositories/settings_repository.dart';

/// What every Settings screen stands on: [builder] draws the stored
/// preferences once they are read, and the store's failure or the wait for the
/// first value is drawn here, the same on every shell.
class PreferencesScope extends ConsumerWidget {
  const PreferencesScope({required this.builder, super.key});

  final Widget Function(AppPreferences preferences) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final body = switch (ref.watch(preferencesProvider)) {
      // A stream that fails before its first value leaves the provider loading
      // with the error attached, which reads here as the error case.
      AsyncValue(:final error?) => Padding(
        padding: EdgeInsets.all(context.tokens.metrics.spacingMd),
        child: StoreFailureCard(error: error),
      ),
      AsyncValue(:final value?) => builder(value),
      _ => const Center(child: GlitchLoader()),
    };

    return Material(type: MaterialType.transparency, child: body);
  }
}
