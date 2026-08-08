// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

enum AppThemeMode { dark, light }

enum LightPalette { neutral, rose, cyan }

enum ThemeVariant {
  dark,
  lightNeutral,
  lightRose,
  lightCyan;

  static ThemeVariant of(AppThemeMode mode, LightPalette palette) =>
      switch (mode) {
        AppThemeMode.dark => ThemeVariant.dark,
        AppThemeMode.light => switch (palette) {
          LightPalette.neutral => ThemeVariant.lightNeutral,
          LightPalette.rose => ThemeVariant.lightRose,
          LightPalette.cyan => ThemeVariant.lightCyan,
        },
      };

  bool get isDark => this == ThemeVariant.dark;
}
