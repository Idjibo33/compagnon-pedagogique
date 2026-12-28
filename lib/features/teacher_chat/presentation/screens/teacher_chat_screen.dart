import 'dart:async';

import 'package:compagnon_pedagogique/core/constants/app_constants.dart';
import 'package:compagnon_pedagogique/core/di/injection_container.dart';
import 'package:compagnon_pedagogique/core/theme/app_theme.dart';
import 'package:compagnon_pedagogique/core/theme/theme_cubit.dart';
import 'package:compagnon_pedagogique/core/utils/emoji_sanitizer.dart';
import 'package:compagnon_pedagogique/core/utils/pdf_exporter.dart';
import 'package:compagnon_pedagogique/core/widgets/plein_soleil_toggle_button.dart';
import 'package:compagnon_pedagogique/features/model_manager/presentation/screens/model_setup_screen.dart';
import 'package:compagnon_pedagogique/features/rag_engine/domain/document_chunk.dart';
import 'package:compagnon_pedagogique/features/teacher_chat/data/edge_ai_llm_provider.dart';
import 'package:compagnon_pedagogique/features/teacher_chat/presentation/screens/saved_pdfs_screen.dart';
import 'package:compagnon_pedagogique/features/teacher_chat/presentation/widgets/final_actions_bar.dart';
import 'package:compagnon_pedagogique/features/teacher_chat/presentation/widgets/generation_state_indicator.dart';
import 'package:compagnon_pedagogique/features/teacher_chat/presentation/widgets/markdown_answer_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_ai_toolkit/flutter_ai_toolkit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:open_filex/open_filex.dart';

class TeacherChatScreen extends StatefulWidget {
  final EdgeAiLlmProvider? provider;

  const TeacherChatScreen({super.key, this.provider});

  @override
  State<TeacherChatScreen> createState() => _TeacherChatScreenState();
}

class _TeacherChatScreenState extends State<TeacherChatScreen> {
  late final EdgeAiLlmProvider _provider;
  StreamSubscription<List<DocumentChunk>>? _sourcesSubscription;
  List<DocumentChunk> _activeSources = [];
  // Surcharge locale uniquement si l'écran est monté sans ThemeCubit global (tests isolés).
  bool? _localPleinSoleilOverride;

  @override
  void initState() {
    super.initState();
    _provider = widget.provider ?? sl<EdgeAiLlmProvider>();
    _provider.addListener(_onProviderUpdate);
    _sourcesSubscription = _provider.sourcesStream.listen((sources) {
      if (mounted) {
        setState(() {
          _activeSources = sources;
        });
      }
    });
  }

  void _onProviderUpdate() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _provider.removeListener(_onProviderUpdate);
    _sourcesSubscription?.cancel();
    super.dispose();
  }

  ThemeCubit? _maybeReadThemeCubit(BuildContext context) {
    try {
      return context.read<ThemeCubit>();
    } catch (_) {
      return null;
    }
  }

  bool _resolvePleinSoleil(BuildContext context) {
    return _localPleinSoleilOverride ?? context.designTokens.isPleinSoleil;
  }

  void _togglePleinSoleil(BuildContext context) {
    final cubit = _maybeReadThemeCubit(context);
    if (cubit != null) {
      cubit.togglePleinSoleil();
      return;
    }
    final current = _resolvePleinSoleil(context);
    setState(() {
      _localPleinSoleilOverride = !current;
    });
  }

  void _handleClarificationChip(String suggestion) {
    if (_provider.currentPhase == GenerationPhase.streamingTokens ||
        _provider.currentPhase == GenerationPhase.loadingModel ||
        _provider.currentPhase == GenerationPhase.retrievingCurriculum) {
      return;
    }
    try {
      HapticFeedback.lightImpact();
    } catch (_) {}
    final stream = _provider.sendMessageStream(suggestion);
    stream.listen(null, onError: (e) {
      debugPrint('[TeacherChatScreen] Erreur flux clarification: $e');
    });
  }

  void _showSourcesModal(BuildContext context) {
    final isPleinSoleil = _resolvePleinSoleil(context);
    final tokens =
        isPleinSoleil ? AppDesignTokens.pleinSoleil : AppDesignTokens.standard;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: tokens.background,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        side: BorderSide(color: tokens.lineStrong, width: tokens.borderWidth),
      ),
      builder: (ctx) {
        return DraggableScrollableSheet(
          initialChildSize: 0.55,
          minChildSize: 0.35,
          maxChildSize: 0.85,
          expand: false,
          builder: (_, scrollController) {
            return Column(
              children: [
                // Poignée de glissement
                Center(
                  child: Container(
                    margin: const EdgeInsets.only(top: 12, bottom: 8),
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: tokens.lineStrong,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),

                // En-tête de la feuille
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  child: Row(
                    children: [
                      Icon(
                        Icons.auto_stories_rounded,
                        color: tokens.accent,
                        size: 22,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Extraits des programmes officiels',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: isPleinSoleil
                                ? FontWeight.w800
                                : FontWeight.bold,
                            color: tokens.ink,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: Icon(Icons.close_rounded, color: tokens.ink),
                        onPressed: () => Navigator.of(ctx).pop(),
                      ),
                    ],
                  ),
                ),
                Divider(
                  height: tokens.borderWidth,
                  thickness: tokens.borderWidth,
                  color: tokens.line,
                ),

                // Liste des sources RAG
                Expanded(
                  child: _activeSources.isEmpty
                      ? Center(
                          child: Text(
                            'Aucun extrait pour cette requête.',
                            style: TextStyle(color: tokens.inkSecondary),
                          ),
                        )
                      : ListView.separated(
                          controller: scrollController,
                          padding: const EdgeInsets.all(16),
                          itemCount: _activeSources.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 12),
                          itemBuilder: (_, index) {
                            final chunk = _activeSources[index];
                            return Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: isPleinSoleil
                                    ? tokens.background
                                    : tokens.backgroundSubtle,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: tokens.line,
                                  width: tokens.borderWidth,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: tokens.accentSubtle,
                                          borderRadius:
                                              BorderRadius.circular(8),
                                          border: isPleinSoleil
                                              ? Border.all(
                                                  color: tokens.accent,
                                                  width: 1.5,
                                                )
                                              : null,
                                        ),
                                        child: Text(
                                          '${chunk.matiere} • ${chunk.niveau}',
                                          style: TextStyle(
                                            color: tokens.accent,
                                            fontSize: 11,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      const Spacer(),
                                      Text(
                                        'Page ${chunk.page}',
                                        style: TextStyle(
                                          color: tokens.inkSecondary,
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    chunk.content,
                                    style: TextStyle(
                                      color: tokens.ink,
                                      fontSize: 13,
                                      height: 1.45,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _exportMessageToPdf(String messageContent) async {
    try {
      // Aucun emoji ne doit atteindre le PDF, même si le modèle en produit un.
      final safeContent = stripEmojis(messageContent);

      // Déterminer un titre propre à partir du premier en-tête ou de la première ligne
      final lines = safeContent.split('\n');
      final firstHeading = lines.firstWhere(
        (line) => line.trim().isNotEmpty,
        orElse: () => 'Fiche Pédagogique',
      );
      final sanitizedTitle = firstHeading
          .replaceAll(RegExp(r'^#+\s*'), '')
          .replaceAll(RegExp(r'[\*\_]'), '')
          .trim();

      final pdfFile = await PdfExporter.generatePedagogicalPdf(
        title: sanitizedTitle,
        content: safeContent,
      );

      // Validation tactile à la confirmation d'export PDF
      try {
        unawaited(HapticFeedback.mediumImpact());
      } catch (_) {}

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppTheme.cardSurface,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: AppTheme.dividerColor),
          ),
          duration: const Duration(seconds: 5),
          content: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: const BoxDecoration(
                  color: AppTheme.statusOfflineGreenLight,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_rounded,
                  color: AppTheme.statusOfflineGreen,
                  size: 18,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Fiche PDF enregistrée',
                      style: TextStyle(
                        color: AppTheme.textDarkSlate,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    Text(
                      'Disponible dans Documents/CompagnonPedagogique/',
                      style: TextStyle(
                        color: AppTheme.textMutedSlate,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              TextButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).hideCurrentSnackBar();
                  PdfExporter.printPdf(pdfFile);
                },
                icon: const Icon(Icons.print_rounded, size: 16),
                label: const Text(
                  'Imprimer',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                ),
              ),
              IconButton(
                tooltip: 'Ouvrir',
                icon: const Icon(
                  Icons.open_in_new_rounded,
                  size: 18,
                  color: AppTheme.primaryRoyalBlue,
                ),
                onPressed: () {
                  ScaffoldMessenger.of(context).hideCurrentSnackBar();
                  OpenFilex.open(pdfFile.path);
                },
              ),
            ],
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppTheme.errorRed,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          content: Text(
            'Erreur lors de l\'export PDF : $e',
            style: const TextStyle(color: Colors.white),
          ),
        ),
      );
    }
  }

  Widget _buildClarificationChipsBar(BuildContext context) {
    final suggestions = _provider.currentClarificationSuggestions;
    if (suggestions.isEmpty) return const SizedBox.shrink();
    final isPleinSoleil = _resolvePleinSoleil(context);
    final tokens =
        isPleinSoleil ? AppDesignTokens.pleinSoleil : AppDesignTokens.standard;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: isPleinSoleil
            ? tokens.background
            : tokens.backgroundSubtle.withAlpha(245),
        border: Border(
          top: BorderSide(
            color: tokens.line,
            width: tokens.borderWidth,
          ),
          bottom: BorderSide(
            color: tokens.line,
            width: tokens.borderWidth,
          ),
        ),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (final suggestion in suggestions) ...[
              ActionChip(
                backgroundColor: tokens.chipBackground,
                elevation: 0,
                side: BorderSide(
                  color: tokens.chipBorderColor,
                  width: tokens.borderWidth,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(tokens.chipRadius),
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                label: Text(
                  suggestion,
                  style: TextStyle(
                    color: isPleinSoleil ? tokens.ink : tokens.accent,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
                onPressed: () => _handleClarificationChip(suggestion),
              ),
              const SizedBox(width: 8),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isPleinSoleil = _resolvePleinSoleil(context);
    final tokens =
        isPleinSoleil ? AppDesignTokens.pleinSoleil : AppDesignTokens.standard;
    final bgColor = isPleinSoleil ? tokens.background : tokens.backgroundSubtle;
    final borderColor = tokens.line;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(66),
        child: Container(
          decoration: BoxDecoration(
            color: tokens.background,
            border: Border(
              bottom: BorderSide(
                color: borderColor,
                width: tokens.borderWidth,
              ),
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.only(
                left: 12,
                right: 4,
                top: 6,
                bottom: 6,
              ),
              child: Row(
                children: [
                  // Logo compact ~32px
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.asset(
                      AppConstants.logoAssetPath,
                      width: 32,
                      height: 32,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: tokens.accentSubtle,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          Icons.school_rounded,
                          color: tokens.accent,
                          size: 20,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),

                  // Titre & badge "● 100% Hors Ligne"
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppConstants.appName,
                          style: TextStyle(
                            color: tokens.ink,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.3,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: tokens.offlineGreenSubtle,
                              borderRadius: BorderRadius.circular(10),
                              border: isPleinSoleil
                                  ? Border.all(
                                      color: tokens.offlineGreen,
                                      width: 1.5,
                                    )
                                  : null,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: tokens.offlineGreen,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const SizedBox(width: 6, height: 6),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '100% Hors Ligne',
                                  style: TextStyle(
                                    color: tokens.offlineGreen,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Pastille compacte Sources RAG dans l'AppBar (sans layout shift)
                  if (_activeSources.isNotEmpty) ...[
                    GestureDetector(
                      onTap: () => _showSourcesModal(context),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: isPleinSoleil
                              ? tokens.background
                              : tokens.accentSubtle,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isPleinSoleil
                                ? tokens.ink
                                : const Color(0xFFBFDBFE),
                            width: tokens.borderWidth,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.auto_stories_rounded,
                              size: 14,
                              color: tokens.accent,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              _activeSources.length > 1
                                  ? '${_activeSources.length} sources'
                                  : '1 source',
                              style: TextStyle(
                                color: tokens.accent,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                  ],

                  // Commutateur global Mode Plein Soleil (WCAG AAA, ≥ 48×48 dp)
                  PleinSoleilToggleButton(
                    isPleinSoleil: isPleinSoleil,
                    onPressed: () => _togglePleinSoleil(context),
                  ),
                  const SizedBox(width: 4),

                  // Icône dossier/PDF -> SavedPdfsScreen
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: tokens.background,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: borderColor,
                        width: tokens.borderWidth,
                      ),
                    ),
                    child: IconButton(
                      padding: EdgeInsets.zero,
                      tooltip: 'Fiches PDF enregistrées',
                      icon: Icon(
                        Icons.picture_as_pdf_outlined,
                        size: 19,
                        color: tokens.ink,
                      ),
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const SavedPdfsScreen(),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 4),

                  // Icône paramètres/stockage -> ModelSetupScreen
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: tokens.background,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: borderColor,
                        width: tokens.borderWidth,
                      ),
                    ),
                    child: IconButton(
                      padding: EdgeInsets.zero,
                      tooltip: 'Paramètres & Modèles',
                      icon: Icon(
                        Icons.tune_rounded,
                        size: 19,
                        color: tokens.ink,
                      ),
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const ModelSetupScreen(),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      body: Stack(
        children: [
          // Interface de Chat LLM fluide
          LlmChatView(
            provider: _provider,
            welcomeMessage:
                'Bonjour Maître. Décrivez le cours ou l\'exercice dont vous avez besoin.',
            suggestions: const [
              'Préparer une fiche de cours',
              'Créer des exercices corrigés',
              'Idée d\'activité pour classe double',
            ],
            style: LlmChatViewStyle(
              backgroundColor: bgColor,
              userMessageStyle: UserMessageStyle(
                textStyle: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  height: 1.4,
                  fontWeight: FontWeight.w600,
                ),
                decoration: BoxDecoration(
                  color: isPleinSoleil ? tokens.ink : tokens.accent,
                  borderRadius: const BorderRadius.all(Radius.circular(16)),
                ),
              ),
              llmMessageStyle: LlmMessageStyle(
                decoration: BoxDecoration(
                  color: tokens.background,
                  border: Border.all(
                    color: borderColor,
                    width: tokens.borderWidth,
                  ),
                  borderRadius: const BorderRadius.all(Radius.circular(20)),
                ),
              ),
            ),
            responseBuilder: (BuildContext context, String response) {
              final isActivelyGenerating =
                  _provider.isActivelyGeneratingFor(response);
              final isClarification =
                  _provider.isClarificationQuestion(response);
              final isError = _provider.currentPhase == GenerationPhase.error ||
                  response.startsWith('Le modèle d\'intelligence') ||
                  response.startsWith('Erreur');

              // Pendant la latence TTFT (réponse encore vide), afficher l'indicateur d'état
              if (response.trim().isEmpty) {
                return GenerationStateIndicator(
                  phase: _provider.currentPhase,
                  highContrast: isPleinSoleil,
                );
              }

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  MarkdownAnswerView(
                    content: response,
                    isStreaming: isActivelyGenerating,
                    highContrast: isPleinSoleil,
                  ),
                  // Afficher la barre d'outils animée à la fin de la génération (hors clarification et erreur)
                  if (!isClarification &&
                      !isActivelyGenerating &&
                      !isError) ...[
                    const SizedBox(height: 12),
                    FinalActionsBar(
                      content: response,
                      onExportPdf: () => _exportMessageToPdf(response),
                      highContrast: isPleinSoleil,
                    ),
                  ],
                ],
              );
            },
          ),

          // Puces de cadrage pédagogique interactives (Zéro Clavier) au-dessus de la saisie
          if (_provider.isAwaitingClarification &&
              _provider.currentClarificationSuggestions.isNotEmpty)
            Positioned(
              left: 0,
              right: 0,
              bottom: 74,
              child: _buildClarificationChipsBar(context),
            ),
        ],
      ),
    );
  }
}
