import 'exam_config.dart';
import 'grammar_form_bank.dart';
import 'grammar_star_bank.dart';
import 'passages_bank.dart';
import 'reading_questions_bank.dart';
import 'simulation_models.dart';
import 'vocab_context_bank.dart';
import 'vocab_kanji_reading_bank.dart';
import 'vocab_orthography_bank.dart';
import 'vocab_paraphrase_bank.dart';

/// Inventory breakdown for a single [ExamQuestionType].
class BankTypeInventory {
  final ExamQuestionType type;
  final int total;
  final int approved;
  final int needsReview;
  final int examQuota;
  final int targetBankSize;

  const BankTypeInventory({
    required this.type,
    required this.total,
    required this.approved,
    required this.needsReview,
    required this.examQuota,
    required this.targetBankSize,
  });

  bool get meetsTargetSize => total >= targetBankSize;
  bool get hasEnoughApprovedForExam => approved >= examQuota;
}

/// Central loader aggregating all modular JLPT N5 simulation banks.
class SimulationQuestionBank {
  SimulationQuestionBank._();

  static final List<ExamQuestion> allQuestions = List.unmodifiable([
    ...vocabKanjiReadingBank,
    ...vocabOrthographyBank,
    ...vocabContextBank,
    ...vocabParaphraseBank,
    ...grammarFormBank,
    ...grammarStarBank,
    ...readingQuestionsBank,
  ]);

  static final List<ExamPassage> allPassages = List.unmodifiable(
    simulationPassagesBank,
  );

  static final Map<String, ExamPassage> passagesById = Map.unmodifiable({
    for (final passage in allPassages) passage.id: passage,
  });

  /// Returns inventory counts per [ExamQuestionType] in canonical [ExamConfig] order.
  static List<BankTypeInventory> inventoryReport() {
    return [
      for (final quota in ExamConfig.allQuotas) _inventoryForQuota(quota),
    ];
  }

  /// Checks whether the bank can currently generate a valid 60-question exam
  /// under the given [includeUnreviewed] policy.
  static bool canGenerateExam({required bool includeUnreviewed}) {
    final eligiblePassageIds = {
      for (final p in allPassages)
        if (includeUnreviewed || !p.needsReview) p.id,
    };

    for (final quota in ExamConfig.allQuotas) {
      final matching = allQuestions.where((q) {
        if (q.type != quota.type) return false;
        if (!includeUnreviewed && q.needsReview) return false;
        if (q.type.requiresPassage) {
          final pid = q.passageId;
          if (pid == null || !eligiblePassageIds.contains(pid)) return false;
        }
        return true;
      }).toList();

      if (!quota.isGroupedPassage) {
        if (matching.length < quota.questionCount) return false;
      } else {
        final Map<String, int> byPassage = {};
        for (final q in matching) {
          final pid = q.passageId;
          if (pid == null) continue;
          byPassage[pid] = (byPassage[pid] ?? 0) + 1;
        }
        final int validGroups = byPassage.values
            .where((count) => count == quota.questionsPerGroup)
            .length;
        if (validGroups < quota.groupCount) return false;
      }
    }
    return true;
  }

  static BankTypeInventory _inventoryForQuota(ExamTypeQuota quota) {
    int total = 0;
    int approved = 0;
    int needsReview = 0;

    for (final q in allQuestions) {
      if (q.type != quota.type) continue;
      total++;
      if (q.needsReview) {
        needsReview++;
      } else {
        approved++;
      }
    }

    return BankTypeInventory(
      type: quota.type,
      total: total,
      approved: approved,
      needsReview: needsReview,
      examQuota: quota.questionCount,
      targetBankSize: ExamConfig.targetBankCountFor(quota.type),
    );
  }
}
