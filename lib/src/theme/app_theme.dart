import 'package:flutter/material.dart';

class AppPalette {
  static const Color primary = Color(0xFF1F7A5A);
  static const Color primaryDark = Color(0xFF14553F);
  static const Color primarySoft = Color(0xFFEFF7F3);
  static const Color accentLime = Color(0xFFE3F7EC);

  static const Color secondary = Color(0xFF8A909B);
  static const Color neutral900 = Color(0xFF1A1A1A);
  static const Color neutral700 = Color(0xFF424B57);
  static const Color neutral500 = Color(0xFF7C8797);
  static const Color neutral300 = Color(0xFFDCE3EC);

  static const Color background = Color(0xFFF5F7F6);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceMuted = Color(0xFFF8FAFC);

  static const Color accentOrange = Color(0xFFFF8A3D);
  static const Color infoBlue = Color(0xFF3B82F6);
  static const Color criticalRed = Color(0xFFFF4D4F);
  static const Color success = Color(0xFF22C55E);
  static const Color whatsapp = Color(0xFF22C55E);

  static const Color healthy = success;
  static const Color lowStock = accentOrange;
  static const Color expiring = Color(0xFFF97316);
  static const Color critical = criticalRed;
  static const Color info = infoBlue;
}

class AppShadows {
  static const List<BoxShadow> soft = <BoxShadow>[
    BoxShadow(color: Color(0x120E121A), blurRadius: 20, offset: Offset(0, 8)),
    BoxShadow(color: Color(0x050E121A), blurRadius: 4, offset: Offset(0, 1)),
  ];

  static const List<BoxShadow> glow = <BoxShadow>[
    BoxShadow(color: Color(0x0D0E121A), blurRadius: 24, offset: Offset(0, 10)),
  ];
}

class AppGradients {
  static const LinearGradient page = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: <Color>[Color(0xFFF9FCFA), AppPalette.background],
  );

  static const LinearGradient hero = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: <Color>[Color(0xFF1F7A5A), Color(0xFF14553F)],
  );

  static const LinearGradient muted = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: <Color>[Color(0xFFFFFFFF), Color(0xFFF6F8FC)],
  );
}

class AppSpacing {
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double section = 24;
}

class AppTheme {
  static ThemeData get lightTheme {
    final ColorScheme colorScheme = ColorScheme.fromSeed(
      seedColor: AppPalette.primary,
      brightness: Brightness.light,
      primary: AppPalette.primary,
      secondary: AppPalette.accentLime,
      error: AppPalette.criticalRed,
      surface: AppPalette.surface,
    );

    const String bodyFamily = '.SF Pro Text';
    const String displayFamily = '.SF Pro Display';
    const List<String> bodyFallback = <String>[
      '.SF Pro Text',
      '.SF Pro Display',
      '-apple-system',
      'Avenir Next',
      'Inter',
      'Roboto',
      'Arial',
      'sans-serif',
    ];
    const List<String> displayFallback = <String>[
      '.SF Pro Display',
      '.SF Pro Text',
      'Avenir Next',
      '-apple-system',
      'Inter',
      'Roboto',
      'Arial',
      'sans-serif',
    ];

    TextStyle bodyStyle({
      required double size,
      FontWeight weight = FontWeight.w400,
      Color color = AppPalette.neutral900,
      double? height,
      double letterSpacing = 0,
    }) {
      return TextStyle(
        fontFamily: bodyFamily,
        fontFamilyFallback: bodyFallback,
        fontSize: size,
        fontWeight: weight,
        color: color,
        height: height,
        letterSpacing: letterSpacing,
      );
    }

    TextStyle displayStyle({
      required double size,
      FontWeight weight = FontWeight.w700,
      Color color = AppPalette.neutral900,
      double? height,
      double letterSpacing = -0.4,
    }) {
      return TextStyle(
        fontFamily: displayFamily,
        fontFamilyFallback: displayFallback,
        fontSize: size,
        fontWeight: weight,
        color: color,
        height: height,
        letterSpacing: letterSpacing,
      );
    }

    final TextTheme textTheme = ThemeData.light().textTheme.copyWith(
      displaySmall: displayStyle(
        size: 32,
        weight: FontWeight.w800,
        color: AppPalette.neutral900,
        height: 1.02,
        letterSpacing: -0.9,
      ),
      headlineMedium: displayStyle(
        size: 26,
        weight: FontWeight.w700,
        color: AppPalette.neutral900,
        height: 1.1,
        letterSpacing: -0.6,
      ),
      titleLarge: displayStyle(
        size: 22.2,
        weight: FontWeight.w800,
        color: AppPalette.neutral900,
        height: 1.1,
        letterSpacing: -0.42,
      ),
      titleMedium: bodyStyle(
        size: 17.4,
        weight: FontWeight.w700,
        color: AppPalette.neutral900,
        height: 1.22,
        letterSpacing: -0.12,
      ),
      titleSmall: bodyStyle(
        size: 15.4,
        weight: FontWeight.w700,
        color: AppPalette.neutral900,
        height: 1.22,
        letterSpacing: -0.05,
      ),
      bodyLarge: bodyStyle(
        size: 14.8,
        weight: FontWeight.w600,
        color: AppPalette.neutral700,
        height: 1.4,
        letterSpacing: 0.05,
      ),
      bodyMedium: bodyStyle(
        size: 13.8,
        weight: FontWeight.w600,
        color: AppPalette.neutral700,
        height: 1.38,
        letterSpacing: 0.02,
      ),
      bodySmall: bodyStyle(
        size: 12.4,
        weight: FontWeight.w600,
        color: AppPalette.neutral500,
        height: 1.35,
        letterSpacing: 0.05,
      ),
      labelLarge: bodyStyle(
        size: 14.4,
        weight: FontWeight.w800,
        letterSpacing: 0.1,
      ),
      labelMedium: bodyStyle(
        size: 12.6,
        weight: FontWeight.w800,
        letterSpacing: 0.12,
      ),
      labelSmall: bodyStyle(
        size: 11.4,
        weight: FontWeight.w800,
        letterSpacing: 0.14,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      textTheme: textTheme,
      fontFamily: bodyFamily,
      scaffoldBackgroundColor: AppPalette.background,
      appBarTheme: AppBarTheme(
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: AppPalette.neutral900,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: AppPalette.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white,
        indicatorColor: AppPalette.primary.withValues(alpha: 0.15),
        labelTextStyle: WidgetStateProperty.all(
          textTheme.labelSmall?.copyWith(
            fontWeight: FontWeight.w700,
            color: AppPalette.neutral700,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith<IconThemeData>(
          (Set<WidgetState> states) {
          final bool selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? AppPalette.primary : AppPalette.neutral500,
          );
        }),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppPalette.surfaceMuted,
        hintStyle: textTheme.bodyMedium?.copyWith(color: AppPalette.neutral500),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 15,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppPalette.neutral300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppPalette.neutral300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppPalette.primary, width: 1.2),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppPalette.primary,
          foregroundColor: Colors.white,
          minimumSize: const Size(0, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: textTheme.labelLarge,
          elevation: 0,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppPalette.neutral700,
          backgroundColor: Colors.white,
          minimumSize: const Size(0, 48),
          side: const BorderSide(color: AppPalette.neutral300),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: textTheme.labelLarge,
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: AppPalette.primaryDark,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppPalette.surfaceMuted,
        selectedColor: AppPalette.accentLime.withValues(alpha: 0.48),
        side: const BorderSide(color: AppPalette.neutral300),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        labelStyle: textTheme.labelMedium,
      ),
      dividerTheme: const DividerThemeData(color: Color(0xFFE7EBF2), space: 1),
    );
  }
}
