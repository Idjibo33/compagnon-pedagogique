import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

/// Mode d'affichage global de l'application (WCAG AA ou Plein Soleil WCAG AAA).
enum AppDisplayMode {
  standard,
  pleinSoleil;

  bool get isPleinSoleil => this == AppDisplayMode.pleinSoleil;
}

/// Tokens sémantiques centralisés du Design System v2 pour Compagnon Pédagogique.
///
/// Alignés sur le prototype validé `prototypes/ux01_final/style.css` et les
/// contraintes terrain rural (360×640 dp, ≥ 48×48 dp, zéro card inutile,
/// polices locales 100 % hors ligne).
@immutable
class AppDesignTokens extends ThemeExtension<AppDesignTokens> {
  const AppDesignTokens({
    required this.isPleinSoleil,
    required this.background,
    required this.backgroundSubtle,
    required this.surfaceMuted,
    required this.ink,
    required this.inkSecondary,
    required this.inkTertiary,
    required this.accent,
    required this.onAccent,
    required this.accentSubtle,
    required this.offlineGreen,
    required this.offlineGreenSubtle,
    required this.dangerRed,
    required this.dangerRedSubtle,
    required this.line,
    required this.lineStrong,
    required this.borderWidth,
    required this.minTouchTarget,
    required this.minTouchSpacing,
    required this.buttonRadius,
    required this.chipRadius,
    required this.composerRadius,
    required this.sunToggleActiveBackground,
    required this.sunToggleActiveForeground,
    required this.greetingStyle,
    required this.docTitleStyle,
    required this.docMetaStyle,
    required this.sectionLabelStyle,
    required this.proseStyle,
    required this.tabIndicatorColor,
    required this.tabIndicatorHeight,
    required this.tabActiveColor,
    required this.tabInactiveColor,
    required this.chipBackground,
    required this.chipBorderColor,
    required this.chipForeground,
    required this.tableHeaderBackground,
    required this.tableHeaderForeground,
    required this.tableBorderColor,
    required this.tableRowDividerColor,
    required this.tableShowVerticalBorders,
    required this.tableCellStyle,
    required this.tableHeaderStyle,
    required this.mathInlineStyle,
    required this.mathStripStyle,
    required this.mathFractionBarThickness,
    required this.corrigeBannerBackground,
    required this.corrigeBannerForeground,
    required this.corrigeBannerLabel,
    required this.userQueryBackground,
    required this.userQueryForeground,
    required this.userQueryBorderColor,
  });

  final bool isPleinSoleil;

  // Palette de surfaces & encres
  final Color background;
  final Color backgroundSubtle;
  final Color surfaceMuted;
  final Color ink;
  final Color inkSecondary;
  final Color inkTertiary;
  final Color accent;
  final Color onAccent;
  final Color accentSubtle;
  final Color offlineGreen;
  final Color offlineGreenSubtle;
  final Color dangerRed;
  final Color dangerRedSubtle;
  final Color line;
  final Color lineStrong;

  // Métriques & rayons
  final double borderWidth;
  final double minTouchTarget;
  final double minTouchSpacing;
  final double buttonRadius;
  final double chipRadius;
  final double composerRadius;

  // Commutateur Mode Plein Soleil
  final Color sunToggleActiveBackground;
  final Color sunToggleActiveForeground;

  // Typographie éditoriale & prose (polices natives 100 % hors ligne)
  final TextStyle greetingStyle;
  final TextStyle docTitleStyle;
  final TextStyle docMetaStyle;
  final TextStyle sectionLabelStyle;
  final TextStyle proseStyle;

  // Onglets soulignés (Tout | Objectifs | Déroulement | Exercices | Corrigé)
  final Color tabIndicatorColor;
  final double tabIndicatorHeight;
  final Color tabActiveColor;
  final Color tabInactiveColor;

  // Puces Zéro Clavier
  final Color chipBackground;
  final Color chipBorderColor;
  final Color chipForeground;

  // Tableaux Markdown pédagogiques
  final Color tableHeaderBackground;
  final Color tableHeaderForeground;
  final Color tableBorderColor;
  final Color tableRowDividerColor;
  final bool tableShowVerticalBorders;
  final TextStyle tableCellStyle;
  final TextStyle tableHeaderStyle;

  // Signes mathématiques (< = > × ÷, fractions)
  final TextStyle mathInlineStyle;
  final TextStyle mathStripStyle;
  final double mathFractionBarThickness;

  // Bandeau Corrigé
  final Color corrigeBannerBackground;
  final Color corrigeBannerForeground;
  final String corrigeBannerLabel;

  // Bulle de requête de l'enseignant
  final Color userQueryBackground;
  final Color userQueryForeground;
  final Color userQueryBorderColor;

  /// Mode Standard — WCAG AA (contraste ≥ 4,5:1).
  static const AppDesignTokens standard = AppDesignTokens(
    isPleinSoleil: false,
    background: Color(0xFFFFFFFF),
    backgroundSubtle: Color(0xFFF7F9FC),
    surfaceMuted: Color(0xFFF1F5F9),
    ink: Color(0xFF0F172A),
    inkSecondary: Color(0xFF475569),
    inkTertiary: Color(0xFF64748B),
    accent: Color(0xFF1A6FEE),
    onAccent: Color(0xFFFFFFFF),
    accentSubtle: Color(0xFFE8F1FD),
    offlineGreen: Color(0xFF15803D),
    offlineGreenSubtle: Color(0xFFDCFCE7),
    dangerRed: Color(0xFFB91C1C),
    dangerRedSubtle: Color(0xFFFEF2F2),
    line: Color(0xFFE2E8F0),
    lineStrong: Color(0xFFCBD5E1),
    borderWidth: 1.0,
    minTouchTarget: 48.0,
    minTouchSpacing: 8.0,
    buttonRadius: 10.0,
    chipRadius: 10.0,
    composerRadius: 12.0,
    sunToggleActiveBackground: Color(0xFF000000),
    sunToggleActiveForeground: Color(0xFFFDE047),
    greetingStyle: TextStyle(
      fontFamily: 'serif',
      fontSize: 23,
      fontWeight: FontWeight.w500,
      height: 1.24,
      letterSpacing: -0.4,
      color: Color(0xFF0F172A),
    ),
    docTitleStyle: TextStyle(
      fontFamily: 'serif',
      fontSize: 21,
      fontWeight: FontWeight.w600,
      height: 1.22,
      letterSpacing: -0.4,
      color: Color(0xFF0F172A),
    ),
    docMetaStyle: TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w400,
      color: Color(0xFF475569),
      fontFeatures: [FontFeature.tabularFigures()],
    ),
    sectionLabelStyle: TextStyle(
      fontSize: 13.5,
      fontWeight: FontWeight.w700,
      color: Color(0xFF1A6FEE),
    ),
    proseStyle: TextStyle(
      fontSize: 14.5,
      fontWeight: FontWeight.w400,
      height: 1.56,
      color: Color(0xFF0F172A),
    ),
    tabIndicatorColor: Color(0xFF1A6FEE),
    tabIndicatorHeight: 2.5,
    tabActiveColor: Color(0xFF0F172A),
    tabInactiveColor: Color(0xFF64748B),
    chipBackground: Color(0xFFFFFFFF),
    chipBorderColor: Color(0xFFCBD5E1),
    chipForeground: Color(0xFF0F172A),
    tableHeaderBackground: Color(0xFFF7F9FC),
    tableHeaderForeground: Color(0xFF0F172A),
    tableBorderColor: Color(0xFFCBD5E1),
    tableRowDividerColor: Color(0xFFE2E8F0),
    tableShowVerticalBorders: false,
    tableCellStyle: TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w400,
      height: 1.42,
      color: Color(0xFF0F172A),
      fontFeatures: [FontFeature.tabularFigures()],
    ),
    tableHeaderStyle: TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w700,
      height: 1.35,
      color: Color(0xFF0F172A),
      fontFeatures: [FontFeature.tabularFigures()],
    ),
    mathInlineStyle: TextStyle(
      fontSize: 14.5,
      fontWeight: FontWeight.w700,
      color: Color(0xFF0F172A),
      fontFeatures: [FontFeature.tabularFigures()],
    ),
    mathStripStyle: TextStyle(
      fontSize: 15,
      fontWeight: FontWeight.w600,
      color: Color(0xFF0F172A),
      fontFeatures: [FontFeature.tabularFigures()],
    ),
    mathFractionBarThickness: 1.5,
    corrigeBannerBackground: Colors.transparent,
    corrigeBannerForeground: Color(0xFF15803D),
    corrigeBannerLabel: 'Corrigé (masqué face aux élèves)',
    userQueryBackground: Color(0xFFF1F5F9),
    userQueryForeground: Color(0xFF0F172A),
    userQueryBorderColor: Color(0xFFE2E8F0),
  );

  /// Mode Plein Soleil — WCAG AAA (contraste ≥ 7:1, bordures 2 px noires).
  static const AppDesignTokens pleinSoleil = AppDesignTokens(
    isPleinSoleil: true,
    background: Color(0xFFFFFFFF),
    backgroundSubtle: Color(0xFFFFFFFF),
    surfaceMuted: Color(0xFFFFFFFF),
    ink: Color(0xFF000000),
    inkSecondary: Color(0xFF000000),
    inkTertiary: Color(0xFF111827),
    accent: Color(0xFF00338D),
    onAccent: Color(0xFFFFFFFF),
    accentSubtle: Color(0xFFFFFFFF),
    offlineGreen: Color(0xFF0A4F23),
    offlineGreenSubtle: Color(0xFFFFFFFF),
    dangerRed: Color(0xFF991B1B),
    dangerRedSubtle: Color(0xFFFFFFFF),
    line: Color(0xFF000000),
    lineStrong: Color(0xFF000000),
    borderWidth: 2.0,
    minTouchTarget: 48.0,
    minTouchSpacing: 8.0,
    buttonRadius: 10.0,
    chipRadius: 10.0,
    composerRadius: 12.0,
    sunToggleActiveBackground: Color(0xFF000000),
    sunToggleActiveForeground: Color(0xFFFDE047),
    greetingStyle: TextStyle(
      fontFamily: 'serif',
      fontSize: 23,
      fontWeight: FontWeight.w700,
      height: 1.24,
      letterSpacing: -0.4,
      color: Color(0xFF000000),
    ),
    docTitleStyle: TextStyle(
      fontFamily: 'serif',
      fontSize: 21,
      fontWeight: FontWeight.w800,
      height: 1.22,
      letterSpacing: -0.4,
      color: Color(0xFF000000),
    ),
    docMetaStyle: TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w600,
      color: Color(0xFF000000),
      fontFeatures: [FontFeature.tabularFigures()],
    ),
    sectionLabelStyle: TextStyle(
      fontSize: 13.5,
      fontWeight: FontWeight.w800,
      color: Color(0xFF000000),
    ),
    proseStyle: TextStyle(
      fontSize: 14.5,
      fontWeight: FontWeight.w600,
      height: 1.56,
      color: Color(0xFF000000),
    ),
    tabIndicatorColor: Color(0xFF000000),
    tabIndicatorHeight: 3.0,
    tabActiveColor: Color(0xFF000000),
    tabInactiveColor: Color(0xFF111827),
    chipBackground: Color(0xFFFFFFFF),
    chipBorderColor: Color(0xFF000000),
    chipForeground: Color(0xFF000000),
    tableHeaderBackground: Color(0xFF000000),
    tableHeaderForeground: Color(0xFFFFFFFF),
    tableBorderColor: Color(0xFF000000),
    tableRowDividerColor: Color(0xFF000000),
    tableShowVerticalBorders: true,
    tableCellStyle: TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w600,
      height: 1.42,
      color: Color(0xFF000000),
      fontFeatures: [FontFeature.tabularFigures()],
    ),
    tableHeaderStyle: TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w800,
      height: 1.35,
      color: Color(0xFFFFFFFF),
      fontFeatures: [FontFeature.tabularFigures()],
    ),
    mathInlineStyle: TextStyle(
      fontSize: 14.5,
      fontWeight: FontWeight.w800,
      color: Color(0xFF000000),
      fontFeatures: [FontFeature.tabularFigures()],
    ),
    mathStripStyle: TextStyle(
      fontSize: 15,
      fontWeight: FontWeight.w700,
      color: Color(0xFF000000),
      fontFeatures: [FontFeature.tabularFigures()],
    ),
    mathFractionBarThickness: 2.0,
    corrigeBannerBackground: Color(0xFF000000),
    corrigeBannerForeground: Color(0xFFFFFFFF),
    corrigeBannerLabel: 'CORRIGÉ — ENSEIGNANT',
    userQueryBackground: Color(0xFF000000),
    userQueryForeground: Color(0xFFFFFFFF),
    userQueryBorderColor: Color(0xFF000000),
  );

  @override
  AppDesignTokens copyWith({
    bool? isPleinSoleil,
    Color? background,
    Color? backgroundSubtle,
    Color? surfaceMuted,
    Color? ink,
    Color? inkSecondary,
    Color? inkTertiary,
    Color? accent,
    Color? onAccent,
    Color? accentSubtle,
    Color? offlineGreen,
    Color? offlineGreenSubtle,
    Color? dangerRed,
    Color? dangerRedSubtle,
    Color? line,
    Color? lineStrong,
    double? borderWidth,
    double? minTouchTarget,
    double? minTouchSpacing,
    double? buttonRadius,
    double? chipRadius,
    double? composerRadius,
    Color? sunToggleActiveBackground,
    Color? sunToggleActiveForeground,
    TextStyle? greetingStyle,
    TextStyle? docTitleStyle,
    TextStyle? docMetaStyle,
    TextStyle? sectionLabelStyle,
    TextStyle? proseStyle,
    Color? tabIndicatorColor,
    double? tabIndicatorHeight,
    Color? tabActiveColor,
    Color? tabInactiveColor,
    Color? chipBackground,
    Color? chipBorderColor,
    Color? chipForeground,
    Color? tableHeaderBackground,
    Color? tableHeaderForeground,
    Color? tableBorderColor,
    Color? tableRowDividerColor,
    bool? tableShowVerticalBorders,
    TextStyle? tableCellStyle,
    TextStyle? tableHeaderStyle,
    TextStyle? mathInlineStyle,
    TextStyle? mathStripStyle,
    double? mathFractionBarThickness,
    Color? corrigeBannerBackground,
    Color? corrigeBannerForeground,
    String? corrigeBannerLabel,
    Color? userQueryBackground,
    Color? userQueryForeground,
    Color? userQueryBorderColor,
  }) {
    return AppDesignTokens(
      isPleinSoleil: isPleinSoleil ?? this.isPleinSoleil,
      background: background ?? this.background,
      backgroundSubtle: backgroundSubtle ?? this.backgroundSubtle,
      surfaceMuted: surfaceMuted ?? this.surfaceMuted,
      ink: ink ?? this.ink,
      inkSecondary: inkSecondary ?? this.inkSecondary,
      inkTertiary: inkTertiary ?? this.inkTertiary,
      accent: accent ?? this.accent,
      onAccent: onAccent ?? this.onAccent,
      accentSubtle: accentSubtle ?? this.accentSubtle,
      offlineGreen: offlineGreen ?? this.offlineGreen,
      offlineGreenSubtle: offlineGreenSubtle ?? this.offlineGreenSubtle,
      dangerRed: dangerRed ?? this.dangerRed,
      dangerRedSubtle: dangerRedSubtle ?? this.dangerRedSubtle,
      line: line ?? this.line,
      lineStrong: lineStrong ?? this.lineStrong,
      borderWidth: borderWidth ?? this.borderWidth,
      minTouchTarget: minTouchTarget ?? this.minTouchTarget,
      minTouchSpacing: minTouchSpacing ?? this.minTouchSpacing,
      buttonRadius: buttonRadius ?? this.buttonRadius,
      chipRadius: chipRadius ?? this.chipRadius,
      composerRadius: composerRadius ?? this.composerRadius,
      sunToggleActiveBackground:
          sunToggleActiveBackground ?? this.sunToggleActiveBackground,
      sunToggleActiveForeground:
          sunToggleActiveForeground ?? this.sunToggleActiveForeground,
      greetingStyle: greetingStyle ?? this.greetingStyle,
      docTitleStyle: docTitleStyle ?? this.docTitleStyle,
      docMetaStyle: docMetaStyle ?? this.docMetaStyle,
      sectionLabelStyle: sectionLabelStyle ?? this.sectionLabelStyle,
      proseStyle: proseStyle ?? this.proseStyle,
      tabIndicatorColor: tabIndicatorColor ?? this.tabIndicatorColor,
      tabIndicatorHeight: tabIndicatorHeight ?? this.tabIndicatorHeight,
      tabActiveColor: tabActiveColor ?? this.tabActiveColor,
      tabInactiveColor: tabInactiveColor ?? this.tabInactiveColor,
      chipBackground: chipBackground ?? this.chipBackground,
      chipBorderColor: chipBorderColor ?? this.chipBorderColor,
      chipForeground: chipForeground ?? this.chipForeground,
      tableHeaderBackground:
          tableHeaderBackground ?? this.tableHeaderBackground,
      tableHeaderForeground:
          tableHeaderForeground ?? this.tableHeaderForeground,
      tableBorderColor: tableBorderColor ?? this.tableBorderColor,
      tableRowDividerColor: tableRowDividerColor ?? this.tableRowDividerColor,
      tableShowVerticalBorders:
          tableShowVerticalBorders ?? this.tableShowVerticalBorders,
      tableCellStyle: tableCellStyle ?? this.tableCellStyle,
      tableHeaderStyle: tableHeaderStyle ?? this.tableHeaderStyle,
      mathInlineStyle: mathInlineStyle ?? this.mathInlineStyle,
      mathStripStyle: mathStripStyle ?? this.mathStripStyle,
      mathFractionBarThickness:
          mathFractionBarThickness ?? this.mathFractionBarThickness,
      corrigeBannerBackground:
          corrigeBannerBackground ?? this.corrigeBannerBackground,
      corrigeBannerForeground:
          corrigeBannerForeground ?? this.corrigeBannerForeground,
      corrigeBannerLabel: corrigeBannerLabel ?? this.corrigeBannerLabel,
      userQueryBackground: userQueryBackground ?? this.userQueryBackground,
      userQueryForeground: userQueryForeground ?? this.userQueryForeground,
      userQueryBorderColor: userQueryBorderColor ?? this.userQueryBorderColor,
    );
  }

  @override
  AppDesignTokens lerp(ThemeExtension<AppDesignTokens>? other, double t) {
    if (other is! AppDesignTokens) return this;
    return AppDesignTokens(
      isPleinSoleil: t < 0.5 ? isPleinSoleil : other.isPleinSoleil,
      background: Color.lerp(background, other.background, t)!,
      backgroundSubtle:
          Color.lerp(backgroundSubtle, other.backgroundSubtle, t)!,
      surfaceMuted: Color.lerp(surfaceMuted, other.surfaceMuted, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      inkSecondary: Color.lerp(inkSecondary, other.inkSecondary, t)!,
      inkTertiary: Color.lerp(inkTertiary, other.inkTertiary, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
      accentSubtle: Color.lerp(accentSubtle, other.accentSubtle, t)!,
      offlineGreen: Color.lerp(offlineGreen, other.offlineGreen, t)!,
      offlineGreenSubtle:
          Color.lerp(offlineGreenSubtle, other.offlineGreenSubtle, t)!,
      dangerRed: Color.lerp(dangerRed, other.dangerRed, t)!,
      dangerRedSubtle: Color.lerp(dangerRedSubtle, other.dangerRedSubtle, t)!,
      line: Color.lerp(line, other.line, t)!,
      lineStrong: Color.lerp(lineStrong, other.lineStrong, t)!,
      borderWidth: lerpDouble(borderWidth, other.borderWidth, t)!,
      minTouchTarget: lerpDouble(minTouchTarget, other.minTouchTarget, t)!,
      minTouchSpacing: lerpDouble(minTouchSpacing, other.minTouchSpacing, t)!,
      buttonRadius: lerpDouble(buttonRadius, other.buttonRadius, t)!,
      chipRadius: lerpDouble(chipRadius, other.chipRadius, t)!,
      composerRadius: lerpDouble(composerRadius, other.composerRadius, t)!,
      sunToggleActiveBackground: Color.lerp(
        sunToggleActiveBackground,
        other.sunToggleActiveBackground,
        t,
      )!,
      sunToggleActiveForeground: Color.lerp(
        sunToggleActiveForeground,
        other.sunToggleActiveForeground,
        t,
      )!,
      greetingStyle: TextStyle.lerp(greetingStyle, other.greetingStyle, t)!,
      docTitleStyle: TextStyle.lerp(docTitleStyle, other.docTitleStyle, t)!,
      docMetaStyle: TextStyle.lerp(docMetaStyle, other.docMetaStyle, t)!,
      sectionLabelStyle:
          TextStyle.lerp(sectionLabelStyle, other.sectionLabelStyle, t)!,
      proseStyle: TextStyle.lerp(proseStyle, other.proseStyle, t)!,
      tabIndicatorColor:
          Color.lerp(tabIndicatorColor, other.tabIndicatorColor, t)!,
      tabIndicatorHeight:
          lerpDouble(tabIndicatorHeight, other.tabIndicatorHeight, t)!,
      tabActiveColor: Color.lerp(tabActiveColor, other.tabActiveColor, t)!,
      tabInactiveColor:
          Color.lerp(tabInactiveColor, other.tabInactiveColor, t)!,
      chipBackground: Color.lerp(chipBackground, other.chipBackground, t)!,
      chipBorderColor: Color.lerp(chipBorderColor, other.chipBorderColor, t)!,
      chipForeground: Color.lerp(chipForeground, other.chipForeground, t)!,
      tableHeaderBackground:
          Color.lerp(tableHeaderBackground, other.tableHeaderBackground, t)!,
      tableHeaderForeground:
          Color.lerp(tableHeaderForeground, other.tableHeaderForeground, t)!,
      tableBorderColor:
          Color.lerp(tableBorderColor, other.tableBorderColor, t)!,
      tableRowDividerColor:
          Color.lerp(tableRowDividerColor, other.tableRowDividerColor, t)!,
      tableShowVerticalBorders:
          t < 0.5 ? tableShowVerticalBorders : other.tableShowVerticalBorders,
      tableCellStyle: TextStyle.lerp(tableCellStyle, other.tableCellStyle, t)!,
      tableHeaderStyle:
          TextStyle.lerp(tableHeaderStyle, other.tableHeaderStyle, t)!,
      mathInlineStyle:
          TextStyle.lerp(mathInlineStyle, other.mathInlineStyle, t)!,
      mathStripStyle: TextStyle.lerp(mathStripStyle, other.mathStripStyle, t)!,
      mathFractionBarThickness: lerpDouble(
        mathFractionBarThickness,
        other.mathFractionBarThickness,
        t,
      )!,
      corrigeBannerBackground: Color.lerp(
        corrigeBannerBackground,
        other.corrigeBannerBackground,
        t,
      )!,
      corrigeBannerForeground: Color.lerp(
        corrigeBannerForeground,
        other.corrigeBannerForeground,
        t,
      )!,
      corrigeBannerLabel:
          t < 0.5 ? corrigeBannerLabel : other.corrigeBannerLabel,
      userQueryBackground:
          Color.lerp(userQueryBackground, other.userQueryBackground, t)!,
      userQueryForeground:
          Color.lerp(userQueryForeground, other.userQueryForeground, t)!,
      userQueryBorderColor:
          Color.lerp(userQueryBorderColor, other.userQueryBorderColor, t)!,
    );
  }
}

/// Accès ergonomique aux tokens du Design System v2 depuis le `BuildContext`.
extension AppDesignTokensContext on BuildContext {
  AppDesignTokens get designTokens =>
      Theme.of(this).extension<AppDesignTokens>() ?? AppDesignTokens.standard;
}
