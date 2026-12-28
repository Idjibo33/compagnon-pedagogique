import 'package:compagnon_pedagogique/core/theme/app_design_tokens.dart';
import 'package:compagnon_pedagogique/core/theme/theme_storage.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// État global du mode d'affichage (Standard AA ↔ Plein Soleil WCAG AAA)
/// partagé par les 3 écrans de Compagnon Pédagogique.
class ThemeCubit extends Cubit<AppDisplayMode> {
  final ThemePreferenceStorage _storage;

  ThemeCubit({
    required ThemePreferenceStorage storage,
    AppDisplayMode initialMode = AppDisplayMode.standard,
  })  : _storage = storage,
        super(initialMode);

  /// Indique si le Mode Plein Soleil (WCAG AAA) est actuellement actif.
  bool get isPleinSoleil => state.isPleinSoleil;

  /// Restaure la préférence sauvegardée avant l'affichage initial (`runApp`).
  Future<void> loadSavedMode() async {
    try {
      final saved = await _storage.load();
      if (!isClosed && saved != state) {
        emit(saved);
      }
    } catch (_) {
      // Conserver le mode courant si la lecture locale échoue.
    }
  }

  /// Bascule entre Mode Standard et Mode Plein Soleil puis persiste le choix.
  Future<void> togglePleinSoleil() {
    final next = state.isPleinSoleil
        ? AppDisplayMode.standard
        : AppDisplayMode.pleinSoleil;
    return setMode(next);
  }

  /// Applique explicitement [mode] puis le persiste localement.
  Future<void> setMode(AppDisplayMode mode) async {
    if (!isClosed && mode != state) {
      emit(mode);
    }
    try {
      await _storage.save(mode);
    } catch (_) {
      // L'état UI reste appliqué même si la persistance échoue.
    }
  }
}
