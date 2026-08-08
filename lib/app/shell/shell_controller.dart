// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../core/result.dart';
import '../../core/theme/theme_variant.dart';
import '../../data/data_providers.dart';
import '../../data/repositories/repository_failure.dart';
import 'shell_destination.dart';

part 'shell_controller.g.dart';

class ShellState {
  const ShellState({
    this.destination = ShellDestination.home,
    this.railExpanded = false,
  });

  final ShellDestination destination;
  final bool railExpanded;

  ShellState copyWith({ShellDestination? destination, bool? railExpanded}) =>
      ShellState(
        destination: destination ?? this.destination,
        railExpanded: railExpanded ?? this.railExpanded,
      );
}

@riverpod
class ShellController extends _$ShellController {
  @override
  ShellState build() => const ShellState();

  void select(ShellDestination destination) =>
      state = state.copyWith(destination: destination);

  void toggleRail() =>
      state = state.copyWith(railExpanded: !state.railExpanded);

  /// The sidebar toggle flips between dark and whichever light palette the user
  /// picked in settings, rather than cycling all four.
  ///
  /// `preferencesProvider` has not loaded on the first frame, where its
  /// `themeMode` reads as dark whatever the user picked; the rendered variant
  /// carries the same fallback the screen is showing.
  /// The rendered theme follows the stored row, so a write the store refuses
  /// leaves the toggle looking dead unless its failure is reported.
  Future<Result<void, RepositoryFailure>> toggleTheme() {
    final settings = ref.read(settingsRepositoryProvider);
    final next =
        ref.read(themeVariantProvider).isDark
            ? AppThemeMode.light
            : AppThemeMode.dark;
    return settings.setThemeMode(next);
  }
}
