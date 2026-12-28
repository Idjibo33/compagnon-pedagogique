import 'package:compagnon_pedagogique/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// Bandeau d'erreur sobre et immédiatement lisible (bordures haut et bas 2 px
/// en rouge d'alerte), sans card inutile, aligné sur le prototype UX-01 validé.
class AppErrorBanner extends StatelessWidget {
  final String title;
  final String message;
  final String? retryLabel;
  final VoidCallback? onRetry;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  const AppErrorBanner({
    super.key,
    required this.title,
    required this.message,
    this.retryLabel,
    this.onRetry,
    this.secondaryLabel,
    this.onSecondary,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final hasRetry = retryLabel != null && onRetry != null;
    final hasSecondary = secondaryLabel != null && onSecondary != null;

    return Semantics(
      liveRegion: true,
      container: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: tokens.background,
          border: Border(
            top: BorderSide(color: tokens.dangerRed, width: 2),
            bottom: BorderSide(color: tokens.dangerRed, width: 2),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                color: tokens.dangerRed,
                fontSize: 14.5,
                fontWeight:
                    tokens.isPleinSoleil ? FontWeight.w800 : FontWeight.w700,
                height: 1.35,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              message,
              style: TextStyle(
                color: tokens.ink,
                fontSize: 13.5,
                fontWeight:
                    tokens.isPleinSoleil ? FontWeight.w600 : FontWeight.w400,
                height: 1.5,
              ),
            ),
            if (hasRetry || hasSecondary) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: tokens.minTouchSpacing,
                runSpacing: tokens.minTouchSpacing,
                children: [
                  if (hasRetry)
                    ElevatedButton(
                      style: AppTheme.dangerButtonStyle(tokens),
                      onPressed: onRetry,
                      child: Text(retryLabel!),
                    ),
                  if (hasSecondary)
                    OutlinedButton(
                      onPressed: onSecondary,
                      child: Text(secondaryLabel!),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
