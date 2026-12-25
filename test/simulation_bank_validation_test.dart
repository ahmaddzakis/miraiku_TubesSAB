import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:miraiku/data/simulation/simulation_bank_loader.dart';
import 'package:miraiku/data/simulation/simulation_exam_generator.dart';
import 'package:miraiku/data/simulation/simulation_models.dart';

void main() {
  group('SimulationQuestionBank integrity', () {
    test('meets >= 2x target bank size for every JLPT N5 question type', () {
      final report = SimulationQuestionBank.inventoryReport();
      expect(report.length, ExamQuestionType.values.length);

      int totalQuestions = 0;
      int totalApproved = 0;
      int totalNeedsReview = 0;

      for (final item in report) {
        expect(
          item.meetsTargetSize,
          isTrue,
          reason:
              '${item.type.storageKey} has ${item.total}, expected >= ${item.targetBankSize}',
        );
        totalQuestions += item.total;
        totalApproved += item.approved;
        totalNeedsReview += item.needsReview;
      }

      expect(totalQuestions, 132);
      expect(totalApproved, 27);
      expect(totalNeedsReview, 105);
      expect(
        SimulationQuestionBank.canGenerateExam(includeUnreviewed: true),
        isTrue,
      );
      expect(
        SimulationQuestionBank.canGenerateExam(includeUnreviewed: false),
        isFalse,
      );
    });

    test('all question and passage IDs are globally unique', () {
      final qIds = SimulationQuestionBank.allQuestions.map((q) => q.id).toList();
      expect(qIds.toSet().length, qIds.length);

      final pIds = SimulationQuestionBank.allPassages.map((p) => p.id).toList();
      expect(pIds.toSet().length, pIds.length);
    });

    test('every question satisfies structural, option, and bilingual invariants',
        () {
      for (final q in SimulationQuestionBank.allQuestions) {
        expect(q.level, 'N5', reason: q.id);
        expect(q.section, q.type.section, reason: q.id);
        expect(q.stemJp.trim(), isNotEmpty, reason: q.id);
        expect(q.options.length, 4, reason: q.id);
        expect(
          q.options.map((o) => o.trim()).toSet().length,
          4,
          reason: 'Duplicate options in ${q.id}: ${q.options}',
        );
        for (final opt in q.options) {
          expect(opt.trim(), isNotEmpty, reason: q.id);
        }
        expect(q.correctAnswerIndex, inInclusiveRange(0, 3), reason: q.id);
        expect(q.explanationId.trim(), isNotEmpty, reason: q.id);
        expect(q.explanationEn.trim(), isNotEmpty, reason: q.id);
        expect(q.topicTag.trim(), isNotEmpty, reason: q.id);

        if (q.targetWordJp != null) {
          expect(
            q.stemJp.contains(q.targetWordJp!),
            isTrue,
            reason:
                '${q.id}: targetWordJp "${q.targetWordJp}" not found in "${q.stemJp}"',
          );
        }

        if (q.type == ExamQuestionType.sentenceStar) {
          expect(q.starSentence, isNotNull, reason: q.id);
          expect(
            q.starSentence!.starSlotIndex,
            inInclusiveRange(0, 3),
            reason: q.id,
          );
        }

        if (q.type.requiresPassage) {
          expect(q.passageId, isNotNull, reason: q.id);
          final passage = SimulationQuestionBank.passagesById[q.passageId!];
          expect(
            passage,
            isNotNull,
            reason: '${q.id} references missing passage ${q.passageId}',
          );

          final expectedPassageType = switch (q.type) {
            ExamQuestionType.textGrammar => ExamPassageType.textGrammar,
            ExamQuestionType.shortReading => ExamPassageType.shortReading,
            ExamQuestionType.mediumReading => ExamPassageType.mediumReading,
            ExamQuestionType.infoRetrieval => ExamPassageType.infoRetrieval,
            _ => ExamPassageType.shortReading,
          };
          expect(passage!.type, expectedPassageType, reason: q.id);

          if (q.type == ExamQuestionType.textGrammar) {
            expect(
              passage.bodyJp.contains('[ ${q.passageOrder} ]'),
              isTrue,
              reason:
                  '${q.id} blank marker [ ${q.passageOrder} ] missing in ${passage.id}',
            );
          }

          if (q.type == ExamQuestionType.infoRetrieval) {
            expect(passage.infoTable, isNotNull, reason: passage.id);
            expect(passage.infoTable!.rows, isNotEmpty, reason: passage.id);
          }
        }
      }
    });

    test(
        'live bank supports two consecutive 60-question exams with zero repeated questions',
        () {
      final generator = SimulationExamGenerator(random: math.Random(2026));

      final exam1 = generator.generate(
        questionBank: SimulationQuestionBank.allQuestions,
        passages: SimulationQuestionBank.allPassages,
        includeUnreviewed: true,
      );
      final exam2 = generator.generate(
        questionBank: SimulationQuestionBank.allQuestions,
        passages: SimulationQuestionBank.allPassages,
        recentQuestionIds: exam1.questionIds,
        includeUnreviewed: true,
      );

      expect(exam1.totalQuestions, 60);
      expect(exam1.part1Questions.length, 25);
      expect(exam1.part2Questions.length, 35);
      expect(exam2.totalQuestions, 60);
      expect(exam2.part1Questions.length, 25);
      expect(exam2.part2Questions.length, 35);

      final overlap = exam1.questionIds.intersection(exam2.questionIds);
      expect(overlap, isEmpty);
    });
  });
}
