import 'dart:async';

import 'package:flutter/foundation.dart';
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
import '../../core/widgets/app_snackbar.dart';
import '../../data/simulation/exam_config.dart';
import '../../data/simulation/simulation_bank_loader.dart';
import '../../data/simulation/simulation_exam_generator.dart';
import '../../data/simulation/simulation_models.dart';
import 'simulation_history_codec.dart';
import 'simulation_result_screen.dart';
import 'simulation_session_engine.dart';
import 'simulation_session_storage.dart';
import 'widgets/exam_shared_widgets.dart';

class SimulationTestScreen extends StatefulWidget {
  /// Optional persisted session to resume without charging the 100 XP ticket.
  final ActiveSimulationSession? resumeSession;

  /// Optional pre-generated exam (primarily used by widget tests).
  final GeneratedExam? initialExam;

  /// Injectable wall-clock supplier for deterministic timer tests.
  final DateTime Function()? clock;

  const SimulationTestScreen({
    super.key,
    this.resumeSession,
    this.initialExam,
    this.clock,
  });

  @override
  State<SimulationTestScreen> createState() => _SimulationTestScreenState();
}

class _SimulationTestScreenState extends State<SimulationTestScreen>
    with WidgetsBindingObserver {
  late final SimulationSessionController _controller;
  bool _hasFinished = false;
  bool _isDialogOpen = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    final DateTime Function() nowFn =
        widget.clock ?? (() => DateTime.now().toUtc());

    final ActiveSimulationSession initialSession;
    if (widget.resumeSession != null) {
      initialSession = widget.resumeSession!;
    } else {
      final GeneratedExam exam = widget.initialExam ??
          SimulationExamGenerator(now: nowFn).generate(
            questionBank: SimulationQuestionBank.allQuestions,
            passages: SimulationQuestionBank.allPassages,
            recentQuestionIds: SimulationHistoryCodec.extractRecentQuestionIds(
              globalSimulationHistory.value,
            ),
            includeUnreviewed: kDebugMode,
          );
      initialSession = ActiveSimulationSession.startNew(
        exam: exam,
        nowUtc: nowFn().toUtc(),
      );
      unawaited(SimulationSessionStorage.save(initialSession));
    }

    _controller = SimulationSessionController(
      initialSession: initialSession,
      now: nowFn,
      onPersist: SimulationSessionStorage.save,
      onClearPersisted: SimulationSessionStorage.clear,
      onTransitionEvent: _handleTransitionEvent,
    );
    _controller.addListener(_onControllerChanged);
    _controller.startTicker();

    // If a resumed session already expired while the app was closed, submit
    // immediately after the first frame using the saved answers.
    if (_controller.phase == ExamSessionPhase.completed) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _finishTest(
            autoSubmitted: _controller.session.part2AutoSubmittedByTimeout,
          );
        }
      });
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && !_hasFinished) {
      _controller.reconcileClock();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller.removeListener(_onControllerChanged);
    _controller.dispose();
    super.dispose();
  }

  void _onControllerChanged() {
    if (!mounted) return;
    if (_controller.phase == ExamSessionPhase.completed && !_hasFinished) {
      _finishTest(
        autoSubmitted: _controller.session.part2AutoSubmittedByTimeout,
      );
      return;
    }
    setState(() {});
  }

  void _handleTransitionEvent(ExamTransitionEvent event) {
    if (!mounted) return;
    if (_isDialogOpen) {
      _isDialogOpen = false;
      Navigator.of(context).pop();
    }

    if (event == ExamTransitionEvent.part1TimedOut) {
      AppSnackbar.showWarning(
        context,
        AppLocalizations.simTransitionTimeoutNotice(),
      );
    } else if (event == ExamTransitionEvent.part2TimedOut) {
      _finishTest(autoSubmitted: true);
    }
  }

  String get _formattedTime {
    final int totalSecs = _controller.remainingSeconds;
    final int minutes = totalSecs ~/ 60;
    final int seconds = totalSecs % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  Color _resolveTimerColor(bool isDark) {
    final int remaining = _controller.remainingSeconds;
    if (remaining <= 60) {
      return isDark ? AppColors.errorDark : AppColors.errorLight;
    }
    if (remaining <= 180) {
      return isDark ? AppColors.warningDark : AppColors.warningLight;
    }
    return isDark ? AppColors.primaryDark : AppColors.primaryLight;
  }

  int? _resolveActiveBlankNumber(
    GeneratedExamQuestion question,
    ExamPassage? passage,
  ) {
    if (question.type != ExamQuestionType.textGrammar || passage == null) {
      return null;
    }
    final siblings = _controller.exam.part2Questions
        .where((q) => q.passageId == passage.id)
        .toList(growable: false);
    final int idx = siblings.indexWhere((q) => q.id == question.id);
    return idx >= 0 ? idx + 1 : null;
  }

  Future<void> _finishTest({bool autoSubmitted = false}) async {
    if (_hasFinished) return;
    _hasFinished = true;

    if (_isDialogOpen && mounted) {
      _isDialogOpen = false;
      Navigator.of(context).pop();
    }

    if (autoSubmitted && mounted) {
      AppSnackbar.showWarning(
        context,
        AppLocalizations.simPart2TimeoutNotice(),
      );
    }

    final summary = _controller.finishExam();
    final session = _controller.session;
    final int totalElapsed = _controller.totalElapsedSeconds;
    final int part1Elapsed =
        session.section1ElapsedSeconds ?? ExamConfig.part1Vocab.durationSeconds;
    final int part2Elapsed = session.section2ElapsedSeconds ?? 0;
    final List<int?> answersSnapshot = List<int?>.from(_controller.userAnswers);
    final Set<int> flaggedSnapshot = Set<int>.from(_controller.flaggedIndices);

    final Map<String, dynamic> newResult =
        SimulationHistoryCodec.buildV2HistoryRecord(
      exam: _controller.exam,
      summary: summary,
      userAnswers: answersSnapshot,
      flaggedIndices: flaggedSnapshot,
      totalElapsedSeconds: totalElapsed,
      part1ElapsedSeconds: part1Elapsed,
      part2ElapsedSeconds: part2Elapsed,
    );

    List<dynamic> history = List<dynamic>.from(globalSimulationHistory.value);
    history.insert(0, newResult);
    if (history.length > 10) {
      history = history.sublist(0, 10);
    }
    globalSimulationHistory.value = history;

    if (summary.totalUnanswered == 0) {
      await GameManager.incrementSimulationCount();
    }
    await SimulationSessionStorage.clear();
    await GameManager.syncToCloud();

    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => SimulationResultScreen(
            languageScore: summary.part1.correctCount,
            languageTotal: summary.part1.totalQuestions,
            readingScore: summary.part2.correctCount,
            readingTotal: summary.part2.totalQuestions,
            timeSpentSeconds: totalElapsed,
            totalPoints: summary.totalScore.toDouble(),
            isPassed: summary.isPassed,
            userAnswers: answersSnapshot,
            formatVersion: ExamConfig.currentFormatVersion,
            part1Points: summary.part1.earnedPoints,
            part2Points: summary.part2.earnedPoints,
            generatedExam: _controller.exam,
            flaggedIndices: flaggedSnapshot,
          ),
        ),
      );
    }
  }

  void _handleNextAction() {
    if (_hasFinished) return;
    final int sectionLength = _controller.currentSectionQuestions.length;
    if (_controller.currentSectionIndex < sectionLength - 1) {
      _controller.nextQuestion();
    } else if (_controller.phase == ExamSessionPhase.part1) {
      _showConfirmPart1Dialog();
    } else if (_controller.phase == ExamSessionPhase.part2) {
      _showFinishConfirmation();
    }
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
            final Color bgColor =
                isDark ? AppColors.backgroundDark : AppColors.backgroundLight;
            final Color textColor =
                isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
            final Color subTextColor = isDark
                ? AppColors.textSecondaryDark
                : AppColors.textSecondaryLight;
            final Color primaryColor =
                isDark ? AppColors.primaryDark : AppColors.primaryLight;
            final Color secondaryColor =
                isDark ? AppColors.secondaryDark : AppColors.secondaryLight;
            final Color warningColor =
                isDark ? AppColors.warningDark : AppColors.warningLight;

            final ExamSessionPhase phase = _controller.phase;
            final bool isActiveQuestionPhase =
                phase == ExamSessionPhase.part1 ||
                    phase == ExamSessionPhase.part2;
            final bool isPart2 = phase == ExamSessionPhase.part2;
            final Color sectionColor = isPart2 ? secondaryColor : primaryColor;
            final Color timerColor = _resolveTimerColor(isDark);

            final String appBarTitle;
            if (phase == ExamSessionPhase.part1) {
              appBarTitle = AppLocalizations.simExamPart1Header();
            } else if (phase == ExamSessionPhase.part2) {
              appBarTitle = AppLocalizations.simExamPart2Header();
            } else {
              appBarTitle = AppLocalizations.simTestAppBarTitle();
            }

            return PopScope(
              canPop: false,
              onPopInvokedWithResult: (didPop, result) {
                if (didPop) return;
                _showExitConfirmation();
              },
              child: Scaffold(
                backgroundColor: bgColor,
                appBar: AppBar(
                  backgroundColor: isDark
                      ? AppColors.surfaceDark
                      : AppColors.surfaceLight,
                  surfaceTintColor: Colors.transparent,
                  elevation: 0,
                  bottom: PreferredSize(
                    preferredSize: const Size.fromHeight(1),
                    child: Container(
                      height: 1,
                      color: isDark
                          ? AppColors.borderDark
                          : AppColors.borderLight,
                    ),
                  ),
                  leading: Semantics(
                    button: true,
                    label: AppLocalizations.simTestExitSemantics(),
                    child: IconButton(
                      icon: Icon(
                        Icons.close_rounded,
                        color: textColor,
                      ),
                      onPressed: _showExitConfirmation,
                    ),
                  ),
                  title: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      appBarTitle,
                      style: AppTextStyles.titleMedium.copyWith(
                        color: textColor,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  centerTitle: true,
                  actions: [
                    if (isActiveQuestionPhase)
                      Padding(
                        padding: const EdgeInsets.only(right: AppSpacing.md),
                        child: Center(
                          child: Semantics(
                            label: AppLocalizations.simTestTimerSemantics(
                              _formattedTime,
                            ),
                            child: AppBadge(
                              label: _formattedTime,
                              icon: _controller.remainingSeconds <= 60
                                  ? Icons.timer_off_outlined
                                  : Icons.timer_outlined,
                              color: timerColor,
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.sm,
                                vertical: 6,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                body: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: AppSpacing.maxContentWidth,
                    ),
                    child: phase == ExamSessionPhase.transition1To2
                        ? _buildTransitionBody(
                            isDark: isDark,
                            textColor: textColor,
                            subTextColor: subTextColor,
                            primaryColor: primaryColor,
                            secondaryColor: secondaryColor,
                            warningColor: warningColor,
                          )
                        : isActiveQuestionPhase
                            ? _buildQuestionPhaseBody(
                                isDark: isDark,
                                reduceMotion: reduceMotion,
                                textColor: textColor,
                                subTextColor: subTextColor,
                                sectionColor: sectionColor,
                                warningColor: warningColor,
                              )
                            : const Center(
                                child: CircularProgressIndicator(),
                              ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildTransitionBody({
    required bool isDark,
    required Color textColor,
    required Color subTextColor,
    required Color primaryColor,
    required Color secondaryColor,
    required Color warningColor,
  }) {
    final bool timedOut = _controller.session.part1AutoSubmittedByTimeout;
    final Color iconColor = timedOut ? warningColor : primaryColor;
    final Color insetBg =
        isDark ? AppColors.surfaceVariantDark : AppColors.surfaceVariantLight;
    final Color borderColor =
        isDark ? AppColors.borderDark : AppColors.borderLight;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: AppCard(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.14),
                shape: BoxShape.circle,
              ),
              child: Icon(
                timedOut
                    ? Icons.timer_off_outlined
                    : Icons.check_circle_outline_rounded,
                size: 48,
                color: iconColor,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              AppLocalizations.simTransitionTitle(),
              textAlign: TextAlign.center,
              style: AppTextStyles.headlineLarge.copyWith(color: textColor),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              timedOut
                  ? AppLocalizations.simTransitionTimeoutNotice()
                  : AppLocalizations.simTransitionManualNotice(),
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMedium.copyWith(color: subTextColor),
            ),
            const SizedBox(height: AppSpacing.md),
            AppBadge(
              label: AppLocalizations.simTransitionPart1Summary(
                _controller.answeredCountInSection(ExamSectionId.vocab),
                _controller.session.exam.part1Questions.length,
              ),
              icon: Icons.fact_check_outlined,
              color: primaryColor,
            ),
            const SizedBox(height: AppSpacing.lg),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: insetBg,
                borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                border: Border.all(color: borderColor),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    decoration: BoxDecoration(
                      color: secondaryColor.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    ),
                    child: Icon(
                      Icons.menu_book_rounded,
                      color: secondaryColor,
                      size: AppSpacing.xl,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppLocalizations.simExamPart2Header(),
                          style: AppTextStyles.titleMedium.copyWith(
                            color: textColor,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          AppLocalizations.simTransitionNextPartMeta(),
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
            const SizedBox(height: AppSpacing.xxl),
            AppButton(
              label: AppLocalizations.simTransitionStartPart2Cta(),
              icon: Icons.play_arrow_rounded,
              onPressed: _controller.startPart2,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuestionPhaseBody({
    required bool isDark,
    required bool reduceMotion,
    required Color textColor,
    required Color subTextColor,
    required Color sectionColor,
    required Color warningColor,
  }) {
    final List<GeneratedExamQuestion> sectionQuestions =
        _controller.currentSectionQuestions;
    final int sectionIdx = _controller.currentSectionIndex;
    final GeneratedExamQuestion item = _controller.currentQuestion;
    final ExamPassage? passage = _controller.currentPassage;
    final ExamSectionId activeSection = _controller.session.activeSection;
    final int? selectedOption = _controller.userAnswers[item.examIndex];
    final bool isFlagged = _controller.isFlagged(item.examIndex);
    final Set<int> flaggedInSection =
        _controller.flaggedSectionIndices(activeSection);

    final List<int> itemNumbers = List<int>.generate(
      sectionQuestions.length,
      (i) => i + 1,
    );
    final List<bool> answeredStates = List<bool>.generate(
      sectionQuestions.length,
      (i) => _controller.userAnswers[sectionQuestions[i].examIndex] != null,
    );

    final int answeredCount = answeredStates.where((a) => a).length;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl,
            AppSpacing.sm,
            AppSpacing.xl,
            AppSpacing.xs,
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: ExamProgressHeader(
                      current: sectionIdx + 1,
                      total: sectionQuestions.length,
                      color: sectionColor,
                      subTextColor: subTextColor,
                      semanticLabel:
                          AppLocalizations.simTestProgressSemantics(),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  _buildQuestionMapButton(
                    isDark: isDark,
                    sectionColor: sectionColor,
                    textColor: textColor,
                    answeredCount: answeredCount,
                    totalCount: sectionQuestions.length,
                    activeIndex: sectionIdx,
                    answeredStates: answeredStates,
                    flaggedIndices: flaggedInSection,
                    warningColor: warningColor,
                    subTextColor: subTextColor,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              QuestionNumberStrip(
                mode: ExamDisplayMode.exam,
                itemNumbers: itemNumbers,
                activeIndex: sectionIdx,
                answeredStates: answeredStates,
                flaggedIndices: flaggedInSection,
                isDark: isDark,
                onTapItem: _controller.goToSectionQuestion,
                itemSemanticBuilder: (number, isActive, isAnswered) {
                  final String base;
                  if (isActive) {
                    base = AppLocalizations.simTestChipActiveSemantics(number);
                  } else if (isAnswered) {
                    base =
                        AppLocalizations.simTestChipAnsweredSemantics(number);
                  } else {
                    base = AppLocalizations.simTestChipUnansweredSemantics(
                      number,
                    );
                  }
                  final bool chipFlagged =
                      flaggedInSection.contains(number - 1);
                  return chipFlagged
                      ? '$base${AppLocalizations.simTestChipFlaggedSuffix()}'
                      : base;
                },
              ),
            ],
          ),
        ),
        Expanded(
          child: AnimatedSwitcher(
            duration: reduceMotion ? Duration.zero : AppSpacing.animNormal,
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            transitionBuilder: (Widget child, Animation<double> animation) {
              if (reduceMotion) return child;
              final slideIn = Tween<Offset>(
                begin: const Offset(0.04, 0.0),
                end: Offset.zero,
              ).animate(animation);

              return FadeTransition(
                opacity: animation,
                child: SlideTransition(position: slideIn, child: child),
              );
            },
            child: SingleChildScrollView(
              key: ValueKey<String>(
                '${_controller.phase.storageKey}_${item.examIndex}',
              ),
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (passage != null) ...[
                    ExamPassageCard(
                      passage: passage,
                      headerLabel: passage.type == ExamPassageType.infoRetrieval
                          ? AppLocalizations.simInfoCardHeader()
                          : AppLocalizations.simPassageCardHeader(),
                      accentColor: sectionColor,
                      isDark: isDark,
                      activeBlankNumber:
                          _resolveActiveBlankNumber(item, passage),
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ],
                  ExamQuestionCardV2(
                    questionNumber: sectionIdx + 1,
                    question: item.question,
                    typeLabel: AppLocalizations.simQuestionTypeShortLabel(
                      item.type.storageKey,
                    ),
                    accentColor: sectionColor,
                    isDark: isDark,
                    starHintText: item.type == ExamQuestionType.sentenceStar
                        ? AppLocalizations.simStarInstructionHint()
                        : null,
                    trailingWidget: _buildFlagToggleButton(
                      isFlagged: isFlagged,
                      isDark: isDark,
                      warningColor: warningColor,
                      subTextColor: subTextColor,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  ...List.generate(item.shuffledOptions.length, (index) {
                    final bool isSelected = selectedOption == index;
                    final String letter = String.fromCharCode(65 + index);
                    final String optionText = item.shuffledOptions[index];
                    return AnswerOptionTile(
                      mode: ExamDisplayMode.exam,
                      index: index,
                      text: optionText,
                      isDark: isDark,
                      isSelected: isSelected,
                      onTap: () => _controller.selectAnswer(index),
                      semanticLabel: AppLocalizations.simTestOptionSemantics(
                        letter,
                        optionText,
                        isSelected,
                      ),
                    );
                  }),
                  const SizedBox(height: AppSpacing.lg),
                ],
              ),
            ),
          ),
        ),
        _buildBottomBar(isDark),
      ],
    );
  }

  Widget _buildFlagToggleButton({
    required bool isFlagged,
    required bool isDark,
    required Color warningColor,
    required Color subTextColor,
  }) {
    final Color fg = isFlagged ? warningColor : subTextColor;
    final Color bg = isFlagged
        ? warningColor.withValues(alpha: 0.14)
        : (isDark
            ? AppColors.surfaceVariantDark
            : AppColors.surfaceVariantLight);
    final Color border = isFlagged
        ? warningColor.withValues(alpha: 0.55)
        : (isDark ? AppColors.borderDark : AppColors.borderLight);

    return Semantics(
      button: true,
      toggled: isFlagged,
      label: AppLocalizations.simFlagToggleSemantics(isFlagged),
      child: Material(
        color: bg,
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
          onTap: () => _controller.toggleFlag(),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: AppSpacing.minTapTarget,
            ),
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.xs,
              ),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                border: Border.all(color: border),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isFlagged
                        ? Icons.flag_rounded
                        : Icons.outlined_flag_rounded,
                    size: 16,
                    color: fg,
                  ),
                  const SizedBox(width: AppSpacing.xxs),
                  Text(
                    AppLocalizations.simFlagLabel(),
                    style: AppTextStyles.labelSmall.copyWith(
                      color: fg,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildQuestionMapButton({
    required bool isDark,
    required Color sectionColor,
    required Color textColor,
    required int answeredCount,
    required int totalCount,
    required int activeIndex,
    required List<bool> answeredStates,
    required Set<int> flaggedIndices,
    required Color warningColor,
    required Color subTextColor,
  }) {
    final Color borderColor =
        isDark ? AppColors.borderDark : AppColors.borderLight;
    final Color surfaceColor =
        isDark ? AppColors.surfaceDark : AppColors.surfaceLight;

    return Semantics(
      button: true,
      label: AppLocalizations.simTestQuestionMapSemantics(
        answeredCount,
        totalCount,
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
        onTap: () => _showQuestionMapDialog(
          isDark: isDark,
          sectionColor: sectionColor,
          warningColor: warningColor,
          textColor: textColor,
          subTextColor: subTextColor,
          activeIndex: activeIndex,
          answeredStates: answeredStates,
          flaggedIndices: flaggedIndices,
        ),
        child: Container(
          constraints: const BoxConstraints(minHeight: AppSpacing.minTapTarget),
          alignment: Alignment.center,
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: 6,
            ),
            decoration: BoxDecoration(
              color: surfaceColor,
              borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
              border: Border.all(color: borderColor),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.grid_view_rounded,
                  size: 15,
                  color: sectionColor,
                ),
                const SizedBox(width: AppSpacing.xxs),
                Text(
                  AppLocalizations.simTestQuestionMapLabel(),
                  style: AppTextStyles.labelSmall.copyWith(
                    color: textColor,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.2,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showQuestionMapDialog({
    required bool isDark,
    required Color sectionColor,
    required Color warningColor,
    required Color textColor,
    required Color subTextColor,
    required int activeIndex,
    required List<bool> answeredStates,
    required Set<int> flaggedIndices,
  }) {
    if (_hasFinished || _isDialogOpen) return;
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    final Color surfaceColor =
        isDark ? AppColors.surfaceDark : AppColors.surfaceLight;
    final Color variantColor =
        isDark ? AppColors.surfaceVariantDark : AppColors.surfaceVariantLight;
    final Color borderColor =
        isDark ? AppColors.borderDark : AppColors.borderLight;
    final Color onAccentColor =
        isDark ? AppColors.onPrimaryDark : AppColors.onPrimaryLight;
    final String sectionTitle = _controller.phase == ExamSessionPhase.part2
        ? AppLocalizations.simExamPart2Header()
        : AppLocalizations.simExamPart1Header();

    _isDialogOpen = true;
    showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      barrierColor: Colors.black.withValues(alpha: 0.54),
      transitionDuration: reduceMotion ? Duration.zero : AppSpacing.animFast,
      pageBuilder: (dialogContext, _, _) {
        return SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Material(
                type: MaterialType.transparency,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppSpacing.maxDialogWidth,
                    maxHeight: 540,
                  ),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    decoration: BoxDecoration(
                      color: surfaceColor,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusXxl),
                      border: Border.all(color: borderColor),
                      boxShadow: AppShadows.dialog(isDark),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    AppLocalizations.simTestQuestionMapTitle(),
                                    style: AppTextStyles.titleLarge.copyWith(
                                      color: textColor,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                  Text(
                                    sectionTitle,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles.labelSmall.copyWith(
                                      color: subTextColor,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.2,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(
                              width: AppSpacing.minTapTarget,
                              height: AppSpacing.minTapTarget,
                              child: IconButton(
                                onPressed: () => Navigator.pop(dialogContext),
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
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),

                        // Compact Legend Row
                        Wrap(
                          spacing: AppSpacing.md,
                          runSpacing: AppSpacing.xs,
                          children: [
                            _MapLegendItem(
                              dotColor: sectionColor,
                              label: AppLocalizations.simTestLegendAnswered(),
                              textColor: subTextColor,
                            ),
                            _MapLegendItem(
                              dotColor: Colors.transparent,
                              borderColor: borderColor,
                              label: AppLocalizations.simTestLegendUnanswered(),
                              textColor: subTextColor,
                            ),
                            _MapLegendItem(
                              icon: Icons.flag_rounded,
                              dotColor: warningColor,
                              label: AppLocalizations.simTestLegendFlagged(),
                              textColor: subTextColor,
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),

                        Flexible(
                          child: GridView.builder(
                            shrinkWrap: true,
                            physics: const BouncingScrollPhysics(),
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 5,
                              mainAxisSpacing: AppSpacing.sm,
                              crossAxisSpacing: AppSpacing.sm,
                              childAspectRatio: 1.0,
                            ),
                            itemCount: answeredStates.length,
                            itemBuilder: (_, index) {
                              final bool isActive = index == activeIndex;
                              final bool isAnswered = answeredStates[index];
                              final bool isFlagged =
                                  flaggedIndices.contains(index);

                              final Color tileBg = isAnswered
                                  ? sectionColor
                                  : (isActive
                                      ? sectionColor.withValues(alpha: 0.14)
                                      : variantColor);
                              final Color tileFg =
                                  isAnswered ? onAccentColor : textColor;
                              final Color tileBorder = isActive
                                  ? sectionColor
                                  : (isFlagged
                                      ? warningColor
                                      : (isAnswered
                                          ? sectionColor
                                          : borderColor));

                              return Semantics(
                                button: true,
                                selected: isActive,
                                label: '${index + 1}',
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(
                                    AppSpacing.radiusMd,
                                  ),
                                  onTap: () {
                                    Navigator.pop(dialogContext);
                                    _controller.goToSectionQuestion(index);
                                  },
                                  child: Stack(
                                    clipBehavior: Clip.none,
                                    children: [
                                      Container(
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          color: tileBg,
                                          borderRadius: BorderRadius.circular(
                                            AppSpacing.radiusMd,
                                          ),
                                          border: Border.all(
                                            color: tileBorder,
                                            width: isActive ? 2.5 : 1.2,
                                          ),
                                        ),
                                        child: Text(
                                          '${index + 1}',
                                          style:
                                              AppTextStyles.titleMedium.copyWith(
                                            color: tileFg,
                                            fontWeight: FontWeight.w900,
                                          ),
                                        ),
                                      ),
                                      if (isFlagged)
                                        Positioned(
                                          top: 3,
                                          right: 3,
                                          child: Icon(
                                            Icons.flag_rounded,
                                            size: 12,
                                            color: isAnswered
                                                ? onAccentColor
                                                : warningColor,
                                          ),
                                        ),
                                    ],
                                  ),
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
    ).then((_) => _isDialogOpen = false);
  }

  Widget _buildConfirmStatsStrip({
    required bool isDark,
    required int answered,
    required int unanswered,
    required int flagged,
    required Color accentColor,
  }) {
    final Color bg =
        isDark ? AppColors.surfaceVariantDark : AppColors.surfaceVariantLight;
    final Color border = isDark ? AppColors.borderDark : AppColors.borderLight;
    final Color textColor =
        isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
    final Color subTextColor =
        isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;
    final Color warningColor =
        isDark ? AppColors.warningDark : AppColors.warningLight;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: border),
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            Expanded(
              child: _ConfirmStatCell(
                value: '$answered',
                label: AppLocalizations.simTestLegendAnswered(),
                valueColor: accentColor,
                labelColor: subTextColor,
              ),
            ),
            VerticalDivider(width: AppSpacing.sm, thickness: 1, color: border),
            Expanded(
              child: _ConfirmStatCell(
                value: '$unanswered',
                label: AppLocalizations.simTestLegendUnanswered(),
                valueColor: unanswered > 0 ? warningColor : textColor,
                labelColor: subTextColor,
              ),
            ),
            VerticalDivider(width: AppSpacing.sm, thickness: 1, color: border),
            Expanded(
              child: _ConfirmStatCell(
                value: '$flagged',
                label: AppLocalizations.simTestLegendFlagged(),
                valueColor: flagged > 0 ? warningColor : subTextColor,
                labelColor: subTextColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomBar(bool isDark) {
    final int sectionIdx = _controller.currentSectionIndex;
    final int sectionTotal = _controller.currentSectionQuestions.length;
    final bool hasPrevious = sectionIdx > 0;
    final bool isLastInSection = sectionIdx == sectionTotal - 1;
    final bool isPart1 = _controller.phase == ExamSessionPhase.part1;
    final Color panelColor =
        isDark ? AppColors.surfaceDark : AppColors.surfaceLight;

    final String primaryLabel;
    final IconData primaryIcon;
    if (!isLastInSection) {
      primaryLabel = AppLocalizations.simTestNextCta();
      primaryIcon = Icons.arrow_forward_rounded;
    } else if (isPart1) {
      primaryLabel = AppLocalizations.simTestNextPart2Cta();
      primaryIcon = Icons.arrow_forward_rounded;
    } else {
      primaryLabel = AppLocalizations.simTestFinishCta();
      primaryIcon = Icons.check_rounded;
    }

    return Container(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.md,
        AppSpacing.xl,
        MediaQuery.of(context).padding.bottom + AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: panelColor,
        border: Border(
          top: BorderSide(
            color: isDark ? AppColors.borderDark : AppColors.borderLight,
          ),
        ),
        boxShadow: AppShadows.navBar(isDark),
      ),
      child: Row(
        children: [
          if (hasPrevious) ...[
            Expanded(
              child: AppButton(
                label: AppLocalizations.simTestPreviousCta(),
                icon: Icons.arrow_back_rounded,
                variant: AppButtonVariant.secondary,
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                onPressed: _controller.previousQuestion,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
          ],
          Expanded(
            child: AppButton(
              label: primaryLabel,
              trailingIcon: primaryIcon,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              onPressed: _handleNextAction,
            ),
          ),
        ],
      ),
    );
  }

  void _showConfirmPart1Dialog() {
    if (_hasFinished || _isDialogOpen) return;
    final bool isDark = globalDarkMode.value;
    final Color primaryColor =
        isDark ? AppColors.primaryDark : AppColors.primaryLight;
    final int answeredCount =
        _controller.answeredCountInSection(ExamSectionId.vocab);
    final int unansweredCount =
        _controller.unansweredCountInSection(ExamSectionId.vocab);
    final int flaggedCount =
        _controller.flaggedSectionIndices(ExamSectionId.vocab).length;

    _isDialogOpen = true;
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: AppSpacing.xs),
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: primaryColor.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.arrow_circle_right_outlined,
                size: 44,
                color: primaryColor,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              AppLocalizations.simTestConfirmPart1Title(),
              textAlign: TextAlign.center,
              style: AppTextStyles.headlineMedium.copyWith(
                color: isDark
                    ? AppColors.textPrimaryDark
                    : AppColors.textPrimaryLight,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            _buildConfirmStatsStrip(
              isDark: isDark,
              answered: answeredCount,
              unanswered: unansweredCount,
              flagged: flaggedCount,
              accentColor: primaryColor,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              unansweredCount > 0
                  ? AppLocalizations.simTestConfirmPart1Unanswered(
                      unansweredCount,
                    )
                  : AppLocalizations.simTestConfirmPart1AllAnswered(),
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMedium.copyWith(
                color: isDark
                    ? AppColors.textSecondaryDark
                    : AppColors.textSecondaryLight,
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: AppLocalizations.simTestCancelCta(),
                    variant: AppButtonVariant.ghost,
                    height: 48,
                    onPressed: () => Navigator.pop(dialogContext),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: AppButton(
                    label: AppLocalizations.simTestNextPart2Cta(),
                    height: 48,
                    onPressed: () {
                      _isDialogOpen = false;
                      Navigator.pop(dialogContext);
                      _controller.finishPart1();
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ).then((_) => _isDialogOpen = false);
  }

  void _showFinishConfirmation() {
    if (_hasFinished || _isDialogOpen) return;
    final bool isDark = globalDarkMode.value;
    final Color primaryColor =
        isDark ? AppColors.primaryDark : AppColors.primaryLight;
    final Color secondaryColor =
        isDark ? AppColors.secondaryDark : AppColors.secondaryLight;
    final int answeredCount =
        _controller.answeredCountInSection(ExamSectionId.grammarReading);
    final int unansweredCount =
        _controller.unansweredCountInSection(ExamSectionId.grammarReading);
    final int flaggedCount =
        _controller.flaggedSectionIndices(ExamSectionId.grammarReading).length;

    _isDialogOpen = true;
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: AppSpacing.xs),
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: primaryColor.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.task_alt_rounded,
                size: 44,
                color: primaryColor,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              AppLocalizations.simTestFinishDialogTitle(),
              textAlign: TextAlign.center,
              style: AppTextStyles.headlineMedium.copyWith(
                color: isDark
                    ? AppColors.textPrimaryDark
                    : AppColors.textPrimaryLight,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            _buildConfirmStatsStrip(
              isDark: isDark,
              answered: answeredCount,
              unanswered: unansweredCount,
              flagged: flaggedCount,
              accentColor: secondaryColor,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              unansweredCount > 0
                  ? AppLocalizations.simTestFinishDialogBodyUnanswered(
                      unansweredCount,
                    )
                  : AppLocalizations.simTestFinishDialogBodyAllAnswered(),
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMedium.copyWith(
                color: isDark
                    ? AppColors.textSecondaryDark
                    : AppColors.textSecondaryLight,
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: AppLocalizations.simTestCancelCta(),
                    variant: AppButtonVariant.ghost,
                    height: 48,
                    onPressed: () => Navigator.pop(dialogContext),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: AppButton(
                    label: AppLocalizations.simTestFinishCta(),
                    height: 48,
                    onPressed: () {
                      _isDialogOpen = false;
                      Navigator.pop(dialogContext);
                      _finishTest();
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ).then((_) => _isDialogOpen = false);
  }

  void _showExitConfirmation() {
    if (_hasFinished || _isDialogOpen) return;
    final bool isDark = globalDarkMode.value;
    final Color errorColor = isDark ? AppColors.errorDark : AppColors.errorLight;

    _isDialogOpen = true;
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: AppSpacing.xs),
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: errorColor.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.warning_amber_rounded,
                size: 48,
                color: errorColor,
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            Text(
              AppLocalizations.simTestExitDialogTitle(),
              textAlign: TextAlign.center,
              style: AppTextStyles.headlineMedium.copyWith(
                color: isDark
                    ? AppColors.textPrimaryDark
                    : AppColors.textPrimaryLight,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              AppLocalizations.simTestExitDialogBody(),
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMedium.copyWith(
                color: isDark
                    ? AppColors.textSecondaryDark
                    : AppColors.textSecondaryLight,
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: AppLocalizations.simTestCancelCta(),
                    variant: AppButtonVariant.ghost,
                    height: 48,
                    onPressed: () => Navigator.pop(dialogContext),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: AppButton(
                    label: AppLocalizations.simTestExitCta(),
                    variant: AppButtonVariant.danger,
                    height: 48,
                    onPressed: () async {
                      _isDialogOpen = false;
                      await SimulationSessionStorage.save(_controller.session);
                      if (dialogContext.mounted) {
                        Navigator.pop(dialogContext);
                      }
                      if (mounted) {
                        Navigator.pop(context);
                      }
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ).then((_) => _isDialogOpen = false);
  }
}

class _MapLegendItem extends StatelessWidget {
  final Color dotColor;
  final Color? borderColor;
  final IconData? icon;
  final String label;
  final Color textColor;

  const _MapLegendItem({
    required this.dotColor,
    required this.label,
    required this.textColor,
    this.borderColor,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null)
          Icon(icon, size: 13, color: dotColor)
        else
          Container(
            width: 11,
            height: 11,
            decoration: BoxDecoration(
              color: dotColor,
              shape: BoxShape.circle,
              border: borderColor != null
                  ? Border.all(color: borderColor!, width: 1.5)
                  : null,
            ),
          ),
        const SizedBox(width: 5),
        Text(
          label,
          style: AppTextStyles.labelSmall.copyWith(
            color: textColor,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.2,
          ),
        ),
      ],
    );
  }
}

class _ConfirmStatCell extends StatelessWidget {
  final String value;
  final String label;
  final Color valueColor;
  final Color labelColor;

  const _ConfirmStatCell({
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
        Text(
          value,
          style: AppTextStyles.titleLarge.copyWith(
            color: valueColor,
            fontWeight: FontWeight.w900,
            height: 1.15,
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
