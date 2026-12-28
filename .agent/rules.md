# Règles de Développement pour les Agents IA (Compagnon Pédagogique)

Ces règles sont strictement contraignantes pour tout agent intervenant sur ce référentiel.

---

## 1. Stack Technique Verrouillée
- **Framework :** Flutter (Stable) + Dart 3
- **State Management :** `flutter_bloc` (utiliser prioritairement `Cubit` pour sa simplicité et concision)
- **Dependency Injection :** `get_it` via `lib/core/di/injection_container.dart`
- **Inférence Locale :** `flutter_edge_ai` + `flutter_edge_ai_llama` (Modèle GGUF `qwen2.5-1.5b-instruct-q4_k_m.gguf`)
- **RAG & Vecteurs :** `sqlite_vec` + `sqflite` (Base `assets/db/programmes_scolaires.db`, Embedding `multilingual-e5-small-q8_0.gguf`, 384 dimensions)
- **Interface Chat :** `flutter_ai_toolkit` (`LlmChatView`)
- **Export :** `pdf` + `printing` + `open_filex` + `share_plus`
- **Ne jamais remplacer ni retirer ces dépendances sans accord explicite de l'utilisateur.**

---

## 2. Principes Architecturaux (Clean Architecture Feature-First)
Chaque fonctionnalité réside dans `lib/features/<nom_feature>/` avec son découpage strict :
- `data/` : Sources de données (SQLite, fichiers locaux, repositories d'implémentation, bridges).
- `domain/` : Entités pures et interfaces abstraites de repositories (aucune dépendance à Flutter UI).
- `presentation/` : Cubits/Blocs, écrans et widgets spécialisés.

### Principes transverses (`lib/core/`) :
- `constants/` : Constantes immuables (chemins, tailles attendues, prompts).
- `theme/` : Design System v2 (`AppTheme`, `AppDesignTokens`, `ThemeCubit`, `DashedRoundedRectangleBorder`) — Standard WCAG AA (Blanc pur `#FFFFFF`, Blanc cassé `#F7F9FC`, Encre `#0F172A`, Bleu Royal `#1A6FEE`, Vert hors ligne `#15803D`, Rouge erreur `#B91C1C`) et Plein Soleil WCAG AAA global (Blanc `#FFFFFF`, Noir `#000000`, Accent `#00338D`, Vert `#0A4F23`, Erreur `#991B1B`).
- `widgets/` : Composants transverses légers (`PleinSoleilToggleButton`, `AppEmptyState`, `AppErrorBanner`).
- `utils/` : Utilitaires réutilisables (exportateur PDF, formatters).
- `di/` : Enregistrement GetIt ordonné (Singletons et Factories).

---

## 3. Contraintes d'Usage & Spécificités Rurales
- **Zéro dépendance au Cloud :** L'application doit fonctionner à 100% sans connectivité internet une fois les modèles ou la base installés.
- **Sobriété mémoire :** Ne pas charger de fichiers lourds entièrement en mémoire RAM. Toujours privilégier les flux (`Stream<List<int>>`) lors de la copie ou du streaming de tokens.
- **Résilience :** Toujours prévoir un fallback robuste (par ex. recherche textuelle/lexicale si l'extension vectorielle native est en cours d'initialisation).
- **Simplicité UI :** Maintenir les 3 écrans uniques sans surcharger de menus, formulaires complexes ou sous-arborescences.

---

## 4. Standards de Code
- Formatter systématiquement le code avec `dart format`.
- Utiliser `const` partout où c'est possible pour préserver les performances de rendu.
- Tout nouveau composant doit être documenté avec des commentaires clairs en français.

---

## 5. Workflow Obligatoire Avant Développement (Doc-First & Prototype)
Avant d'implémenter toute nouvelle fonctionnalité, tout nouvel écran ou toute refonte de design dans `lib/` :
1. **Documentation & Architecture d'abord :** Mettre à jour ou rédiger la documentation nécessaire (descriptions fonctionnelles, règles `.agent/rules.md`, schémas `.agent/architecture.md`, et ADR dans `docs/decisions/` si la décision est structurante) ainsi que le suivi Notion.
2. **Prototypage & Validation Design (`prototype`) :** Utiliser systématiquement la skill **`prototype`** (branche `UI` pour les écrans/interfaces, branche `LOGIC` pour les machines d'état et flux) afin de produire un prototype jetable permettant de discuter et valider le design avec l'utilisateur **avant** tout développement en production.
3. **Intégration propre :** Une fois le design validé, intégrer uniquement la décision finale dans `lib/` et veiller à ne laisser aucun fichier de prototype jetable sur `main`.
