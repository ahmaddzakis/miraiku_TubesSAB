import '../../data/simulation/exam_config.dart';
import '../../data/simulation/simulation_bank_loader.dart';
import '../../data/simulation/simulation_models.dart';
import '../../data/simulation/simulation_scorer.dart';

/// Encodes, decodes, and inspects JLPT N5 simulation history entries across
/// both format v2 (`/120`, 2 timed sections) and legacy v1 (`/180`).
class SimulationHistoryCodec {
  SimulationHistoryCodec._();

  /// Returns `true` when [entry] is a new v2 (`/120`) simulation record.
  static bool isV2Entry(Map<String, dynamic> entry) {
    final int version = (entry['formatVersion'] as num?)?.toInt() ??
        ExamConfig.legacyFormatVersion;
    return version >= ExamConfig.currentFormatVersion;
  }

  /// Builds a compact, offline-first v2 history record suitable for
  /// `SharedPreferences`, `globalSimulationHistory`, and `public.simulation_history`.
  ///
  /// Stores question IDs + option permutations instead of full question text
  /// so payloads remain small while still supporting lossless offline Review.
  static Map<String, dynamic> buildV2HistoryRecord({
    required GeneratedExam exam,
    required ExamScoreSummary summary,
    required List<int?> userAnswers,
    required Set<int> flaggedIndices,
    required int totalElapsedSeconds,
    required int part1ElapsedSeconds,
    required int part2ElapsedSeconds,
    DateTime? completedAtUtc,
  }) {
    final DateTime completed = (completedAtUtc ?? DateTime.now()).toUtc();
    final List<GeneratedExamQuestion> allQuestions = exam.allQuestions;

    return {
      'formatVersion': ExamConfig.currentFormatVersion,
      'examId': exam.examId,
      'date': completed.toIso8601String(),
      // Unified fields (also readable by legacy helpers safely via formatVersion)
      'languageScore': summary.part1.correctCount,
      'languageTotal': summary.part1.totalQuestions,
      'readingScore': summary.part2.correctCount,
      'readingTotal': summary.part2.totalQuestions,
      // Explicit v2 points & limits
      'part1Points': summary.part1.earnedPoints,
      'part1MaxPoints': summary.part1.maxPoints,
      'part2Points': summary.part2.earnedPoints,
      'part2MaxPoints': summary.part2.maxPoints,
      'totalPoints': summary.totalScore,
      'maxScore': summary.maxScore,
      'passingScore': summary.passingScore,
      'isPassed': summary.isPassed,
      'timeSpentSeconds': totalElapsedSeconds,
      'part1ElapsedSeconds': part1ElapsedSeconds,
      'part2ElapsedSeconds': part2ElapsedSeconds,
      'questionIds': [for (final q in allQuestions) q.id],
      'optionOrders': [for (final q in allQuestions) q.optionOrder],
      'userAnswers': List<int?>.from(userAnswers),
      'flaggedIndices': (flaggedIndices.toList()..sort()),
      'typeBreakdowns': {
        for (final entry in summary.typeBreakdowns.entries)
          entry.key.storageKey: {
            'correct': entry.value.correctCount,
            'total': entry.value.totalQuestions,
          },
      },
    };
  }

  /// Extracts question IDs seen across the most recent [attemptsWindow] v2
  /// history entries so [SimulationExamGenerator] can prioritize unseen items.
  static Set<String> extractRecentQuestionIds(
    List<dynamic> rawHistory, {
    int attemptsWindow = ExamConfig.recentAttemptsWindow,
  }) {
    final Set<String> seen = <String>{};
    int collectedAttempts = 0;

    for (final raw in rawHistory) {
      if (collectedAttempts >= attemptsWindow) break;
      if (raw is! Map) continue;
      final map = Map<String, dynamic>.from(raw);
      if (!isV2Entry(map)) continue;

      final ids = map['questionIds'];
      if (ids is List && ids.isNotEmpty) {
        for (final id in ids) {
          if (id is String && id.isNotEmpty) {
            seen.add(id);
          }
        }
        collectedAttempts++;
      }
    }
    return seen;
  }

  /// Reconstructs a [GeneratedExam] from a saved v2 history entry using the
  /// local [SimulationQuestionBank], restoring the exact shuffled option order
  /// that the user originally saw during that attempt.
  static GeneratedExam? reconstructExamFromV2History(
    Map<String, dynamic> entry, {
    List<ExamQuestion>? questionBank,
    Map<String, ExamPassage>? passagesById,
  }) {
    if (!isV2Entry(entry)) return null;

    final rawIds = entry['questionIds'];
    if (rawIds is! List || rawIds.isEmpty) return null;

    final rawOrders = entry['optionOrders'] as List?;
    final bankList = questionBank ?? SimulationQuestionBank.allQuestions;
    final passageMap = passagesById ?? SimulationQuestionBank.passagesById;
    final Map<String, ExamQuestion> questionById = {
      for (final q in bankList) q.id: q,
    };

    final List<GeneratedExamQuestion> part1 = <GeneratedExamQuestion>[];
    final List<GeneratedExamQuestion> part2 = <GeneratedExamQuestion>[];
    final Map<String, ExamPassage> usedPassages = <String, ExamPassage>{};

    int globalIndex = 0;
    for (int i = 0; i < rawIds.length; i++) {
      final String id = rawIds[i].toString();
      final ExamQuestion? q = questionById[id];
      if (q == null) return null;

      List<int> order = const [0, 1, 2, 3];
      if (rawOrders != null && i < rawOrders.length && rawOrders[i] is List) {
        final parsed = (rawOrders[i] as List)
            .whereType<num>()
            .map((e) => e.toInt())
            .toList();
        if (parsed.length == 4 && parsed.toSet().length == 4) {
          order = parsed;
        }
      }

      final List<String> shuffledOptions = [
        for (final origIdx in order) q.options[origIdx],
      ];
      final int mappedCorrect = order.indexOf(q.correctAnswerIndex);

      if (q.passageId != null && passageMap.containsKey(q.passageId)) {
        usedPassages[q.passageId!] = passageMap[q.passageId!]!;
      }

      final int secIndex =
          q.section == ExamSectionId.vocab ? part1.length : part2.length;
      final item = GeneratedExamQuestion(
        question: q,
        shuffledOptions: List.unmodifiable(shuffledOptions),
        correctAnswerIndex: mappedCorrect >= 0 ? mappedCorrect : 0,
        optionOrder: List.unmodifiable(order),
        examIndex: globalIndex++,
        sectionIndex: secIndex,
      );

      if (q.section == ExamSectionId.vocab) {
        part1.add(item);
      } else {
        part2.add(item);
      }
    }

    return GeneratedExam(
      examId: entry['examId']?.toString() ?? 'reconstructed',
      formatVersion: ExamConfig.currentFormatVersion,
      part1Questions: List.unmodifiable(part1),
      part2Questions: List.unmodifiable(part2),
      passagesById: Map.unmodifiable(usedPassages),
      createdAtUtc:
          DateTime.tryParse(entry['date']?.toString() ?? '')?.toUtc() ??
              DateTime.now().toUtc(),
    );
  }
}
