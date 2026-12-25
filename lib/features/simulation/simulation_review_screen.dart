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
import '../../data/simulation/simulation_models.dart';
import '../../data/simulation_data.dart';
import 'widgets/exam_shared_widgets.dart';

enum _ReviewFilter { all, wrong, correct }

enum _SectionFilter { all, part1, part2 }

class SimulationReviewScreen extends StatefulWidget {
  final List<int?> userAnswers;

  /// V2 generated exam payload (preferred).
  final GeneratedExam? generatedExam;

  /// Optional global indices flagged during the v2 exam.
  final Set<int>? flaggedIndices;

  /// Legacy v1 question list kept for reviewing old `/180` history entries.
  final List<SimulationQuestion>? questions;

  const SimulationReviewScreen({
    super.key,
    required this.userAnswers,
    this.generatedExam,
    this.flaggedIndices,
    this.questions,
  });

  @override
  State<SimulationReviewScreen> createState() => _SimulationReviewScreenState();
}

class _SimulationReviewScreenState extends State<SimulationReviewScreen> {
  int _filteredCursor = 0;
  _ReviewFilter _activeFilter = _ReviewFilter.all;
  _SectionFilter _sectionFilter = _SectionFilter.all;

  late final List<GeneratedExamQuestion>? _v2Questions;
  late final List<SimulationQuestion> _legacyQuestions;

  bool get _isV2 => _v2Questions != null;

  int get _totalQuestionCount =>
      _isV2 ? _v2Questions!.length : _legacyQuestions.length;

  @override
  void initState() {
    super.initState();
    _v2Questions = widget.generatedExam?.allQuestions;
    _legacyQuestions = widget.questions ?? SimulationData.n5Questions;
  }

  bool _isQuestionCorrect(int originalIndex) {
    final int? userAnswer = originalIndex < widget.userAnswers.length
        ? widget.userAnswers[originalIndex]
        : null;
    if (_isV2) {
      return userAnswer == _v2Questions![originalIndex].correctAnswerIndex;
    }
    return userAnswer == _legacyQuestions[originalIndex].correctAnswerIndex;
  }

  bool _matchesSectionFilter(int originalIndex) {
    if (!_isV2 || _sectionFilter == _SectionFilter.all) return true;
    final section = _v2Questions![originalIndex].section;
    if (_sectionFilter == _SectionFilter.part1) {
      return section == ExamSectionId.vocab;
    }
    return section == ExamSectionId.grammarReading;
  }

  List<int> get _sectionIndices {
    final List<int> indices = [];
    for (int i = 0; i < _totalQuestionCount; i++) {
      if (_matchesSectionFilter(i)) indices.add(i);
    }
    return indices;
  }

  List<int> get _filteredIndices {
    final List<int> indices = [];
    for (final i in _sectionIndices) {
      final bool correct = _isQuestionCorrect(i);
      if (_activeFilter == _ReviewFilter.all ||
          (_activeFilter == _ReviewFilter.correct && correct) ||
          (_activeFilter == _ReviewFilter.wrong && !correct)) {
        indices.add(i);
      }
    }
    return indices;
  }

  void _setFilter(_ReviewFilter filter) {
    if (_activeFilter == filter) return;
    setState(() {
      _activeFilter = filter;
      _filteredCursor = 0;
    });
  }

  void _setSectionFilter(_SectionFilter section) {
    if (_sectionFilter == section) return;
    setState(() {
      _sectionFilter = section;
      _filteredCursor = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: globalDarkMode,
      builder: (context, isDark, _) {
        return ValueListenableBuilder<String>(
          valueListenable: globalLanguage,
          builder: (context, lang, _) {
            final Color bgColor =
                isDark ? AppColors.backgroundDark : AppColors.backgroundLight;
            final Color cardColor =
                isDark ? AppColors.surfaceDark : AppColors.surfaceLight;
            final Color primaryColor =
                isDark ? AppColors.primaryDark : AppColors.primaryLight;
            final Color secondaryColor =
                isDark ? AppColors.secondaryDark : AppColors.secondaryLight;
            final Color successColor =
                isDark ? AppColors.successDark : AppColors.successLight;
            final Color errorColor =
                isDark ? AppColors.errorDark : AppColors.errorLight;

            final List<int> sectionScoped = _sectionIndices;
            int totalCorrect = 0;
            for (final i in sectionScoped) {
              if (_isQuestionCorrect(i)) totalCorrect++;
            }
            final int totalWrong = sectionScoped.length - totalCorrect;

            final List<int> visibleIndices = _filteredIndices;
            final int safeCursor = visibleIndices.isEmpty
                ? 0
                : _filteredCursor.clamp(0, visibleIndices.length - 1);

            final Set<int> visibleFlaggedPositions = {
              if (widget.flaggedIndices != null)
                for (int i = 0; i < visibleIndices.length; i++)
                  if (widget.flaggedIndices!.contains(visibleIndices[i])) i,
            };

            return Scaffold(
              backgroundColor: bgColor,
              appBar: AppBar(
                backgroundColor: Colors.transparent,
                elevation: 0,
                leading: Semantics(
                  button: true,
                  label: AppLocalizations.simReviewBackSemantics(),
                  child: IconButton(
                    icon: Icon(
                      Icons.arrow_back_ios_new_rounded,
                      color: _textColor(isDark),
                      size: 20,
                    ),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
                title: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    AppLocalizations.simReviewAppBarTitle(),
                    style: AppTextStyles.titleLarge.copyWith(
                      color: _textColor(isDark),
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1,
                    ),
                  ),
                ),
                centerTitle: true,
              ),
              body: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppSpacing.maxContentWidth,
                  ),
                  child: Column(
                    children: [
                      // 1. Section Group Tabs (v2) + Status Filter Chips + Strip
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.xl,
                          vertical: AppSpacing.xs,
                        ),
                        child: Column(
                          children: [
                            if (_isV2) ...[
                              Row(
                                children: [
                                  Expanded(
                                    child: _buildFilterChip(
                                      label: AppLocalizations
                                          .simReviewSectionAll(),
                                      isSelected:
                                          _sectionFilter == _SectionFilter.all,
                                      activeColor: primaryColor,
                                      isDark: isDark,
                                      onTap: () =>
                                          _setSectionFilter(_SectionFilter.all),
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.xs),
                                  Expanded(
                                    child: _buildFilterChip(
                                      label: AppLocalizations
                                          .simReviewSectionPart1(),
                                      isSelected: _sectionFilter ==
                                          _SectionFilter.part1,
                                      activeColor: primaryColor,
                                      isDark: isDark,
                                      onTap: () => _setSectionFilter(
                                        _SectionFilter.part1,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.xs),
                                  Expanded(
                                    child: _buildFilterChip(
                                      label: AppLocalizations
                                          .simReviewSectionPart2(),
                                      isSelected: _sectionFilter ==
                                          _SectionFilter.part2,
                                      activeColor: secondaryColor,
                                      isDark: isDark,
                                      onTap: () => _setSectionFilter(
                                        _SectionFilter.part2,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.xs),
                            ],
                            Row(
                              children: [
                                Expanded(
                                  child: _buildFilterChip(
                                    label: AppLocalizations.simReviewFilterAll(
                                      sectionScoped.length,
                                    ),
                                    isSelected:
                                        _activeFilter == _ReviewFilter.all,
                                    activeColor: primaryColor,
                                    isDark: isDark,
                                    onTap: () => _setFilter(_ReviewFilter.all),
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.xs),
                                Expanded(
                                  child: _buildFilterChip(
                                    label:
                                        AppLocalizations.simReviewFilterWrong(
                                      totalWrong,
                                    ),
                                    isSelected:
                                        _activeFilter == _ReviewFilter.wrong,
                                    activeColor: errorColor,
                                    isDark: isDark,
                                    onTap: () =>
                                        _setFilter(_ReviewFilter.wrong),
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.xs),
                                Expanded(
                                  child: _buildFilterChip(
                                    label:
                                        AppLocalizations.simReviewFilterCorrect(
                                      totalCorrect,
                                    ),
                                    isSelected:
                                        _activeFilter == _ReviewFilter.correct,
                                    activeColor: successColor,
                                    isDark: isDark,
                                    onTap: () =>
                                        _setFilter(_ReviewFilter.correct),
                                  ),
                                ),
                              ],
                            ),
                            if (visibleIndices.isNotEmpty) ...[
                              const SizedBox(height: AppSpacing.sm),
                              ExamProgressHeader(
                                current: safeCursor + 1,
                                total: visibleIndices.length,
                                color: primaryColor,
                                subTextColor: _subTextColor(isDark),
                                semanticLabel: AppLocalizations
                                    .simReviewProgressSemantics(),
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              QuestionNumberStrip(
                                mode: ExamDisplayMode.review,
                                itemNumbers: visibleIndices
                                    .map((origIdx) => origIdx + 1)
                                    .toList(),
                                activeIndex: safeCursor,
                                correctStates: visibleIndices
                                    .map(_isQuestionCorrect)
                                    .toList(),
                                flaggedIndices: visibleFlaggedPositions,
                                isDark: isDark,
                                onTapItem: (idx) =>
                                    setState(() => _filteredCursor = idx),
                              ),
                            ],
                          ],
                        ),
                      ),

                      // 2. Question, Answer Comparison, and Study Note Explanation
                      Expanded(
                        child: visibleIndices.isEmpty
                            ? _buildEmptyFilterState(
                                isDark: isDark,
                                primaryColor: primaryColor,
                              )
                            : _isV2
                                ? _buildV2QuestionReviewContent(
                                    originalIndex: visibleIndices[safeCursor],
                                    isDark: isDark,
                                    primaryColor: primaryColor,
                                    secondaryColor: secondaryColor,
                                    successColor: successColor,
                                    errorColor: errorColor,
                                  )
                                : _buildLegacyQuestionReviewContent(
                                    originalIndex: visibleIndices[safeCursor],
                                    isDark: isDark,
                                    primaryColor: primaryColor,
                                    secondaryColor: secondaryColor,
                                    successColor: successColor,
                                    errorColor: errorColor,
                                  ),
                      ),

                      // 3. Bottom Navigation Bar
                      if (visibleIndices.isNotEmpty)
                        Container(
                          padding: EdgeInsets.fromLTRB(
                            AppSpacing.xl,
                            AppSpacing.md,
                            AppSpacing.xl,
                            MediaQuery.of(context).padding.bottom +
                                AppSpacing.md,
                          ),
                          decoration: BoxDecoration(
                            color: cardColor,
                            border: Border(
                              top: BorderSide(
                                color: isDark
                                    ? AppColors.borderDark
                                    : AppColors.borderLight,
                              ),
                            ),
                            boxShadow: AppShadows.navBar(isDark),
                          ),
                          child: Row(
                            children: [
                              if (safeCursor > 0) ...[
                                Expanded(
                                  child: AppButton(
                                    label: AppLocalizations
                                        .simReviewPreviousCta(),
                                    icon: Icons.arrow_back_rounded,
                                    variant: AppButtonVariant.secondary,
                                    onPressed: () => setState(
                                      () => _filteredCursor = safeCursor - 1,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.md),
                              ],
                              Expanded(
                                child: AppButton(
                                  label: safeCursor < visibleIndices.length - 1
                                      ? AppLocalizations.simReviewNextCta()
                                      : AppLocalizations.simReviewDoneCta(),
                                  trailingIcon:
                                      safeCursor < visibleIndices.length - 1
                                          ? Icons.arrow_forward_rounded
                                          : Icons.check_rounded,
                                  onPressed:
                                      safeCursor < visibleIndices.length - 1
                                          ? () => setState(
                                                () => _filteredCursor =
                                                    safeCursor + 1,
                                              )
                                          : () => Navigator.pop(context),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildFilterChip({
    required String label,
    required bool isSelected,
    required Color activeColor,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    final Color borderColor = isSelected
        ? activeColor
        : (isDark ? AppColors.borderDark : AppColors.borderLight);
    final Color bgColor = isSelected
        ? activeColor.withValues(alpha: isDark ? 0.2 : 0.14)
        : (isDark ? AppColors.surfaceDark : AppColors.surfaceLight);
    final Color labelColor =
        isSelected ? activeColor : _subTextColor(isDark);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 40),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.xs,
          ),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
            border: Border.all(
              color: borderColor,
              width: isSelected ? 1.5 : 1.0,
            ),
          ),
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                style: AppTextStyles.labelSmall.copyWith(
                  color: labelColor,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyFilterState({
    required bool isDark,
    required Color primaryColor,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: AppCard(
          padding: const EdgeInsets.all(AppSpacing.xxl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.check_circle_outline_rounded,
                size: 56,
                color: primaryColor,
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                AppLocalizations.simReviewEmptyFilterTitle(),
                textAlign: TextAlign.center,
                style: AppTextStyles.titleLarge.copyWith(
                  color: _textColor(isDark),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              AppButton(
                label: AppLocalizations.simReviewShowAllCta(),
                expand: false,
                onPressed: () {
                  setState(() {
                    _activeFilter = _ReviewFilter.all;
                    _sectionFilter = _SectionFilter.all;
                    _filteredCursor = 0;
                  });
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildV2QuestionReviewContent({
    required int originalIndex,
    required bool isDark,
    required Color primaryColor,
    required Color secondaryColor,
    required Color successColor,
    required Color errorColor,
  }) {
    final GeneratedExamQuestion item = _v2Questions![originalIndex];
    final ExamQuestion q = item.question;
    final ExamPassage? passage = widget.generatedExam?.passageFor(item);
    final bool isPart2 = q.section == ExamSectionId.grammarReading;
    final Color sectionColor = isPart2 ? secondaryColor : primaryColor;
    final int? userAnswer = originalIndex < widget.userAnswers.length
        ? widget.userAnswers[originalIndex]
        : null;
    final bool isCorrect = userAnswer == item.correctAnswerIndex;
    final bool isEn = globalLanguage.value == 'en';

    return SingleChildScrollView(
      key: ValueKey<int>(originalIndex),
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (passage != null) ...[
            ExamPassageCard(
              passage: passage,
              headerLabel: passage.infoTable != null
                  ? AppLocalizations.simInfoCardHeader()
                  : AppLocalizations.simPassageCardHeader(),
              accentColor: sectionColor,
              isDark: isDark,
              activeBlankNumber: q.type == ExamQuestionType.textGrammar
                  ? q.passageOrder
                  : null,
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          ExamQuestionCardV2(
            questionNumber: originalIndex + 1,
            question: q,
            typeLabel:
                AppLocalizations.simQuestionTypeShortLabel(q.type.storageKey),
            accentColor: sectionColor,
            isDark: isDark,
            starHintText: q.starSentence != null
                ? AppLocalizations.simStarInstructionHint()
                : null,
            trailingWidget: AppBadge(
              label: isCorrect
                  ? AppLocalizations.simReviewStatusCorrect()
                  : AppLocalizations.simReviewStatusWrong(),
              icon: isCorrect
                  ? Icons.check_circle_rounded
                  : Icons.cancel_rounded,
              color: isCorrect ? successColor : errorColor,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          ...List.generate(item.shuffledOptions.length, (index) {
            final bool isCorrectOption = index == item.correctAnswerIndex;
            final bool isUserSelected = index == userAnswer;

            String? statusTag;
            if (isCorrectOption) {
              statusTag = isUserSelected
                  ? AppLocalizations.simReviewTagYourAnswer()
                  : AppLocalizations.simReviewTagCorrectAnswer();
            } else if (isUserSelected && !isCorrectOption) {
              statusTag = AppLocalizations.simReviewTagYourChoice();
            }

            return AnswerOptionTile(
              mode: ExamDisplayMode.review,
              index: index,
              text: item.shuffledOptions[index],
              isDark: isDark,
              isSelected: isUserSelected,
              isCorrectOption: isCorrectOption,
              reviewStatusTag: statusTag,
            );
          }),
          const SizedBox(height: AppSpacing.md),
          _buildExplanationCard(
            explanation: q.explanationForLocale(isEn),
            isDark: isDark,
            primaryColor: primaryColor,
          ),
          const SizedBox(height: AppSpacing.xxl),
        ],
      ),
    );
  }

  Widget _buildLegacyQuestionReviewContent({
    required int originalIndex,
    required bool isDark,
    required Color primaryColor,
    required Color secondaryColor,
    required Color successColor,
    required Color errorColor,
  }) {
    final question = _legacyQuestions[originalIndex];
    final bool isReading = question.section == 'Reading';
    final Color sectionColor = isReading ? secondaryColor : primaryColor;
    final int? userAnswer = originalIndex < widget.userAnswers.length
        ? widget.userAnswers[originalIndex]
        : null;
    final bool isCorrect = userAnswer == question.correctAnswerIndex;

    return SingleChildScrollView(
      key: ValueKey<int>(originalIndex),
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ExamQuestionCard(
            questionNumber: originalIndex + 1,
            question: question,
            sectionLabel: isReading
                ? AppLocalizations.simExamSectionReading()
                : AppLocalizations.simExamSectionLanguage(),
            sectionColor: sectionColor,
            isDark: isDark,
            trailingBadge: AppBadge(
              label: isCorrect
                  ? AppLocalizations.simReviewStatusCorrect()
                  : AppLocalizations.simReviewStatusWrong(),
              icon: isCorrect
                  ? Icons.check_circle_rounded
                  : Icons.cancel_rounded,
              color: isCorrect ? successColor : errorColor,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          ...List.generate(question.options.length, (index) {
            final bool isCorrectOption = index == question.correctAnswerIndex;
            final bool isUserSelected = index == userAnswer;

            String? statusTag;
            if (isCorrectOption) {
              statusTag = isUserSelected
                  ? AppLocalizations.simReviewTagYourAnswer()
                  : AppLocalizations.simReviewTagCorrectAnswer();
            } else if (isUserSelected && !isCorrectOption) {
              statusTag = AppLocalizations.simReviewTagYourChoice();
            }

            return AnswerOptionTile(
              mode: ExamDisplayMode.review,
              index: index,
              text: question.options[index],
              isDark: isDark,
              isSelected: isUserSelected,
              isCorrectOption: isCorrectOption,
              reviewStatusTag: statusTag,
            );
          }),
          const SizedBox(height: AppSpacing.md),
          if (question.explanationId != null || question.explanationEn != null)
            _buildExplanationCard(
              explanation: (globalLanguage.value == 'id'
                      ? question.explanationId
                      : question.explanationEn) ??
                  question.explanationId ??
                  '',
              isDark: isDark,
              primaryColor: primaryColor,
            ),
          const SizedBox(height: AppSpacing.xxl),
        ],
      ),
    );
  }

  Widget _buildExplanationCard({
    required String explanation,
    required bool isDark,
    required Color primaryColor,
  }) {
    if (explanation.trim().isEmpty) return const SizedBox.shrink();
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.primaryContainerDark.withValues(alpha: 0.45)
            : AppColors.primaryContainerLight.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        border: Border.all(
          color: primaryColor.withValues(alpha: 0.35),
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpacing.xs),
                decoration: BoxDecoration(
                  color: primaryColor.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                ),
                child: Icon(
                  Icons.lightbulb_outline_rounded,
                  size: 18,
                  color: primaryColor,
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  AppLocalizations.simReviewExplanationHeader(),
                  style: AppTextStyles.labelMedium.copyWith(
                    color: primaryColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            explanation,
            style: AppTextStyles.bodyLarge.copyWith(
              color: _textColor(isDark),
            ),
          ),
        ],
      ),
    );
  }

  Color _textColor(bool isDark) =>
      isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
  Color _subTextColor(bool isDark) =>
      isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;
}
