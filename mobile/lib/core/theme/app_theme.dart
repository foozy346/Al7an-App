import 'package:material_ui/material_ui.dart';

class AppPalette {
  const AppPalette._();

  static const navy = Color(0xFF002665);
  static const navyDeep = Color(0xFF001A4D);
  static const navyBright = Color(0xFF0B3D91);
  static const gold = Color(0xFFC9A24A);
  static const cream = Color(0xFFFDF6EC);
  static const sand = Color(0xFFF3E2CE);
  static const ink = Color(0xFF13233F);
  static const night = Color(0xFF07111F);
  static const nightCard = Color(0xFF102544);
  static const success = Color(0xFF2E7D5B);
}

class AppTheme {
  const AppTheme._();

  static ThemeData get light {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: AppPalette.navy,
          brightness: Brightness.light,
        ).copyWith(
          primary: AppPalette.navy,
          onPrimary: Colors.white,
          secondary: AppPalette.gold,
          onSecondary: AppPalette.navyDeep,
          surface: AppPalette.cream,
          onSurface: AppPalette.ink,
          surfaceContainerHighest: AppPalette.sand,
          outlineVariant: const Color(0xFFE3D4C0),
          error: const Color(0xFFB3261E),
        );

    return _build(scheme, AppPalette.cream);
  }

  static ThemeData get dark {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: AppPalette.navy,
          brightness: Brightness.dark,
        ).copyWith(
          primary: const Color(0xFF8FB6EA),
          onPrimary: AppPalette.navyDeep,
          secondary: AppPalette.gold,
          onSecondary: AppPalette.navyDeep,
          surface: AppPalette.night,
          onSurface: const Color(0xFFF6EEDF),
          surfaceContainerHighest: AppPalette.nightCard,
          outlineVariant: const Color(0xFF263C5C),
          error: const Color(0xFFFFB4AB),
        );

    return _build(scheme, AppPalette.night);
  }

  static ThemeData _build(ColorScheme scheme, Color scaffoldBackground) {
    final isDark = scheme.brightness == Brightness.dark;
    final fieldFill = isDark ? AppPalette.nightCard : Colors.white;
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scaffoldBackground,
      fontFamily: 'Tajawal',
    );

    return base.copyWith(
      textTheme: base.textTheme.apply(
        fontFamily: 'Tajawal',
        bodyColor: scheme.onSurface,
        displayColor: scheme.onSurface,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontFamily: 'Tajawal',
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: scheme.onSurface,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: fieldFill,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 16,
        ),
        labelStyle: TextStyle(color: scheme.onSurfaceVariant),
        hintStyle: TextStyle(color: scheme.onSurfaceVariant),
        prefixIconColor: scheme.onSurfaceVariant,
        suffixIconColor: scheme.onSurfaceVariant,
        border: _inputBorder(scheme.outlineVariant),
        enabledBorder: _inputBorder(scheme.outlineVariant),
        focusedBorder: _inputBorder(scheme.primary, width: 1.6),
        errorBorder: _inputBorder(scheme.error),
        focusedErrorBorder: _inputBorder(scheme.error, width: 1.6),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: isDark ? scheme.primary : AppPalette.navy,
          foregroundColor: isDark ? AppPalette.navyDeep : Colors.white,
          minimumSize: const Size.fromHeight(54),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(
            fontFamily: 'Tajawal',
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: scheme.primary,
          textStyle: const TextStyle(
            fontFamily: 'Tajawal',
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 76,
        elevation: 0,
        backgroundColor: isDark ? AppPalette.nightCard : AppPalette.navy,
        indicatorColor: AppPalette.gold.withValues(alpha: 0.22),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontFamily: 'Tajawal',
            fontSize: 11,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? Colors.white : Colors.white70,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 24,
            color: selected ? AppPalette.gold : Colors.white70,
          );
        }),
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant.withValues(alpha: 0.6),
        thickness: 1,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: isDark ? AppPalette.navyDeep : Colors.white,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: scheme.onSurface,
        contentTextStyle: TextStyle(
          fontFamily: 'Tajawal',
          color: scheme.surface,
        ),
      ),
    );
  }

  static OutlineInputBorder _inputBorder(Color color, {double width = 1}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: color, width: width),
    );
  }
}
