import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:miraiku/data/simulation/exam_config.dart';
import 'package:miraiku/data/simulation/simulation_bank_loader.dart';
import 'package:miraiku/data/simulation/simulation_exam_generator.dart';
import 'package:miraiku/data/simulation/simulation_models.dart';
import 'package:miraiku/features/simulation/simulation_history_codec.dart';
import 'package:miraiku/features/simulation/simulation_session_engine.dart';
import 'package:miraiku/features/simulation/simulation_session_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late GeneratedExam sampleExam;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    sampleExam = SimulationExamGenerator(
      random: math.Random(2026),
      now: () => DateTime.utc(2026, 12, 15, 10, 0, 0),
    ).generate(
      questionBank: SimulationQuestionBank.allQuestions,
      passages: SimulationQuestionBank.allPassages,
      includeUnreviewed: true,
    );
  });

  group('SimulationSessionController — deadline timers & one-way lock', () {
    test('tracks Part 1 deadline accurately across background time jumps', () {
      DateTime fakeNow = DateTime.utc(2026, 12, 15, 10, 0, 0);
      final initial = ActiveSimulationSession.startNew(
        exam: sampleExam,
        nowUtc: fakeNow,
      );
      final controller = SimulationSessionController(
        initialSession: initial,
        now: () => fakeNow,
      );
      addTearDown(controller.dispose);

      expect(controller.phase, ExamSessionPhase.part1);
      expect(controller.remainingSeconds, 20 * 60);

      // Simulate app backgrounded for 7 minutes and 15 seconds.
      fakeNow = fakeNow.add(const Duration(minutes: 7, seconds: 15));
      expect(controller.remainingSeconds, 12 * 60 + 45);
      expect(controller.reconcileClock(), isFalse);
      expect(controller.phase, ExamSessionPhase.part1);
    });

    test('never rolls over unused Part 1 time into Part 2 (strictly 40m)', () {
      DateTime fakeNow = DateTime.utc(2026, 12, 15, 10, 0, 0);
      final controller = SimulationSessionController(
        initialSession: ActiveSimulationSession.startNew(
          exam: sampleExam,
          nowUtc: fakeNow,
        ),
        now: () => fakeNow,
      );
      addTearDown(controller.dispose);

      // Finish Part 1 early after 5 minutes (15 minutes unused).
      fakeNow = fakeNow.add(const Duration(minutes: 5));
      expect(controller.finishPart1(), isTrue);
      expect(controller.phase, ExamSessionPhase.transition1To2);
      expect(controller.session.section1ElapsedSeconds, 5 * 60);
      expect(controller.session.part1AutoSubmittedByTimeout, isFalse);

      // Start Part 2 one minute later -> deadline must be exactly +40m, not +55m.
      fakeNow = fakeNow.add(const Duration(minutes: 1));
      expect(controller.startPart2(), isTrue);
      expect(controller.phase, ExamSessionPhase.part2);
      expect(controller.remainingSeconds, 40 * 60);
      expect(
        controller.activeDeadlineUtc,
        fakeNow.add(const Duration(minutes: 40)),
      );
      // One-way lock: cannot re-finish Part 1 or navigate to Part 1 questions.
      expect(controller.finishPart1(), isFalse);
      expect(controller.currentQuestion.section, ExamSectionId.grammarReading);
      expect(controller.currentQuestion.examIndex, 25);
    });

    test('auto-submits Part 1 on timeout and Part 2 on timeout', () {
      DateTime fakeNow = DateTime.utc(2026, 12, 15, 10, 0, 0);
      final List<ExamTransitionEvent> events = [];
      bool cleared = false;

      final controller = SimulationSessionController(
        initialSession: ActiveSimulationSession.startNew(
          exam: sampleExam,
          nowUtc: fakeNow,
        ),
        now: () => fakeNow,
        onTransitionEvent: events.add,
        onClearPersisted: () async {
          cleared = true;
        },
      );
      addTearDown(controller.dispose);

      // Answer Q1 of Part 1 before timeout.
      controller.selectAnswer(sampleExam.part1Questions[0].correctAnswerIndex);

      // Jump past Part 1 deadline (20m + 5s).
      fakeNow = fakeNow.add(const Duration(minutes: 20, seconds: 5));
      expect(controller.reconcileClock(), isTrue);
      expect(controller.phase, ExamSessionPhase.transition1To2);
      expect(controller.session.part1AutoSubmittedByTimeout, isTrue);
      expect(controller.session.section1ElapsedSeconds, 20 * 60);
      expect(events, [ExamTransitionEvent.part1TimedOut]);
      // Saved answer before timeout is preserved.
      expect(
        controller.userAnswers[0],
        sampleExam.part1Questions[0].correctAnswerIndex,
      );

      // Start Part 2 and answer its first question.
      expect(controller.startPart2(), isTrue);
      controller.selectAnswer(sampleExam.part2Questions[0].correctAnswerIndex);

      // Jump past Part 2 deadline (40m + 2s).
      fakeNow = fakeNow.add(const Duration(minutes: 40, seconds: 2));
      expect(controller.reconcileClock(), isTrue);
      expect(controller.phase, ExamSessionPhase.completed);
      expect(controller.session.part2AutoSubmittedByTimeout, isTrue);
      expect(controller.session.section2ElapsedSeconds, 40 * 60);
      expect(cleared, isTrue);
      expect(events, [
        ExamTransitionEvent.part1TimedOut,
        ExamTransitionEvent.part2TimedOut,
      ]);

      final summary = controller.gradeCurrentAnswers();
      expect(summary.part1.earnedPoints, 2);
      expect(summary.part2.earnedPoints, 2);
      expect(summary.totalScore, 4);
    });

    test('supports free within-section navigation, unanswered counts, and flags',
        () {
      final fakeNow = DateTime.utc(2026, 12, 15, 10, 0, 0);
      final controller = SimulationSessionController(
        initialSession: ActiveSimulationSession.startNew(
          exam: sampleExam,
          nowUtc: fakeNow,
        ),
        now: () => fakeNow,
      );
      addTearDown(controller.dispose);

      expect(controller.unansweredCountInSection(ExamSectionId.vocab), 25);
      expect(controller.goToSectionQuestion(24), isTrue);
      expect(controller.currentSectionIndex, 24);
      expect(controller.goToSectionQuestion(25), isFalse);
      expect(controller.goToSectionQuestion(-1), isFalse);

      // Answer and flag question 24 (index 24), then jump back to index 2.
      controller.selectAnswer(1);
      controller.toggleFlag();
      expect(controller.isFlagged(24), isTrue);
      expect(controller.flaggedSectionIndices(ExamSectionId.vocab), {24});
      expect(controller.unansweredCountInSection(ExamSectionId.vocab), 24);

      expect(controller.goToSectionQuestion(2), isTrue);
      controller.toggleFlag();
      expect(controller.flaggedSectionIndices(ExamSectionId.vocab), {2, 24});

      // Unflag question 2.
      controller.toggleFlag();
      expect(controller.flaggedSectionIndices(ExamSectionId.vocab), {24});
    });
  });

  group('SimulationSessionStorage — interrupted exam resume', () {
    test('persists & restores active session without re-charging 100 XP ticket',
        () async {
      final startTime = DateTime.utc(2026, 12, 15, 10, 0, 0);
      final controller = SimulationSessionController(
        initialSession: ActiveSimulationSession.startNew(
          exam: sampleExam,
          nowUtc: startTime,
          ticketAlreadyCharged: true,
        ),
        now: () => startTime,
      );
      addTearDown(controller.dispose);

      controller.selectAnswer(2);
      controller.toggleFlag();
      controller.goToSectionQuestion(5);
      controller.selectAnswer(0);

      await SimulationSessionStorage.save(controller.session);
      expect(await SimulationSessionStorage.hasActiveSession(), isTrue);

      final restored = await SimulationSessionStorage.load();
      expect(restored, isNotNull);
      expect(restored!.exam.examId, sampleExam.examId);
      expect(restored.phase, ExamSessionPhase.part1);
      expect(restored.currentSectionIndex, 5);
      expect(restored.userAnswers[0], 2);
      expect(restored.userAnswers[5], 0);
      expect(restored.flaggedIndices, {0});
      expect(restored.ticketAlreadyCharged, isTrue);

      // Resuming 10 minutes later still has 10 minutes left in Part 1.
      final resumeController = SimulationSessionController(
        initialSession: restored,
        now: () => startTime.add(const Duration(minutes: 10)),
      );
      addTearDown(resumeController.dispose);
      expect(resumeController.reconcileClock(), isFalse);
      expect(resumeController.remainingSeconds, 10 * 60);

      await SimulationSessionStorage.clear();
      expect(await SimulationSessionStorage.hasActiveSession(), isFalse);
    });

    test('auto-advances restored session if deadline expired while app was closed',
        () async {
      final startTime = DateTime.utc(2026, 12, 15, 10, 0, 0);
      final session = ActiveSimulationSession.startNew(
        exam: sampleExam,
        nowUtc: startTime,
      );
      await SimulationSessionStorage.save(session);

      final restored = await SimulationSessionStorage.load();
      final controller = SimulationSessionController(
        initialSession: restored!,
        now: () => startTime.add(const Duration(minutes: 35)),
      );
      addTearDown(controller.dispose);

      expect(controller.reconcileClock(), isTrue);
      expect(controller.phase, ExamSessionPhase.transition1To2);
      expect(controller.session.part1AutoSubmittedByTimeout, isTrue);
    });
  });

  group('SimulationHistoryCodec — v2 persistence & anti-repeat', () {
    test('encodes v2 record, reconstructs exact shuffled exam, and extracts recent IDs',
        () {
      final answers = List<int?>.generate(
        60,
        (i) => i < 30 ? sampleExam.allQuestions[i].correctAnswerIndex : null,
      );
      final controller = SimulationSessionController(
        initialSession: ActiveSimulationSession.startNew(
          exam: sampleExam,
          nowUtc: DateTime.utc(2026, 12, 15, 10, 0),
        ),
        now: () => DateTime.utc(2026, 12, 15, 10, 15),
      );
      addTearDown(controller.dispose);

      final summary = SimulationHistoryCodec.buildV2HistoryRecord(
        exam: sampleExam,
        summary: controller.finishExam(),
        userAnswers: answers,
        flaggedIndices: {1, 27},
        totalElapsedSeconds: 2100,
        part1ElapsedSeconds: 900,
        part2ElapsedSeconds: 1200,
        completedAtUtc: DateTime.utc(2026, 12, 15, 10, 35),
      );

      expect(SimulationHistoryCodec.isV2Entry(summary), isTrue);
      expect(summary['formatVersion'], ExamConfig.currentFormatVersion);
      expect(summary['maxScore'], 120);
      expect(summary['passingScore'], 54);
      expect((summary['questionIds'] as List).length, 60);

      // Reconstruct exam with exact original option permutations & passages.
      final reconstructed =
          SimulationHistoryCodec.reconstructExamFromV2History(summary);
      expect(reconstructed, isNotNull);
      expect(reconstructed!.part1Questions.length, 25);
      expect(reconstructed.part2Questions.length, 35);
      for (int i = 0; i < 60; i++) {
        expect(
          reconstructed.allQuestions[i].id,
          sampleExam.allQuestions[i].id,
        );
        expect(
          reconstructed.allQuestions[i].shuffledOptions,
          sampleExam.allQuestions[i].shuffledOptions,
        );
        expect(
          reconstructed.allQuestions[i].correctAnswerIndex,
          sampleExam.allQuestions[i].correctAnswerIndex,
        );
      }

      // Extract recent IDs ignores legacy v1 entries and reads v2 entries.
      final legacyV1 = {
        'date': '2026-10-01T10:00:00.000Z',
        'totalPoints': 110,
        'isPassed': true,
      };
      expect(SimulationHistoryCodec.isV2Entry(legacyV1), isFalse);

      final recentIds = SimulationHistoryCodec.extractRecentQuestionIds([
        legacyV1,
        summary,
      ]);
      expect(recentIds, sampleExam.questionIds);
    });
  });
}
