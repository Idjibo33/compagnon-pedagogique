import 'dart:io';

import 'package:compagnon_pedagogique/core/di/injection_container.dart';
import 'package:compagnon_pedagogique/core/errors/failures.dart';
import 'package:compagnon_pedagogique/core/theme/app_theme.dart';
import 'package:compagnon_pedagogique/core/theme/theme_cubit.dart';
import 'package:compagnon_pedagogique/core/theme/theme_storage.dart';
import 'package:compagnon_pedagogique/features/model_manager/data/model_manager_repository.dart';
import 'package:compagnon_pedagogique/features/model_manager/domain/model_status.dart';
import 'package:compagnon_pedagogique/features/model_manager/presentation/cubit/model_manager_cubit.dart';
import 'package:compagnon_pedagogique/features/model_manager/presentation/screens/model_setup_screen.dart';
import 'package:compagnon_pedagogique/features/rag_engine/domain/document_chunk.dart';
import 'package:compagnon_pedagogique/features/rag_engine/domain/rag_repository.dart';
import 'package:compagnon_pedagogique/features/teacher_chat/data/edge_ai_llm_provider.dart';
import 'package:compagnon_pedagogique/features/teacher_chat/presentation/screens/saved_pdfs_screen.dart';
import 'package:compagnon_pedagogique/features/teacher_chat/presentation/screens/teacher_chat_screen.dart';
import 'package:compagnon_pedagogique/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class _FakePathProvider extends Fake
    with MockPlatformInterfaceMixin
    implements PathProviderPlatform {
  final String dir;
  _FakePathProvider(this.dir);

  @override
  Future<String?> getApplicationDocumentsPath() async => dir;
}

class _FakeRagRepo implements RagRepository {
  @override
  Future<void> initialize() async {}
  @override
  Future<void> initializeDatabase() async {}
  @override
  Future<List<DocumentChunk>> searchRelevantChunks(String query,
          {int limit = 3}) async =>
      const [];
  @override
  String formatChunksForPrompt(List<DocumentChunk> chunks) => '';
  @override
  Future<void> dispose() async {}
}

class _FakeModelRepo implements ModelManagerRepository {
  @override
  Future<bool> areAllModelsReady() async => true;
  @override
  Future<Directory> getModelsDirectory() async => Directory.systemTemp;
  @override
  Future<String> getModelPath(String fileName) async => '/tmp/$fileName';
  @override
  TaskEither<Failure, Map<String, ModelFileStatus>> checkModelsStatus() =>
      TaskEither.right({});
  @override
  Future<void> pauseDownload() async {}
  @override
  TaskEither<Failure, String?> importModelFromFilePicker(
          {required Function(double progress) onCopyProgress}) =>
      TaskEither.right(null);
  @override
  TaskEither<Failure, Unit> startDownload({
    required Function(String fileName, double progress, int bytes) onProgress,
    required Function(
      String fileName,
      Either<Failure, ModelDownloadState> status,
    ) onStatus,
  }) =>
      TaskEither.right(unit);
  @override
  Future<int?> getAvailableDiskSpace() async => 2500000000;
  @override
  Future<bool> hasEnoughDiskSpace({int requiredBytes = 1610612736}) async =>
      true;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;

  setUpAll(() async {
    GoogleFonts.roboto();
    GoogleFonts.robotoMono();
    await GoogleFonts.pendingFonts();
  });

  setUp(() async {
    tempDir = Directory.systemTemp.createTempSync('global_theme_test_');
    PathProviderPlatform.instance = _FakePathProvider(tempDir.path);
    await resetDependencies();
    sl.registerLazySingleton<ModelManagerRepository>(() => _FakeModelRepo());
    sl.registerFactory<ModelManagerCubit>(
      () => ModelManagerCubit(repository: sl<ModelManagerRepository>()),
    );
    sl.registerLazySingleton<ThemePreferenceStorage>(
      () => InMemoryThemePreferenceStorage(),
    );
    sl.registerLazySingleton<ThemeCubit>(
      () => ThemeCubit(storage: sl<ThemePreferenceStorage>()),
    );
  });

  tearDown(() async {
    await resetDependencies();
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  testWidgets(
      'le Mode Plein Soleil bascule globalement sur les 3 écrans via ThemeCubit',
      (tester) async {
    final provider = EdgeAiLlmProvider(
      ragRepository: _FakeRagRepo(),
      modelRepository: _FakeModelRepo(),
      fallbackStreamer: (p, fp, s) async* {
        yield 'Réponse test';
      },
    );
    final themeCubit = sl<ThemeCubit>();

    await tester.pumpWidget(
      CompagnonPedagogiqueApp(
        initialModelsReady: true,
        customLlmProvider: provider,
        customThemeCubit: themeCubit,
      ),
    );
    await tester.pump();

    // État initial Standard AA
    expect(themeCubit.isPleinSoleil, isFalse);
    expect(find.byTooltip('Mode Plein Soleil (WCAG AAA)'), findsOneWidget);

    // 1. Activer Plein Soleil depuis TeacherChatScreen
    await tester.tap(find.byTooltip('Mode Plein Soleil (WCAG AAA)'));
    await tester.pump();
    expect(themeCubit.isPleinSoleil, isTrue);

    final chatMaterialApp =
        tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(
      chatMaterialApp.theme?.extension<AppDesignTokens>()?.isPleinSoleil,
      isTrue,
    );

    // 2. Naviguer vers SavedPdfsScreen — le thème AAA est déjà actif
    await tester.tap(find.byTooltip('Fiches PDF enregistrées'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(SavedPdfsScreen), findsOneWidget);
    expect(
      tester.element(find.byType(SavedPdfsScreen)).designTokens.isPleinSoleil,
      isTrue,
    );
    expect(find.byTooltip('Désactiver le Mode Plein Soleil'), findsOneWidget);

    // Désactiver depuis SavedPdfsScreen — le thème global revient en Standard AA
    await tester.tap(find.byTooltip('Désactiver le Mode Plein Soleil'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    expect(themeCubit.isPleinSoleil, isFalse);
    expect(
      tester.element(find.byType(SavedPdfsScreen)).designTokens.isPleinSoleil,
      isFalse,
    );
    expect(
      tester
          .widget<MaterialApp>(find.byType(MaterialApp))
          .theme
          ?.extension<AppDesignTokens>()
          ?.isPleinSoleil,
      isFalse,
    );

    // Retour vers TeacherChatScreen et navigation vers ModelSetupScreen
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(TeacherChatScreen), findsOneWidget);

    await tester.tap(find.byTooltip('Paramètres & Modèles'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(ModelSetupScreen), findsOneWidget);
    expect(
      tester.element(find.byType(ModelSetupScreen)).designTokens.isPleinSoleil,
      isFalse,
    );
    expect(find.byTooltip('Mode Plein Soleil (WCAG AAA)'), findsOneWidget);

    // Activer depuis ModelSetupScreen
    await tester.tap(find.byTooltip('Mode Plein Soleil (WCAG AAA)'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    expect(themeCubit.isPleinSoleil, isTrue);
    expect(
      tester.element(find.byType(ModelSetupScreen)).designTokens.isPleinSoleil,
      isTrue,
    );
    expect(
      tester
          .widget<MaterialApp>(find.byType(MaterialApp))
          .theme
          ?.extension<AppDesignTokens>()
          ?.isPleinSoleil,
      isTrue,
    );
  });

  testWidgets(
      'TeacherChatScreen isolé dans pleinSoleilTheme sans ThemeCubit peut désactiver le mode',
      (tester) async {
    final provider = EdgeAiLlmProvider(
      ragRepository: _FakeRagRepo(),
      modelRepository: _FakeModelRepo(),
      fallbackStreamer: (p, fp, s) async* {
        yield 'Réponse test';
      },
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.pleinSoleilTheme,
        home: TeacherChatScreen(provider: provider),
      ),
    );
    await tester.pump();

    expect(find.byTooltip('Désactiver le Mode Plein Soleil'), findsOneWidget);
    await tester.tap(find.byTooltip('Désactiver le Mode Plein Soleil'));
    await tester.pump();
    expect(find.byTooltip('Mode Plein Soleil (WCAG AAA)'), findsOneWidget);
  });

  testWidgets(
      'les 3 écrans s\'affichent sans overflow à 360×640 dp et police 1.3× (AA & AAA)',
      (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final dummyPdf = File('${tempDir.path}/fiche_fractions_cm1_20261228.pdf')
      ..writeAsStringSync('pdf');

    for (final mode in AppDisplayMode.values) {
      final themeCubit = ThemeCubit(
        storage: InMemoryThemePreferenceStorage(initialMode: mode),
        initialMode: mode,
      );

      // Écran 1 : ModelSetupScreen
      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<ThemeCubit>.value(value: themeCubit),
            BlocProvider<ModelManagerCubit>(
              create: (_) => sl<ModelManagerCubit>(),
            ),
          ],
          child: MediaQuery(
            data: const MediaQueryData(
              size: Size(360, 640),
              textScaler: TextScaler.linear(1.3),
            ),
            child: MaterialApp(
              theme: AppTheme.themeFor(mode),
              home: const ModelSetupScreen(),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull, reason: 'ModelSetupScreen $mode');

      // Écran 2 : TeacherChatScreen
      final provider = EdgeAiLlmProvider(
        ragRepository: _FakeRagRepo(),
        modelRepository: _FakeModelRepo(),
        fallbackStreamer: (p, fp, s) async* {
          yield 'Réponse test';
        },
      );
      await tester.pumpWidget(
        BlocProvider<ThemeCubit>.value(
          value: themeCubit,
          child: MediaQuery(
            data: const MediaQueryData(
              size: Size(360, 640),
              textScaler: TextScaler.linear(1.3),
            ),
            child: MaterialApp(
              theme: AppTheme.themeFor(mode),
              home: TeacherChatScreen(provider: provider),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull, reason: 'TeacherChatScreen $mode');

      // Écran 3 : SavedPdfsScreen
      await tester.pumpWidget(
        BlocProvider<ThemeCubit>.value(
          value: themeCubit,
          child: MediaQuery(
            data: const MediaQueryData(
              size: Size(360, 640),
              textScaler: TextScaler.linear(1.3),
            ),
            child: MaterialApp(
              theme: AppTheme.themeFor(mode),
              home: SavedPdfsScreen(initialFiles: [dummyPdf]),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull, reason: 'SavedPdfsScreen $mode');

      await themeCubit.close();
    }
  });
}
