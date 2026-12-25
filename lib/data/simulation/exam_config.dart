import 'simulation_models.dart';

/// Quota specification for a single JLPT N5 question type within an exam.
class ExamTypeQuota {
  final ExamQuestionType type;

  /// Number of questions of this type included in a single exam attempt.
  final int questionCount;

  /// Number of passage groups to select (`0` for standalone non-passage items).
  final int groupCount;

  /// Exact number of sub-questions required per passage group (`1` if standalone).
  final int questionsPerGroup;

  const ExamTypeQuota({
    required this.type,
    required this.questionCount,
    this.groupCount = 0,
    this.questionsPerGroup = 1,
  }) : assert(
          groupCount == 0 || groupCount * questionsPerGroup == questionCount,
          'groupCount * questionsPerGroup must equal questionCount',
        );

  bool get isGroupedPassage => groupCount > 0;
}

/// Configuration for one timed exam section.
class ExamSectionConfig {
  final ExamSectionId id;
  final int durationMinutes;
  final List<ExamTypeQuota> quotas;

  const ExamSectionConfig({
    required this.id,
    required this.durationMinutes,
    required this.quotas,
  });

  Duration get duration => Duration(minutes: durationMinutes);
  int get durationSeconds => durationMinutes * 60;

  int get questionCount =>
      quotas.fold<int>(0, (sum, quota) => sum + quota.questionCount);

  int get maxPoints => questionCount * ExamConfig.pointsPerQuestion;
}

/// Single source of truth for all JLPT N5 written simulation rules & constants.
///
/// Format v2 mirrors the official JLPT N5 written sections (without Listening):
/// - Total: 60 questions, 60 minutes (20 + 40), 4 options (A–D), 2 pts each.
/// - Max score: 120 (Part 1 = 50, Part 2 = 70).
/// - Passing target: 54 / 120 (45.0%, aligned with official 80 / 180 = 44.4%).
class ExamConfig {
  ExamConfig._();

  // --- Versioning ---
  static const int currentFormatVersion = 2;
  static const int legacyFormatVersion = 1;

  // --- Access & Economy (unchanged MIRAIku rules) ---
  static const int minXpToUnlock = 1500;
  static const int ticketCostXp = 100;

  // --- Scoring Rules (v2) ---
  static const int optionsPerQuestion = 4;
  static const int pointsPerQuestion = 2;
  static const int unansweredPoints = 0;
  static const int wrongAnswerPenalty = 0;
  static const int maxScore = 120;
  static const int passingScore = 54;

  // --- Performance Tier Thresholds (v2, out of 120) ---
  static const int tierMasteryMinScore = 96; // 80%
  static const int tierReadyMinScore = 74; // ~61.7%
  static const int tierPassedMinScore = passingScore; // 45%
  static const int tierAlmostMinScore = 36; // 30%

  // --- Legacy Format Constants (v1, read-only for old history entries) ---
  static const int legacyMaxScore = 180;
  static const int legacyPassingScore = 80;
  static const int legacyMaxLangPoints = 60;
  static const int legacyMaxReadPoints = 120;
  static const int legacyTierMasteryMinScore = 144;
  static const int legacyTierReadyMinScore = 110;
  static const int legacyTierAlmostMinScore = 50;

  // --- Anti-Repeat & Bank Health ---
  /// Minimum bank multiplier relative to a single exam (2x per question type).
  static const int targetBankMultiplier = 2;

  /// Number of recent attempts considered when avoiding repeated questions.
  static const int recentAttemptsWindow = 2;

  // --- Section Definitions ---
  static const ExamSectionConfig part1Vocab = ExamSectionConfig(
    id: ExamSectionId.vocab,
    durationMinutes: 20,
    quotas: [
      ExamTypeQuota(
        type: ExamQuestionType.kanjiReading,
        questionCount: 8,
      ),
      ExamTypeQuota(
        type: ExamQuestionType.orthography,
        questionCount: 6,
      ),
      ExamTypeQuota(
        type: ExamQuestionType.contextVocab,
        questionCount: 7,
      ),
      ExamTypeQuota(
        type: ExamQuestionType.paraphrase,
        questionCount: 4,
      ),
    ],
  );

  static const ExamSectionConfig part2GrammarReading = ExamSectionConfig(
    id: ExamSectionId.grammarReading,
    durationMinutes: 40,
    quotas: [
      ExamTypeQuota(
        type: ExamQuestionType.grammarForm,
        questionCount: 15,
      ),
      ExamTypeQuota(
        type: ExamQuestionType.sentenceStar,
        questionCount: 5,
      ),
      ExamTypeQuota(
        type: ExamQuestionType.textGrammar,
        questionCount: 5,
        groupCount: 1,
        questionsPerGroup: 5,
      ),
      ExamTypeQuota(
        type: ExamQuestionType.shortReading,
        questionCount: 4,
        groupCount: 4,
        questionsPerGroup: 1,
      ),
      ExamTypeQuota(
        type: ExamQuestionType.mediumReading,
        questionCount: 4,
        groupCount: 2,
        questionsPerGroup: 2,
      ),
      ExamTypeQuota(
        type: ExamQuestionType.infoRetrieval,
        questionCount: 2,
        groupCount: 1,
        questionsPerGroup: 2,
      ),
    ],
  );

  static const List<ExamSectionConfig> sections = [
    part1Vocab,
    part2GrammarReading,
  ];

  static ExamSectionConfig sectionById(ExamSectionId id) =>
      id == ExamSectionId.vocab ? part1Vocab : part2GrammarReading;

  static List<ExamTypeQuota> get allQuotas => [
        ...part1Vocab.quotas,
        ...part2GrammarReading.quotas,
      ];

  static int get totalQuestions =>
      part1Vocab.questionCount + part2GrammarReading.questionCount;

  static int get totalMinutes =>
      part1Vocab.durationMinutes + part2GrammarReading.durationMinutes;

  static const int part1MaxPoints = 50;
  static const int part2MaxPoints = 70;

  /// Target bank count per question type (2x single exam quota).
  static int targetBankCountFor(ExamQuestionType type) {
    final quota = allQuotas.firstWhere((q) => q.type == type);
    return quota.questionCount * targetBankMultiplier;
  }
}
