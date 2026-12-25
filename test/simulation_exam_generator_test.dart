import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:miraiku/data/simulation/exam_config.dart';
import 'package:miraiku/data/simulation/simulation_exam_generator.dart';
import 'package:miraiku/data/simulation/simulation_models.dart';
import 'package:miraiku/data/simulation/simulation_scorer.dart';

/// Builds a synthetic 2x JLPT N5 bank (120 questions across all 10 types +
/// matching passages) so generator & scorer invariants can be verified
/// independently of the live question bank.
({List<ExamQuestion> questions, List<ExamPassage> passages})
    _buildSyntheticBank({
  int multiplier = 2,
  bool markExtraAsNeedsReview = false,
}) {
  final List<ExamQuestion> questions = <ExamQuestion>[];
  final List<ExamPassage> passages = <ExamPassage>[];

  for (final quota in ExamConfig.allQuotas) {
    if (!quota.isGroupedPassage) {
      final int total = quota.questionCount * multiplier;
      for (int i = 0; i < total; i++) {
        final bool isExtra = i >= quota.questionCount;
        final int correctIdx = i % 4;
        questions.add(
          ExamQuestion(
            id: '${quota.type.storageKey}_q_$i',
            section: quota.type.section,
            type: quota.type,
            stemJp: '問題 ${quota.type.storageKey} #$i',
            targetWordJp: quota.type == ExamQuestionType.kanjiReading
                ? '山'
                : null,
            starSentence: quota.type == ExamQuestionType.sentenceStar
                ? const ExamStarSentence(
                    prefixJp: 'きのう　',
                    suffixJp: '　買いました。',
                    starSlotIndex: 2,
                  )
                : null,
            options: [
              'opt_${i}_0',
              'opt_${i}_1',
              'opt_${i}_2',
              'opt_${i}_3',
            ],
            correctAnswerIndex: correctIdx,
            explanationId: 'Penjelasan ID #$i',
            explanationEn: 'Explanation EN #$i',
            topicTag: quota.type.storageKey,
            needsReview: markExtraAsNeedsReview && isExtra,
          ),
        );
      }
    } else {
      final int totalGroups = quota.groupCount * multiplier;
      final ExamPassageType passageType = switch (quota.type) {
        ExamQuestionType.textGrammar => ExamPassageType.textGrammar,
        ExamQuestionType.shortReading => ExamPassageType.shortReading,
        ExamQuestionType.mediumReading => ExamPassageType.mediumReading,
        ExamQuestionType.infoRetrieval => ExamPassageType.infoRetrieval,
        _ => ExamPassageType.shortReading,
      };

      for (int g = 0; g < totalGroups; g++) {
        final bool isExtra = g >= quota.groupCount;
        final String passageId = '${quota.type.storageKey}_p_$g';
        passages.add(
          ExamPassage(
            id: passageId,
            type: passageType,
            titleJp: 'タイトル #$g',
            bodyJp: '本文 ${quota.type.storageKey} #$g',
            infoTable: passageType == ExamPassageType.infoRetrieval
                ? ExamInfoTable(
                    headingJp: 'お知らせ #$g',
                    columnHeadersJp: const ['曜日', '時間'],
                    rows: const [
                      ExamInfoRow(labelJp: '月〜金', valueJp: '9:00 - 17:00'),
                      ExamInfoRow(labelJp: '土', valueJp: '10:00 - 14:00'),
                    ],
                    footerNoteJp: '日曜日は休みです。',
                  )
                : null,
            needsReview: markExtraAsNeedsReview && isExtra,
          ),
        );

        // Intentionally insert sub-questions in reverse order to verify the
        // generator sorts them strictly by `passageOrder`.
        for (int order = quota.questionsPerGroup; order >= 1; order--) {
          final int correctIdx = (g + order) % 4;
          questions.add(
            ExamQuestion(
              id: '${passageId}_q_$order',
              section: quota.type.section,
              type: quota.type,
              passageId: passageId,
              passageOrder: order,
              stemJp: '質問 $passageId ($order)',
              options: [
                'p_${g}_${order}_0',
                'p_${g}_${order}_1',
                'p_${g}_${order}_2',
                'p_${g}_${order}_3',
              ],
              correctAnswerIndex: correctIdx,
              explanationId: 'Penjelasan bacaan $passageId #$order',
              explanationEn: 'Reading explanation $passageId #$order',
              topicTag: quota.type.storageKey,
              needsReview: markExtraAsNeedsReview && isExtra,
            ),
          );
        }
      }
    }
  }

  return (questions: questions, passages: passages);
}

void main() {
  group('ExamConfig invariants', () {
    test('matches official JLPT N5 non-listening structure & scoring', () {
      expect(ExamConfig.currentFormatVersion, 2);
      expect(ExamConfig.totalQuestions, 60);
      expect(ExamConfig.totalMinutes, 60);
      expect(ExamConfig.optionsPerQuestion, 4);
      expect(ExamConfig.pointsPerQuestion, 2);
      expect(ExamConfig.unansweredPoints, 0);
      expect(ExamConfig.wrongAnswerPenalty, 0);
      expect(ExamConfig.maxScore, 120);
      expect(ExamConfig.passingScore, 54);

      expect(ExamConfig.part1Vocab.durationMinutes, 20);
      expect(ExamConfig.part1Vocab.questionCount, 25);
      expect(ExamConfig.part1MaxPoints, 50);

      expect(ExamConfig.part2GrammarReading.durationMinutes, 40);
      expect(ExamConfig.part2GrammarReading.questionCount, 35);
      expect(ExamConfig.part2MaxPoints, 70);
      expect(
        ExamConfig.part1MaxPoints + ExamConfig.part2MaxPoints,
        ExamConfig.maxScore,
      );

      // Verify all 10 ExamQuestionType values are accounted for once.
      final quotaTypes = ExamConfig.allQuotas.map((q) => q.type).toSet();
      expect(quotaTypes, ExamQuestionType.values.toSet());
    });
  });

  group('SimulationExamGenerator', () {
    test('generates exact section and per-type composition with no duplicates',
        () {
      final bank = _buildSyntheticBank(multiplier: 2);
      final generator = SimulationExamGenerator(
        random: math.Random(42),
        now: () => DateTime.utc(2026, 12, 15, 10, 0),
      );

      final exam = generator.generate(
        questionBank: bank.questions,
        passages: bank.passages,
        includeUnreviewed: true,
      );

      expect(exam.formatVersion, ExamConfig.currentFormatVersion);
      expect(exam.totalQuestions, 60);
      expect(exam.part1Questions.length, 25);
      expect(exam.part2Questions.length, 35);

      // Zero duplicate question IDs.
      final allIds = exam.allQuestions.map((q) => q.id).toList();
      expect(allIds.toSet().length, 60);

      // Sequential global and per-section indices.
      for (int i = 0; i < 60; i++) {
        expect(exam.allQuestions[i].examIndex, i);
      }
      for (int i = 0; i < 25; i++) {
        expect(exam.part1Questions[i].sectionIndex, i);
        expect(exam.part1Questions[i].section, ExamSectionId.vocab);
      }
      for (int i = 0; i < 35; i++) {
        expect(exam.part2Questions[i].sectionIndex, i);
        expect(exam.part2Questions[i].section, ExamSectionId.grammarReading);
      }

      // Exact count for each of the 10 question types.
      final Map<ExamQuestionType, int> counts = {};
      for (final item in exam.allQuestions) {
        counts[item.type] = (counts[item.type] ?? 0) + 1;
      }
      for (final quota in ExamConfig.allQuotas) {
        expect(
          counts[quota.type],
          quota.questionCount,
          reason: 'Count mismatch for ${quota.type}',
        );
      }
    });

    test('keeps multi-question passages grouped and ordered sequentially', () {
      final bank = _buildSyntheticBank(multiplier: 2);
      final generator = SimulationExamGenerator(random: math.Random(7));

      final exam = generator.generate(
        questionBank: bank.questions,
        passages: bank.passages,
        includeUnreviewed: true,
      );

      void assertGrouped(
        ExamQuestionType type,
        int expectedGroups,
        int expectedPerGroup,
      ) {
        final items = exam.part2Questions.where((q) => q.type == type).toList();
        expect(items.length, expectedGroups * expectedPerGroup);

        final Set<String> seenPassages = {};
        for (int g = 0; g < expectedGroups; g++) {
          final slice = items.sublist(
            g * expectedPerGroup,
            (g + 1) * expectedPerGroup,
          );
          final String? pid = slice.first.passageId;
          expect(pid, isNotNull);
          expect(seenPassages.add(pid!), isTrue);
          expect(exam.passagesById[pid], isNotNull);

          for (int i = 0; i < slice.length; i++) {
            expect(slice[i].passageId, pid);
            expect(slice[i].question.passageOrder, i + 1);
          }
        }
      }

      assertGrouped(ExamQuestionType.textGrammar, 1, 5);
      assertGrouped(ExamQuestionType.shortReading, 4, 1);
      assertGrouped(ExamQuestionType.mediumReading, 2, 2);
      assertGrouped(ExamQuestionType.infoRetrieval, 1, 2);
    });

    test('shuffles options while preserving exact correct answer mapping', () {
      final bank = _buildSyntheticBank(multiplier: 2);
      final examA = SimulationExamGenerator(random: math.Random(101)).generate(
        questionBank: bank.questions,
        passages: bank.passages,
        includeUnreviewed: true,
      );
      final examB = SimulationExamGenerator(random: math.Random(202)).generate(
        questionBank: bank.questions,
        passages: bank.passages,
        includeUnreviewed: true,
      );

      bool anyShuffled = false;
      for (final item in examA.allQuestions) {
        expect(item.shuffledOptions.length, 4);
        expect(item.shuffledOptions.toSet(), item.question.options.toSet());
        expect(
          item.shuffledOptions[item.correctAnswerIndex],
          item.question.options[item.question.correctAnswerIndex],
        );
        expect(item.optionOrder.toSet(), {0, 1, 2, 3});
        if (item.optionOrder.join(',') != '0,1,2,3') {
          anyShuffled = true;
        }
      }
      expect(anyShuffled, isTrue);

      // Different seeds should produce different option orderings or question selections.
      final sigA = examA.allQuestions
          .map((q) => '${q.id}:${q.optionOrder.join()}')
          .join('|');
      final sigB = examB.allQuestions
          .map((q) => '${q.id}:${q.optionOrder.join()}')
          .join('|');
      expect(sigA, isNot(sigB));
    });

    test('avoids repeating questions from previous attempt when 2x bank exists',
        () {
      final bank = _buildSyntheticBank(multiplier: 2);
      final generator = SimulationExamGenerator(random: math.Random(12));

      final attempt1 = generator.generate(
        questionBank: bank.questions,
        passages: bank.passages,
        includeUnreviewed: true,
      );
      final attempt2 = generator.generate(
        questionBank: bank.questions,
        passages: bank.passages,
        recentQuestionIds: attempt1.questionIds,
        includeUnreviewed: true,
      );

      final overlap = attempt1.questionIds.intersection(attempt2.questionIds);
      expect(overlap, isEmpty);
      expect(attempt2.totalQuestions, 60);
    });

    test('falls back cleanly to seen questions when unseen pool is smaller',
        () {
      final bank = _buildSyntheticBank(multiplier: 1);
      final generator = SimulationExamGenerator(random: math.Random(99));

      final attempt1 = generator.generate(
        questionBank: bank.questions,
        passages: bank.passages,
        includeUnreviewed: true,
      );
      final attempt2 = generator.generate(
        questionBank: bank.questions,
        passages: bank.passages,
        recentQuestionIds: attempt1.questionIds,
        includeUnreviewed: true,
      );

      expect(attempt2.totalQuestions, 60);
      expect(attempt2.questionIds.length, 60);
    });

    test('respects needsReview flag and throws typed exception if insufficient',
        () {
      final bank = _buildSyntheticBank(
        multiplier: 2,
        markExtraAsNeedsReview: true,
      );
      final generator = SimulationExamGenerator(random: math.Random(5));

      // Exactly 1x approved questions exist -> succeeds when includeUnreviewed: false.
      final exam = generator.generate(
        questionBank: bank.questions,
        passages: bank.passages,
        includeUnreviewed: false,
      );
      expect(exam.totalQuestions, 60);
      expect(exam.allQuestions.every((q) => !q.question.needsReview), isTrue);

      // Removing one approved kanjiReading question causes insufficient bank error.
      final trimmedQuestions = bank.questions
          .where((q) => q.id != 'kanji_reading_q_0')
          .toList();
      expect(
        () => generator.generate(
          questionBank: trimmedQuestions,
          passages: bank.passages,
          includeUnreviewed: false,
        ),
        throwsA(
          isA<ExamBankInsufficientException>()
              .having(
                (e) => e.questionType,
                'questionType',
                ExamQuestionType.kanjiReading,
              )
              .having((e) => e.requiredCount, 'requiredCount', 8)
              .having((e) => e.availableCount, 'availableCount', 7)
              .having((e) => e.includeUnreviewed, 'includeUnreviewed', false),
        ),
      );
    });

    test('GeneratedExam serializes and deserializes losslessly', () {
      final bank = _buildSyntheticBank(multiplier: 2);
      final original = SimulationExamGenerator(
        random: math.Random(33),
        now: () => DateTime.utc(2026, 12, 15, 11, 0),
      ).generate(
        questionBank: bank.questions,
        passages: bank.passages,
        includeUnreviewed: true,
      );

      final restored = GeneratedExam.fromJson(original.toJson());
      expect(restored.examId, original.examId);
      expect(restored.formatVersion, original.formatVersion);
      expect(restored.part1Questions.length, 25);
      expect(restored.part2Questions.length, 35);
      expect(restored.passagesById.length, original.passagesById.length);

      for (int i = 0; i < 60; i++) {
        final a = original.allQuestions[i];
        final b = restored.allQuestions[i];
        expect(b.id, a.id);
        expect(b.shuffledOptions, a.shuffledOptions);
        expect(b.correctAnswerIndex, a.correctAnswerIndex);
        expect(b.optionOrder, a.optionOrder);
        expect(b.examIndex, a.examIndex);
        expect(b.sectionIndex, a.sectionIndex);
      }

      // Verify info table round-trip on infoRetrieval passage.
      final infoItem = restored.part2Questions
          .firstWhere((q) => q.type == ExamQuestionType.infoRetrieval);
      final infoPassage = restored.passageFor(infoItem);
      expect(infoPassage?.infoTable, isNotNull);
      expect(infoPassage!.infoTable!.rows.length, 2);
    });
  });

  group('SimulationScorer', () {
    late GeneratedExam sampleExam;

    setUp(() {
      final bank = _buildSyntheticBank(multiplier: 2);
      sampleExam = SimulationExamGenerator(random: math.Random(77)).generate(
        questionBank: bank.questions,
        passages: bank.passages,
        includeUnreviewed: true,
      );
    });

    test('scores all unanswered as 0/120 without negative marks', () {
      final answers = List<int?>.filled(60, null);
      final summary = SimulationScorer.grade(
        exam: sampleExam,
        userAnswers: answers,
      );

      expect(summary.totalScore, 0);
      expect(summary.maxScore, 120);
      expect(summary.passingScore, 54);
      expect(summary.isPassed, isFalse);
      expect(summary.gapToPass, 54);
      expect(summary.part1.earnedPoints, 0);
      expect(summary.part1.maxPoints, 50);
      expect(summary.part1.unansweredCount, 25);
      expect(summary.part2.earnedPoints, 0);
      expect(summary.part2.maxPoints, 70);
      expect(summary.part2.unansweredCount, 35);
      expect(summary.performanceTier, ExamPerformanceTier.practice);
    });

    test('scores all 60 correct as 120/120 (50 + 70) and mastery tier', () {
      final answers = [
        for (final q in sampleExam.allQuestions) q.correctAnswerIndex,
      ];
      final summary = SimulationScorer.grade(
        exam: sampleExam,
        userAnswers: answers,
      );

      expect(summary.totalScore, 120);
      expect(summary.part1.earnedPoints, 50);
      expect(summary.part2.earnedPoints, 70);
      expect(summary.totalCorrect, 60);
      expect(summary.totalWrong, 0);
      expect(summary.totalUnanswered, 0);
      expect(summary.isPassed, isTrue);
      expect(summary.gapToPass, 0);
      expect(summary.performanceTier, ExamPerformanceTier.mastery);
    });

    test('enforces exact 54/120 passing boundary (26 fail vs 27 pass)', () {
      // 26 correct = 52 pts (fail), 34 wrong = 0 penalty.
      final answers52 = List<int?>.generate(60, (i) {
        final correct = sampleExam.allQuestions[i].correctAnswerIndex;
        return i < 26 ? correct : (correct + 1) % 4;
      });
      final summary52 = SimulationScorer.grade(
        exam: sampleExam,
        userAnswers: answers52,
      );
      expect(summary52.totalScore, 52);
      expect(summary52.totalWrong, 34);
      expect(summary52.isPassed, isFalse);
      expect(summary52.gapToPass, 2);
      expect(summary52.performanceTier, ExamPerformanceTier.almost);

      // 27 correct = 54 pts (pass).
      final answers54 = List<int?>.generate(60, (i) {
        final correct = sampleExam.allQuestions[i].correctAnswerIndex;
        return i < 27 ? correct : null;
      });
      final summary54 = SimulationScorer.grade(
        exam: sampleExam,
        userAnswers: answers54,
      );
      expect(summary54.totalScore, 54);
      expect(summary54.part1.earnedPoints, 50); // indices 0..24 (25 * 2)
      expect(summary54.part2.earnedPoints, 4); // indices 25..26 (2 * 2)
      expect(summary54.isPassed, isTrue);
      expect(summary54.gapToPass, 0);
      expect(summary54.performanceTier, ExamPerformanceTier.passed);
    });

    test('produces accurate per-question-type breakdowns', () {
      final answers = List<int?>.filled(60, null);
      // Answer all kanjiReading (first 8 items) correctly.
      for (int i = 0; i < 8; i++) {
        answers[i] = sampleExam.allQuestions[i].correctAnswerIndex;
      }
      final summary = SimulationScorer.grade(
        exam: sampleExam,
        userAnswers: answers,
      );

      final kr = summary.typeBreakdowns[ExamQuestionType.kanjiReading]!;
      expect(kr.totalQuestions, 8);
      expect(kr.correctCount, 8);
      expect(kr.earnedPoints, 16);
      expect(kr.maxPoints, 16);

      final ortho = summary.typeBreakdowns[ExamQuestionType.orthography]!;
      expect(ortho.totalQuestions, 6);
      expect(ortho.unansweredCount, 6);
      expect(ortho.earnedPoints, 0);
    });

    test('preserves legacy v1 (/180, pass 80) tier & gap compatibility', () {
      expect(
        SimulationScorer.computeGapToPass(
          72,
          formatVersion: ExamConfig.legacyFormatVersion,
        ),
        8,
      );
      expect(
        SimulationScorer.resolveTier(
          80,
          formatVersion: ExamConfig.legacyFormatVersion,
        ),
        ExamPerformanceTier.passed,
      );
      expect(
        SimulationScorer.resolveTier(
          144,
          formatVersion: ExamConfig.legacyFormatVersion,
        ),
        ExamPerformanceTier.mastery,
      );
    });
  });
}
