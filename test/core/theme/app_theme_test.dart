import 'dart:math' as math;

import 'package:compagnon_pedagogique/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

double _contrastRatio(Color a, Color b) {
  final l1 = a.computeLuminance();
  final l2 = b.computeLuminance();
  final lighter = math.max(l1, l2);
  final darker = math.min(l1, l2);
  return (lighter + 0.05) / (darker + 0.05);
}

void main() {
  group('AppTheme & AppDesignTokens v2', () {
    test('respecte les ratios de contraste WCAG AA en mode Standard', () {
      const t = AppDesignTokens.standard;
      expect(_contrastRatio(t.ink, t.background), greaterThanOrEqualTo(4.5));
      expect(
        _contrastRatio(t.inkSecondary, t.background),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(t.inkTertiary, t.background),
        greaterThanOrEqualTo(4.5),
      );
      expect(_contrastRatio(t.accent, t.background), greaterThanOrEqualTo(4.5));
      expect(
        _contrastRatio(t.onAccent, t.accent),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(t.offlineGreen, t.background),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(t.dangerRed, t.background),
        greaterThanOrEqualTo(4.5),
      );
      expect(t.borderWidth, 1.0);
      expect(t.tableShowVerticalBorders, isFalse);
      expect(t.corrigeBannerBackground, Colors.transparent);
      expect(t.minTouchTarget, greaterThanOrEqualTo(48.0));
      expect(t.minTouchSpacing, greaterThanOrEqualTo(8.0));
    });

    test('respecte les ratios de contraste WCAG AAA en mode Plein Soleil', () {
      const t = AppDesignTokens.pleinSoleil;
      expect(_contrastRatio(t.ink, t.background), greaterThanOrEqualTo(7.0));
      expect(
        _contrastRatio(t.inkSecondary, t.background),
        greaterThanOrEqualTo(7.0),
      );
      expect(_contrastRatio(t.accent, t.background), greaterThanOrEqualTo(7.0));
      expect(
        _contrastRatio(t.offlineGreen, t.background),
        greaterThanOrEqualTo(7.0),
      );
      expect(
        _contrastRatio(t.dangerRed, t.background),
        greaterThanOrEqualTo(7.0),
      );
      expect(
        _contrastRatio(t.tableHeaderForeground, t.tableHeaderBackground),
        greaterThanOrEqualTo(7.0),
      );
      expect(
        _contrastRatio(t.corrigeBannerForeground, t.corrigeBannerBackground),
        greaterThanOrEqualTo(7.0),
      );
      expect(t.borderWidth, 2.0);
      expect(t.tableShowVerticalBorders, isTrue);
      expect(t.corrigeBannerBackground, const Color(0xFF000000));
      expect(t.corrigeBannerLabel, 'CORRIGÉ — ENSEIGNANT');
    });

    test('themeFor retourne le ThemeData correspondant et ses extensions', () {
      final standard = AppTheme.themeFor(AppDisplayMode.standard);
      final soleil = AppTheme.themeFor(AppDisplayMode.pleinSoleil);

      expect(
        standard.extension<AppDesignTokens>(),
        same(AppDesignTokens.standard),
      );
      expect(
        soleil.extension<AppDesignTokens>(),
        same(AppDesignTokens.pleinSoleil),
      );
      expect(identical(AppTheme.lightTheme, AppTheme.lightTheme), isTrue);
      expect(
        identical(AppTheme.pleinSoleilTheme, AppTheme.pleinSoleilTheme),
        isTrue,
      );
      expect(standard.scaffoldBackgroundColor, const Color(0xFFFFFFFF));
      expect(soleil.scaffoldBackgroundColor, const Color(0xFFFFFFFF));
      expect(standard.dividerTheme.thickness, 1);
      expect(soleil.dividerTheme.thickness, 2);
    });

    test(
        'dangerButtonStyle, ghostButtonStyle et outlinedButtonTheme gèrent AAA désactivé sans opacité réduite',
        () {
      final danger = AppTheme.dangerButtonStyle(AppDesignTokens.pleinSoleil);
      expect(
        danger.backgroundColor?.resolve({}),
        AppDesignTokens.pleinSoleil.dangerRed,
      );
      expect(
        danger.backgroundColor?.resolve({WidgetState.disabled}),
        const Color(0xFFFFFFFF),
      );
      expect(
        danger.shape?.resolve({WidgetState.disabled}),
        isA<DashedRoundedRectangleBorder>(),
      );

      final ghost = AppTheme.ghostButtonStyle(AppDesignTokens.pleinSoleil);
      expect(
        ghost.foregroundColor?.resolve({WidgetState.disabled}),
        const Color(0xFF000000),
      );
      expect(
        ghost.shape?.resolve({WidgetState.disabled}),
        isA<DashedRoundedRectangleBorder>(),
      );

      final outlined = AppTheme.pleinSoleilTheme.outlinedButtonTheme.style!;
      expect(
        outlined.shape?.resolve({WidgetState.disabled}),
        isA<DashedRoundedRectangleBorder>(),
      );
      expect(
        outlined.foregroundColor?.resolve({WidgetState.disabled}),
        const Color(0xFF000000),
      );
    });

    test('les boutons ont une cible minimale ≥ 48×48 dp dans les deux modes',
        () {
      for (final theme in [AppTheme.lightTheme, AppTheme.pleinSoleilTheme]) {
        expect(
          theme.elevatedButtonTheme.style?.minimumSize?.resolve({}),
          const Size(48, 48),
        );
        expect(
          theme.outlinedButtonTheme.style?.minimumSize?.resolve({}),
          const Size(48, 48),
        );
        expect(
          theme.textButtonTheme.style?.minimumSize?.resolve({}),
          const Size(48, 48),
        );
        expect(
          theme.iconButtonTheme.style?.minimumSize?.resolve({}),
          const Size(48, 48),
        );
      }
    });

    test(
        'les boutons désactivés en mode Plein Soleil AAA utilisent une bordure pointillée nette sans transparence',
        () {
      final style = AppTheme.pleinSoleilTheme.elevatedButtonTheme.style!;
      final disabledBg = style.backgroundColor?.resolve({WidgetState.disabled});
      final disabledFg = style.foregroundColor?.resolve({WidgetState.disabled});
      final disabledShape = style.shape?.resolve({WidgetState.disabled});

      expect(disabledBg, const Color(0xFFFFFFFF));
      expect(disabledFg, const Color(0xFF000000));
      expect(disabledBg!.a, 1.0);
      expect(disabledFg!.a, 1.0);
      expect(disabledShape, isA<DashedRoundedRectangleBorder>());
      final dashed = disabledShape as DashedRoundedRectangleBorder;
      expect(dashed.side.color, const Color(0xFF000000));
      expect(dashed.side.width, 2.0);
    });

    test('copyWith et lerp interpolent correctement les tokens', () {
      const a = AppDesignTokens.standard;
      const b = AppDesignTokens.pleinSoleil;

      final copied = a.copyWith(borderWidth: 3.0);
      expect(copied.borderWidth, 3.0);
      expect(copied.accent, a.accent);

      final mid = a.lerp(b, 0.5);
      expect(mid.borderWidth, 1.5);
      expect(mid.tabIndicatorHeight, 2.75);
      expect(mid.mathFractionBarThickness, 1.75);
      expect(mid.isPleinSoleil, isTrue);
    });

    testWidgets('DashedRoundedRectangleBorder se peint sans exception',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.pleinSoleilTheme,
          home: const Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: null,
                child: Text('Désactivé AAA'),
              ),
            ),
          ),
        ),
      );

      expect(find.text('Désactivé AAA'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
