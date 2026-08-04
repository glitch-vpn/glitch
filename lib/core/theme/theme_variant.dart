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
