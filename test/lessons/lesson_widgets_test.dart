import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miraiku/core/game_manager.dart';
import 'package:miraiku/core/settings_controller.dart';
import 'package:miraiku/data/lessons/lesson_models.dart';
import 'package:miraiku/data/lessons/lesson_session_controller.dart';
import 'package:miraiku/data/lessons/romaji_policy.dart';
import 'package:miraiku/data/simulation/simulation_models.dart';
import 'package:miraiku/features/learn/widgets/lesson_romaji_text.dart';
import 'package:miraiku/features/learn/widgets/reading_exercise_views.dart';
import 'package:miraiku/features/profile/screen_settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

List<LessonExercise> _buildAllElevenExercises() => const [
      LessonExercise(
        id: 'w_intro',
        unitId: 1,
        lessonId: 'greetings',
        type: LessonExerciseType.introCard,
        skill: LessonSkill.vocab,
        introItems: [
          VocabIntroItem(
            kanji: '一',
            kana: 'いち',
            romaji: 'ichi',
            meaning: BilingualText(id: 'Satu', en: 'One'),
            exampleJp: 'いちじ です。',
            exampleRomaji: 'ichiji desu.',
            exampleMeaning: BilingualText(id: 'Jam satu.', en: 'It is 1 o\'clock.'),
          ),
          VocabIntroItem(
            kana: 'おはよう',
            romaji: 'ohayou',
            meaning: BilingualText(id: 'Selamat pagi', en: 'Good morning'),
          ),
        ],
      ),
      LessonExercise(
        id: 'w_tip',
        unitId: 1,
        lessonId: 'greetings',
        type: LessonExerciseType.grammarTip,
        skill: LessonSkill.grammar,
        grammarTip: GrammarTipContent(
          title: BilingualText(id: 'Pola Waktu', en: 'Time Pattern'),
          summary: BilingualText(
            id: 'Gunakan いま [angka]じ です untuk menyatakan jam sekarang.',
            en: 'Use いま [number]じ です to state the current hour.',
          ),
          exampleJp: 'いま さんじ です。',
          exampleRomaji: 'ima sanji desu.',
          exampleMeaning: BilingualText(
            id: 'Sekarang jam 3.',
            en: 'It is 3 o\'clock now.',
          ),
        ),
      ),
      LessonExercise(
        id: 'w_meaning',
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
            text: BilingualText(id: 'Permisi', en: 'Excuse me'),
          ),
          LessonChoiceOption.meaning(
            text: BilingualText(id: 'Selamat malam', en: 'Good evening'),
          ),
          LessonChoiceOption.meaning(
            text: BilingualText(id: 'Sampai jumpa', en: 'Goodbye'),
          ),
        ],
        correctOptionIndex: 0,
        explanation: BilingualText(
          id: 'ありがとう berarti terima kasih.',
          en: 'ありがとう means thank you.',
        ),
      ),
      LessonExercise(
        id: 'w_kanji',
        unitId: 1,
        lessonId: 'numbers',
        type: LessonExerciseType.kanjiReading,
        jlptType: ExamQuestionType.kanjiReading,
        skill: LessonSkill.kanji,
        promptJp: '三',
        options: [
          LessonChoiceOption.jp(text: 'さん'),
          LessonChoiceOption.jp(text: 'いち'),
          LessonChoiceOption.jp(text: 'に'),
          LessonChoiceOption.jp(text: 'ご'),
        ],
        correctOptionIndex: 0,
        explanation: BilingualText(id: '三 dibaca さん.', en: '三 is read さん.'),
      ),
      LessonExercise(
        id: 'w_ortho',
        unitId: 1,
        lessonId: 'numbers',
        type: LessonExerciseType.orthography,
        jlptType: ExamQuestionType.orthography,
        skill: LessonSkill.kanji,
        promptText: BilingualText(id: 'Lima', en: 'Five'),
        options: [
          LessonChoiceOption.jp(text: '五'),
          LessonChoiceOption.jp(text: '三'),
          LessonChoiceOption.jp(text: '七'),
          LessonChoiceOption.jp(text: '九'),
        ],
        correctOptionIndex: 0,
        explanation: BilingualText(id: '五 adalah kanji 5.', en: '五 is 5.'),
      ),
      LessonExercise(
        id: 'w_blank',
        unitId: 1,
        lessonId: 'greetings',
        type: LessonExerciseType.fillBlank,
        jlptType: ExamQuestionType.contextVocab,
        skill: LessonSkill.vocab,
        promptJp: 'ねる まえ に「（　　）」と いいます。',
        promptRomaji: 'neru mae ni "(    )" to iimasu.',
        options: [
          LessonChoiceOption.jp(text: 'おやすみなさい', romaji: 'oyasuminasai'),
          LessonChoiceOption.jp(text: 'おはようございます', romaji: 'ohayou gozaimasu'),
          LessonChoiceOption.jp(text: 'いただきます', romaji: 'itadakimasu'),
          LessonChoiceOption.jp(text: 'こんにちは', romaji: 'konnichiwa'),
        ],
        correctOptionIndex: 0,
        explanation: BilingualText(
          id: 'おやすみなさい diucapkan sebelum tidur.',
          en: 'おやすみなさい is said before sleeping.',
        ),
      ),
      LessonExercise(
        id: 'w_bank',
        unitId: 1,
        lessonId: 'numbers',
        type: LessonExerciseType.wordBank,
        jlptType: ExamQuestionType.sentenceStar,
        skill: LessonSkill.grammar,
        wordBank: WordBankConfig(
          promptMeaning: BilingualText(
            id: 'Sekarang jam dua.',
            en: 'It is two o\'clock now.',
          ),
          correctSequence: [
            WordBankToken(id: 't1', surfaceJp: 'いま', romaji: 'ima'),
            WordBankToken(id: 't2', surfaceJp: 'にじ', romaji: 'niji'),
            WordBankToken(id: 't3', surfaceJp: 'です', romaji: 'desu'),
          ],
          distractors: [
            WordBankToken(id: 'd1', surfaceJp: 'か', romaji: 'ka'),
          ],
          starSlotIndex: 1,
        ),
        explanation: BilingualText(
          id: 'Susunan: いま にじ です.',
          en: 'Order: いま にじ です.',
        ),
      ),
      LessonExercise(
        id: 'w_match',
        unitId: 1,
        lessonId: 'greetings',
        type: LessonExerciseType.matchPairs,
        jlptType: ExamQuestionType.paraphrase,
        skill: LessonSkill.vocab,
        matchPairs: [
          MatchPairItem.wordMeaning(
            id: 'p1',
            leftJp: 'おはよう',
            leftRomaji: 'ohayou',
            meaning: BilingualText(id: 'Pagi', en: 'Morning'),
          ),
          MatchPairItem.wordMeaning(
            id: 'p2',
            leftJp: 'こんにちは',
            leftRomaji: 'konnichiwa',
            meaning: BilingualText(id: 'Siang', en: 'Afternoon'),
          ),
          MatchPairItem.wordMeaning(
            id: 'p3',
            leftJp: 'こんばんは',
            leftRomaji: 'konbanwa',
            meaning: BilingualText(id: 'Malam', en: 'Evening'),
          ),
          MatchPairItem.wordMeaning(
            id: 'p4',
            leftJp: 'ありがとう',
            leftRomaji: 'arigatou',
            meaning: BilingualText(id: 'Terima kasih', en: 'Thanks'),
          ),
        ],
        explanation: BilingualText(id: 'Pasangan sapaan.', en: 'Greeting pairs.'),
      ),
      LessonExercise(
        id: 'w_dialog',
        unitId: 1,
        lessonId: 'greetings',
        type: LessonExerciseType.dialogBlank,
        jlptType: ExamQuestionType.textGrammar,
        skill: LessonSkill.grammar,
        dialogTurns: [
          DialogTurn(
            speaker: 'Mochi',
            isMochi: true,
            textJp: 'ただいま！',
            romaji: 'tadaima!',
          ),
          DialogTurn(
            speaker: 'ハナ',
            textJp: '（　　）。',
            romaji: '(    ).',
          ),
        ],
        options: [
          LessonChoiceOption.jp(text: 'おかえりなさい', romaji: 'okaerinasai'),
          LessonChoiceOption.jp(text: 'いってきます', romaji: 'ittekimasu'),
          LessonChoiceOption.jp(text: 'ごめんなさい', romaji: 'gomennasai'),
          LessonChoiceOption.jp(text: 'さようなら', romaji: 'sayounara'),
        ],
        correctOptionIndex: 0,
        explanation: BilingualText(
          id: 'Balasan untuk ただいま adalah おかえりなさい.',
          en: 'The reply to ただいま is おかえりなさい.',
        ),
      ),
      LessonExercise(
        id: 'w_reading',
        unitId: 1,
        lessonId: 'numbers',
        type: LessonExerciseType.miniReading,
        jlptType: ExamQuestionType.shortReading,
        skill: LessonSkill.reading,
        readingPassage: MiniReadingPassage(
          bodyJp: 'いま しちじ はん です。がっこう は はちじ から です。',
          bodyRomaji: 'ima shichiji han desu. gakkou wa hachiji kara desu.',
        ),
        promptText: BilingualText(
          id: 'Jam berapa sekolah dimulai?',
          en: 'What time does school start?',
        ),
        options: [
          LessonChoiceOption.meaning(
            text: BilingualText(id: 'Jam 8:00', en: '8:00'),
          ),
          LessonChoiceOption.meaning(
            text: BilingualText(id: 'Jam 7:30', en: '7:30'),
          ),
          LessonChoiceOption.meaning(
            text: BilingualText(id: 'Jam 9:00', en: '9:00'),
          ),
          LessonChoiceOption.meaning(
            text: BilingualText(id: 'Jam 6:00', en: '6:00'),
          ),
        ],
        correctOptionIndex: 0,
        explanation: BilingualText(
          id: 'はちじ から berarti mulai jam 8:00.',
          en: 'はちじ から means starting from 8:00.',
        ),
      ),
      LessonExercise(
        id: 'w_info',
        unitId: 1,
        lessonId: 'numbers',
        type: LessonExerciseType.infoReading,
        jlptType: ExamQuestionType.infoRetrieval,
        skill: LessonSkill.reading,
        infoTable: ExamInfoTable(
          headingJp: 'バス の じかん',
          rows: [
            ExamInfoRow(labelJp: '1ばん', valueJp: '8:15'),
            ExamInfoRow(labelJp: '2ばん', valueJp: '9:30'),
          ],
        ),
        promptText: BilingualText(
          id: 'Jam berapa bus nomor 2 berangkat?',
          en: 'What time does bus #2 leave?',
        ),
        options: [
          LessonChoiceOption.meaning(
            text: BilingualText(id: '9:30', en: '9:30'),
          ),
          LessonChoiceOption.meaning(
            text: BilingualText(id: '8:15', en: '8:15'),
          ),
          LessonChoiceOption.meaning(
            text: BilingualText(id: '10:00', en: '10:00'),
          ),
          LessonChoiceOption.meaning(
            text: BilingualText(id: '7:30', en: '7:30'),
          ),
        ],
        correctOptionIndex: 0,
        explanation: BilingualText(
          id: 'Baris 2ばん menunjukkan 9:30.',
          en: 'Row 2ばん shows 9:30.',
        ),
      ),
    ];

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    globalLanguage.value = 'id';
    globalDarkMode.value = false;
    globalShowRomaji.value = false;
  });

  testWidgets(
    'LessonExerciseRenderer renders all 11 exercise types and supports tap interactions on 360px screen',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final exercises = _buildAllElevenExercises();
      final controller = LessonSessionController(
        exercises: exercises,
        random: Random(11),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SafeArea(
              child: ListenableBuilder(
                listenable: controller,
                builder: (context, _) => SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: LessonExerciseRenderer(
                    controller: controller,
                    romajiMode: RomajiDisplayMode.visible,
                    isDark: false,
                    langCode: 'id',
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      // 1. intro_card: front shows 一 and tapping flips to show meaning "Satu"
      expect(find.text('KOSAKATA BARU'), findsOneWidget);
      expect(find.text('一'), findsOneWidget);
      await tester.tap(find.text('一'));
      await tester.pumpAndSettle();
      expect(find.text('Satu'), findsOneWidget);
      controller.submitOrAdvance();
      await tester.pumpAndSettle();

      // 2. grammar_tip
      expect(find.text('TIPS TATA BAHASA'), findsOneWidget);
      expect(find.text('Pola Waktu'), findsOneWidget);
      controller.submitOrAdvance();
      await tester.pumpAndSettle();

      // 3. choose_meaning -> select & advance
      expect(find.text('PILIH ARTI'), findsOneWidget);
      await tester.tap(find.text('Terima kasih'));
      await tester.pump();
      expect(controller.canCheck, isTrue);
      controller.submitOrAdvance();
      controller.continueAfterFeedback();
      await tester.pumpAndSettle();

      // 4. kanji_reading
      expect(find.text('BACAAN KANJI'), findsOneWidget);
      await tester.tap(find.text('さん'));
      await tester.pump();
      controller.submitOrAdvance();
      controller.continueAfterFeedback();
      await tester.pumpAndSettle();

      // 5. orthography
      expect(find.text('PENULISAN'), findsOneWidget);
      await tester.tap(find.text('五'));
      await tester.pump();
      controller.submitOrAdvance();
      controller.continueAfterFeedback();
      await tester.pumpAndSettle();

      // 6. fill_blank
      expect(find.text('LENGKAPI KALIMAT'), findsOneWidget);
      await tester.tap(find.text('おやすみなさい'));
      await tester.pump();
      controller.submitOrAdvance();
      controller.continueAfterFeedback();
      await tester.pumpAndSettle();

      // 7. word_bank (with ★ slot) -> tap 3 tokens in order
      expect(find.text('SUSUN KALIMAT'), findsOneWidget);
      expect(find.text('★'), findsOneWidget);
      await tester.tap(find.text('いま'));
      await tester.pump();
      await tester.tap(find.text('にじ'));
      await tester.pump();
      await tester.tap(find.text('です'));
      await tester.pump();
      expect(controller.canCheck, isTrue);
      controller.submitOrAdvance();
      expect(controller.lastFeedback?.isCorrect, isTrue);
      controller.continueAfterFeedback();
      await tester.pumpAndSettle();

      // 8. match_pairs -> tap 4 pairs
      expect(find.text('COCOKKAN PASANGAN'), findsOneWidget);
      for (final pair in controller.currentStep.leftMatchItems) {
        controller.tapLeftMatchItem(pair.id);
        controller.tapRightMatchItem(pair.id);
      }
      await tester.pump();
      expect(controller.canCheck, isTrue);
      controller.submitOrAdvance();
      expect(controller.lastFeedback?.isCorrect, isTrue);
      controller.continueAfterFeedback();
      await tester.pumpAndSettle();

      // 9. dialog_blank
      expect(find.text('DIALOG SINGKAT'), findsOneWidget);
      expect(find.text('Mochi'), findsOneWidget);
      await tester.tap(find.text('おかえりなさい'));
      await tester.pump();
      controller.submitOrAdvance();
      controller.continueAfterFeedback();
      await tester.pumpAndSettle();

      // 10. mini_reading
      expect(find.text('BACAAN SINGKAT'), findsOneWidget);
      await tester.tap(find.text('Jam 8:00'));
      await tester.pump();
      controller.submitOrAdvance();
      controller.continueAfterFeedback();
      await tester.pumpAndSettle();

      // 11. info_reading
      expect(find.text('BACA INFO'), findsOneWidget);
      expect(find.text('バス の じかん'), findsOneWidget);
      await tester.tap(find.text('9:30').last);
      await tester.pump();
      controller.submitOrAdvance();
      expect(controller.lastFeedback?.isCorrect, isTrue);
      controller.continueAfterFeedback();
      expect(controller.isCompleted, isTrue);
    },
  );

  testWidgets('LessonRomajiText tapToPeek reveals romaji on tap and auto-hides', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: LessonRomajiText(
            japaneseText: 'ありがとう',
            romajiText: 'arigatou',
            mode: RomajiDisplayMode.tapToPeek,
            japaneseStyle: TextStyle(fontSize: 22),
            isDark: false,
            showPeekHintLabel: true,
          ),
        ),
      ),
    );

    expect(find.text('arigatou'), findsNothing);
    await tester.tap(find.text('ありがとう'));
    await tester.pumpAndSettle();
    expect(find.text('arigatou'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 2700));
    await tester.pumpAndSettle();
    expect(find.text('arigatou'), findsNothing);
  });

  testWidgets('SettingsScreen toggles Show romaji preference', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({'app_language_code': 'id'});
    await SettingsController.instance.init();

    await tester.pumpWidget(
      const MaterialApp(
        home: SettingsScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Tampilkan romaji'), findsOneWidget);
    expect(globalShowRomaji.value, isFalse);

    final Finder romajiSwitch = find.descendant(
      of: find.bySemanticsLabel('Tampilkan romaji, nonaktif'),
      matching: find.byType(Switch),
    );
    expect(romajiSwitch, findsOneWidget);

    await tester.tap(romajiSwitch);
    await tester.pumpAndSettle();

    expect(globalShowRomaji.value, isTrue);
  });
}
