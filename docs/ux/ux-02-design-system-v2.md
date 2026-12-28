# [UX-02] Spécification du Design System v2 & Thème Plein Soleil (WCAG AAA)

> **Statut :** ✅ Validé & Implémenté (Sprint 1 — Refonte UX/UI & Identité Terrain Rural)
> **Sources de vérité :** [`PRODUCT.md`](../../PRODUCT.md), [`docs/ux/ux-01-audit-parcours.md`](./ux-01-audit-parcours.md), [`prototypes/ux01_final/style.css`](../../prototypes/ux01_final/style.css), [`GLOSSARY.md`](../../GLOSSARY.md).

---

## 1. Principes Directeurs

1. **Sobriété institutionnelle (zéro card inutile, zéro emoji, zéro jargon) :**
   La hiérarchie visuelle repose sur la typographie, l'espace blanc et des filets nets (`1 px` en Standard AA, `2 px` noirs en Plein Soleil AAA), jamais sur des ombres portées ou des boîtes empilées.
2. **Double mode global aux 3 écrans :**
   Le basculement **Mode Standard (WCAG AA ≥ 4,5:1)** ↔ **Mode Plein Soleil (WCAG AAA ≥ 7:1)** est porté au sommet de l'application (`ThemeCubit`) et persiste hors ligne entre deux lancements.
3. **Ergonomie terrain rural (`360×640 dp`, 4 Go RAM, 100 % hors ligne) :**
   - Cibles tactiles minimales : **≥ 48×48 dp**, espacement minimal **≥ 8 dp**.
   - Support `textScaleFactor` jusqu'à **1.3×** sans overflow horizontal ni troncature critique.
   - **Polices locales 100 % hors ligne** : `Roboto` (sans-serif Android natif) pour l'UI, `serif` système pour les titres éditoriaux (`greeting`, `docTitle`), `FontFeature.tabularFigures()` pour les chiffres, tableaux pédagogiques et mathématiques. Aucun appel réseau, 0 Ko ajouté à l'APK.

---

## 2. Tokens Sémantiques de Couleurs (AA vs AAA)

| Token (`AppDesignTokens`) | Mode Standard (WCAG AA) | Mode Plein Soleil (WCAG AAA) | Usage |
| :--- | :--- | :--- | :--- |
| `background` | `#FFFFFF` | `#FFFFFF` | Fond principal des écrans et AppBar |
| `backgroundSubtle` | `#F7F9FC` | `#FFFFFF` | Fond discret (champ de saisie, en-tête tableau, bandeau USB) |
| `surfaceMuted` | `#F1F5F9` | `#FFFFFF` | Survol discret, bulle requête enseignant |
| `ink` | `#0F172A` | `#000000` | Texte principal, titres |
| `inkSecondary` | `#475569` | `#000000` | Métadonnées, descriptions, aides |
| `inkTertiary` | `#64748B` | `#111827` | Libellés inactifs, onglets non sélectionnés |
| `accent` | `#1A6FEE` | `#00338D` | Accent unique Bleu Royal / Bleu Nuit AAA (≥ 7:1 sur blanc) |
| `onAccent` | `#FFFFFF` | `#FFFFFF` | Texte/icône sur fond `accent` |
| `accentSubtle` | `#E8F1FD` | `#FFFFFF` | Conteneur d'accent discret |
| `offlineGreen` | `#15803D` | `#0A4F23` | Statut 100 % hors ligne, validation, `Corrigé` AA |
| `offlineGreenSubtle` | `#DCFCE7` | `#FFFFFF` | Conteneur de confirmation discret |
| `dangerRed` | `#B91C1C` | `#991B1B` | Erreurs critiques, disque plein, suppression |
| `dangerRedSubtle` | `#FEF2F2` | `#FFFFFF` | Fond discret d'alerte erreur |
| `line` | `#E2E8F0` | `#000000` | Séparateurs standards (`1 px` AA / `2 px` AAA) |
| `lineStrong` | `#CBD5E1` | `#000000` | Bordures de champs, boutons secondaires, puces, tableaux |
| `sunToggleActiveBackground` | `#000000` | `#000000` | Fond du commutateur Plein Soleil actif |
| `sunToggleActiveForeground` | `#FDE047` | `#FDE047` | Icône du commutateur Plein Soleil actif |

### Règles de Contraste Vérifiées
- **Mode Standard (AA) :** `#0F172A` / `#FFFFFF` (17,9:1), `#475569` / `#FFFFFF` (7,6:1), `#1A6FEE` / `#FFFFFF` (4,7:1), `#15803D` / `#FFFFFF` (5,1:1), `#B91C1C` / `#FFFFFF` (6,5:1).
- **Mode Plein Soleil (AAA) :** `#000000` / `#FFFFFF` (21:1), `#00338D` / `#FFFFFF` (11,5:1), `#0A4F23` / `#FFFFFF` (9,8:1), `#991B1B` / `#FFFFFF` (7,9:1), `#FFFFFF` / `#000000` (21:1).

---

## 3. Métriques, Bordures & États Désactivés

| Métrique | Mode Standard (AA) | Mode Plein Soleil (AAA) |
| :--- | :--- | :--- |
| `borderWidth` | `1.0 dp` | `2.0 dp` |
| `minTouchTarget` | `48.0 dp` | `48.0 dp` |
| `minTouchSpacing` | `8.0 dp` | `8.0 dp` |
| `buttonRadius` / `chipRadius` | `10.0 dp` | `10.0 dp` |
| `composerRadius` | `12.0 dp` | `12.0 dp` |
| `tabIndicatorHeight` | `2.5 dp` | `3.0 dp` |
| `mathFractionBarThickness` | `1.5 dp` | `2.0 dp` |
| Boutons désactivés | Fond neutre lisible, bordure `line` | **Zéro faible opacité (`opacity: 1.0`)**, fond `#FFFFFF`, texte `#000000`, bordure pointillée `2 px` noire (`DashedRoundedRectangleBorder`) |

---

## 4. Échelle Typographique Hors Ligne

| Style (`AppDesignTokens` / `TextTheme`) | Famille | Taille | Graisse AA | Graisse AAA | Interligne / Features |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `greetingStyle` | `serif` | `23 sp` | `w500` | `w700` | `1.24`, tracking `-0.4` |
| `docTitleStyle` | `serif` | `21 sp` | `w600` | `w800` | `1.22`, tracking `-0.4` |
| `headlineLarge` | sans-serif | `26 sp` | `w700` | `w900` | tracking `-0.5` |
| `headlineMedium` | sans-serif | `20 sp` | `w700` | `w800` | tracking `-0.3` |
| `titleLarge` | sans-serif | `18 sp` | `w600` | `w800` | — |
| `titleMedium` | sans-serif | `16 sp` | `w700` | `w800` | tracking `-0.2` |
| `proseStyle` | sans-serif | `14.5 sp` | `w400` | `w600` | `1.56` |
| `sectionLabelStyle` | sans-serif | `13.5 sp` | `w700` | `w800` | couleur `accent` (AA) / `#000000` (AAA) |
| `docMetaStyle` | sans-serif | `13 sp` | `w400` | `w600` | `tabularFigures()` |
| `tableHeaderStyle` | sans-serif | `13 sp` | `w700` | `w800` | `tabularFigures()` |
| `tableCellStyle` | sans-serif | `13 sp` | `w400` | `w600` | `1.42`, `tabularFigures()` |
| `mathInlineStyle` | sans-serif | `14.5 sp` | `w700` | `w800` | `tabularFigures()` |
| `mathStripStyle` | sans-serif | `15 sp` | `w600` | `w700` | `tabularFigures()` |

---

## 5. Tokens Spécialisés pour `[UX-03]` et `[UX-04]`

- **Onglets soulignés (`Tout | Objectifs | Déroulement | Exercices | Corrigé`) :**
  Indicateur inférieur de `2.5 dp` en `accent` (AA) ou `3.0 dp` en `#000000` (AAA), hauteur minimale `48 dp`.
- **Puces *Zéro Clavier* (`CP`–`CM2`, `Double niveau`) :**
  Fond `background`, bordure `lineStrong` (`1 px` AA / `2 px` AAA), texte `ink`, rayon `10 dp`, hauteur minimale `48 dp`.
- **Tableaux Markdown pédagogiques :**
  En-tête `#F7F9FC` / `#0F172A` sans bordures verticales internes en AA ; en-tête inversé `#000000` / `#FFFFFF` avec quadrillage complet `2 px` noir (`tableShowVerticalBorders: true`) en AAA.
- **Signes mathématiques (`< = > × ÷` et fractions) :**
  Chiffres tabulaires (`FontFeature.tabularFigures()`), barre de fraction `1.5 dp` (AA) / `2.0 dp` (AAA).
- **Bandeau `Corrigé` :**
  Standard : fond transparent, texte `#15803D`, libellé `'Corrigé (masqué face aux élèves)'`.
  Plein Soleil AAA : fond `#000000` inversé, texte `#FFFFFF`, libellé `'CORRIGÉ — ENSEIGNANT'`.
- **Bulle de requête enseignant :**
  Standard : fond `#F1F5F9`, texte `#0F172A`, bordure `#E2E8F0` `1 px`.
  Plein Soleil AAA : fond `#000000` inversé, texte `#FFFFFF`, bordure `#000000` `2 px`.

---

## 6. Composants Transverses (`lib/core/widgets/`)

1. **`PleinSoleilToggleButton`** : bouton d'AppBar `48×48 dp`, `Semantics(button: true, toggled: ...)`, retour haptique léger, style inversé noir/jaune actif. Se connecte automatiquement au `ThemeCubit` (ou accepte `isPleinSoleil` / `onPressed` explicites en test isolé).
2. **`AppEmptyState`** : état vide centré sans card (icône optionnelle, titre, description sobre, action principale optionnelle ≥ 48 dp), sans overflow sur `360 dp` / `1.3×`.
3. **`AppErrorBanner`** : bandeau d'erreur bordé haut et bas `2 px` (`dangerRed`), `Semantics(liveRegion: true)`, titre, description, action principale `dangerButtonStyle` et action secondaire optionnelle `OutlinedButton`, sans overflow sur `360 dp` / `1.3×`.

---

## 7. Architecture d'État Global (`ThemeCubit`)

- **`AppDisplayMode`** (`standard`, `pleinSoleil`) stocké dans `display_mode.txt` via `path_provider` (`ThemePreferenceStorage`), avec fallback silencieux en mémoire (`InMemoryThemePreferenceStorage` pour les tests).
- **`ThemeCubit`** enregistré en `LazySingleton` dans `get_it`, préchargé avant `runApp(...)` dans `lib/main.dart` (zéro flash visuel au démarrage), et injecté dans `MultiBlocProvider` autour de `MaterialApp`.
- **Migration *expand-contract* :** Les constantes statiques v1 d'`AppTheme` restent exposées en alias sans `@Deprecated` pendant la transition vers `[UX-03]` et `[UX-04]`, afin de maintenir `flutter analyze` à `0 warning`.
