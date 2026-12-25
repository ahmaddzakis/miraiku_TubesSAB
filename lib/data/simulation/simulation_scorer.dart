import 'dart:math' as math;

import 'exam_config.dart';
import 'simulation_models.dart';

/// Supportive performance tier derived from an exam score.
enum ExamPerformanceTier {
  mastery,
  ready,
  passed,
  almost,
  practice,
}

/// Score summary for a single timed exam section.
class ExamSectionScore {
  final ExamSectionId section;
  final int totalQuestions;
  final int correctCount;
  final int wrongCount;
  final int unansweredCount;
  final int earnedPoints;
  final int maxPoints;

  const ExamSectionScore({
    required this.section,
    required this.totalQuestions,
    required this.correctCount,
    required this.wrongCount,
    required this.unansweredCount,
    required this.earnedPoints,
    required this.maxPoints,
  });

  int get answeredCount => correctCount + wrongCount;

  double get accuracy =>
      totalQuestions == 0 ? 0.0 : correctCount / totalQuestions;

  double get scoreRatio => maxPoints == 0 ? 0.0 : earnedPoints / maxPoints;
}

/// Per-question-type diagnostic count for review and post-exam breakdown.
class ExamTypeBreakdown {
  final ExamQuestionType type;
  final int totalQuestions;
  final int correctCount;
  final int wrongCount;
  final int unansweredCount;

  const ExamTypeBreakdown({
    required this.type,
    required this.totalQuestions,
    required this.correctCount,
    required this.wrongCount,
    required this.unansweredCount,
  });

  int get earnedPoints => correctCount * ExamConfig.pointsPerQuestion;
  int get maxPoints => totalQuestions * ExamConfig.pointsPerQuestion;
}

/// Complete grading output for a JLPT N5 v2 written simulation attempt.
class ExamScoreSummary {
  final int formatVersion;
  final ExamSectionScore part1;
  final ExamSectionScore part2;
  final int totalScore;
  final int maxScore;
  final int passingScore;
  final bool isPassed;
  final ExamPerformanceTier performanceTier;
  final Map<ExamQuestionType, ExamTypeBreakdown> typeBreakdowns;

  const ExamScoreSummary({
    required this.formatVersion,
    required this.part1,
    required this.part2,
    required this.totalScore,
    required this.maxScore,
    required this.passingScore,
    required this.isPassed,
    required this.performanceTier,
    required this.typeBreakdowns,
  });

  int get totalQuestions => part1.totalQuestions + part2.totalQuestions;
  int get totalCorrect => part1.correctCount + part2.correctCount;
  int get totalWrong => part1.wrongCount + part2.wrongCount;
  int get totalUnanswered => part1.unansweredCount + part2.unansweredCount;

  int get gapToPass => math.max(0, passingScore - totalScore);

  double get overallRatio => maxScore == 0 ? 0.0 : totalScore / maxScore;
}

/// Pure scoring calculator strictly driven by [ExamConfig].
class SimulationScorer {
  const SimulationScorer._();

  /// Grades [exam] against [userAnswers] (indexed 0..59 matching
  /// [GeneratedExam.allQuestions]).
  ///
  /// Rules:
  /// - Correct answer: +[ExamConfig.pointsPerQuestion] (2 pts).
  /// - Wrong answer: 0 pts (no negative marking).
  /// - Unanswered (`null` or out-of-range): 0 pts.
  /// - Passed when `totalScore >= ExamConfig.passingScore` (54 / 120).
  static ExamScoreSummary grade({
    required GeneratedExam exam,
    required List<int?> userAnswers,
  }) {
    final List<GeneratedExamQuestion> allQuestions = exam.allQuestions;

    final ExamSectionScore part1 = _gradeSection(
      section: ExamSectionId.vocab,
      questions: exam.part1Questions,
      userAnswers: userAnswers,
    );

    final ExamSectionScore part2 = _gradeSection(
      section: ExamSectionId.grammarReading,
      questions: exam.part2Questions,
      userAnswers: userAnswers,
    );

    final Map<ExamQuestionType, ExamTypeBreakdown> breakdowns =
        _gradeByType(allQuestions: allQuestions, userAnswers: userAnswers);

    final int totalScore = part1.earnedPoints + part2.earnedPoints;
    final int maxScore = part1.maxPoints + part2.maxPoints;
    final bool isPassed = totalScore >= ExamConfig.passingScore;

    return ExamScoreSummary(
      formatVersion: exam.formatVersion,
      part1: part1,
      part2: part2,
      totalScore: totalScore,
      maxScore: maxScore,
      passingScore: ExamConfig.passingScore,
      isPassed: isPassed,
      performanceTier: resolveTier(
        totalScore,
        formatVersion: exam.formatVersion,
      ),
      typeBreakdowns: Map.unmodifiable(breakdowns),
    );
  }

  /// Resolves the supportive tier for both v2 (`/120`, pass `54`) and legacy
  /// v1 (`/180`, pass `80`) history records.
  static ExamPerformanceTier resolveTier(
    num score, {
    int formatVersion = ExamConfig.currentFormatVersion,
  }) {
    final int pts = score.round();
    if (formatVersion <= ExamConfig.legacyFormatVersion) {
      if (pts >= ExamConfig.legacyTierMasteryMinScore) {
        return ExamPerformanceTier.mastery;
      }
      if (pts >= ExamConfig.legacyTierReadyMinScore) {
        return ExamPerformanceTier.ready;
      }
      if (pts >= ExamConfig.legacyPassingScore) {
        return ExamPerformanceTier.passed;
      }
      if (pts >= ExamConfig.legacyTierAlmostMinScore) {
        return ExamPerformanceTier.almost;
      }
      return ExamPerformanceTier.practice;
    }

    if (pts >= ExamConfig.tierMasteryMinScore) {
      return ExamPerformanceTier.mastery;
    }
    if (pts >= ExamConfig.tierReadyMinScore) {
      return ExamPerformanceTier.ready;
    }
    if (pts >= ExamConfig.tierPassedMinScore) {
      return ExamPerformanceTier.passed;
    }
    if (pts >= ExamConfig.tierAlmostMinScore) {
      return ExamPerformanceTier.almost;
    }
    return ExamPerformanceTier.practice;
  }

  /// Remaining points to reach the passing target for the given format version.
  static int computeGapToPass(
    num score, {
    int formatVersion = ExamConfig.currentFormatVersion,
  }) {
    final bool isLegacy = formatVersion <= ExamConfig.legacyFormatVersion;
    final int maxPts =
        isLegacy ? ExamConfig.legacyMaxScore : ExamConfig.maxScore;
    final int target =
        isLegacy ? ExamConfig.legacyPassingScore : ExamConfig.passingScore;
    final int clamped = score.round().clamp(0, maxPts);
    return math.max(0, target - clamped);
  }

  static ExamSectionScore _gradeSection({
    required ExamSectionId section,
    required List<GeneratedExamQuestion> questions,
    required List<int?> userAnswers,
  }) {
    int correct = 0;
    int wrong = 0;
    int unanswered = 0;

    for (final item in questions) {
      final int? selected = item.examIndex < userAnswers.length
          ? userAnswers[item.examIndex]
          : null;
      if (selected == null) {
        unanswered++;
      } else if (selected == item.correctAnswerIndex) {
        correct++;
      } else {
        wrong++;
      }
    }

    final int earnedPoints = (correct * ExamConfig.pointsPerQuestion) +
        (unanswered * ExamConfig.unansweredPoints) -
        (wrong * ExamConfig.wrongAnswerPenalty);

    return ExamSectionScore(
      section: section,
      totalQuestions: questions.length,
      correctCount: correct,
      wrongCount: wrong,
      unansweredCount: unanswered,
      earnedPoints: math.max(0, earnedPoints),
      maxPoints: questions.length * ExamConfig.pointsPerQuestion,
    );
  }

  static Map<ExamQuestionType, ExamTypeBreakdown> _gradeByType({
    required List<GeneratedExamQuestion> allQuestions,
    required List<int?> userAnswers,
  }) {
    final Map<ExamQuestionType, _MutableTypeCount> counts = {};

    for (final item in allQuestions) {
      final bucket = counts.putIfAbsent(item.type, _MutableTypeCount.new);
      bucket.total++;
      final int? selected = item.examIndex < userAnswers.length
          ? userAnswers[item.examIndex]
          : null;
      if (selected == null) {
        bucket.unanswered++;
      } else if (selected == item.correctAnswerIndex) {
        bucket.correct++;
      } else {
        bucket.wrong++;
      }
    }

    return {
      for (final entry in counts.entries)
        entry.key: ExamTypeBreakdown(
          type: entry.key,
          totalQuestions: entry.value.total,
          correctCount: entry.value.correct,
          wrongCount: entry.value.wrong,
          unansweredCount: entry.value.unanswered,
        ),
    };
  }
}

class _MutableTypeCount {
  int total = 0;
  int correct = 0;
  int wrong = 0;
  int unanswered = 0;
}
