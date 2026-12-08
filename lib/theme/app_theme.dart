import 'package:flutter/material.dart';

/// Visual identity of ServiGo (colors taken from the logo).
class AppTheme {
  AppTheme._();

  static const Color navy = Color(0xFF0B2A66);
  static const Color orange = Color(0xFFFF8A00);
  static const Color amber = Color(0xFFFFB400);
  static const Color background = Color(0xFFF6F8FC);
  static const Color success = Color(0xFF1E9E5A);
  static const Color danger = Color(0xFFD64545);

  static Color get muted => Colors.blueGrey.shade600;

  // Dark palette: the navy becomes a light blue so text and icons stay readable.
  static const Color _inkDark = Color(0xFF9DB8F5);
  static const Color _backgroundDark = Color(0xFF0F1626);
  static const Color _surfaceDark = Color(0xFF18223A);

  static ThemeData get light => _build(Brightness.light);
  static ThemeData get dark => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final ink = isDark ? _inkDark : navy;
    final bg = isDark ? _backgroundDark : background;
    final surface = isDark ? _surfaceDark : Colors.white;
    final cardBorder = isDark
        ? const Color(0xFF2A3654)
        : const Color(0xFFE3E9F4);
    final scheme = ColorScheme.fromSeed(
      seedColor: navy,
      primary: ink,
      secondary: orange,
      surface: isDark ? surface : null,
      brightness: brightness,
    );
    OutlineInputBorder border(Color color, double width) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: color, width: width),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: bg,
      textTheme: TextTheme(
        headlineMedium: TextStyle(fontWeight: FontWeight.w800, color: ink),
        titleMedium: TextStyle(fontWeight: FontWeight.w700, color: ink),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: bg,
        foregroundColor: ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w800,
          color: ink,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: orange,
          foregroundColor: Colors.white,
          disabledBackgroundColor: orange.withValues(alpha: 0.6),
          disabledForegroundColor: Colors.white,
          minimumSize: const Size.fromHeight(54),
          textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: cardBorder),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: border(Colors.transparent, 0),
        enabledBorder: border(Colors.blueGrey.shade100, 1),
        focusedBorder: border(orange, 2),
        errorBorder: border(danger, 1),
        focusedErrorBorder: border(danger, 2),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surface,
        indicatorColor: orange.withValues(alpha: 0.18),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            fontSize: 12,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w800
                : FontWeight.w500,
            color: states.contains(WidgetState.selected)
                ? ink
                : Colors.blueGrey,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? orange
                : Colors.blueGrey,
          ),
        ),
      ),
    );
  }
}

extension AppColors on BuildContext {
  /// The navy of the logo; a light blue in the dark theme (text, icons).
  Color get navy => Theme.of(this).colorScheme.primary;

  /// Background of cards and tiles: white in light, dark blue in dark.
  Color get card => Theme.of(this).cardTheme.color ?? Colors.white;
}
