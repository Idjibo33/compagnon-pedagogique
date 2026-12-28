import 'package:compagnon_pedagogique/core/theme/app_design_tokens.dart';
import 'package:flutter/material.dart';

/// État vide sobre et sans card inutile, aligné sur le Design System v2.
///
/// Compatible `360×640 dp`, `textScaleFactor` jusqu'à `1.3×`, Modes Standard
/// (AA) et Plein Soleil (AAA) avec cible d'action ≥ 48 dp.
class AppEmptyState extends StatelessWidget {
  final String title;
  final String description;
  final IconData? icon;
  final String? actionLabel;
  final VoidCallback? onAction;

  const AppEmptyState({
    super.key,
    required this.title,
    required this.description,
    this.icon,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 36,
                color: tokens.inkSecondary,
              ),
              const SizedBox(height: 12),
            ],
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: tokens.ink,
                fontSize: 16,
                fontWeight:
                    tokens.isPleinSoleil ? FontWeight.w800 : FontWeight.w700,
                height: 1.3,
              ),
            ),
            const SizedBox(height: 8),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 280),
              child: Text(
                description,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: tokens.inkSecondary,
                  fontSize: 13.5,
                  fontWeight:
                      tokens.isPleinSoleil ? FontWeight.w600 : FontWeight.w400,
                  height: 1.5,
                ),
              ),
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: onAction,
                child: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
