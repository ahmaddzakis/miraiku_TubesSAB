import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/game_manager.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/repository/local_repository.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_shadows.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/app_badge.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_progress_bar.dart';
import '../../core/widgets/app_snackbar.dart';
import '../../data/simulation/exam_config.dart';
import '../../data/simulation/simulation_bank_loader.dart';
import 'screen_simulation_history.dart';
import 'screen_simulation_test.dart';
import 'simulation_history_codec.dart';
import 'simulation_session_engine.dart';
import 'simulation_session_storage.dart';

class SimulationScreen extends StatefulWidget {
  const SimulationScreen({super.key});

  @override
  State<SimulationScreen> createState() => _SimulationScreenState();
}

class _SimulationScreenState extends State<SimulationScreen> {
  static const int _unlockCostXp = ExamConfig.minXpToUnlock;
  static const int _sessionCostXp = ExamConfig.ticketCostXp;
  static const int _maxScore = ExamConfig.maxScore;
  static const int _passingScore = ExamConfig.passingScore;

  bool _isUnlocked = false;
  bool _isLoading = true;
  bool _isProcessing = false;
  ActiveSimulationSession? _activeSession;

  @override
  void initState() {
    super.initState();
    _loadInitialState();
  }

  Future<void> _loadInitialState() async {
    await Future.wait([
      _checkUnlockStatus(),
      _checkActiveSession(),
    ]);
  }

  Future<void> _checkUnlockStatus() async {
    Map<String, dynamic> meta = {};
    if (!GameManager.isDevSession) {
      User? user;
      try {
        user = Supabase.instance.client.auth.currentUser;
      } catch (_) {}
      meta = user?.userMetadata ?? {};
    }
    if (meta.isEmpty) {
      meta = await LocalRepository.getUserProgress();
    }
    if (!mounted) return;
    setState(() {
      _isUnlocked = meta['unlocked_sim_n5'] ?? false;
      _isLoading = false;
    });
  }

  Future<void> _checkActiveSession() async {
    final session = await SimulationSessionStorage.load();
    if (!mounted) return;
    setState(() {
      _activeSession =
          (session != null && session.phase != ExamSessionPhase.completed)
              ? session
              : null;
    });
  }

  Future<void> _resumeActiveSession() async {
    final session = _activeSession;
    if (session == null || _isProcessing) return;
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SimulationTestScreen(resumeSession: session),
      ),
    );
    await _checkActiveSession();
  }

  Future<void> _handleSimulationAction() async {
    if (_isProcessing) return;

    if (!_isUnlocked) {
      setState(() => _isProcessing = true);
      try {
        if (globalXP.value < _unlockCostXp) {
          AppSnackbar.showError(
            context,
            AppLocalizations.simNotEnoughXpToUnlock(),
          );
          return;
        }

        final bool success = await GameManager.spendXP(
          _unlockCostXp,
          extraData: {'unlocked_sim_n5': true},
        );

        if (success) {
          setState(() => _isUnlocked = true);
          if (mounted) {
            AppSnackbar.showSuccess(
              context,
              AppLocalizations.simUnlockedSuccessMessage(),
            );
          }
        }
      } catch (e) {
        if (mounted) {
          AppSnackbar.showError(
            context,
            AppLocalizations.simErrorMessage(e),
          );
        }
      } finally {
        if (mounted) setState(() => _isProcessing = false);
      }
    } else {
      if (_activeSession != null) {
        await _resumeActiveSession();
        return;
      }

      if (globalXP.value < _sessionCostXp) {
        AppSnackbar.showError(
          context,
          AppLocalizations.simNotEnoughXpToStart(),
        );
        return;
      }

      _showStartConfirmation();
    }
  }

  void _showStartConfirmation() {
    final bool isDark = globalDarkMode.value;
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    final Color primaryColor =
        isDark ? AppColors.primaryDark : AppColors.primaryLight;
    final Color secondaryColor =
        isDark ? AppColors.secondaryDark : AppColors.secondaryLight;
    final Color warningColor =
        isDark ? AppColors.warningDark : AppColors.warningLight;
    final Color surfaceColor =
        isDark ? AppColors.surfaceDark : AppColors.surfaceLight;
    final Color variantColor =
        isDark ? AppColors.surfaceVariantDark : AppColors.surfaceVariantLight;
    final Color borderColor =
        isDark ? AppColors.borderDark : AppColors.borderLight;
    final Color textColor =
        isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
    final Color subTextColor =
        isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;
    final int remainingXp = math.max(0, globalXP.value - _sessionCostXp);

    showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      barrierColor: Colors.black.withValues(alpha: 0.56),
      transitionDuration: reduceMotion ? Duration.zero : AppSpacing.animFast,
      pageBuilder: (dialogContext, _, _) {
        return SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.lg,
              ),
              child: Material(
                type: MaterialType.transparency,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppSpacing.maxDialogWidth,
                  ),
                  child: Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: surfaceColor,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusXxl),
                      border: Border.all(color: borderColor),
                      boxShadow: AppShadows.dialog(isDark),
                    ),
                    child: SingleChildScrollView(
                      physics: const ClampingScrollPhysics(),
                      padding: const EdgeInsets.all(AppSpacing.xl),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Clean 1-line header: Briefing Badge + Close button
                          Row(
                            children: [
                              Expanded(
                                child: Align(
                                  alignment: Alignment.centerLeft,
                                  child: AppBadge(
                                    label: AppLocalizations.simBriefingBadge(),
                                    icon: Icons.assignment_turned_in_rounded,
                                    color: primaryColor,
                                  ),
                                ),
                              ),
                              Semantics(
                                button: true,
                                label: AppLocalizations.cancelLabel(),
                                child: SizedBox(
                                  width: AppSpacing.minTapTarget,
                                  height: AppSpacing.minTapTarget,
                                  child: IconButton(
                                    onPressed: () =>
                                        Navigator.pop(dialogContext),
                                    icon: Icon(
                                      Icons.close_rounded,
                                      color: subTextColor,
                                    ),
                                    style: IconButton.styleFrom(
                                      backgroundColor:
                                          variantColor.withValues(alpha: 0.7),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.sm),

                          Text(
                            AppLocalizations.simReadyToStartTitle(),
                            style: AppTextStyles.headlineMedium.copyWith(
                              color: textColor,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xxs),
                          Text(
                            AppLocalizations.simReadyToStartSubtitle(),
                            style: AppTextStyles.bodyMedium.copyWith(
                              color: subTextColor,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.lg),

                          // Transparent 3-row briefing summary
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(AppSpacing.md),
                            decoration: BoxDecoration(
                              color: variantColor,
                              borderRadius:
                                  BorderRadius.circular(AppSpacing.radiusLg),
                              border: Border.all(color: borderColor),
                            ),
                            child: Column(
                              children: [
                                _BriefingRow(
                                  icon: Icons.timer_outlined,
                                  iconColor: primaryColor,
                                  title: AppLocalizations.simRuleDurationTitle(),
                                  subtitle:
                                      AppLocalizations.simRuleDurationSubtitle(),
                                  textColor: textColor,
                                  subTextColor: subTextColor,
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: AppSpacing.sm,
                                  ),
                                  child: Divider(height: 1, color: borderColor),
                                ),
                                _BriefingRow(
                                  icon: Icons.verified_outlined,
                                  iconColor: secondaryColor,
                                  title:
                                      AppLocalizations.simRulePassScoreTitle(),
                                  subtitle: AppLocalizations
                                      .simRulePassScoreSubtitle(),
                                  textColor: textColor,
                                  subTextColor: subTextColor,
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: AppSpacing.sm,
                                  ),
                                  child: Divider(height: 1, color: borderColor),
                                ),
                                _BriefingRow(
                                  icon: Icons.bolt_rounded,
                                  iconColor: warningColor,
                                  title: AppLocalizations.simRuleTicketTitle(),
                                  subtitle: AppLocalizations
                                      .simBriefingBalanceNote(remainingXp),
                                  textColor: textColor,
                                  subTextColor: subTextColor,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xl),

                          Row(
                            children: [
                              Expanded(
                                child: AppButton(
                                  label: AppLocalizations.cancelLabel(),
                                  variant: AppButtonVariant.ghost,
                                  height: AppSpacing.minTapTarget,
                                  onPressed: () => Navigator.pop(dialogContext),
                                ),
                              ),
                              const SizedBox(width: AppSpacing.md),
                              Expanded(
                                child: AppButton(
                                  label: AppLocalizations.simStartExamAction(),
                                  icon: Icons.play_arrow_rounded,
                                  height: AppSpacing.minTapTarget,
                                  onPressed: () async {
                                    Navigator.pop(dialogContext);

                                    // Guard before deducting 100 XP so Release mode
                                    // never spends XP while question bank awaits review.
                                    if (!SimulationQuestionBank.canGenerateExam(
                                      includeUnreviewed: kDebugMode,
                                    )) {
                                      if (mounted) {
                                        AppSnackbar.showError(
                                          context,
                                          AppLocalizations
                                              .simBankNotReadyError(),
                                        );
                                      }
                                      return;
                                    }

                                    setState(() => _isProcessing = true);

                                    try {
                                      final bool success =
                                          await GameManager.spendXP(
                                        _sessionCostXp,
                                      );

                                      if (success && mounted) {
                                        await Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) =>
                                                const SimulationTestScreen(),
                                          ),
                                        );
                                        await _checkActiveSession();
                                      } else if (!success && mounted) {
                                        AppSnackbar.showError(
                                          context,
                                          AppLocalizations
                                              .simNotEnoughXpToStart(),
                                        );
                                      }
                                    } catch (e) {
                                      if (mounted) {
                                        AppSnackbar.showError(
                                          context,
                                          AppLocalizations.simErrorMessage(e),
                                        );
                                      }
                                    } finally {
                                      if (mounted) {
                                        setState(() => _isProcessing = false);
                                      }
                                    }
                                  },
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
      transitionBuilder: (_, animation, _, child) {
        if (reduceMotion) return child;
        final CurvedAnimation curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.94, end: 1.0).animate(curved),
            child: child,
          ),
        );
      },
    );
  }

  void _openHistoryScreen() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const SimulationHistoryScreen(),
      ),
    );
  }

  int _computeBestScore(List<dynamic> historyList) {
    int bestScore = 0;
    for (final item in historyList) {
      if (item is Map) {
        final map = Map<String, dynamic>.from(item);
        if (!SimulationHistoryCodec.isV2Entry(map)) continue;
        final int points = (map['totalPoints'] as num?)?.toInt() ?? 0;
        if (points > bestScore) bestScore = points;
      }
    }
    return bestScore.clamp(0, _maxScore);
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primaryLight),
      );
    }

    final media = MediaQuery.of(context);
    final bool isTablet = media.size.width > 600;

    return ValueListenableBuilder<bool>(
      valueListenable: globalDarkMode,
      builder: (context, isDark, _) {
        return ValueListenableBuilder<String>(
          valueListenable: globalLanguage,
          builder: (context, lang, _) {
            return ValueListenableBuilder<int>(
              valueListenable: globalXP,
              builder: (context, currentXp, _) {
                return ValueListenableBuilder<List<dynamic>>(
                  valueListenable: globalSimulationHistory,
                  builder: (context, historyList, _) {
                    final Color bgColor = isDark
                        ? AppColors.backgroundDark
                        : AppColors.backgroundLight;
                    final Color textColor = isDark
                        ? AppColors.textPrimaryDark
                        : AppColors.textPrimaryLight;
                    final Color subTextColor = isDark
                        ? AppColors.textSecondaryDark
                        : AppColors.textSecondaryLight;
                    final Color primaryColor = isDark
                        ? AppColors.primaryDark
                        : AppColors.primaryLight;
                    final Color secondaryColor = isDark
                        ? AppColors.secondaryDark
                        : AppColors.secondaryLight;
                    final Color successColor = isDark
                        ? AppColors.successDark
                        : AppColors.successLight;
                    final Color warningColor = isDark
                        ? AppColors.warningDark
                        : AppColors.warningLight;
                    final int bestScore = _computeBestScore(historyList);

                    return Scaffold(
                      backgroundColor: bgColor,
                      body: SafeArea(
                        child: RefreshIndicator(
                          color: primaryColor,
                          onRefresh: () async {
                            await _loadInitialState();
                            await GameManager.syncToCloud();
                          },
                          child: SingleChildScrollView(
                            physics: const AlwaysScrollableScrollPhysics(
                              parent: BouncingScrollPhysics(),
                            ),
                            padding: EdgeInsets.fromLTRB(
                              isTablet ? AppSpacing.huge : AppSpacing.lg,
                              AppSpacing.md,
                              isTablet ? AppSpacing.huge : AppSpacing.lg,
                              AppSpacing.huge,
                            ),
                            child: Center(
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: AppSpacing.maxContentWidth,
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Interrupted Exam Resume Banner (Priority #1)
                                    if (_activeSession != null) ...[
                                      _buildResumeBannerCard(
                                        isDark: isDark,
                                        textColor: textColor,
                                        subTextColor: subTextColor,
                                        warningColor: warningColor,
                                      ),
                                      const SizedBox(height: AppSpacing.md),
                                    ],

                                    // Card 1: Unified Hero + Adaptive Progress + Primary Action
                                    _buildUnifiedHeroCard(
                                      isDark: isDark,
                                      textColor: textColor,
                                      subTextColor: subTextColor,
                                      primaryColor: primaryColor,
                                      secondaryColor: secondaryColor,
                                      successColor: successColor,
                                      warningColor: warningColor,
                                      historyCount: historyList.length,
                                      bestScore: bestScore,
                                      currentXp: currentXp,
                                    ),
                                    const SizedBox(height: AppSpacing.lg),

                                    // Card 2 & Card 3: Exam Flow (1 -> 2) + Guidelines
                                    if (isTablet)
                                      Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Expanded(
                                            flex: 6,
                                            child: _buildExamFlowCard(
                                              isDark: isDark,
                                              textColor: textColor,
                                              subTextColor: subTextColor,
                                              primaryColor: primaryColor,
                                              secondaryColor: secondaryColor,
                                            ),
                                          ),
                                          const SizedBox(width: AppSpacing.lg),
                                          Expanded(
                                            flex: 5,
                                            child: _buildGuidelinesCard(
                                              isDark: isDark,
                                              textColor: textColor,
                                              subTextColor: subTextColor,
                                              primaryColor: primaryColor,
                                              secondaryColor: secondaryColor,
                                              successColor: successColor,
                                            ),
                                          ),
                                        ],
                                      )
                                    else ...[
                                      _buildExamFlowCard(
                                        isDark: isDark,
                                        textColor: textColor,
                                        subTextColor: subTextColor,
                                        primaryColor: primaryColor,
                                        secondaryColor: secondaryColor,
                                      ),
                                      const SizedBox(height: AppSpacing.lg),
                                      _buildGuidelinesCard(
                                        isDark: isDark,
                                        textColor: textColor,
                                        subTextColor: subTextColor,
                                        primaryColor: primaryColor,
                                        secondaryColor: secondaryColor,
                                        successColor: successColor,
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _buildResumeBannerCard({
    required bool isDark,
    required Color textColor,
    required Color subTextColor,
    required Color warningColor,
  }) {
    return AppCard(
      borderColor: warningColor.withValues(alpha: 0.55),
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color: warningColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                ),
                child: Icon(
                  Icons.restore_rounded,
                  color: warningColor,
                  size: AppSpacing.xl,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppLocalizations.simResumeBannerTitle(),
                      style: AppTextStyles.titleMedium.copyWith(
                        color: textColor,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      AppLocalizations.simResumeBannerSubtitle(),
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: subTextColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          AppButton(
            label: AppLocalizations.simResumeCta(),
            icon: Icons.play_arrow_rounded,
            height: AppSpacing.minTapTarget,
            onPressed: _resumeActiveSession,
          ),
        ],
      ),
    );
  }

  Widget _buildUnifiedHeroCard({
    required bool isDark,
    required Color textColor,
    required Color subTextColor,
    required Color primaryColor,
    required Color secondaryColor,
    required Color successColor,
    required Color warningColor,
    required int historyCount,
    required int bestScore,
    required int currentXp,
  }) {
    final bool hasPassedBest = bestScore >= _passingScore;
    final Color progressColor = hasPassedBest ? successColor : primaryColor;
    final double scoreProgress = (bestScore / _maxScore).clamp(0.0, 1.0);
    final double unlockProgress = (currentXp / _unlockCostXp).clamp(0.0, 1.0);
    final int actionCost = _isUnlocked ? _sessionCostXp : _unlockCostXp;

    final Color cardTint = isDark
        ? AppColors.primaryContainerDark.withValues(alpha: 0.28)
        : AppColors.primaryContainerLight.withValues(alpha: 0.45);
    final Color surfaceColor =
        isDark ? AppColors.surfaceDark : AppColors.surfaceLight;
    final Color insetSurface = isDark
        ? AppColors.surfaceVariantDark.withValues(alpha: 0.78)
        : AppColors.surfaceLight.withValues(alpha: 0.9);
    final Color borderColor =
        isDark ? AppColors.borderDark : AppColors.borderLight;
    final Color buttonBg = _isUnlocked
        ? (isDark ? AppColors.bannerPrimaryDark : AppColors.primaryLight)
        : (isDark
            ? AppColors.surfaceContainerHighDark
            : AppColors.textSecondaryLight);

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [cardTint, surfaceColor],
        ),
        borderRadius: BorderRadius.circular(AppSpacing.radiusXxl),
        border: Border.all(
          color: primaryColor.withValues(alpha: isDark ? 0.28 : 0.2),
        ),
        boxShadow: AppShadows.card(isDark),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          // Subtle Japanese Kanji watermark ("試験" - Exam)
          Positioned(
            right: AppSpacing.md,
            top: 42,
            child: IgnorePointer(
              child: Opacity(
                opacity: isDark ? 0.045 : 0.055,
                child: Text(
                  '試験',
                  style: AppTextStyles.japaneseHero.copyWith(
                    color: primaryColor,
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Row: Single-line Format Badge + Compact History Button (never wraps)
                Row(
                  children: [
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: AppBadge(
                          label: AppLocalizations.simCompactFormatBadge(),
                          icon: Icons.verified_rounded,
                          color: primaryColor,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    _buildCompactHistoryButton(
                      isDark: isDark,
                      textColor: textColor,
                      primaryColor: primaryColor,
                      borderColor: borderColor,
                      historyCount: historyCount,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),

                // Title
                Text(
                  AppLocalizations.simTitle(),
                  style: AppTextStyles.headlineLarge.copyWith(
                    fontSize: 24,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),

                // Clean 3-Column Metric Strip (zero repeated badges)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.md,
                  ),
                  decoration: BoxDecoration(
                    color: insetSurface,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                    border: Border.all(
                      color: borderColor.withValues(alpha: 0.9),
                    ),
                  ),
                  child: IntrinsicHeight(
                    child: Row(
                      children: [
                        Expanded(
                          child: _HeroMetricCell(
                            value: '${ExamConfig.totalQuestions}',
                            label: AppLocalizations.simMetricQuestionsLabel(),
                            valueColor: textColor,
                            labelColor: subTextColor,
                          ),
                        ),
                        VerticalDivider(
                          width: AppSpacing.md,
                          thickness: 1,
                          color: borderColor,
                        ),
                        Expanded(
                          child: _HeroMetricCell(
                            value: AppLocalizations.simSummaryPillTime(),
                            label: AppLocalizations.simMetricDurationLabel(),
                            valueColor: primaryColor,
                            labelColor: subTextColor,
                          ),
                        ),
                        VerticalDivider(
                          width: AppSpacing.md,
                          thickness: 1,
                          color: borderColor,
                        ),
                        Expanded(
                          child: _HeroMetricCell(
                            value: '$_passingScore/$_maxScore',
                            label: AppLocalizations.simMetricPassLabel(),
                            valueColor: successColor,
                            labelColor: subTextColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),

                // Adaptive Progress Strip (Locked XP Readiness vs Unlocked Best Score)
                if (!_isUnlocked) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: insetSurface,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                      border: Border.all(
                        color: primaryColor.withValues(alpha: 0.25),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.lock_outline_rounded,
                              size: 16,
                              color: primaryColor,
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            Expanded(
                              child: Text(
                                AppLocalizations.simXpReadinessLabel(),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.labelLarge.copyWith(
                                  color: textColor,
                                ),
                              ),
                            ),
                            Text(
                              '$currentXp / $_unlockCostXp XP',
                              style: AppTextStyles.labelLarge.copyWith(
                                color: primaryColor,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        AppProgressBar(
                          progress: unlockProgress,
                          height: AppSpacing.xs,
                          color: primaryColor,
                          semanticLabel:
                              AppLocalizations.simUnlockProgressSemantics(),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          AppLocalizations.simUnlockRequirementInfo(),
                          style: AppTextStyles.labelSmall.copyWith(
                            color: subTextColor,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.1,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                ] else ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: insetSurface,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                      border: Border.all(
                        color: progressColor.withValues(alpha: 0.28),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: double.infinity,
                          child: Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: AppSpacing.xs,
                            runSpacing: AppSpacing.xxs,
                            children: [
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.emoji_events_rounded,
                                    size: 18,
                                    color: progressColor,
                                  ),
                                  const SizedBox(width: AppSpacing.xs),
                                  Flexible(
                                    child: Text(
                                      '${AppLocalizations.simBestScoreTitle()}: $bestScore / $_maxScore',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTextStyles.labelLarge.copyWith(
                                        color: textColor,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              AppBadge(
                                label: hasPassedBest
                                    ? AppLocalizations.simPassedBadge()
                                    : AppLocalizations.simPassTargetBadge(),
                                icon: hasPassedBest
                                    ? Icons.check_circle_rounded
                                    : Icons.flag_rounded,
                                color: progressColor,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.xs,
                                  vertical: 3,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        AppProgressBar(
                          progress: scoreProgress,
                          height: AppSpacing.xs,
                          color: progressColor,
                          semanticLabel:
                              AppLocalizations.simBestScoreSemantics(),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.md),

                // Primary CTA right inside Hero Card (always visible above the fold)
                AppButton(
                  label: _isUnlocked
                      ? AppLocalizations.simStartButton()
                      : AppLocalizations.simUnlockButton(),
                  height: 54.0,
                  isLoading: _isProcessing,
                  backgroundColor: buttonBg,
                  foregroundColor: AppColors.onBannerPrimary,
                  onPressed: _handleSimulationAction,
                  customChild: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          _isUnlocked
                              ? Icons.play_arrow_rounded
                              : Icons.lock_open_rounded,
                          color: AppColors.onBannerPrimary,
                          size: 22,
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Text(
                          _isUnlocked
                              ? AppLocalizations.simStartButton()
                              : AppLocalizations.simUnlockButton(),
                          style: AppTextStyles.titleMedium.copyWith(
                            color: AppColors.onBannerPrimary,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.8,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.onBannerPrimary
                                .withValues(alpha: 0.2),
                            borderRadius:
                                BorderRadius.circular(AppSpacing.radiusPill),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.bolt_rounded,
                                color: AppColors.onBannerPrimary,
                                size: 14,
                              ),
                              const SizedBox(width: 2),
                              Text(
                                '$actionCost XP',
                                style: AppTextStyles.labelMedium.copyWith(
                                  color: AppColors.onBannerPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (_isUnlocked && currentXp < _sessionCostXp) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    children: [
                      Icon(
                        Icons.info_outline_rounded,
                        size: 16,
                        color: warningColor,
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: Text(
                          AppLocalizations.simMinXpWarning(),
                          style: AppTextStyles.labelSmall.copyWith(
                            color: warningColor,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.1,
                            height: 1.35,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompactHistoryButton({
    required bool isDark,
    required Color textColor,
    required Color primaryColor,
    required Color borderColor,
    required int historyCount,
  }) {
    return Semantics(
      button: true,
      label: AppLocalizations.simHistorySemantics(),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
        onTap: _openHistoryScreen,
        child: Container(
          constraints: const BoxConstraints(minHeight: AppSpacing.minTapTarget),
          alignment: Alignment.center,
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm + 2,
              vertical: 7,
            ),
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.surfaceVariantDark
                  : AppColors.surfaceLight,
              borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
              border: Border.all(color: borderColor),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.history_rounded,
                  size: 16,
                  color: textColor,
                ),
                const SizedBox(width: AppSpacing.xxs),
                Text(
                  AppLocalizations.simHistoryLabel(),
                  style: AppTextStyles.labelMedium.copyWith(
                    color: textColor,
                    letterSpacing: 0.2,
                  ),
                ),
                if (historyCount > 0) ...[
                  const SizedBox(width: AppSpacing.xs),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 1,
                    ),
                    decoration: BoxDecoration(
                      color: primaryColor,
                      borderRadius:
                          BorderRadius.circular(AppSpacing.radiusPill),
                    ),
                    child: Text(
                      '$historyCount',
                      style: AppTextStyles.labelSmall.copyWith(
                        color: AppColors.onBannerPrimary,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Card 2: Cohesive 2-step Exam Flow Card (Part 1 -> Part 2)
  Widget _buildExamFlowCard({
    required bool isDark,
    required Color textColor,
    required Color subTextColor,
    required Color primaryColor,
    required Color secondaryColor,
  }) {
    final Color borderColor =
        isDark ? AppColors.borderDark : AppColors.borderLight;

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  AppLocalizations.simModulesSectionTitle(),
                  style: AppTextStyles.titleLarge.copyWith(
                    color: textColor,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              AppBadge(
                label: AppLocalizations.simSummaryPillParts(),
                icon: Icons.layers_outlined,
                color: secondaryColor,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          _ExamFlowStepRow(
            stepNumber: '1',
            showConnectorBelow: true,
            connectorColor: borderColor,
            title: AppLocalizations.simModule1Title(),
            durationLabel: AppLocalizations.simModuleDuration20(),
            summary: AppLocalizations.simModule1CompactSummary(),
            accentColor: primaryColor,
            textColor: textColor,
            subTextColor: subTextColor,
            isDark: isDark,
          ),
          _ExamFlowStepRow(
            stepNumber: '2',
            showConnectorBelow: false,
            connectorColor: borderColor,
            title: AppLocalizations.simModule2Title(),
            durationLabel: AppLocalizations.simModuleDuration40(),
            summary: AppLocalizations.simModule2CompactSummary(),
            accentColor: secondaryColor,
            textColor: textColor,
            subTextColor: subTextColor,
            isDark: isDark,
          ),
        ],
      ),
    );
  }

  /// Card 3: Unified Rules & Pass Criteria Card (3 concise iconic rows)
  Widget _buildGuidelinesCard({
    required bool isDark,
    required Color textColor,
    required Color subTextColor,
    required Color primaryColor,
    required Color secondaryColor,
    required Color successColor,
  }) {
    final Color borderColor =
        isDark ? AppColors.borderDark : AppColors.borderLight;

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppLocalizations.simGuidelinesCardTitle(),
            style: AppTextStyles.titleLarge.copyWith(
              color: textColor,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          _GuidelineItemRow(
            icon: Icons.analytics_rounded,
            accentColor: successColor,
            title: AppLocalizations.simGradingSystemTitle(),
            body: AppLocalizations.simPassCriteriaNote(),
            textColor: textColor,
            subTextColor: subTextColor,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
            child: Divider(height: 1, color: borderColor),
          ),
          _GuidelineItemRow(
            icon: Icons.timer_outlined,
            accentColor: primaryColor,
            title: AppLocalizations.simStrictRulesTitle(),
            body: AppLocalizations.simStrictRulesDescription(),
            textColor: textColor,
            subTextColor: subTextColor,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
            child: Divider(height: 1, color: borderColor),
          ),
          _GuidelineItemRow(
            icon: Icons.headset_off_rounded,
            accentColor: secondaryColor,
            title: AppLocalizations.simFormatRuleTitle(),
            body: AppLocalizations.simFormatRuleBody(),
            textColor: textColor,
            subTextColor: subTextColor,
          ),
        ],
      ),
    );
  }
}

class _HeroMetricCell extends StatelessWidget {
  final String value;
  final String label;
  final Color valueColor;
  final Color labelColor;

  const _HeroMetricCell({
    required this.value,
    required this.label,
    required this.valueColor,
    required this.labelColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            maxLines: 1,
            style: AppTextStyles.titleLarge.copyWith(
              color: valueColor,
              fontWeight: FontWeight.w900,
              height: 1.15,
            ),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.labelSmall.copyWith(
            color: labelColor,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.2,
          ),
        ),
      ],
    );
  }
}

class _ExamFlowStepRow extends StatelessWidget {
  final String stepNumber;
  final bool showConnectorBelow;
  final Color connectorColor;
  final String title;
  final String durationLabel;
  final String summary;
  final Color accentColor;
  final Color textColor;
  final Color subTextColor;
  final bool isDark;

  const _ExamFlowStepRow({
    required this.stepNumber,
    required this.showConnectorBelow,
    required this.connectorColor,
    required this.title,
    required this.durationLabel,
    required this.summary,
    required this.accentColor,
    required this.textColor,
    required this.subTextColor,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final Color stepFg = isDark
        ? AppColors.onPrimaryDark
        : AppColors.onPrimaryLight;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 30,
            child: Column(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: accentColor,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    stepNumber,
                    style: AppTextStyles.labelLarge.copyWith(
                      color: stepFg,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                if (showConnectorBelow)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      color: connectorColor,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                bottom: showConnectorBelow ? AppSpacing.md : 0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: AppTextStyles.titleMedium.copyWith(
                            color: textColor,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      AppBadge(
                        label: durationLabel,
                        icon: Icons.timer_outlined,
                        color: accentColor,
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.xs,
                          vertical: 3,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    summary,
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: subTextColor,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GuidelineItemRow extends StatelessWidget {
  final IconData icon;
  final Color accentColor;
  final String title;
  final String body;
  final Color textColor;
  final Color subTextColor;

  const _GuidelineItemRow({
    required this.icon,
    required this.accentColor,
    required this.title,
    required this.body,
    required this.textColor,
    required this.subTextColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 36,
          height: 36,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: accentColor.withValues(alpha: 0.13),
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          ),
          child: Icon(icon, color: accentColor, size: 19),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTextStyles.titleMedium.copyWith(
                  color: textColor,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                body,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: subTextColor,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _BriefingRow extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final Color textColor;
  final Color subTextColor;

  const _BriefingRow({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.textColor,
    required this.subTextColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(AppSpacing.xs),
          decoration: BoxDecoration(
            color: iconColor.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
          ),
          child: Icon(icon, color: iconColor, size: 18),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTextStyles.titleMedium.copyWith(
                  color: textColor,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: AppTextStyles.labelSmall.copyWith(
                  color: subTextColor,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.1,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
