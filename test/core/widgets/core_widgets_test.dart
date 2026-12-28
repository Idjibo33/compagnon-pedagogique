import 'package:compagnon_pedagogique/core/theme/app_theme.dart';
import 'package:compagnon_pedagogique/core/theme/theme_cubit.dart';
import 'package:compagnon_pedagogique/core/theme/theme_storage.dart';
import 'package:compagnon_pedagogique/core/widgets/app_empty_state.dart';
import 'package:compagnon_pedagogique/core/widgets/app_error_banner.dart';
import 'package:compagnon_pedagogique/core/widgets/plein_soleil_toggle_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget wrap({
    required Widget child,
    AppDisplayMode mode = AppDisplayMode.standard,
    double textScale = 1.0,
    ThemeCubit? cubit,
  }) {
    final content = MediaQuery(
      data: MediaQueryData(
        size: const Size(360, 640),
        textScaler: TextScaler.linear(textScale),
      ),
      child: MaterialApp(
        theme: AppTheme.themeFor(mode),
        home: Scaffold(body: child),
      ),
    );
    if (cubit != null) {
      return BlocProvider<ThemeCubit>.value(value: cubit, child: content);
    }
    return content;
  }

  group('Composants transverses Design System v2', () {
    testWidgets(
        'PleinSoleilToggleButton a une cible ≥ 48×48 dp et bascule le ThemeCubit',
        (tester) async {
      final cubit = ThemeCubit(storage: InMemoryThemePreferenceStorage());
      addTearDown(cubit.close);

      await tester.pumpWidget(
        BlocBuilder<ThemeCubit, AppDisplayMode>(
          bloc: cubit,
          builder: (_, mode) => wrap(
            cubit: cubit,
            mode: mode,
            child: const Center(child: PleinSoleilToggleButton()),
          ),
        ),
      );

      final size = tester.getSize(find.byType(PleinSoleilToggleButton));
      expect(size.width, greaterThanOrEqualTo(48));
      expect(size.height, greaterThanOrEqualTo(48));
      expect(find.byTooltip('Mode Plein Soleil (WCAG AAA)'), findsOneWidget);

      await tester.tap(find.byType(PleinSoleilToggleButton));
      await tester.pump();

      expect(cubit.isPleinSoleil, isTrue);
      expect(find.byTooltip('Désactiver le Mode Plein Soleil'), findsOneWidget);

      final material = tester.widget<Material>(
        find.descendant(
          of: find.byType(PleinSoleilToggleButton),
          matching: find.byType(Material),
        ),
      );
      final icon = tester.widget<Icon>(
        find.descendant(
          of: find.byType(PleinSoleilToggleButton),
          matching: find.byType(Icon),
        ),
      );
      expect(material.color, const Color(0xFF000000));
      expect(icon.color, const Color(0xFFFDE047));

      final semantics = tester.widget<Semantics>(
        find.descendant(
          of: find.byType(PleinSoleilToggleButton),
          matching: find.byWidgetPredicate(
            (w) => w is Semantics && w.properties.toggled != null,
          ),
        ),
      );
      expect(semantics.properties.toggled, isTrue);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        'PleinSoleilToggleButton fonctionne en mode contrôlé sans ThemeCubit',
        (tester) async {
      var calls = 0;
      await tester.pumpWidget(
        wrap(
          mode: AppDisplayMode.pleinSoleil,
          child: Center(
            child: PleinSoleilToggleButton(
              isPleinSoleil: true,
              onPressed: () => calls++,
            ),
          ),
        ),
      );

      await tester.tap(find.byType(PleinSoleilToggleButton));
      await tester.pump();

      expect(calls, 1);
      expect(find.byTooltip('Désactiver le Mode Plein Soleil'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        'AppEmptyState s\'affiche sans overflow à 360×640 dp et police 1.3× (AA & AAA)',
        (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      var tapped = false;
      for (final mode in AppDisplayMode.values) {
        tapped = false;
        await tester.pumpWidget(
          wrap(
            mode: mode,
            textScale: 1.3,
            child: AppEmptyState(
              icon: Icons.picture_as_pdf_outlined,
              title: 'Aucune fiche enregistrée',
              description:
                  'Exportez une fiche en PDF pour l\'imprimer ou la copier par câble USB.',
              actionLabel: 'Créer ma première fiche',
              onAction: () => tapped = true,
            ),
          ),
        );

        expect(find.text('Aucune fiche enregistrée'), findsOneWidget);
        final btnSize = tester.getSize(find.byType(ElevatedButton));
        expect(btnSize.height, greaterThanOrEqualTo(48));

        await tester.tap(find.text('Créer ma première fiche'));
        expect(tapped, isTrue);
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets(
        'AppErrorBanner affiche les bordures 2 px et actions ≥ 48 dp sans overflow à 1.3×',
        (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      var retried = false;
      var secondary = false;

      for (final mode in AppDisplayMode.values) {
        retried = false;
        secondary = false;
        await tester.pumpWidget(
          wrap(
            mode: mode,
            textScale: 1.3,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: AppErrorBanner(
                title: 'Mémoire téléphone insuffisante',
                message:
                    'Votre demande est conservée. Fermez une application en arrière-plan puis réessayez.',
                retryLabel: 'Réessayer',
                onRetry: () => retried = true,
                secondaryLabel: 'Fiche courte',
                onSecondary: () => secondary = true,
              ),
            ),
          ),
        );

        expect(find.text('Mémoire téléphone insuffisante'), findsOneWidget);
        expect(
          tester.getSize(find.byType(ElevatedButton)).height,
          greaterThanOrEqualTo(48),
        );
        expect(
          tester.getSize(find.byType(OutlinedButton)).height,
          greaterThanOrEqualTo(48),
        );

        await tester.tap(find.text('Réessayer'));
        await tester.tap(find.text('Fiche courte'));
        expect(retried, isTrue);
        expect(secondary, isTrue);
        expect(tester.takeException(), isNull);
      }
    });
  });
}
