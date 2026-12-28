import 'dart:io';

import 'package:compagnon_pedagogique/core/theme/app_design_tokens.dart';
import 'package:compagnon_pedagogique/core/theme/theme_cubit.dart';
import 'package:compagnon_pedagogique/core/theme/theme_storage.dart';
import 'package:flutter_test/flutter_test.dart';

class _ThrowingStorage implements ThemePreferenceStorage {
  @override
  Future<AppDisplayMode> load() async =>
      throw const FileSystemException('denied');

  @override
  Future<void> save(AppDisplayMode mode) async =>
      throw const FileSystemException('denied');
}

void main() {
  group('ThemeCubit & ThemePreferenceStorage', () {
    test('bascule entre Standard et Plein Soleil et persiste en mémoire',
        () async {
      final storage = InMemoryThemePreferenceStorage();
      final cubit = ThemeCubit(storage: storage);

      expect(cubit.state, AppDisplayMode.standard);
      expect(cubit.isPleinSoleil, isFalse);

      await cubit.togglePleinSoleil();
      expect(cubit.state, AppDisplayMode.pleinSoleil);
      expect(cubit.isPleinSoleil, isTrue);
      expect(await storage.load(), AppDisplayMode.pleinSoleil);

      await cubit.togglePleinSoleil();
      expect(cubit.state, AppDisplayMode.standard);
      expect(await storage.load(), AppDisplayMode.standard);

      await cubit.close();
    });

    test('loadSavedMode restaure le mode persisté sur disque', () async {
      final tempDir =
          Directory.systemTemp.createTempSync('theme_storage_test_');
      try {
        final storage = FileThemePreferenceStorage(
          directoryProvider: () async => tempDir,
        );
        final firstCubit = ThemeCubit(storage: storage);
        await firstCubit.setMode(AppDisplayMode.pleinSoleil);
        await firstCubit.close();

        final secondCubit = ThemeCubit(storage: storage);
        await secondCubit.loadSavedMode();
        expect(secondCubit.state, AppDisplayMode.pleinSoleil);
        await secondCubit.close();
      } finally {
        tempDir.deleteSync(recursive: true);
      }
    });

    test(
        'FileThemePreferenceStorage revient silencieusement à standard en erreur',
        () async {
      final storage = FileThemePreferenceStorage(
        directoryProvider: () async =>
            throw const FileSystemException('no dir'),
      );
      final mode = await storage.load();
      expect(mode, AppDisplayMode.standard);

      // save() ne doit pas lancer d'exception
      await storage.save(AppDisplayMode.pleinSoleil);
    });

    test('ThemeCubit gère loadSavedMode sans exception si le storage échoue',
        () async {
      final cubit = ThemeCubit(storage: _ThrowingStorage());
      await cubit.loadSavedMode();
      expect(cubit.state, AppDisplayMode.standard);
      await cubit.close();
    });

    test('ThemeCubit applique togglePleinSoleil sans exception si save échoue',
        () async {
      final cubit = ThemeCubit(storage: _ThrowingStorage());
      await cubit.togglePleinSoleil();
      expect(cubit.state, AppDisplayMode.pleinSoleil);
      expect(cubit.isPleinSoleil, isTrue);
      await cubit.close();
    });
  });
}
