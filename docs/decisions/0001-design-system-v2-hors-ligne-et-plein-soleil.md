# ADR 0001 — Polices natives hors ligne et thème Plein Soleil global persistant

Pour le Design System v2 (`[UX-02]`), nous utilisons exclusivement les polices système Android natives (`Roboto` pour l'interface, `serif` natif pour les titres éditoriaux et `FontFeature.tabularFigures()` pour les tableaux et mathématiques) plutôt que d'embarquer des fichiers `.ttf` `DM Sans` / `Newsreader` (~350–500 Ko) ou d'appeler un CDN réseau. Nous portons également le **Mode Plein Soleil (WCAG AAA)** dans un `ThemeCubit` global alimenté par `ThemeExtension<AppDesignTokens>` et persisté dans un fichier drapeau local via `path_provider` (déjà présent dans le projet), préchargé avant `runApp` pour éviter tout flash visuel au démarrage.

## Considered Options

- **Embarquer `DM Sans` + `Newsreader` en local dans `assets/fonts/`** : écarté pour garder 0 Ko supplémentaire sur l'APK et limiter le risque de poids/maintenance tout en garantissant un rendu immédiat sur les appareils 4 Go RAM.
- **Charger les polices via `google_fonts` en ligne** : écarté car contraire au principe d'autonomie 100 % hors ligne.
- **Ajouter `shared_preferences` pour persister le mode d'affichage** : écarté car `pubspec.yaml` verrouille les dépendances et un simple fichier texte géré par `path_provider` suffit avec un repli mémoire silencieux en test.
- **Conserver `_isPleinSoleil` en état local par écran** : écarté car les trois écrans doivent basculer de façon cohérente et immédiate ensemble.

## Consequences

- L'apparence des titres `serif` peut varier légèrement selon la fonte serif par défaut du constructeur Android, mais le rendu reste rapide, sobre et 100 % hors ligne.
- Les anciens alias statiques `AppTheme.*` sont conservés sans `@Deprecated` jusqu'à la fin de `[UX-03]` et `[UX-04]` pour assurer une migration progressive avec 0 avertissement d'analyse statique.
