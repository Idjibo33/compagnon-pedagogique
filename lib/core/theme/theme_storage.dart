import 'dart:io';

import 'package:compagnon_pedagogique/core/theme/app_design_tokens.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Contrat minimal de persistance locale du mode d'affichage (Standard / Plein Soleil).
abstract interface class ThemePreferenceStorage {
  Future<AppDisplayMode> load();
  Future<void> save(AppDisplayMode mode);
}

/// Persistance légère via un fichier texte local dans le répertoire applicatif
/// (`path_provider`, aucune dépendance externe ajoutée).
///
/// En cas d'erreur d'accès disque (ex. environnement de test), revient
/// silencieusement à [AppDisplayMode.standard] sans bloquer l'application.
class FileThemePreferenceStorage implements ThemePreferenceStorage {
  static const String fileName = 'display_mode.txt';

  final Future<Directory> Function()? _directoryProvider;

  const FileThemePreferenceStorage({
    Future<Directory> Function()? directoryProvider,
  }) : _directoryProvider = directoryProvider;

  Future<File> _resolveFile() async {
    final dir =
        await (_directoryProvider ?? getApplicationDocumentsDirectory)();
    return File(p.join(dir.path, fileName));
  }

  @override
  Future<AppDisplayMode> load() async {
    try {
      final file = await _resolveFile();
      if (!await file.exists()) return AppDisplayMode.standard;
      final raw = (await file.readAsString()).trim();
      if (raw == AppDisplayMode.pleinSoleil.name) {
        return AppDisplayMode.pleinSoleil;
      }
      return AppDisplayMode.standard;
    } catch (_) {
      return AppDisplayMode.standard;
    }
  }

  @override
  Future<void> save(AppDisplayMode mode) async {
    try {
      final file = await _resolveFile();
      if (!await file.parent.exists()) {
        await file.parent.create(recursive: true);
      }
      await file.writeAsString(mode.name, flush: true);
    } catch (_) {
      // Fallback silencieux en mémoire si le stockage n'est pas disponible.
    }
  }
}

/// Implémentation en mémoire pour les tests unitaires et widgets.
class InMemoryThemePreferenceStorage implements ThemePreferenceStorage {
  AppDisplayMode _mode;

  InMemoryThemePreferenceStorage({
    AppDisplayMode initialMode = AppDisplayMode.standard,
  }) : _mode = initialMode;

  @override
  Future<AppDisplayMode> load() async => _mode;

  @override
  Future<void> save(AppDisplayMode mode) async {
    _mode = mode;
  }
}
