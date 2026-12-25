import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miraiku/core/game_manager.dart';
import 'package:miraiku/data/lessons/lesson_models.dart';
import 'package:miraiku/data/simulation/simulation_models.dart';
import 'package:miraiku/features/learn/screen_exercise.dart';
import 'package:miraiku/features/learn/screen_learn.dart';
import 'package:miraiku/features/learn/widgets/lesson_feedback_panel.dart';
import 'package:miraiku/features/learn/widgets/lesson_summary_view.dart';
import 'package:miraiku/features/simulation/widgets/exam_shared_widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    globalLanguage.value = 'id';
    globalDarkMode.value = false;
    globalShowRomaji.value = false;
    globalHearts.value = 5;
    globalXP.value = 0;
    globalStreak.value = 3;
  });

  testWidgets(
    'ExerciseScreen structured lesson flow handles intro, skip (no heart loss), wrong (heart loss + 1 retry), feedback panel, and summary on 360x800',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      bool quizPassedCalled = false;

      const exercises = [
        LessonExercise(
          id: 'flow_intro',
          unitId: 1,
          lessonId: 'greetings',
          type: LessonExerciseType.introCard,
          skill: LessonSkill.vocab,
          introItems: [
            VocabIntroItem(
              kana: 'おはよう',
              romaji: 'ohayou',
              meaning: BilingualText(id: 'Selamat pagi', en: 'Good morning'),
            ),
          ],
        ),
        LessonExercise(
          id: 'flow_q1',
          unitId: 1,
          lessonId: 'greetings',
          type: LessonExerciseType.chooseMeaning,
          jlptType: ExamQuestionType.paraphrase,
          skill: LessonSkill.vocab,
          promptJp: 'おはよう',
          promptRomaji: 'ohayou',
          options: [
            LessonChoiceOption.meaning(
              text: BilingualText(id: 'Selamat pagi', en: 'Good morning'),
            ),
            LessonChoiceOption.meaning(
              text: BilingualText(id: 'Selamat malam', en: 'Good evening'),
            ),
            LessonChoiceOption.meaning(
              text: BilingualText(id: 'Permisi', en: 'Excuse me'),
            ),
            LessonChoiceOption.meaning(
              text: BilingualText(id: 'Terima kasih', en: 'Thank you'),
            ),
          ],
          correctOptionIndex: 0,
          explanation: BilingualText(
            id: 'おはよう digunakan untuk menyapa di pagi hari.',
            en: 'おはよう is used to greet in the morning.',
          ),
        ),
        LessonExercise(
          id: 'flow_q2',
          unitId: 1,
          lessonId: 'greetings',
          type: LessonExerciseType.chooseMeaning,
          jlptType: ExamQuestionType.paraphrase,
          skill: LessonSkill.vocab,
          promptJp: 'ありがとう',
          promptRomaji: 'arigatou',
          options: [
            LessonChoiceOption.meaning(
              text: BilingualText(id: 'Terima kasih', en: 'Thank you'),
            ),
            LessonChoiceOption.meaning(
              text: BilingualText(id: 'Sampai jumpa', en: 'Goodbye'),
            ),
            LessonChoiceOption.meaning(
              text: BilingualText(id: 'Selamat siang', en: 'Good afternoon'),
            ),
            LessonChoiceOption.meaning(
              text: BilingualText(id: 'Maaf', en: 'Sorry'),
            ),
          ],
          correctOptionIndex: 0,
          explanation: BilingualText(
            id: 'ありがとう berarti terima kasih.',
            en: 'ありがとう means thank you.',
          ),
        ),
      ];

      await tester.pumpWidget(
        MaterialApp(
          home: ExerciseScreen(
            unit: 1,
            difficulty: 'greetings',
            currentStars: 0,
            overrideExercises: exercises,
            onQuizPassed: () => quizPassedCalled = true,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // 1. Intro card has GOT IT ("MENGERTI") and NO Skip button
      expect(find.text('KOSAKATA BARU'), findsOneWidget);
      expect(find.text('MENGERTI'), findsOneWidget);
      expect(find.text('LOMPATI'), findsNothing);
      await tester.tap(find.text('MENGERTI'));
      await tester.pumpAndSettle();

      // 2. Question 1 -> tap SKIP ("LOMPATI"): no heart lost, shows explanation + retry note
      expect(find.text('LOMPATI'), findsOneWidget);
      expect(find.text('PERIKSA'), findsOneWidget);
      await tester.tap(find.text('LOMPATI'));
      await tester.pumpAndSettle();

      expect(find.byType(LessonFeedbackPanel), findsOneWidget);
      expect(find.text('Dilompati (Nyawa tetap aman)'), findsOneWidget);
      expect(
        find.text('おはよう digunakan untuk menyapa di pagi hari.'),
        findsOneWidget,
      );
      expect(globalHearts.value, 5);

      await tester.tap(find.text('LANJUT'));
      await tester.pumpAndSettle();

      // 3. Question 2 -> pick wrong option ("Maaf") -> Check: loses 1 heart (5 -> 4)
      await tester.tap(find.text('Maaf'));
      await tester.pump();
      await tester.tap(find.text('PERIKSA'));
      await tester.pumpAndSettle();

      expect(find.text('Belum tepat'), findsOneWidget);
      expect(find.text('ありがとう berarti terima kasih.'), findsOneWidget);
      expect(globalHearts.value, 4);

      await tester.tap(find.text('LANJUT'));
      await tester.pumpAndSettle();

      // 4. Retry #1 (flow_q1) -> badge "COBA LAGI", answer correctly ("Selamat pagi")
      expect(find.text('COBA LAGI'), findsOneWidget);
      await tester.tap(find.text('Selamat pagi'));
      await tester.pump();
      await tester.tap(find.text('PERIKSA'));
      await tester.pumpAndSettle();
      expect(find.text('Tepat sekali!'), findsOneWidget);

      await tester.tap(find.text('LANJUT'));
      await tester.pumpAndSettle();

      // 5. Retry #2 (flow_q2) -> answer correctly ("Terima kasih")
      expect(find.text('COBA LAGI'), findsOneWidget);
      await tester.tap(find.text('Terima kasih'));
      await tester.pump();
      await tester.tap(find.text('PERIKSA'));
      await tester.pumpAndSettle();
      expect(find.text('Tepat sekali!'), findsOneWidget);

      await tester.tap(find.text('LANJUT'));
      await tester.pumpAndSettle();

      // 6. Summary screen shows XP (+50 for 2 solved), accuracy 50%, streak 3, and new word chip
      expect(find.byType(LessonSummaryView), findsOneWidget);
      expect(find.text('Pelajaran Selesai!'), findsOneWidget);
      expect(find.text('+50'), findsOneWidget);
      expect(find.text('50%'), findsOneWidget);
      expect(find.text('KATA BARU DIPELAJARI'), findsOneWidget);
      expect(find.text('おはよう'), findsOneWidget);
      expect(quizPassedCalled, isTrue);
    },
  );

  testWidgets(
    'ExerciseScreen Unit Quiz renders untimed JLPT simulation components with instant feedback',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      const passage = ExamPassage(
        id: 'p_flow_info',
        type: ExamPassageType.infoRetrieval,
        bodyJp: 'クラス の じかん',
        infoTable: ExamInfoTable(
          headingJp: 'じかんわり',
          rows: [ExamInfoRow(labelJp: 'にほんご', valueJp: '9:00')],
        ),
        needsReview: true,
      );

      final quiz = UnitQuizDefinition(
        unitId: 1,
        quizId: 'u1_test',
        progressKey: 'u1_test_stars',
        title: const BilingualText(id: 'Kuis Unit 1', en: 'Unit 1 Quiz'),
        targetQuestionCount: 2,
        passages: const {'p_flow_info': passage},
        questions: const [
          ExamQuestion(
            id: 'uq_1',
            section: ExamSectionId.vocab,
            type: ExamQuestionType.kanjiReading,
            stemJp: '一 は なん と よみますか。',
            targetWordJp: '一',
            options: ['いち', 'に', 'さん', 'よん'],
            correctAnswerIndex: 0,
            explanationId: '一 dibaca いち.',
            explanationEn: '一 is read いち.',
            topicTag: 'unit1',
            needsReview: true,
          ),
          ExamQuestion(
            id: 'uq_2',
            section: ExamSectionId.grammarReading,
            type: ExamQuestionType.infoRetrieval,
            passageId: 'p_flow_info',
            passageOrder: 1,
            stemJp: 'にほんご は なんじ ですか。',
            options: ['9:00', '10:00', '11:00', '12:00'],
            correctAnswerIndex: 0,
            explanationId: 'Kelas bahasa Jepang jam 9:00.',
            explanationEn: 'Japanese class is at 9:00.',
            topicTag: 'unit1',
            needsReview: true,
          ),
        ],
      );

      await tester.pumpWidget(
        MaterialApp(
          home: ExerciseScreen(
            unit: 1,
            difficulty: 'test',
            overrideUnitQuiz: quiz,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Reuses ExamQuestionCardV2 & AnswerOptionTile without any countdown timer
      expect(find.text('KUIS UNIT • TANPA TIMER'), findsOneWidget);
      expect(find.byType(ExamQuestionCardV2), findsOneWidget);
      expect(find.byType(AnswerOptionTile), findsNWidgets(4));

      // Answer Q1 correctly
      await tester.tap(find.text('いち'));
      await tester.pump();
      await tester.tap(find.text('PERIKSA'));
      await tester.pumpAndSettle();
      expect(find.text('Tepat sekali!'), findsOneWidget);
      expect(find.text('一 dibaca いち.'), findsOneWidget);
      await tester.tap(find.text('LANJUT'));
      await tester.pumpAndSettle();

      // Q2 displays ExamPassageCard (info table) + question card
      expect(find.byType(ExamPassageCard), findsOneWidget);
      await tester.ensureVisible(find.text('9:00').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('9:00').last);
      await tester.pump();
      await tester.tap(find.text('PERIKSA'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('LANJUT'));
      await tester.pumpAndSettle();

      // Completes into LessonSummaryView for Unit Quiz
      expect(find.byType(LessonSummaryView), findsOneWidget);
      expect(find.text('Kuis Unit Selesai!'), findsOneWidget);
      expect(find.text('100%'), findsOneWidget);
    },
  );

  testWidgets(
    'Real Pilot Unit 1 lessons (greetings, numbers Star 3, u1_test) and untouched hiragana_1 load cleanly via LessonRepository on 360x800 in ID & EN (Light & Dark)',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      // 1. Unit 1 Greetings Star 1 in Indonesian (Light mode)
      globalLanguage.value = 'id';
      globalDarkMode.value = false;
      await tester.pumpWidget(
        const MaterialApp(
          home: ExerciseScreen(
            key: ValueKey('pilot_u1_greet_s1'),
            unit: 1,
            difficulty: 'greetings',
            currentStars: 0,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('KOSAKATA BARU'), findsOneWidget);
      expect(find.text('MENGERTI'), findsOneWidget);
      expect(find.text('おはよう'), findsOneWidget);
      expect(tester.takeException(), isNull);

      // 2. Unit 1 Numbers Star 3 (Time expressions) in English (Dark mode)
      globalLanguage.value = 'en';
      globalDarkMode.value = true;
      await tester.pumpWidget(
        const MaterialApp(
          home: ExerciseScreen(
            key: ValueKey('pilot_u1_num_s3'),
            unit: 1,
            difficulty: 'numbers',
            currentStars: 2,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('NEW VOCABULARY'), findsOneWidget);
      expect(find.text('GOT IT'), findsOneWidget);
      expect(find.text('いま'), findsOneWidget);
      expect(tester.takeException(), isNull);

      // 3. Unit 1 Quiz (10 real untimed JLPT-format questions) in English (Light mode)
      globalLanguage.value = 'en';
      globalDarkMode.value = false;
      await tester.pumpWidget(
        const MaterialApp(
          home: ExerciseScreen(
            key: ValueKey('pilot_u1_quiz'),
            unit: 1,
            difficulty: 'test',
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('UNIT QUIZ • NO TIMER'), findsOneWidget);
      expect(find.byType(ExamQuestionCardV2), findsOneWidget);
      expect(find.byType(AnswerOptionTile), findsNWidgets(4));
      expect(tester.takeException(), isNull);

      // 4. Hiragana 1 stays untouched on legacy flow (no structured badges)
      globalLanguage.value = 'id';
      await tester.pumpWidget(
        const MaterialApp(
          home: ExerciseScreen(
            key: ValueKey('pilot_u1_hira1'),
            unit: 1,
            difficulty: 'hiragana_1',
            currentStars: 0,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('KOSAKATA BARU'), findsNothing);
      expect(find.text('KUIS UNIT • TANPA TIMER'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Real Units 2, 3, and 4 lessons & quizzes (and untouched katakana_1) render cleanly via LessonRepository on 360x800 in ID & EN (Light & Dark)',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      // 1. Unit 2 Katakana Words Star 1 (ID, Light)
      globalLanguage.value = 'id';
      globalDarkMode.value = false;
      await tester.pumpWidget(
        const MaterialApp(
          home: ExerciseScreen(
            key: ValueKey('u2_kw_s1'),
            unit: 2,
            difficulty: 'katakana_words',
            currentStars: 0,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('KOSAKATA BARU'), findsOneWidget);
      expect(find.text('カメラ'), findsOneWidget);
      expect(tester.takeException(), isNull);

      // 2. Unit 3 Kanji People Star 3 — Directions 上 (EN, Dark)
      globalLanguage.value = 'en';
      globalDarkMode.value = true;
      await tester.pumpWidget(
        const MaterialApp(
          home: ExerciseScreen(
            key: ValueKey('u3_pe_s3'),
            unit: 3,
            difficulty: 'kanji_people',
            currentStars: 2,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('NEW VOCABULARY'), findsOneWidget);
      expect(find.text('上'), findsOneWidget);
      expect(tester.takeException(), isNull);

      // 3. Unit 4 Basic Particles Star 1 (ID, Dark)
      globalLanguage.value = 'id';
      globalDarkMode.value = true;
      await tester.pumpWidget(
        const MaterialApp(
          home: ExerciseScreen(
            key: ValueKey('u4_pa_s1'),
            unit: 4,
            difficulty: 'grammar_particles',
            currentStars: 0,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('KOSAKATA BARU'), findsOneWidget);
      expect(find.text('は'), findsOneWidget);
      expect(tester.takeException(), isNull);

      // 4. Unit 4 Quiz (10 real untimed JLPT-format questions, ID, Light)
      globalLanguage.value = 'id';
      globalDarkMode.value = false;
      await tester.pumpWidget(
        const MaterialApp(
          home: ExerciseScreen(
            key: ValueKey('u4_quiz'),
            unit: 4,
            difficulty: 'test',
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('KUIS UNIT • TANPA TIMER'), findsOneWidget);
      expect(find.byType(ExamQuestionCardV2), findsOneWidget);
      expect(find.byType(AnswerOptionTile), findsNWidgets(4));
      expect(tester.takeException(), isNull);

      // 5. Katakana 1 remains untouched on legacy Kana flow
      await tester.pumpWidget(
        const MaterialApp(
          home: ExerciseScreen(
            key: ValueKey('u2_kata1'),
            unit: 2,
            difficulty: 'katakana_1',
            currentStars: 0,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('KOSAKATA BARU'), findsNothing);
      expect(find.text('KUIS UNIT • TANPA TIMER'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'LearnScreen unlocks all Units 1–4 and star tier preview in Developer Quick Login mode while keeping normal mode locked',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(400, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(() async {
        await GameManager.setDevSession(false);
      });

      // 1. Normal session: later lessons & Units 2-4 are locked
      await GameManager.setDevSession(false);
      globalLanguage.value = 'id';
      globalHearts.value = 5;

      await tester.pumpWidget(
        MaterialApp(
          home: LearnScreen(
            key: const ValueKey('learn_normal'),
            isUnit1Completed: false,
            onUnit1Completed: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('MODE DEVELOPER • SEMUA UNIT TERBUKA'), findsNothing);
      expect(find.text('TERKUNCI'), findsWidgets);

      // 2. Developer Quick Login session: all Units 1-4 unlocked + star picker works
      await GameManager.setDevSession(true);
      globalLanguage.value = 'id';

      await tester.pumpWidget(
        MaterialApp(
          home: LearnScreen(
            key: const ValueKey('learn_dev'),
            isUnit1Completed: false,
            onUnit1Completed: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('MODE DEVELOPER • SEMUA UNIT TERBUKA'), findsOneWidget);
      expect(find.text('TERKUNCI'), findsNothing);

      // Scroll to Unit 4 "Partikel Dasar", pick Bintang 3, and launch ExerciseScreen
      final Finder unit4Particles = find.text('Partikel Dasar');
      await tester.scrollUntilVisible(
        unit4Particles,
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();

      await tester.tap(unit4Particles);
      await tester.pumpAndSettle();

      expect(find.text('Pilih Bintang Pratinjau'), findsOneWidget);
      expect(find.text('Bintang 3'), findsOneWidget);

      await tester.tap(find.text('Bintang 3'));
      await tester.pump();
      await tester.tap(find.text('MULAI'));
      await tester.pumpAndSettle();

      expect(find.byType(ExerciseScreen), findsOneWidget);
      expect(find.text('KOSAKATA BARU'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
