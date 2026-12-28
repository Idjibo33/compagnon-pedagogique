import 'package:compagnon_pedagogique/core/theme/app_design_tokens.dart';
import 'package:compagnon_pedagogique/core/theme/theme_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Commutateur global Mode Standard ↔ Mode Plein Soleil (WCAG AAA).
///
/// Respecte une cible tactile minimale de 48×48 dp, expose une sémantique
/// `toggled` pour les lecteurs d'écran et adopte un rendu noir/jaune inversé
/// haute visibilité lorsqu'il est actif.
///
/// Se connecte automatiquement au [ThemeCubit] global s'il est fourni dans
/// l'arbre ; accepte également [isPleinSoleil] et [onPressed] explicites pour
/// les tests widgets isolés.
class PleinSoleilToggleButton extends StatelessWidget {
  final bool? isPleinSoleil;
  final VoidCallback? onPressed;

  const PleinSoleilToggleButton({
    super.key,
    this.isPleinSoleil,
    this.onPressed,
  });

  ThemeCubit? _maybeReadThemeCubit(BuildContext context) {
    try {
      return context.watch<ThemeCubit>();
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final cubit = (isPleinSoleil == null || onPressed == null)
        ? _maybeReadThemeCubit(context)
        : null;
    final active =
        isPleinSoleil ?? cubit?.isPleinSoleil ?? tokens.isPleinSoleil;
    final tooltip = active
        ? 'Désactiver le Mode Plein Soleil'
        : 'Mode Plein Soleil (WCAG AAA)';

    return Semantics(
      button: true,
      toggled: active,
      label: tooltip,
      child: Tooltip(
        message: tooltip,
        child: SizedBox(
          width: tokens.minTouchTarget,
          height: tokens.minTouchTarget,
          child: Material(
            color:
                active ? tokens.sunToggleActiveBackground : Colors.transparent,
            borderRadius: BorderRadius.circular(tokens.buttonRadius),
            child: InkWell(
              borderRadius: BorderRadius.circular(tokens.buttonRadius),
              onTap: () {
                try {
                  HapticFeedback.lightImpact();
                } catch (_) {}
                if (onPressed != null) {
                  onPressed!();
                } else {
                  cubit?.togglePleinSoleil();
                }
              },
              child: Center(
                child: Icon(
                  active ? Icons.wb_sunny_rounded : Icons.wb_sunny_outlined,
                  size: 20,
                  color: active ? tokens.sunToggleActiveForeground : tokens.ink,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
