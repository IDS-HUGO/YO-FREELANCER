import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Sistema de diseño de YO FREE-LANCER.
/// Optimizado con Verde Vivo Esmeralda-Lima y alto contraste WCAG AAA
/// para lectura perfecta en exteriores bajo luz solar directa.
class AppTheme {
  AppTheme._();

  // ── Verdes vivos de marca y alto contraste solar ──────────────────────────
  static const Color brandGreen        = Color(0xFF16C72E); // Verde vivo principal
  static const Color brandGreenVivid   = Color(0xFF2EE648); // Verde luminoso sobre oscuro (11.5:1)
  static const Color brandGreenLight   = Color(0xFF22E53E); // Tono vivo secundario
  static const Color brandGreenDark    = Color(0xFF087319); // Verde esmeralda intenso para luz solar sobre claro (6.1:1)
  static const Color brandGreenDeep    = Color(0xFF055212); // Tinta verde ultra oscura (9.2:1 sobre blanco)
  static const Color brandGreenAccent  = Color(0xFFD6F9DC); // Contenedor menta vivo
  static const Color brandOrangeAccent = Color(0xFFFF5E2B); // Mandarina viva del isotipo

  // ── Superficies y textos Modo Oscuro (Alto contraste OLED) ────────────────
  static const Color bgDark            = Color(0xFF07120A); // Obsidiana esmeralda profundo
  static const Color surfaceDark       = Color(0xFF0D1B11); // Elevación 1
  static const Color cardDark          = Color(0xFF132619); // Elevación 2
  static const Color cardInnerDark     = Color(0xFF1A3322); // Elevación 3
  static const Color borderDark        = Color(0xFF284D34); // Borde nítido
  static const Color textPrimaryDark   = Color(0xFFFFFFFF); // Blanco puro (19.5:1)
  static const Color textSecondaryDark = Color(0xFFD2E5D6); // Secundario nítido (13.8:1)
  static const Color textHintDark      = Color(0xFF93B09A); // Hint legible al sol (7.2:1)

  // ── Semánticos ────────────────────────────────────────────────────────────
  static const Color alertRed          = Color(0xFFC62828);
  static const Color alertRedLight     = Color(0xFFFF5252);
  static const Color warningOrange     = Color(0xFFFF5E2B);
  static const Color warningOrangeDark = Color(0xFFC23A0E); // Legible sobre blanco (5.7:1)
  static const Color infoBlue          = Color(0xFF0277BD);
  static const Color infoBlueLight     = Color(0xFF40C4FF);

  // ── Superficies y textos Modo Claro (Anti-reflejo solar exterior) ─────────
  static const Color bgLight           = Color(0xFFF4FAF5); // Blanco fresco diurno
  static const Color surfaceLight      = Color(0xFFFFFFFF); // Blanco puro máximo contraste
  static const Color cardLight         = Color(0xFFEAF5EC); // Elevación suave
  static const Color cardInnerLight    = Color(0xFFD9EFE0); // Contenedor interior
  static const Color borderLight       = Color(0xFFB5D2BC); // Borde definido al sol
  static const Color textPrimaryLight  = Color(0xFF07170B); // Tinta casi negra (18.4:1)
  static const Color textSecondaryLight= Color(0xFF233B29); // Secundario profundo (11.6:1)
  static const Color textHintLight     = Color(0xFF43614B); // Subtítulo legible al sol (6.5:1)

  static TextTheme _buildTextTheme(Color primary, Color secondary) {
    final base = GoogleFonts.spaceGroteskTextTheme();
    return base.copyWith(
      displayLarge: base.displayLarge?.copyWith(
        color: primary, fontWeight: FontWeight.w800, letterSpacing: -1.0,
      ),
      displayMedium: base.displayMedium?.copyWith(
        color: primary, fontWeight: FontWeight.w800, letterSpacing: -0.5,
      ),
      displaySmall: base.displaySmall?.copyWith(
        color: primary, fontWeight: FontWeight.w800,
      ),
      headlineLarge: base.headlineLarge?.copyWith(
        color: primary, fontWeight: FontWeight.w800,
      ),
      headlineMedium: base.headlineMedium?.copyWith(
        color: primary, fontWeight: FontWeight.w700,
      ),
      headlineSmall: base.headlineSmall?.copyWith(
        color: primary, fontWeight: FontWeight.w700,
      ),
      titleLarge: base.titleLarge?.copyWith(
        color: primary, fontWeight: FontWeight.w700,
      ),
      titleMedium: base.titleMedium?.copyWith(
        color: primary, fontWeight: FontWeight.w700,
      ),
      titleSmall: base.titleSmall?.copyWith(
        color: primary, fontWeight: FontWeight.w600,
      ),
      bodyLarge: base.bodyLarge?.copyWith(
        color: primary, fontWeight: FontWeight.w500,
      ),
      bodyMedium: base.bodyMedium?.copyWith(
        color: secondary, fontWeight: FontWeight.w500,
      ),
      bodySmall: base.bodySmall?.copyWith(
        color: secondary, fontSize: 12.5, fontWeight: FontWeight.w500,
      ),
      labelLarge: base.labelLarge?.copyWith(
        color: primary, fontWeight: FontWeight.w700, letterSpacing: 0.4,
      ),
      labelMedium: base.labelMedium?.copyWith(
        color: secondary, fontWeight: FontWeight.w600, letterSpacing: 0.6,
      ),
      labelSmall: base.labelSmall?.copyWith(
        color: secondary, fontWeight: FontWeight.w600, letterSpacing: 0.8,
      ),
    );
  }

  static final ColorScheme _darkScheme = ColorScheme.fromSeed(
    seedColor: brandGreen,
    brightness: Brightness.dark,
  ).copyWith(
    primary: brandGreenVivid,
    onPrimary: const Color(0xFF041707),
    primaryContainer: cardInnerDark,
    onPrimaryContainer: brandGreenAccent,
    secondary: brandGreen,
    onSecondary: const Color(0xFF041707),
    secondaryContainer: cardDark,
    onSecondaryContainer: textPrimaryDark,
    tertiary: const Color(0xFFFF7A4D),
    onTertiary: const Color(0xFF1A0700),
    tertiaryContainer: const Color(0xFF4A2010),
    onTertiaryContainer: const Color(0xFFFFDBCF),
    error: alertRedLight,
    onError: Colors.black,
    errorContainer: const Color(0xFF4A1616),
    onErrorContainer: const Color(0xFFFFB4AB),
    surface: surfaceDark,
    onSurface: textPrimaryDark,
    onSurfaceVariant: textSecondaryDark,
    outline: borderDark,
    outlineVariant: textHintDark,
    shadow: Colors.black,
    scrim: Colors.black,
    inverseSurface: textPrimaryDark,
    onInverseSurface: bgDark,
    inversePrimary: brandGreenDark,
    surfaceContainerLowest: bgDark,
    surfaceContainerLow: surfaceDark,
    surfaceContainer: cardDark,
    surfaceContainerHigh: cardInnerDark,
    surfaceContainerHighest: const Color(0xFF23402B),
  );

  // En modo claro, `primary` es brandGreenDark (#087319) para que TODO texto,
  // ícono, precio o etiqueta que use `context.colors.primary` tenga contraste
  // 6.1:1 sobre blanco y jamás se pierda bajo la luz directa del sol.
  static final ColorScheme _lightScheme = ColorScheme.fromSeed(
    seedColor: brandGreen,
    brightness: Brightness.light,
  ).copyWith(
    primary: brandGreenDark,
    onPrimary: Colors.white,
    primaryContainer: brandGreenAccent,
    onPrimaryContainer: brandGreenDeep,
    secondary: brandGreen,
    onSecondary: const Color(0xFF041707),
    secondaryContainer: cardLight,
    onSecondaryContainer: textPrimaryLight,
    tertiary: warningOrangeDark,
    onTertiary: Colors.white,
    tertiaryContainer: const Color(0xFFFFDFD5),
    onTertiaryContainer: const Color(0xFF471200),
    error: alertRed,
    onError: Colors.white,
    errorContainer: const Color(0xFFFFDAD6),
    onErrorContainer: const Color(0xFF410002),
    surface: surfaceLight,
    onSurface: textPrimaryLight,
    onSurfaceVariant: textSecondaryLight,
    outline: borderLight,
    outlineVariant: const Color(0xFFCDE2D2),
    shadow: const Color(0x1F000000),
    scrim: const Color(0x88000000),
    inverseSurface: surfaceDark,
    onInverseSurface: textPrimaryDark,
    inversePrimary: brandGreenVivid,
    surfaceContainerLowest: Colors.white,
    surfaceContainerLow: bgLight,
    surfaceContainer: cardLight,
    surfaceContainerHigh: cardInnerLight,
    surfaceContainerHighest: const Color(0xFFD5EBDC),
  );

  static RoundedRectangleBorder get _buttonShape => RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
      );

  static TextStyle _buttonTextStyle({FontWeight weight = FontWeight.w800}) =>
      GoogleFonts.spaceGrotesk(
        fontSize: 15,
        fontWeight: weight,
        letterSpacing: 0.3,
      );

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: _darkScheme,
      textTheme: _buildTextTheme(textPrimaryDark, textSecondaryDark),
      scaffoldBackgroundColor: bgDark,
      splashFactory: InkSparkle.splashFactory,

      appBarTheme: AppBarTheme(
        backgroundColor: bgDark,
        foregroundColor: textPrimaryDark,
        elevation: 0,
        scrolledUnderElevation: 2,
        surfaceTintColor: Colors.transparent,
        centerTitle: true,
        titleTextStyle: GoogleFonts.spaceGrotesk(
          color: textPrimaryDark,
          fontSize: 17,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.4,
        ),
        iconTheme: const IconThemeData(color: textPrimaryDark),
        actionsIconTheme: const IconThemeData(color: textPrimaryDark),
      ),

      cardTheme: CardThemeData(
        color: cardDark,
        elevation: 1,
        shadowColor: Colors.black.withValues(alpha: 0.35),
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
          side: const BorderSide(color: borderDark, width: 1.0),
        ),
        margin: EdgeInsets.zero,
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: brandGreenLight,
          foregroundColor: const Color(0xFF041707),
          elevation: 0,
          minimumSize: const Size.fromHeight(52),
          shape: _buttonShape,
          textStyle: _buttonTextStyle(),
        ),
      ),

      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: brandGreenLight,
          foregroundColor: const Color(0xFF041707),
          minimumSize: const Size.fromHeight(52),
          shape: _buttonShape,
          textStyle: _buttonTextStyle(),
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: brandGreenVivid,
          side: const BorderSide(color: brandGreenVivid, width: 1.8),
          minimumSize: const Size.fromHeight(52),
          shape: _buttonShape,
          textStyle: _buttonTextStyle(weight: FontWeight.w700),
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: brandGreenVivid,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          textStyle: GoogleFonts.spaceGrotesk(
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),

      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          backgroundColor: cardDark,
          foregroundColor: textPrimaryDark,
          selectedBackgroundColor: brandGreenLight,
          selectedForegroundColor: const Color(0xFF041707),
          side: const BorderSide(color: borderDark, width: 1.0),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          textStyle: GoogleFonts.spaceGrotesk(
            fontSize: 13, fontWeight: FontWeight.w700,
          ),
        ),
      ),

      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: textPrimaryDark,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: cardDark,
        hintStyle: GoogleFonts.spaceGrotesk(
          color: textHintDark,
          fontSize: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          borderSide: const BorderSide(color: borderDark, width: 1.0),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          borderSide: const BorderSide(color: borderDark, width: 1.0),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          borderSide: const BorderSide(color: brandGreenVivid, width: 2.0),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          borderSide: const BorderSide(color: alertRedLight, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          borderSide: const BorderSide(color: alertRedLight, width: 2.0),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16, vertical: 14,
        ),
        prefixIconColor: textSecondaryDark,
        suffixIconColor: textSecondaryDark,
        labelStyle: GoogleFonts.spaceGrotesk(color: textSecondaryDark, fontWeight: FontWeight.w600),
      ),

      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surfaceDark,
        elevation: 4,
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.black.withValues(alpha: 0.4),
        indicatorColor: brandGreenVivid.withValues(alpha: 0.22),
        indicatorShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
        height: 68,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: brandGreenVivid);
          }
          return const IconThemeData(color: textSecondaryDark);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final base = GoogleFonts.spaceGrotesk(fontSize: 11);
          if (states.contains(WidgetState.selected)) {
            return base.copyWith(
              color: brandGreenVivid, fontWeight: FontWeight.w800,
            );
          }
          return base.copyWith(color: textSecondaryDark, fontWeight: FontWeight.w600);
        }),
      ),

      chipTheme: ChipThemeData(
        backgroundColor: cardDark,
        selectedColor: brandGreenLight,
        secondarySelectedColor: brandGreenLight,
        labelStyle: GoogleFonts.spaceGrotesk(
          fontSize: 12.5, fontWeight: FontWeight.w600, color: textPrimaryDark,
        ),
        secondaryLabelStyle: GoogleFonts.spaceGrotesk(
          fontSize: 12.5, fontWeight: FontWeight.w800, color: const Color(0xFF041707),
        ),
        side: const BorderSide(color: borderDark),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
      ),

      dividerTheme: const DividerThemeData(
        color: borderDark,
        thickness: 0.8,
        space: 0,
      ),

      dialogTheme: DialogThemeData(
        backgroundColor: cardDark,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xxl),
        ),
        titleTextStyle: GoogleFonts.spaceGrotesk(
          color: textPrimaryDark, fontSize: 18, fontWeight: FontWeight.w800,
        ),
        contentTextStyle: GoogleFonts.spaceGrotesk(
          color: textSecondaryDark, fontSize: 14,
        ),
      ),

      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: surfaceDark,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadius.xxl),
          ),
        ),
      ),

      snackBarTheme: SnackBarThemeData(
        backgroundColor: cardInnerDark,
        contentTextStyle: GoogleFonts.spaceGrotesk(
          color: textPrimaryDark, fontSize: 14, fontWeight: FontWeight.w600,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        behavior: SnackBarBehavior.floating,
      ),

      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: brandGreenVivid,
      ),

      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return brandGreenVivid;
          return textHintDark;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return brandGreen.withValues(alpha: 0.45);
          }
          return borderDark;
        }),
      ),
    );
  }

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: _lightScheme,
      textTheme: _buildTextTheme(textPrimaryLight, textSecondaryLight),
      scaffoldBackgroundColor: bgLight,
      splashFactory: InkSparkle.splashFactory,

      appBarTheme: AppBarTheme(
        backgroundColor: surfaceLight,
        foregroundColor: textPrimaryLight,
        elevation: 0,
        scrolledUnderElevation: 2,
        surfaceTintColor: Colors.transparent,
        centerTitle: true,
        titleTextStyle: GoogleFonts.spaceGrotesk(
          color: textPrimaryLight,
          fontSize: 17,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.4,
        ),
        iconTheme: const IconThemeData(color: textPrimaryLight),
        actionsIconTheme: const IconThemeData(color: textPrimaryLight),
      ),

      cardTheme: CardThemeData(
        color: surfaceLight,
        elevation: 1.5,
        shadowColor: Colors.black.withValues(alpha: 0.08),
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
          side: const BorderSide(color: borderLight, width: 1.0),
        ),
        margin: EdgeInsets.zero,
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: brandGreenDark,
          foregroundColor: Colors.white,
          elevation: 0,
          minimumSize: const Size.fromHeight(52),
          shape: _buttonShape,
          textStyle: _buttonTextStyle(),
        ),
      ),

      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: brandGreenDark,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(52),
          shape: _buttonShape,
          textStyle: _buttonTextStyle(),
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: brandGreenDeep,
          side: const BorderSide(color: brandGreenDark, width: 1.8),
          minimumSize: const Size.fromHeight(52),
          shape: _buttonShape,
          textStyle: _buttonTextStyle(weight: FontWeight.w700),
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: brandGreenDeep,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          textStyle: GoogleFonts.spaceGrotesk(
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),

      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          backgroundColor: surfaceLight,
          foregroundColor: textPrimaryLight,
          selectedBackgroundColor: brandGreenDark,
          selectedForegroundColor: Colors.white,
          side: const BorderSide(color: borderLight, width: 1.0),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          textStyle: GoogleFonts.spaceGrotesk(
            fontSize: 13, fontWeight: FontWeight.w700,
          ),
        ),
      ),

      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: textPrimaryLight,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceLight,
        hintStyle: GoogleFonts.spaceGrotesk(
          color: textHintLight,
          fontSize: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          borderSide: const BorderSide(color: borderLight, width: 1.2),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          borderSide: const BorderSide(color: borderLight, width: 1.2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          borderSide: const BorderSide(color: brandGreenDark, width: 2.0),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          borderSide: const BorderSide(color: alertRed, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          borderSide: const BorderSide(color: alertRed, width: 2.0),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16, vertical: 14,
        ),
        prefixIconColor: textSecondaryLight,
        suffixIconColor: textSecondaryLight,
        labelStyle: GoogleFonts.spaceGrotesk(color: textSecondaryLight, fontWeight: FontWeight.w600),
      ),

      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surfaceLight,
        elevation: 4,
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.black.withValues(alpha: 0.12),
        indicatorColor: brandGreenAccent,
        indicatorShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
        height: 68,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: brandGreenDeep);
          }
          return const IconThemeData(color: textSecondaryLight);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final base = GoogleFonts.spaceGrotesk(fontSize: 11);
          if (states.contains(WidgetState.selected)) {
            return base.copyWith(
              color: brandGreenDeep, fontWeight: FontWeight.w800,
            );
          }
          return base.copyWith(color: textSecondaryLight, fontWeight: FontWeight.w600);
        }),
      ),

      chipTheme: ChipThemeData(
        backgroundColor: surfaceLight,
        selectedColor: brandGreenDark,
        secondarySelectedColor: brandGreenDark,
        labelStyle: GoogleFonts.spaceGrotesk(
          fontSize: 12.5, fontWeight: FontWeight.w600, color: textPrimaryLight,
        ),
        secondaryLabelStyle: GoogleFonts.spaceGrotesk(
          fontSize: 12.5, fontWeight: FontWeight.w800, color: Colors.white,
        ),
        side: const BorderSide(color: borderLight),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
      ),

      dividerTheme: const DividerThemeData(
        color: borderLight,
        thickness: 0.8,
        space: 0,
      ),

      dialogTheme: DialogThemeData(
        backgroundColor: surfaceLight,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xxl),
        ),
        titleTextStyle: GoogleFonts.spaceGrotesk(
          color: textPrimaryLight, fontSize: 18, fontWeight: FontWeight.w800,
        ),
        contentTextStyle: GoogleFonts.spaceGrotesk(
          color: textSecondaryLight, fontSize: 14,
        ),
      ),

      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: surfaceLight,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadius.xxl),
          ),
        ),
      ),

      snackBarTheme: SnackBarThemeData(
        backgroundColor: textPrimaryLight,
        contentTextStyle: GoogleFonts.spaceGrotesk(
          color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        behavior: SnackBarBehavior.floating,
      ),

      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: brandGreenDark,
      ),

      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return brandGreenDark;
          return textHintLight;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return brandGreen.withValues(alpha: 0.35);
          }
          return cardInnerLight;
        }),
      ),
    );
  }

  // Degradado vivo esmeralda con excelente contraste para encabezados y tarjetas hero
  static const LinearGradient greenGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF14B82A), Color(0xFF076B17)],
  );

  // Degradado vibrante eléctrico para Splash / Welcome
  static const LinearGradient vividHeroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF22E53E), Color(0xFF0DAB24)],
  );

  static const LinearGradient darkGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [bgDark, surfaceDark],
  );

  static LinearGradient cardGradient(bool isDark) => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: isDark
            ? [cardDark, cardInnerDark.withValues(alpha: 0.85)]
            : [surfaceLight, cardLight.withValues(alpha: 0.9)],
      );
}

/// Extensiones de contexto para acceso rápido al tema y colores de alto contraste solar.
extension ThemeExtension on BuildContext {
  ThemeData get theme => Theme.of(this);
  ColorScheme get colors => Theme.of(this).colorScheme;
  TextTheme get textTheme => Theme.of(this).textTheme;
  bool get isDark => Theme.of(this).brightness == Brightness.dark;

  Color get bg            => isDark ? AppTheme.bgDark : AppTheme.bgLight;
  Color get surface       => isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight;
  Color get card          => isDark ? AppTheme.cardDark : AppTheme.cardLight;
  Color get cardInner     => isDark ? AppTheme.cardInnerDark : AppTheme.cardInnerLight;
  Color get border        => isDark ? AppTheme.borderDark : AppTheme.borderLight;
  Color get textPrimary   => isDark ? AppTheme.textPrimaryDark : AppTheme.textPrimaryLight;
  Color get textSecondary => isDark ? AppTheme.textSecondaryDark : AppTheme.textSecondaryLight;
  Color get textHint      => isDark ? AppTheme.textHintDark : AppTheme.textHintLight;

  /// Verde semántico para TEXTOS, PRECIOS, ETIQUETAS e ÍCONOS.
  /// - En modo claro (bajo el sol): Verde Esmeralda Intenso (#087319, contraste >6.1:1)
  /// - En modo oscuro: Verde Lima Luminoso (#2EE648, contraste >11.5:1)
  Color get accentGreen   => isDark ? AppTheme.brandGreenVivid : AppTheme.brandGreenDark;

  /// Fondo suave para chips y badges con borde nítido al sol.
  Color get accentGreenBg => isDark
      ? AppTheme.brandGreenVivid.withValues(alpha: 0.16)
      : AppTheme.brandGreenAccent;

  /// Naranja semántico legible tanto en claro como en oscuro.
  Color get accentOrange  => isDark ? const Color(0xFFFF7A4D) : AppTheme.warningOrangeDark;
}

/// Radios de borde estándar
class AppRadius {
  static const double xs  = 4;
  static const double sm  = 8;
  static const double md  = 12;
  static const double lg  = 16;
  static const double xl  = 20;
  static const double xxl = 24;
  static const double pill = 100;

  static BorderRadius get xsR   => BorderRadius.circular(xs);
  static BorderRadius get smR   => BorderRadius.circular(sm);
  static BorderRadius get mdR   => BorderRadius.circular(md);
  static BorderRadius get lgR   => BorderRadius.circular(lg);
  static BorderRadius get xlR   => BorderRadius.circular(xl);
  static BorderRadius get xxlR  => BorderRadius.circular(xxl);
  static BorderRadius get pillR => BorderRadius.circular(pill);
}

/// Espaciados estándar
class AppSpacing {
  static const double xs  = 4;
  static const double sm  = 8;
  static const double md  = 12;
  static const double lg  = 16;
  static const double xl  = 20;
  static const double xxl = 24;
  static const double xxxl = 32;
  static const double huge = 48;
}
