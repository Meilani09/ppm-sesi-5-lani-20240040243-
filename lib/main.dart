import 'package:flutter/material.dart';

import 'screens/home_events_screen.dart';

void main() {
  runApp(const NusaEventApp());
}

/// Palet "Electric Festival": indigo elektrik, kuning-oranye matahari, dan
/// cyan segar di atas latar lavender lembut (terang) atau navy-violet (gelap).
class AppColors {
  AppColors._();

  // Light
  static const Color mist = Color(0xFFF4F2FF); // latar
  static const Color indigo = Color(0xFF4F3FE8); // primary
  static const Color sun = Color(0xFFFF9F1C); // secondary
  static const Color cyan = Color(0xFF0E7490); // tertiary
  static const Color ink = Color(0xFF1B1740); // teks
  static const Color lavenderLine = Color(0xFFDAD5F7);
  static const Color headerStartLight = Color(0xFF5B47F0);
  static const Color headerEndLight = Color(0xFF0891B2);

  // Dark
  static const Color night = Color(0xFF0E0B24);
  static const Color nightSurface = Color(0xFF1A1540);
  static const Color periwinkle = Color(0xFFA89BFF);
  static const Color gold = Color(0xFFFFC247);
  static const Color mint = Color(0xFF4FE0D0);
  static const Color frost = Color(0xFFF1EEFF);
  static const Color nightLine = Color(0xFF3A3170);
  static const Color headerStartDark = Color(0xFF3B2FB8);
  static const Color headerEndDark = Color(0xFF0B6B84);
}

class AppTheme {
  AppTheme._();

  // primaryContainer & tertiaryContainer dipakai sebagai warna gradient header
  // (selalu cukup gelap untuk teks putih di mode terang maupun gelap).
  static const ColorScheme _lightScheme = ColorScheme(
    brightness: Brightness.light,
    primary: AppColors.indigo,
    onPrimary: Colors.white,
    primaryContainer: AppColors.headerStartLight,
    onPrimaryContainer: Colors.white,
    secondary: AppColors.sun,
    onSecondary: Color(0xFF2A1A00),
    tertiary: AppColors.cyan,
    onTertiary: Colors.white,
    tertiaryContainer: AppColors.headerEndLight,
    onTertiaryContainer: Colors.white,
    error: Color(0xFFD92D20),
    onError: Colors.white,
    surface: Colors.white,
    onSurface: AppColors.ink,
    outline: AppColors.lavenderLine,
  );

  static const ColorScheme _darkScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: AppColors.periwinkle,
    onPrimary: Color(0xFF1A1245),
    primaryContainer: AppColors.headerStartDark,
    onPrimaryContainer: Colors.white,
    secondary: AppColors.gold,
    onSecondary: Color(0xFF2A1A00),
    tertiary: AppColors.mint,
    onTertiary: Color(0xFF062B28),
    tertiaryContainer: AppColors.headerEndDark,
    onTertiaryContainer: Colors.white,
    error: Color(0xFFFF7A8A),
    onError: AppColors.night,
    surface: AppColors.nightSurface,
    onSurface: AppColors.frost,
    outline: AppColors.nightLine,
  );

  static ThemeData get light => _build(_lightScheme, AppColors.mist);
  static ThemeData get dark => _build(_darkScheme, AppColors.night);

  static ThemeData _build(ColorScheme scheme, Color scaffold) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: scheme.outline),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scaffold,
      cardTheme: CardThemeData(
        color: scheme.surface,
        elevation: 2,
        shadowColor: scheme.primary.withAlpha(70),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: scheme.outline),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surface,
        border: border,
        enabledBorder: border,
        focusedBorder: border.copyWith(
          borderSide: BorderSide(color: scheme.primary, width: 2),
        ),
        errorBorder: border.copyWith(
          borderSide: BorderSide(color: scheme.error),
        ),
        focusedErrorBorder: border.copyWith(
          borderSide: BorderSide(color: scheme.error, width: 2),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: scheme.primary.withAlpha(120)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        side: BorderSide(color: scheme.outline),
        selectedColor: scheme.primary,
        secondarySelectedColor: scheme.primary,
        checkmarkColor: scheme.onPrimary,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: scheme.tertiary,
        contentTextStyle: TextStyle(
          color: scheme.onTertiary,
          fontWeight: FontWeight.w600,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
      badgeTheme: BadgeThemeData(
        backgroundColor: scheme.secondary,
        textColor: scheme.onSecondary,
      ),
      dividerTheme: DividerThemeData(color: scheme.outline),
    );
  }
}

class NusaEventApp extends StatelessWidget {
  const NusaEventApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NusaEvent Hub',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      home: const HomeEventsScreen(),
    );
  }
}
