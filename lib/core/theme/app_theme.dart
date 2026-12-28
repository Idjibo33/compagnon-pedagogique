import 'package:compagnon_pedagogique/core/theme/app_design_tokens.dart';
import 'package:compagnon_pedagogique/core/theme/dashed_border.dart';
import 'package:flutter/material.dart';

export 'app_design_tokens.dart';
export 'dashed_border.dart';

/// Design System v2 de Compagnon Pédagogique.
///
/// Fournit deux thèmes complets mis en cache :
/// - [lightTheme] : Mode Standard (WCAG AA ≥ 4,5:1), filets nets 1 px.
/// - [pleinSoleilTheme] : Mode Plein Soleil (WCAG AAA ≥ 7:1), fond blanc pur,
///   texte noir pur, bordures 2 px noires et états désactivés lisibles sans
///   faible opacité.
class AppTheme {
  AppTheme._();

  // Constantes v2 — Mode Standard (WCAG AA)
  static const Color surfacePureWhite = Color(0xFFFFFFFF);
  static const Color scaffoldBackground = Color(0xFFF7F9FC);
  static const Color cardSurface = Color(0xFFFFFFFF);
  static const Color surfaceMuted = Color(0xFFF1F5F9);
  static const Color primaryRoyalBlue = Color(0xFF1A6FEE);
  static const Color primaryRoyalBlueLight = Color(0xFFE8F1FD);
  static const Color textDarkSlate = Color(0xFF0F172A);
  static const Color textSecondarySlate = Color(0xFF475569);
  static const Color textMutedSlate = Color(0xFF64748B);
  static const Color statusOfflineGreen = Color(0xFF15803D);
  static const Color statusOfflineGreenLight = Color(0xFFDCFCE7);
  static const Color dividerColor = Color(0xFFE2E8F0);
  static const Color lineStrong = Color(0xFFCBD5E1);
  static const Color errorRed = Color(0xFFB91C1C);
  static const Color errorRedLight = Color(0xFFFEF2F2);

  // Constantes v2 — Mode Plein Soleil (WCAG AAA)
  static const Color pleinSoleilScaffold = Color(0xFFFFFFFF);
  static const Color pleinSoleilCard = Color(0xFFFFFFFF);
  static const Color pleinSoleilText = Color(0xFF000000);
  static const Color pleinSoleilPrimary = Color(0xFF00338D);
  static const Color pleinSoleilGreen = Color(0xFF0A4F23);
  static const Color pleinSoleilError = Color(0xFF991B1B);
  static const Color pleinSoleilBorder = Color(0xFF000000);

  static const Size minTouchSize = Size(48, 48);

  /// Thème Standard v2 (WCAG AA ≥ 4,5:1), instancié une seule fois.
  static final ThemeData lightTheme = _buildTheme(AppDesignTokens.standard);

  /// Thème Plein Soleil v2 (WCAG AAA ≥ 7:1), instancié une seule fois.
  static final ThemeData pleinSoleilTheme =
      _buildTheme(AppDesignTokens.pleinSoleil);

  /// Retourne le thème correspondant au mode d'affichage global.
  static ThemeData themeFor(AppDisplayMode mode) {
    return mode.isPleinSoleil ? pleinSoleilTheme : lightTheme;
  }

  /// Style de bouton destructif / reprise d'erreur (≥ 48 dp, AA/AAA).
  static ButtonStyle dangerButtonStyle(AppDesignTokens tokens) {
    final radius = BorderRadius.circular(tokens.buttonRadius);
    return ButtonStyle(
      elevation: const WidgetStatePropertyAll(0),
      minimumSize: WidgetStatePropertyAll(
        Size(tokens.minTouchTarget, tokens.minTouchTarget),
      ),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
      textStyle: WidgetStatePropertyAll(
        TextStyle(
          fontSize: 14,
          fontWeight: tokens.isPleinSoleil ? FontWeight.w700 : FontWeight.w600,
        ),
      ),
      backgroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return tokens.isPleinSoleil ? tokens.background : tokens.surfaceMuted;
        }
        return tokens.dangerRed;
      }),
      foregroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return tokens.isPleinSoleil ? tokens.ink : tokens.inkSecondary;
        }
        return Colors.white;
      }),
      shape: WidgetStateProperty.resolveWith((states) {
        final isDisabled = states.contains(WidgetState.disabled);
        return _buttonShape(
          tokens: tokens,
          radius: radius,
          isDisabled: isDisabled,
          enabledBorderColor:
              tokens.isPleinSoleil ? tokens.ink : tokens.dangerRed,
          disabledBorderColor: tokens.lineStrong,
        );
      }),
    );
  }

  /// Style de bouton secondaire discret (ghost), compatible AA/AAA (≥ 48 dp).
  static ButtonStyle ghostButtonStyle(AppDesignTokens tokens) {
    final radius = BorderRadius.circular(tokens.buttonRadius);
    return ButtonStyle(
      elevation: const WidgetStatePropertyAll(0),
      minimumSize: WidgetStatePropertyAll(
        Size(tokens.minTouchTarget, tokens.minTouchTarget),
      ),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      ),
      textStyle: WidgetStatePropertyAll(
        TextStyle(
          fontSize: 14,
          fontWeight: tokens.isPleinSoleil ? FontWeight.w700 : FontWeight.w600,
        ),
      ),
      backgroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return tokens.isPleinSoleil ? tokens.background : Colors.transparent;
        }
        if (states.contains(WidgetState.hovered) ||
            states.contains(WidgetState.pressed)) {
          return tokens.surfaceMuted;
        }
        return Colors.transparent;
      }),
      foregroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return tokens.isPleinSoleil ? tokens.ink : tokens.inkTertiary;
        }
        return tokens.isPleinSoleil ? tokens.ink : tokens.inkSecondary;
      }),
      shape: WidgetStateProperty.resolveWith((states) {
        final isDisabled = states.contains(WidgetState.disabled);
        if (isDisabled && tokens.isPleinSoleil) {
          return DashedRoundedRectangleBorder(
            borderRadius: radius,
            side: BorderSide(color: tokens.ink, width: tokens.borderWidth),
          );
        }
        return RoundedRectangleBorder(
          borderRadius: radius,
          side: tokens.isPleinSoleil
              ? BorderSide(color: tokens.ink, width: tokens.borderWidth)
              : BorderSide.none,
        );
      }),
    );
  }

  static OutlinedBorder _buttonShape({
    required AppDesignTokens tokens,
    required BorderRadius radius,
    required bool isDisabled,
    required Color enabledBorderColor,
    required Color disabledBorderColor,
  }) {
    if (isDisabled && tokens.isPleinSoleil) {
      return DashedRoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: tokens.ink, width: tokens.borderWidth),
      );
    }
    return RoundedRectangleBorder(
      borderRadius: radius,
      side: BorderSide(
        color: isDisabled ? disabledBorderColor : enabledBorderColor,
        width: tokens.borderWidth,
      ),
    );
  }

  /// Construit un [ThemeData] complet à partir d'un jeu de [AppDesignTokens].
  static ThemeData _buildTheme(AppDesignTokens tokens) {
    final aaa = tokens.isPleinSoleil;
    final buttonRadius = BorderRadius.circular(tokens.buttonRadius);
    final chipRadius = BorderRadius.circular(tokens.chipRadius);
    final composerRadius = BorderRadius.circular(tokens.composerRadius);
    final bodyWeight = aaa ? FontWeight.w600 : FontWeight.w400;
    final actionWeight = aaa ? FontWeight.w700 : FontWeight.w600;
    final headingWeight = aaa ? FontWeight.w800 : FontWeight.w700;
    final minSize = Size(tokens.minTouchTarget, tokens.minTouchTarget);

    return ThemeData(
      useMaterial3: true,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      scaffoldBackgroundColor: tokens.background,
      extensions: <ThemeExtension<dynamic>>[tokens],
      colorScheme: ColorScheme(
        brightness: Brightness.light,
        primary: tokens.accent,
        onPrimary: tokens.onAccent,
        primaryContainer: tokens.accentSubtle,
        onPrimaryContainer: tokens.accent,
        secondary: tokens.offlineGreen,
        onSecondary: Colors.white,
        secondaryContainer: tokens.offlineGreenSubtle,
        onSecondaryContainer: tokens.offlineGreen,
        surface: tokens.background,
        onSurface: tokens.ink,
        error: tokens.dangerRed,
        onError: Colors.white,
        outline: tokens.lineStrong,
        outlineVariant: tokens.line,
      ),
      dividerTheme: DividerThemeData(
        color: tokens.line,
        thickness: tokens.borderWidth,
        space: tokens.borderWidth,
      ),
      cardTheme: CardThemeData(
        color: tokens.background,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: tokens.line, width: tokens.borderWidth),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: tokens.background,
        foregroundColor: tokens.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: tokens.ink,
          fontSize: 16,
          fontWeight: headingWeight,
          letterSpacing: -0.25,
        ),
        shape: Border(
          bottom: BorderSide(color: tokens.line, width: tokens.borderWidth),
        ),
      ),
      textTheme: TextTheme(
        headlineLarge: TextStyle(
          color: tokens.ink,
          fontSize: 26,
          fontWeight: aaa ? FontWeight.w900 : FontWeight.w700,
          letterSpacing: -0.5,
        ),
        headlineMedium: TextStyle(
          color: tokens.ink,
          fontSize: 20,
          fontWeight: headingWeight,
          letterSpacing: -0.3,
        ),
        titleLarge: TextStyle(
          color: tokens.ink,
          fontSize: 18,
          fontWeight: aaa ? FontWeight.w800 : FontWeight.w600,
        ),
        titleMedium: TextStyle(
          color: tokens.ink,
          fontSize: 16,
          fontWeight: headingWeight,
          letterSpacing: -0.2,
        ),
        bodyLarge: TextStyle(
          color: tokens.ink,
          fontSize: 15,
          fontWeight: bodyWeight,
          height: 1.5,
        ),
        bodyMedium: TextStyle(
          color: tokens.ink,
          fontSize: 14,
          fontWeight: bodyWeight,
          height: 1.45,
        ),
        bodySmall: TextStyle(
          color: tokens.inkSecondary,
          fontSize: 12,
          fontWeight: bodyWeight,
        ),
        labelLarge: TextStyle(
          color: tokens.onAccent,
          fontSize: 14,
          fontWeight: actionWeight,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: minSize,
          foregroundColor: tokens.ink,
          shape: RoundedRectangleBorder(borderRadius: buttonRadius),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ButtonStyle(
          elevation: const WidgetStatePropertyAll(0),
          minimumSize: WidgetStatePropertyAll(minSize),
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) {
              return aaa ? tokens.background : tokens.surfaceMuted;
            }
            return tokens.accent;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) {
              return aaa ? tokens.ink : tokens.inkSecondary;
            }
            return tokens.onAccent;
          }),
          shape: WidgetStateProperty.resolveWith((states) {
            return _buttonShape(
              tokens: tokens,
              radius: buttonRadius,
              isDisabled: states.contains(WidgetState.disabled),
              enabledBorderColor: aaa ? tokens.ink : tokens.accent,
              disabledBorderColor: tokens.line,
            );
          }),
          textStyle: WidgetStatePropertyAll(
            TextStyle(fontSize: 14, fontWeight: actionWeight),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: ButtonStyle(
          elevation: const WidgetStatePropertyAll(0),
          minimumSize: WidgetStatePropertyAll(minSize),
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (!aaa &&
                (states.contains(WidgetState.pressed) ||
                    states.contains(WidgetState.hovered))) {
              return tokens.surfaceMuted;
            }
            return tokens.background;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (!aaa && states.contains(WidgetState.disabled)) {
              return tokens.inkTertiary;
            }
            return tokens.ink;
          }),
          shape: WidgetStateProperty.resolveWith((states) {
            return _buttonShape(
              tokens: tokens,
              radius: buttonRadius,
              isDisabled: states.contains(WidgetState.disabled),
              enabledBorderColor: tokens.lineStrong,
              disabledBorderColor: tokens.line,
            );
          }),
          textStyle: WidgetStatePropertyAll(
            TextStyle(fontSize: 14, fontWeight: actionWeight),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: ghostButtonStyle(tokens),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: tokens.tabActiveColor,
        unselectedLabelColor: tokens.tabInactiveColor,
        labelStyle: TextStyle(fontSize: 13, fontWeight: headingWeight),
        unselectedLabelStyle: TextStyle(fontSize: 13, fontWeight: actionWeight),
        indicatorColor: tokens.tabIndicatorColor,
        indicatorSize: TabBarIndicatorSize.label,
        dividerColor: tokens.line,
        dividerHeight: tokens.borderWidth,
        indicator: UnderlineTabIndicator(
          borderSide: BorderSide(
            color: tokens.tabIndicatorColor,
            width: tokens.tabIndicatorHeight,
          ),
          borderRadius: aaa
              ? BorderRadius.zero
              : const BorderRadius.vertical(top: Radius.circular(2)),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: tokens.chipBackground,
        selectedColor: aaa ? tokens.ink : tokens.accentSubtle,
        disabledColor: aaa ? tokens.background : tokens.surfaceMuted,
        labelStyle: TextStyle(
          color: tokens.chipForeground,
          fontSize: 13.5,
          fontWeight: actionWeight,
        ),
        secondaryLabelStyle: TextStyle(
          color: aaa ? Colors.white : tokens.accent,
          fontSize: 13.5,
          fontWeight: FontWeight.w700,
        ),
        side: BorderSide(
          color: tokens.chipBorderColor,
          width: tokens.borderWidth,
        ),
        shape: RoundedRectangleBorder(borderRadius: chipRadius),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        elevation: 0,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: aaa ? tokens.background : tokens.backgroundSubtle,
        hintStyle: TextStyle(
          color: tokens.inkTertiary,
          fontSize: 14,
          fontWeight: bodyWeight,
        ),
        border: OutlineInputBorder(
          borderRadius: composerRadius,
          borderSide:
              BorderSide(color: tokens.lineStrong, width: tokens.borderWidth),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: composerRadius,
          borderSide:
              BorderSide(color: tokens.lineStrong, width: tokens.borderWidth),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: composerRadius,
          borderSide: BorderSide(
            color: tokens.accent,
            width: aaa ? 2.5 : 1.5,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: composerRadius,
          borderSide:
              BorderSide(color: tokens.dangerRed, width: tokens.borderWidth),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: aaa ? Colors.black : tokens.ink,
        contentTextStyle: TextStyle(
          color: Colors.white,
          fontSize: 13,
          fontWeight: aaa ? FontWeight.w700 : FontWeight.w500,
        ),
        actionTextColor:
            aaa ? const Color(0xFFFDE047) : const Color(0xFF93C5FD),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: buttonRadius,
          side: aaa
              ? const BorderSide(color: Colors.white, width: 1)
              : BorderSide.none,
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: tokens.background,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: tokens.lineStrong, width: tokens.borderWidth),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: tokens.background,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          side: BorderSide(color: tokens.lineStrong, width: tokens.borderWidth),
        ),
      ),
    );
  }
}
