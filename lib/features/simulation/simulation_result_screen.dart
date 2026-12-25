import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/game_manager.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_shadows.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/app_badge.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_progress_bar.dart';
import '../../data/simulation/exam_config.dart';
import '../../data/simulation/simulation_models.dart';
import '../../data/simulation_data.dart';
import '../../widgets/rounded_mochi_asset.dart';
import 'simulation_history_codec.dart';
import 'simulation_review_screen.dart';

/// Strength / focus tag assigned to each section in [SectionScoreTile].
enum SectionStrengthTag {
  strongest,
  needsPractice,
  balanced,
}

/// Pure, testable analytics helper for [SimulationResultScreen].
///
/// Defaults to JLPT N5 v2 (`maxScore = 120`, `passTarget = 54`, `50 + 70`),
/// while also supporting legacy v1 (`180`, `80`, `60 + 120`) when inspecting
/// older history records.
class SimulationResultAnalytics {
  static const int maxScore = ExamConfig.maxScore; // 120
  static const int passTarget = ExamConfig.passingScore; // 54
  static const int maxLangPoints = ExamConfig.part1MaxPoints; // 50
  static const int maxReadPoints = ExamConfig.part2MaxPoints; // 70

  final int formatVersion;
  final int maxScoreLimit;
  final int passTargetLimit;
  final int maxPart1Points;
  final int maxPart2Points;
  final int durationLimitMinutes;

  final int totalScore;
  final bool isPassed;
  final int gapToPass;
  final int surplusAboveTarget;
  final String grade;
  final double passThresholdPercent;
  final String passThresholdPercentText;
  final int langPoints;
  final int readPoints;
  final double langRatio;
  final double readRatio;
  final SectionStrengthTag langTag;
  final SectionStrengthTag readTag;
  final int totalCorrect;
  final int totalQuestions;
  final int accuracyPercent;
  final int? previousScoreDelta;

  bool get isLegacyFormat => formatVersion <= ExamConfig.legacyFormatVersion;

  const SimulationResultAnalytics({
    this.formatVersion = ExamConfig.currentFormatVersion,
    this.maxScoreLimit = maxScore,
    this.passTargetLimit = passTarget,
    this.maxPart1Points = maxLangPoints,
    this.maxPart2Points = maxReadPoints,
    this.durationLimitMinutes = 60,
    required this.totalScore,
    required this.isPassed,
    required this.gapToPass,
    required this.surplusAboveTarget,
    required this.grade,
    required this.passThresholdPercent,
    required this.passThresholdPercentText,
    required this.langPoints,
    required this.readPoints,
    required this.langRatio,
    required this.readRatio,
    required this.langTag,
    required this.readTag,
    required this.totalCorrect,
    required this.totalQuestions,
    required this.accuracyPercent,
    required this.previousScoreDelta,
  });

  /// Computes the exact passing percentage from [target] and [max]
  /// (54 / 120 = 45.0%; legacy 80 / 180 = 44.4%).
  static double computePassThresholdPercent({
    int target = passTarget,
    int max = maxScore,
  }) {
    if (max <= 0) return 0.0;
    final double raw = (target / max) * 100.0;
    return (raw * 10).round() / 10.0;
  }

  /// Formats the computed passing threshold percentage to 1 decimal place.
  static String formatPassThresholdPercent({
    int target = passTarget,
    int max = maxScore,
  }) {
    return computePassThresholdPercent(target: target, max: max)
        .toStringAsFixed(1);
  }

  /// Computes remaining points needed to reach [target].
  static int computeGapToPass(
    num score, {
    int target = passTarget,
    int max = maxScore,
  }) {
    final int pts = score.round().clamp(0, max);
    return math.max(0, target - pts);
  }

  /// Computes letter grade consistently with the active format pass threshold.
  static String computeGrade(
    num score, {
    int target = passTarget,
    int max = maxScore,
  }) {
    final int pts = score.round().clamp(0, max);
    final double percent = max > 0 ? (pts / max) * 100.0 : 0.0;
    if (percent >= 90.0) return 'S';
    if (percent >= 80.0) return 'A';
    if (percent >= 70.0) return 'B';
    if (pts >= target) return 'C';
    return 'D';
  }

  /// Determines section strength tags ('Strongest' vs 'Needs practice') from
  /// sectional accuracy ratios.
  static (SectionStrengthTag, SectionStrengthTag) evaluateSectionTags({
    required double langRatio,
    required double readRatio,
    double passRatio = passTarget / maxScore,
  }) {
    final double diff = (langRatio - readRatio).abs();

    if (diff >= 0.05) {
      if (langRatio > readRatio) {
        final SectionStrengthTag langTag = langRatio >= passRatio
            ? SectionStrengthTag.strongest
            : SectionStrengthTag.balanced;
        return (langTag, SectionStrengthTag.needsPractice);
      } else {
        final SectionStrengthTag readTag = readRatio >= passRatio
            ? SectionStrengthTag.strongest
            : SectionStrengthTag.balanced;
        return (SectionStrengthTag.needsPractice, readTag);
      }
    }

    if (langRatio < passRatio && readRatio < passRatio) {
      return (
        SectionStrengthTag.needsPractice,
        SectionStrengthTag.needsPractice,
      );
    }
    return (SectionStrengthTag.strongest, SectionStrengthTag.balanced);
  }

  /// Resolves score delta compared to the chronologically previous attempt
  /// of the SAME format version (v2 compared against v2; legacy against legacy).
  static int? computePreviousScoreDelta({
    required int currentScore,
    required int currentTimeSpentSeconds,
    required List<dynamic> rawHistory,
    int formatVersion = ExamConfig.currentFormatVersion,
  }) {
    final bool targetIsV2 = formatVersion >= ExamConfig.currentFormatVersion;
    final int maxPts =
        targetIsV2 ? ExamConfig.maxScore : ExamConfig.legacyMaxScore;

    final List<Map<String, dynamic>> sorted = rawHistory
        .whereType<Map>()
        .map((m) => Map<String, dynamic>.from(m))
        .where((m) => SimulationHistoryCodec.isV2Entry(m) == targetIsV2)
        .toList()
      ..sort((a, b) {
        final DateTime dateA =
            DateTime.tryParse('${a['date']}') ?? DateTime(1970);
        final DateTime dateB =
            DateTime.tryParse('${b['date']}') ?? DateTime(1970);
        return dateB.compareTo(dateA);
      });

    if (sorted.length < 2) return null;

    int matchedIndex = -1;
    for (int i = 0; i < sorted.length; i++) {
      final int itemScore =
          ((sorted[i]['totalPoints'] as num?) ?? 0).round().clamp(0, maxPts);
      final int itemTime =
          (sorted[i]['timeSpentSeconds'] as num?)?.toInt() ?? -1;
      if (itemScore == currentScore && itemTime == currentTimeSpentSeconds) {
        matchedIndex = i;
        break;
      }
    }

    if (matchedIndex == -1) {
      for (int i = 0; i < sorted.length; i++) {
        final int itemScore =
            ((sorted[i]['totalPoints'] as num?) ?? 0).round().clamp(0, maxPts);
        if (itemScore == currentScore) {
          matchedIndex = i;
          break;
        }
      }
    }

    final int currentIdx = matchedIndex >= 0 ? matchedIndex : 0;
    if (currentIdx + 1 >= sorted.length) return null;

    final int prevScore = ((sorted[currentIdx + 1]['totalPoints'] as num?) ?? 0)
        .round()
        .clamp(0, maxPts);
    return currentScore - prevScore;
  }

  /// Builds a complete [SimulationResultAnalytics] snapshot.
  factory SimulationResultAnalytics.compute({
    required double totalPoints,
    required bool isPassed,
    required int languageScore,
    required int languageTotal,
    required int readingScore,
    required int readingTotal,
    required int timeSpentSeconds,
    List<dynamic> rawHistory = const [],
    int formatVersion = ExamConfig.currentFormatVersion,
    int? explicitPart1Points,
    int? explicitPart2Points,
  }) {
    final bool isLegacy = formatVersion <= ExamConfig.legacyFormatVersion;
    final int maxPts =
        isLegacy ? ExamConfig.legacyMaxScore : ExamConfig.maxScore;
    final int targetPts =
        isLegacy ? ExamConfig.legacyPassingScore : ExamConfig.passingScore;
    final int maxP1 = isLegacy
        ? ExamConfig.legacyMaxLangPoints
        : ExamConfig.part1MaxPoints;
    final int maxP2 = isLegacy
        ? ExamConfig.legacyMaxReadPoints
        : ExamConfig.part2MaxPoints;
    final int durationLimit = isLegacy ? 50 : ExamConfig.totalMinutes;

    final int totalScore = totalPoints.round().clamp(0, maxPts);
    final double langRatio =
        languageTotal > 0 ? (languageScore / languageTotal).clamp(0.0, 1.0) : 0.0;
    final double readRatio =
        readingTotal > 0 ? (readingScore / readingTotal).clamp(0.0, 1.0) : 0.0;

    final int langPoints = explicitPart1Points != null
        ? explicitPart1Points.clamp(0, maxP1)
        : (isLegacy
            ? (langRatio * maxP1).round().clamp(0, maxP1)
            : (languageScore * ExamConfig.pointsPerQuestion).clamp(0, maxP1));
    final int readPoints = explicitPart2Points != null
        ? explicitPart2Points.clamp(0, maxP2)
        : (isLegacy
            ? (readRatio * maxP2).round().clamp(0, maxP2)
            : (readingScore * ExamConfig.pointsPerQuestion).clamp(0, maxP2));

    final double passRatio = maxPts > 0 ? targetPts / maxPts : 0.45;
    final (langTag, readTag) = evaluateSectionTags(
      langRatio: langRatio,
      readRatio: readRatio,
      passRatio: passRatio,
    );

    final int totalQuestions = languageTotal + readingTotal;
    final int totalCorrect = languageScore + readingScore;
    final int accuracyPercent = totalQuestions > 0
        ? ((totalCorrect / totalQuestions) * 100).round().clamp(0, 100)
        : 0;

    final int gapToPass = computeGapToPass(
      totalScore,
      target: targetPts,
      max: maxPts,
    );
    final int surplus = math.max(0, totalScore - targetPts);
    final double thresholdPct =
        computePassThresholdPercent(target: targetPts, max: maxPts);

    return SimulationResultAnalytics(
      formatVersion: formatVersion,
      maxScoreLimit: maxPts,
      passTargetLimit: targetPts,
      maxPart1Points: maxP1,
      maxPart2Points: maxP2,
      durationLimitMinutes: durationLimit,
      totalScore: totalScore,
      isPassed: isPassed,
      gapToPass: gapToPass,
      surplusAboveTarget: surplus,
      grade: computeGrade(totalScore, target: targetPts, max: maxPts),
      passThresholdPercent: thresholdPct,
      passThresholdPercentText:
          formatPassThresholdPercent(target: targetPts, max: maxPts),
      langPoints: langPoints,
      readPoints: readPoints,
      langRatio: langRatio,
      readRatio: readRatio,
      langTag: langTag,
      readTag: readTag,
      totalCorrect: totalCorrect,
      totalQuestions: totalQuestions,
      accuracyPercent: accuracyPercent,
      previousScoreDelta: computePreviousScoreDelta(
        currentScore: totalScore,
        currentTimeSpentSeconds: timeSpentSeconds,
        rawHistory: rawHistory,
        formatVersion: formatVersion,
      ),
    );
  }
}

class SimulationResultScreen extends StatefulWidget {
  final int languageScore;
  final int languageTotal;
  final int readingScore;
  final int readingTotal;
  final int timeSpentSeconds;
  final double totalPoints;
  final bool isPassed;
  final List<int?> userAnswers;
  final int formatVersion;
  final int? part1Points;
  final int? part2Points;
  final GeneratedExam? generatedExam;
  final Set<int>? flaggedIndices;
  final List<SimulationQuestion>? questions;

  const SimulationResultScreen({
    super.key,
    required this.languageScore,
    required this.languageTotal,
    required this.readingScore,
    required this.readingTotal,
    required this.timeSpentSeconds,
    required this.totalPoints,
    required this.isPassed,
    required this.userAnswers,
    this.formatVersion = ExamConfig.currentFormatVersion,
    this.part1Points,
    this.part2Points,
    this.generatedExam,
    this.flaggedIndices,
    this.questions,
  });

  @override
  State<SimulationResultScreen> createState() => _SimulationResultScreenState();
}

class _SimulationResultScreenState extends State<SimulationResultScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entryController;

  @override
  void initState() {
    super.initState();
    _entryController = AnimationController(
      vsync: this,
      duration: AppSpacing.animSlow,
    )..forward();
  }

  @override
  void dispose() {
    _entryController.dispose();
    super.dispose();
  }

  String _formatDuration(int seconds) {
    final int minutes = seconds ~/ 60;
    final int remainingSeconds = seconds % 60;
    return '${minutes}m ${remainingSeconds}s';
  }

  void _openReviewScreen() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SimulationReviewScreen(
          userAnswers: widget.userAnswers,
          generatedExam: widget.generatedExam,
          flaggedIndices: widget.flaggedIndices,
          questions: widget.questions,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);

    return ValueListenableBuilder<bool>(
      valueListenable: globalDarkMode,
      builder: (context, isDark, _) {
        return ValueListenableBuilder<String>(
          valueListenable: globalLanguage,
          builder: (context, lang, _) {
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
                final Color primaryColor =
                    isDark ? AppColors.primaryDark : AppColors.primaryLight;
                final Color secondaryColor =
                    isDark ? AppColors.secondaryDark : AppColors.secondaryLight;
                final Color successColor =
                    isDark ? AppColors.successDark : AppColors.successLight;
                final Color accentColor =
                    isDark ? AppColors.accentDark : AppColors.accentLight;

                final analytics = SimulationResultAnalytics.compute(
                  totalPoints: widget.totalPoints,
                  isPassed: widget.isPassed,
                  languageScore: widget.languageScore,
                  languageTotal: widget.languageTotal,
                  readingScore: widget.readingScore,
                  readingTotal: widget.readingTotal,
                  timeSpentSeconds: widget.timeSpentSeconds,
                  rawHistory: historyList,
                  formatVersion: widget.formatVersion,
                  explicitPart1Points: widget.part1Points,
                  explicitPart2Points: widget.part2Points,
                );

                return Scaffold(
                  backgroundColor: bgColor,
                  appBar: AppBar(
                    backgroundColor: Colors.transparent,
                    elevation: 0,
                    leading: Semantics(
                      button: true,
                      label: AppLocalizations.simResultCloseSemantics(),
                      child: IconButton(
                        icon: Icon(
                          Icons.close_rounded,
                          color: textColor,
                        ),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),
                    title: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          AppLocalizations.simResultAppBarTitle(),
                          style: AppTextStyles.titleLarge.copyWith(
                            color: textColor,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.0,
                          ),
                        ),
                        Text(
                          AppLocalizations.simResultAppBarSubtitle(),
                          style: AppTextStyles.labelSmall.copyWith(
                            color: subTextColor,
                          ),
                        ),
                      ],
                    ),
                    centerTitle: true,
                  ),
                  body: SafeArea(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.xl,
                        vertical: AppSpacing.md,
                      ),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            maxWidth: AppSpacing.maxContentWidth,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // 1. ScoreRingHero Card
                              _StaggeredSlideFade(
                                controller: _entryController,
                                stepIndex: 0,
                                reduceMotion: reduceMotion,
                                child: ScoreRingHero(
                                  analytics: analytics,
                                  isDark: isDark,
                                  reduceMotion: reduceMotion,
                                  textColor: textColor,
                                  subTextColor: subTextColor,
                                  primaryColor: primaryColor,
                                  successColor: successColor,
                                  accentColor: accentColor,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.lg),

                              // 2. Sectional Score Breakdown Card
                              _StaggeredSlideFade(
                                controller: _entryController,
                                stepIndex: 1,
                                reduceMotion: reduceMotion,
                                child: _SectionalBreakdownCard(
                                  analytics: analytics,
                                  languageScore: widget.languageScore,
                                  languageTotal: widget.languageTotal,
                                  readingScore: widget.readingScore,
                                  readingTotal: widget.readingTotal,
                                  isDark: isDark,
                                  textColor: textColor,
                                  subTextColor: subTextColor,
                                  primaryColor: primaryColor,
                                  secondaryColor: secondaryColor,
                                  successColor: successColor,
                                  accentColor: accentColor,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.lg),

                              // 3. Unified Accuracy & Duration Summary Card
                              _StaggeredSlideFade(
                                controller: _entryController,
                                stepIndex: 2,
                                reduceMotion: reduceMotion,
                                child: _ReportMetricsCard(
                                  accuracyLabel: AppLocalizations
                                      .simResultAccuracyLabel(),
                                  accuracyValue: '${analytics.accuracyPercent}%',
                                  accuracySubtitle: AppLocalizations
                                      .simResultCorrectCount(
                                    analytics.totalCorrect,
                                    analytics.totalQuestions,
                                  ),
                                  durationLabel: AppLocalizations
                                      .simResultDurationLabel(),
                                  durationValue: _formatDuration(
                                    widget.timeSpentSeconds,
                                  ),
                                  durationSubtitle: AppLocalizations
                                      .simResultDurationSubtitle(
                                    null,
                                    analytics.durationLimitMinutes,
                                  ),
                                  primaryColor: primaryColor,
                                  secondaryColor: secondaryColor,
                                  textColor: textColor,
                                  subTextColor: subTextColor,
                                  isDark: isDark,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.md),

                              // Small disclaimer: simulated estimate, not official JLPT score
                              Text(
                                AppLocalizations.simResultDisclaimer(),
                                textAlign: TextAlign.center,
                                style: AppTextStyles.labelSmall.copyWith(
                                  color: subTextColor,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.lg),

                              // 4. ExamActionBar (Review Answers)
                              _StaggeredSlideFade(
                                controller: _entryController,
                                stepIndex: 3,
                                reduceMotion: reduceMotion,
                                child: ExamActionBar(
                                  onReviewAnswers: _openReviewScreen,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.xxl),
                            ],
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
  }
}

/// Hero card showing Pass/Not-Passed status, animated score ring (`/120` or
/// legacy `/180`), target marker (`54` or legacy `80`), gap/delta, and Mochi.
class ScoreRingHero extends StatelessWidget {
  final SimulationResultAnalytics analytics;
  final bool isDark;
  final bool reduceMotion;
  final Color textColor;
  final Color subTextColor;
  final Color primaryColor;
  final Color successColor;
  final Color accentColor;

  const ScoreRingHero({
    super.key,
    required this.analytics,
    required this.isDark,
    required this.reduceMotion,
    required this.textColor,
    required this.subTextColor,
    required this.primaryColor,
    required this.successColor,
    required this.accentColor,
  });

  Color _resolveGradeColor(String grade) {
    switch (grade) {
      case 'S':
      case 'A':
        return successColor;
      case 'B':
        return isDark ? AppColors.secondaryDark : AppColors.secondaryLight;
      case 'C':
        return accentColor;
      default:
        return primaryColor;
    }
  }

  @override
  Widget build(BuildContext context) {
    final Color heroAccent = analytics.isPassed ? successColor : primaryColor;
    final Color surfaceColor =
        isDark ? AppColors.surfaceDark : AppColors.surfaceLight;
    final Color containerTint = analytics.isPassed
        ? (isDark
            ? AppColors.successContainerDark.withValues(alpha: 0.28)
            : AppColors.successContainerLight.withValues(alpha: 0.48))
        : (isDark
            ? AppColors.primaryContainerDark.withValues(alpha: 0.24)
            : AppColors.primaryContainerLight.withValues(alpha: 0.42));
    final Color gradeColor = _resolveGradeColor(analytics.grade);
    final double scoreProgress =
        (analytics.totalScore / analytics.maxScoreLimit).clamp(0.0, 1.0);

    final String targetStatusText = analytics.isPassed
        ? AppLocalizations.simResultPassedAboveTarget(
            analytics.surplusAboveTarget,
          )
        : AppLocalizations.simResultGapToPass(analytics.gapToPass);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [containerTint, surfaceColor],
        ),
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        border: Border.all(
          color: isDark ? AppColors.borderDark : AppColors.borderLight,
        ),
        boxShadow: AppShadows.card(isDark),
      ),
      child: Column(
        children: [
          // 1. Header Row: Status Badge + Grade / Legacy Badge
          SizedBox(
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                AppBadge(
                  label: analytics.isPassed
                      ? AppLocalizations.simResultStatusPassedBadge()
                      : AppLocalizations.simResultStatusNotPassedBadge(),
                  icon: analytics.isPassed
                      ? Icons.check_circle_rounded
                      : Icons.flag_rounded,
                  color: heroAccent,
                ),
                Wrap(
                  spacing: AppSpacing.xs,
                  children: [
                    if (analytics.isLegacyFormat)
                      AppBadge(
                        label: AppLocalizations.simHistoryLegacyBadge(),
                        color: subTextColor,
                      ),
                    AppBadge(
                      label: AppLocalizations.simResultGradeBadge(
                        analytics.grade,
                      ),
                      icon: Icons.workspace_premium_rounded,
                      color: gradeColor,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          // 2. Inset Score Gauge Block
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.lg,
            ),
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.surfaceVariantDark.withValues(alpha: 0.75)
                  : AppColors.surfaceLight.withValues(alpha: 0.9),
              borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
              border: Border.all(
                color: heroAccent.withValues(alpha: 0.25),
              ),
            ),
            child: Column(
              children: [
                Semantics(
                  label: AppLocalizations.simResultRingSemantics(
                    analytics.totalScore,
                    analytics.maxScoreLimit,
                    targetStatusText,
                  ),
                  child: RepaintBoundary(
                    child: TweenAnimationBuilder<double>(
                      tween: Tween<double>(
                        begin: reduceMotion ? 1.0 : 0.0,
                        end: 1.0,
                      ),
                      duration:
                          reduceMotion ? Duration.zero : AppSpacing.animSlow,
                      curve: Curves.easeOutCubic,
                      builder: (context, animValue, _) {
                        final double animatedProgress =
                            scoreProgress * animValue;
                        final int animatedScore =
                            (analytics.totalScore * animValue).round();

                        return SizedBox(
                          width: 164,
                          height: 164,
                          child: CustomPaint(
                            painter: _ScoreRingPainter(
                              progress: animatedProgress,
                              targetRatio: analytics.passTargetLimit /
                                  analytics.maxScoreLimit,
                              targetLabel: '${analytics.passTargetLimit}',
                              activeColor: heroAccent,
                              trackColor: isDark
                                  ? AppColors.surfaceDark
                                  : AppColors.borderLight,
                              markerColor: analytics.isPassed
                                  ? successColor
                                  : accentColor,
                              labelStyle: AppTextStyles.labelSmall.copyWith(
                                color: subTextColor,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            child: Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    '$animatedScore',
                                    style: AppTextStyles.displayLarge.copyWith(
                                      color: textColor,
                                    ),
                                  ),
                                  Text(
                                    '/ ${analytics.maxScoreLimit}',
                                    style: AppTextStyles.titleMedium.copyWith(
                                      color: subTextColor,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xxs,
                  children: [
                    Text(
                      targetStatusText,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.titleMedium.copyWith(
                        color: heroAccent,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (analytics.previousScoreDelta != null &&
                        analytics.previousScoreDelta != 0)
                      _ResultScoreDeltaChip(
                        delta: analytics.previousScoreDelta!,
                        successColor: successColor,
                        accentColor: accentColor,
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xxs),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    AppLocalizations.simResultPassMarkPill(
                      analytics.passTargetLimit,
                      analytics.maxScoreLimit,
                    ),
                    maxLines: 1,
                    style: AppTextStyles.labelSmall.copyWith(
                      color: subTextColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          // 3. Inset Mochi Motivation Row
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.surfaceVariantDark
                  : AppColors.surfaceVariantLight,
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                RoundedMochiAsset(
                  assetPath: analytics.isPassed
                      ? 'assets/images/mochi_senang.png'
                      : 'assets/images/mochi_semangat.png',
                  size: 56,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        analytics.isPassed
                            ? AppLocalizations.simResultMotivationTitlePassed()
                            : AppLocalizations
                                .simResultMotivationTitleNotPassed(),
                        style: AppTextStyles.titleMedium.copyWith(
                          color: textColor,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        analytics.isPassed
                            ? AppLocalizations.simResultMotivationBodyPassed()
                            : AppLocalizations
                                .simResultMotivationBodyNotPassed(),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: subTextColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// CustomPainter for the circular score gauge with a dynamic pass target marker.
class _ScoreRingPainter extends CustomPainter {
  final double progress;
  final double targetRatio;
  final String targetLabel;
  final Color activeColor;
  final Color trackColor;
  final Color markerColor;
  final TextStyle labelStyle;

  const _ScoreRingPainter({
    required this.progress,
    required this.targetRatio,
    required this.targetLabel,
    required this.activeColor,
    required this.trackColor,
    required this.markerColor,
    required this.labelStyle,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const double strokeWidth = 11.0;
    const double startAngle = -math.pi / 2;
    const double fullSweep = 2 * math.pi;

    final Offset center = Offset(size.width / 2, size.height / 2);
    final double radius =
        (math.min(size.width, size.height) / 2) - strokeWidth - 6.0;
    final Rect arcRect = Rect.fromCircle(center: center, radius: radius);

    final Paint trackPaint = Paint()
      ..color = trackColor
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, radius, trackPaint);

    if (progress > 0) {
      final Paint activePaint = Paint()
        ..color = activeColor
        ..strokeWidth = strokeWidth
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(
        arcRect,
        startAngle,
        fullSweep * progress.clamp(0.0, 1.0),
        false,
        activePaint,
      );
    }

    final double targetAngle = startAngle + (fullSweep * targetRatio);
    final Offset innerTick = Offset(
      center.dx + (radius - (strokeWidth / 2) - 2) * math.cos(targetAngle),
      center.dy + (radius - (strokeWidth / 2) - 2) * math.sin(targetAngle),
    );
    final Offset outerTick = Offset(
      center.dx + (radius + (strokeWidth / 2) + 3) * math.cos(targetAngle),
      center.dy + (radius + (strokeWidth / 2) + 3) * math.sin(targetAngle),
    );

    final Paint tickPaint = Paint()
      ..color = markerColor
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(innerTick, outerTick, tickPaint);

    final TextPainter tp = TextPainter(
      text: TextSpan(text: targetLabel, style: labelStyle),
      textDirection: TextDirection.ltr,
    )..layout();

    final double labelRadius = radius + (strokeWidth / 2) + 12.0;
    final Offset labelCenter = Offset(
      center.dx + labelRadius * math.cos(targetAngle),
      center.dy + labelRadius * math.sin(targetAngle),
    );
    tp.paint(
      canvas,
      Offset(labelCenter.dx - tp.width / 2, labelCenter.dy - tp.height / 2),
    );
  }

  @override
  bool shouldRepaint(covariant _ScoreRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.targetRatio != targetRatio ||
        oldDelegate.targetLabel != targetLabel ||
        oldDelegate.activeColor != activeColor ||
        oldDelegate.trackColor != trackColor;
  }
}

class _ResultScoreDeltaChip extends StatelessWidget {
  final int delta;
  final Color successColor;
  final Color accentColor;

  const _ResultScoreDeltaChip({
    required this.delta,
    required this.successColor,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    final bool isPositive = delta > 0;
    final Color color = isPositive ? successColor : accentColor;
    final String text = isPositive ? '+$delta' : '$delta';

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: AppSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isPositive
                ? Icons.trending_up_rounded
                : Icons.trending_down_rounded,
            size: 14,
            color: color,
          ),
          const SizedBox(width: 2),
          Text(
            text,
            style: AppTextStyles.labelSmall.copyWith(
              color: color,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionalBreakdownCard extends StatelessWidget {
  final SimulationResultAnalytics analytics;
  final int languageScore;
  final int languageTotal;
  final int readingScore;
  final int readingTotal;
  final bool isDark;
  final Color textColor;
  final Color subTextColor;
  final Color primaryColor;
  final Color secondaryColor;
  final Color successColor;
  final Color accentColor;

  const _SectionalBreakdownCard({
    required this.analytics,
    required this.languageScore,
    required this.languageTotal,
    required this.readingScore,
    required this.readingTotal,
    required this.isDark,
    required this.textColor,
    required this.subTextColor,
    required this.primaryColor,
    required this.secondaryColor,
    required this.successColor,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    final double thresholdRatio =
        analytics.passTargetLimit / analytics.maxScoreLimit;

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.xl),
      borderRadius: AppSpacing.radiusXl,
      borderWidth: 1.0,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.bar_chart_rounded,
                color: primaryColor,
                size: AppSpacing.lg,
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  AppLocalizations.simResultBreakdownTitle().toUpperCase(),
                  style: AppTextStyles.labelMedium.copyWith(
                    color: subTextColor,
                    letterSpacing: 1.0,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          SectionScoreTile(
            title: AppLocalizations.simModule1Title(),
            correctCountText: AppLocalizations.simResultCorrectCount(
              languageScore,
              languageTotal,
            ),
            scoreText: '${analytics.langPoints} / ${analytics.maxPart1Points}',
            progress: analytics.langRatio,
            thresholdRatio: thresholdRatio,
            tag: analytics.langTag,
            icon: Icons.translate_rounded,
            color: primaryColor,
            successColor: successColor,
            accentColor: accentColor,
            textColor: textColor,
            subTextColor: subTextColor,
            isDark: isDark,
          ),
          const SizedBox(height: AppSpacing.sm),
          SectionScoreTile(
            title: AppLocalizations.simModule2Title(),
            correctCountText: AppLocalizations.simResultCorrectCount(
              readingScore,
              readingTotal,
            ),
            scoreText: '${analytics.readPoints} / ${analytics.maxPart2Points}',
            progress: analytics.readRatio,
            thresholdRatio: thresholdRatio,
            tag: analytics.readTag,
            icon: Icons.menu_book_rounded,
            color: secondaryColor,
            successColor: successColor,
            accentColor: accentColor,
            textColor: textColor,
            subTextColor: subTextColor,
            isDark: isDark,
          ),
        ],
      ),
    );
  }
}

class SectionScoreTile extends StatelessWidget {
  final String title;
  final String correctCountText;
  final String scoreText;
  final double progress;
  final double thresholdRatio;
  final SectionStrengthTag tag;
  final IconData icon;
  final Color color;
  final Color successColor;
  final Color accentColor;
  final Color textColor;
  final Color subTextColor;
  final bool isDark;

  const SectionScoreTile({
    super.key,
    required this.title,
    required this.correctCountText,
    required this.scoreText,
    required this.progress,
    this.thresholdRatio =
        ExamConfig.passingScore / ExamConfig.maxScore,
    required this.tag,
    required this.icon,
    required this.color,
    required this.successColor,
    required this.accentColor,
    required this.textColor,
    required this.subTextColor,
    required this.isDark,
  });

  String _tagLabel() {
    switch (tag) {
      case SectionStrengthTag.strongest:
        return AppLocalizations.simResultTagStrongest();
      case SectionStrengthTag.needsPractice:
        return AppLocalizations.simResultTagNeedsPractice();
      case SectionStrengthTag.balanced:
        return AppLocalizations.simResultTagBalanced();
    }
  }

  Color _tagColor() {
    switch (tag) {
      case SectionStrengthTag.strongest:
        return successColor;
      case SectionStrengthTag.needsPractice:
        return accentColor;
      case SectionStrengthTag.balanced:
        return color;
    }
  }

  @override
  Widget build(BuildContext context) {
    final Color badgeColor = _tagColor();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.surfaceVariantDark
            : AppColors.surfaceVariantLight,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpacing.xs),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                ),
                child: Icon(icon, size: AppSpacing.md, color: color),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.titleMedium.copyWith(
                    color: textColor,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Text(
                scoreText,
                style: AppTextStyles.titleMedium.copyWith(
                  color: color,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          SizedBox(
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xxs,
              children: [
                Text(
                  correctCountText,
                  style: AppTextStyles.labelSmall.copyWith(
                    color: subTextColor,
                  ),
                ),
                AppBadge(
                  label: _tagLabel(),
                  color: badgeColor,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xs,
                    vertical: 2,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          LayoutBuilder(
            builder: (context, constraints) {
              final double width = constraints.maxWidth.isFinite
                  ? constraints.maxWidth
                  : MediaQuery.of(context).size.width;
              final double markerLeft = (width * thresholdRatio)
                  .clamp(0.0, math.max(0.0, width - 2.0));

              return Stack(
                clipBehavior: Clip.none,
                children: [
                  AppProgressBar(
                    progress: progress,
                    height: 8,
                    color: color,
                    trackColor: isDark
                        ? AppColors.surfaceDark
                        : AppColors.borderLight,
                  ),
                  Positioned(
                    left: markerLeft,
                    top: -2,
                    bottom: -2,
                    child: Container(
                      width: 2,
                      decoration: BoxDecoration(
                        color: textColor.withValues(alpha: 0.65),
                        borderRadius: BorderRadius.circular(1),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ReportMetricsCard extends StatelessWidget {
  final String accuracyLabel;
  final String accuracyValue;
  final String accuracySubtitle;
  final String durationLabel;
  final String durationValue;
  final String durationSubtitle;
  final Color primaryColor;
  final Color secondaryColor;
  final Color textColor;
  final Color subTextColor;
  final bool isDark;

  const _ReportMetricsCard({
    required this.accuracyLabel,
    required this.accuracyValue,
    required this.accuracySubtitle,
    required this.durationLabel,
    required this.durationValue,
    required this.durationSubtitle,
    required this.primaryColor,
    required this.secondaryColor,
    required this.textColor,
    required this.subTextColor,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final Color insetBg =
        isDark ? AppColors.surfaceVariantDark : AppColors.surfaceVariantLight;

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      borderRadius: AppSpacing.radiusXl,
      borderWidth: 1.0,
      child: IntrinsicHeight(
        child: Row(
          children: [
            Expanded(
              child: _MetricInsetTile(
                icon: Icons.track_changes_rounded,
                label: accuracyLabel,
                value: accuracyValue,
                subtitle: accuracySubtitle,
                color: primaryColor,
                textColor: textColor,
                subTextColor: subTextColor,
                insetBg: insetBg,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: _MetricInsetTile(
                icon: Icons.timer_outlined,
                label: durationLabel,
                value: durationValue,
                subtitle: durationSubtitle,
                color: secondaryColor,
                textColor: textColor,
                subTextColor: subTextColor,
                insetBg: insetBg,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricInsetTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final String subtitle;
  final Color color;
  final Color textColor;
  final Color subTextColor;
  final Color insetBg;

  const _MetricInsetTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.subtitle,
    required this.color,
    required this.textColor,
    required this.subTextColor,
    required this.insetBg,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: insetBg,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  label.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.labelSmall.copyWith(
                    color: subTextColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: AppTextStyles.headlineMedium.copyWith(
                color: textColor,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.labelSmall.copyWith(
              color: subTextColor,
            ),
          ),
        ],
      ),
    );
  }
}

class ExamActionBar extends StatelessWidget {
  final VoidCallback onReviewAnswers;

  const ExamActionBar({
    super.key,
    required this.onReviewAnswers,
  });

  @override
  Widget build(BuildContext context) {
    return AppButton(
      label: AppLocalizations.simResultReviewAnswersCta(),
      icon: Icons.fact_check_outlined,
      onPressed: onReviewAnswers,
    );
  }
}

class _StaggeredSlideFade extends StatelessWidget {
  final AnimationController controller;
  final int stepIndex;
  final bool reduceMotion;
  final Widget child;

  const _StaggeredSlideFade({
    required this.controller,
    required this.stepIndex,
    required this.reduceMotion,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    if (reduceMotion) return child;
    final double start = (stepIndex * 0.14).clamp(0.0, 0.7);
    final double end = (start + 0.5).clamp(0.0, 1.0);
    final Animation<double> curved = CurvedAnimation(
      parent: controller,
      curve: Interval(start, end, curve: Curves.easeOutCubic),
    );
    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.06),
          end: Offset.zero,
        ).animate(curved),
        child: child,
      ),
    );
  }
}
