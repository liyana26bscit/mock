import 'package:material_ui/material_ui.dart';

abstract final class AppTheme {
  static const navy = Color(0xFF173B63);
  static const blue = Color(0xFF2F6FAE);
  static const lightBlue = Color(0xFFE2EEF9);
  static const softGray = Color(0xFFF3F6F9);
  static const mutedText = Color(0xFF526579);
  static const outline = Color(0xFFD2DCE6);

  static ThemeData get light => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: navy,
          brightness: Brightness.light,
        ).copyWith(
          primary: navy,
          onPrimary: Colors.white,
          secondary: blue,
          onSecondary: Colors.white,
          tertiary: blue,
          onTertiary: Colors.white,
          primaryContainer: lightBlue,
          onPrimaryContainer: navy,
          secondaryContainer: const Color(0xFFDCEAF7),
          onSecondaryContainer: navy,
          surface: Colors.white,
          onSurface: navy,
          surfaceContainerHighest: softGray,
          onSurfaceVariant: mutedText,
          outline: outline,
        ),
        scaffoldBackgroundColor: softGray,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: navy,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          centerTitle: false,
        ),
        cardTheme: const CardThemeData(
          color: Colors.white,
          elevation: 0,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(14)),
            side: BorderSide(color: outline),
          ),
        ),
        navigationDrawerTheme: const NavigationDrawerThemeData(
          backgroundColor: Colors.white,
          indicatorColor: lightBlue,
          surfaceTintColor: Colors.transparent,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: softGray,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: outline),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: outline),
          ),
        ),
        dividerColor: outline,
      );

  static ThemeData get dark => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: blue,
          brightness: Brightness.dark,
        ).copyWith(
          primary: const Color(0xFF9FC3E8),
          onPrimary: const Color(0xFF0D2742),
          secondary: const Color(0xFF83B5E5),
          onSecondary: const Color(0xFF102B46),
          tertiary: const Color(0xFF83B5E5),
          onTertiary: const Color(0xFF102B46),
          primaryContainer: const Color(0xFF234769),
          onPrimaryContainer: const Color(0xFFE3F0FC),
          secondaryContainer: const Color(0xFF294766),
          onSecondaryContainer: const Color(0xFFE3F0FC),
          surface: const Color(0xFF14283B),
          onSurface: const Color(0xFFE8EFF6),
          surfaceContainerHighest: const Color(0xFF20364A),
          onSurfaceVariant: const Color(0xFFB7C7D7),
          outline: const Color(0xFF52677C),
        ),
        scaffoldBackgroundColor: const Color(0xFF0D1D2D),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF14283B),
          foregroundColor: Color(0xFFE8EFF6),
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          centerTitle: false,
        ),
        cardTheme: const CardThemeData(
          color: Color(0xFF14283B),
          elevation: 0,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(14)),
            side: BorderSide(color: Color(0xFF344B61)),
          ),
        ),
        navigationDrawerTheme: const NavigationDrawerThemeData(
          backgroundColor: Color(0xFF14283B),
          indicatorColor: Color(0xFF294766),
          surfaceTintColor: Colors.transparent,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFF20364A),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Color(0xFF52677C)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Color(0xFF52677C)),
          ),
        ),
        dividerColor: const Color(0xFF344B61),
      );
}
