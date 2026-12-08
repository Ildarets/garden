import 'package:material_ui/material_ui.dart';

abstract final class AppColors {
  static const Color leaf = Color(0xFF2E7D32);
  static const Color earth = Color(0xFF795548);
  static const Color sun = Color(0xFFFFC107);
  static const Color canvas = Color(0xFFF7F8F4);
  static const Color frost = Color(0xFF267A9A);
}

abstract final class AppTheme {
  static ThemeData light() {
    final ColorScheme base = ColorScheme.fromSeed(
      seedColor: AppColors.leaf,
      brightness: Brightness.light,
    );
    final ColorScheme colors = base.copyWith(
      primary: AppColors.leaf,
      secondary: AppColors.earth,
      tertiary: AppColors.sun,
      surface: const Color(0xFFFFFFFF),
      surfaceContainerLowest: AppColors.canvas,
      outlineVariant: const Color(0xFFD8DED2),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colors,
      scaffoldBackgroundColor: AppColors.canvas,
      visualDensity: VisualDensity.standard,
      textTheme: const TextTheme(
        headlineSmall: TextStyle(fontSize: 26, fontWeight: FontWeight.w700),
        titleLarge: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
        titleMedium: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        bodyLarge: TextStyle(fontSize: 17, height: 1.4),
        bodyMedium: TextStyle(fontSize: 16, height: 1.4),
        labelLarge: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
      ),
      checkboxTheme: CheckboxThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.surfaceContainerLowest,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: colors.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: colors.outlineVariant),
        ),
      ),
    );
  }
}
