import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:miraiku/data/lessons/lesson_content_validator.dart';
import 'package:miraiku/data/lessons/lesson_models.dart';
import 'package:miraiku/data/lessons/lesson_repository.dart';
import 'package:miraiku/data/lessons/lesson_session_controller.dart';
import 'package:miraiku/data/lessons/romaji_policy.dart';
import 'package:miraiku/data/lessons/unit_quiz_session_controller.dart';
import 'package:miraiku/data/simulation/simulation_models.dart';

LessonStarSession _buildValidSampleStarSession({int starTier = 1}) {
  final String p = 't${starTier}_';
  return LessonStarSession(
    starTier: starTier,
    exercises: [
      LessonExercise(
        id: '${p}intro',
        unitId: 1,
        lessonId: 'greetings',
        starTier: starTier,
        type: LessonExerciseType.introCard,
        skill: LessonSkill.vocab,
        introItems: const [
          VocabIntroItem(
            kana: 'おはよう',
            romaji: 'ohayou',
            meaning: BilingualText(
              id: 'Selamat pagi (santai)',
              en: 'Good morning (casual)',
            ),
          ),
          VocabIntroItem(
            kanji: '一',
            kana: 'いち',
            romaji: 'ichi',
            meaning: BilingualText(id: 'Satu', en: 'One'),
          ),
        ],
      ),
      LessonExercise(
        id: '${p}tip',
        unitId: 1,
        lessonId: 'greetings',
        starTier: starTier,
        type: LessonExerciseType.grammarTip,
        skill: LessonSkill.grammar,
        grammarTip: const GrammarTipContent(
          title: BilingualText(id: 'Sapaan Sopan', en: 'Polite Greeting'),
          summary: BilingualText(
            id: 'Tambahkan ございます setelah おはよう untuk situasi sopan.',
            en: 'Add ございます after おはよう for polite situations.',
          ),
          exampleJp: 'おはようございます。',
          exampleRomaji: 'ohayou gozaimasu.',
          exampleMeaning: BilingualText(
            id: 'Selamat pagi (sopan).',
            en: 'Good morning (polite).',
          ),
        ),
      ),
      LessonExercise(
        id: '${p}q1',
        unitId: 1,
        lessonId: 'greetings',
        starTier: starTier,
        type: LessonExerciseType.chooseMeaning,
        jlptType: ExamQuestionType.paraphrase,
        skill: LessonSkill.vocab,
        promptJp: 'おはようございます',
        promptRomaji: 'ohayou gozaimasu',
        options: const [
          LessonChoiceOption.meaning(
            text: BilingualText(id: 'Selamat pagi', en: 'Good morning'),
          ),
          LessonChoiceOption.meaning(
            text: BilingualText(id: 'Selamat malam', en: 'Good evening'),
          ),
          LessonChoiceOption.meaning(
            text: BilingualText(id: 'Terima kasih', en: 'Thank you'),
          ),
          LessonChoiceOption.meaning(
            text: BilingualText(id: 'Sampai jumpa', en: 'Goodbye'),
          ),
        ],
        correctOptionIndex: 0,
        explanation: const BilingualText(
          id: 'おはようございます diucapkan pada pagi hari dengan sopan.',
          en: 'おはようございます is a polite morning greeting.',
        ),
      ),
      LessonExercise(
        id: '${p}q2',
        unitId: 1,
        lessonId: 'greetings',
        starTier: starTier,
        type: LessonExerciseType.kanjiReading,
        jlptType: ExamQuestionType.kanjiReading,
        skill: LessonSkill.kanji,
        promptJp: '一',
        options: const [
          LessonChoiceOption.jp(text: 'いち'),
          LessonChoiceOption.jp(text: 'に'),
          LessonChoiceOption.jp(text: 'さん'),
          LessonChoiceOption.jp(text: 'よん'),
        ],
        correctOptionIndex: 0,
        explanation: const BilingualText(
          id: 'Kanji 一 dibaca いち (satu).',
          en: 'The kanji 一 is read いち (one).',
        ),
      ),
      LessonExercise(
        id: '${p}q3',
        unitId: 1,
        lessonId: 'greetings',
        starTier: starTier,
        type: LessonExerciseType.orthography,
        jlptType: ExamQuestionType.orthography,
        skill: LessonSkill.vocab,
        promptText: const BilingualText(
          id: 'Terima kasih',
          en: 'Thank you',
        ),
        options: const [
          LessonChoiceOption.jp(text: 'ありがとう'),
          LessonChoiceOption.jp(text: 'すみません'),
          LessonChoiceOption.jp(text: 'さようなら'),
          LessonChoiceOption.jp(text: 'こんばんは'),
        ],
        correctOptionIndex: 0,
        explanation: const BilingualText(
          id: 'ありがとう berarti terima kasih.',
          en: 'ありがとう means thank you.',
        ),
      ),
      LessonExercise(
        id: '${p}q4',
        unitId: 1,
        lessonId: 'greetings',
        starTier: starTier,
        type: LessonExerciseType.fillBlank,
        jlptType: ExamQuestionType.contextVocab,
        skill: LessonSkill.vocab,
        promptJp: 'あさ、せんせいに「（　　）」と いいます。',
        promptRomaji: 'asa, sensei ni "(    )" to iimasu.',
        options: const [
          LessonChoiceOption.jp(
            text: 'おはようございます',
            romaji: 'ohayou gozaimasu',
          ),
          LessonChoiceOption.jp(
            text: 'おやすみなさい',
            romaji: 'oyasuminasai',
          ),
          LessonChoiceOption.jp(
            text: 'こんばんは',
            romaji: 'konbanwa',
          ),
          LessonChoiceOption.jp(
            text: 'いただきます',
            romaji: 'itadakimasu',
          ),
        ],
        correctOptionIndex: 0,
        explanation: const BilingualText(
          id: 'Kepada guru di pagi hari gunakan おはようございます.',
          en: 'To a teacher in the morning, use おはようございます.',
        ),
      ),
      LessonExercise(
        id: '${p}q5',
        unitId: 1,
        lessonId: 'greetings',
        starTier: starTier,
        type: LessonExerciseType.wordBank,
        jlptType: ExamQuestionType.sentenceStar,
        skill: LessonSkill.grammar,
        wordBank: const WordBankConfig(
          promptMeaning: BilingualText(
            id: 'Sekarang jam tiga.',
            en: 'It is three o\'clock now.',
          ),
          correctSequence: [
            WordBankToken(id: 'w1', surfaceJp: 'いま', romaji: 'ima'),
            WordBankToken(id: 'w2', surfaceJp: 'は', romaji: 'wa'),
            WordBankToken(id: 'w3', surfaceJp: 'さんじ', romaji: 'sanji'),
            WordBankToken(id: 'w4', surfaceJp: 'です', romaji: 'desu'),
          ],
          distractors: [
            WordBankToken(id: 'd1', surfaceJp: 'に', romaji: 'ni'),
          ],
          starSlotIndex: 2,
        ),
        explanation: const BilingualText(
          id: 'Pola waktu: いま は [waktu] です.',
          en: 'Time pattern: いま は [time] です.',
        ),
      ),
      LessonExercise(
        id: '${p}q6',
        unitId: 1,
        lessonId: 'greetings',
        starTier: starTier,
        type: LessonExerciseType.matchPairs,
        jlptType: ExamQuestionType.paraphrase,
        skill: LessonSkill.vocab,
        matchPairs: const [
          MatchPairItem.wordMeaning(
            id: 'm1',
            leftJp: 'おはよう',
            leftRomaji: 'ohayou',
            meaning: BilingualText(id: 'Selamat pagi', en: 'Good morning'),
          ),
          MatchPairItem.wordMeaning(
            id: 'm2',
            leftJp: 'こんにちは',
            leftRomaji: 'konnichiwa',
            meaning: BilingualText(id: 'Selamat siang', en: 'Good afternoon'),
          ),
          MatchPairItem.wordMeaning(
            id: 'm3',
            leftJp: 'こんばんは',
            leftRomaji: 'konbanwa',
            meaning: BilingualText(id: 'Selamat malam', en: 'Good evening'),
          ),
          MatchPairItem.wordMeaning(
            id: 'm4',
            leftJp: 'さようなら',
            leftRomaji: 'sayounara',
            meaning: BilingualText(id: 'Sampai jumpa', en: 'Goodbye'),
          ),
        ],
        explanation: const BilingualText(
          id: 'Cocokkan sapaan sesuai waktu pagi, siang, malam, dan perpisahan.',
          en: 'Match each greeting to morning, afternoon, evening, and farewell.',
        ),
      ),
      LessonExercise(
        id: '${p}q7',
        unitId: 1,
        lessonId: 'greetings',
        starTier: starTier,
        type: LessonExerciseType.dialogBlank,
        jlptType: ExamQuestionType.textGrammar,
        skill: LessonSkill.grammar,
        dialogTurns: const [
          DialogTurn(
            speaker: 'Mochi',
            isMochi: true,
            textJp: 'はじめまして。もちです。',
            romaji: 'hajimemashite. mochi desu.',
          ),
          DialogTurn(
            speaker: 'リナ',
            textJp: 'はじめまして。（　　）。',
            romaji: 'hajimemashite. (    ).',
          ),
        ],
        options: const [
          LessonChoiceOption.jp(
            text: 'よろしく おねがいします',
            romaji: 'yoroshiku onegaishimasu',
          ),
          LessonChoiceOption.jp(
            text: 'ごちそうさまでした',
            romaji: 'gochisousama deshita',
          ),
          LessonChoiceOption.jp(
            text: 'おやすみなさい',
            romaji: 'oyasuminasai',
          ),
          LessonChoiceOption.jp(
            text: 'ただいま',
            romaji: 'tadaima',
          ),
        ],
        correctOptionIndex: 0,
        explanation: const BilingualText(
          id: 'Perkenalan ditutup dengan よろしく おねがいします.',
          en: 'Self-introductions close with よろしく おねがいします.',
        ),
      ),
      LessonExercise(
        id: '${p}q8',
        unitId: 1,
        lessonId: 'greetings',
        starTier: starTier,
        type: LessonExerciseType.miniReading,
        jlptType: ExamQuestionType.shortReading,
        skill: LessonSkill.reading,
        readingPassage: const MiniReadingPassage(
          bodyJp: 'いま ごぜん はちじ です。わたし は「おはようございます」と いいます。',
          bodyRomaji:
              'ima gozen hachiji desu. watashi wa "ohayou gozaimasu" to iimasu.',
        ),
        promptText: const BilingualText(
          id: 'Kapan kalimat ini diucapkan?',
          en: 'When is this spoken?',
        ),
        options: const [
          LessonChoiceOption.meaning(
            text: BilingualText(id: 'Jam 8 pagi', en: '8:00 AM'),
          ),
          LessonChoiceOption.meaning(
            text: BilingualText(id: 'Jam 8 malam', en: '8:00 PM'),
          ),
          LessonChoiceOption.meaning(
            text: BilingualText(id: 'Jam 3 sore', en: '3:00 PM'),
          ),
          LessonChoiceOption.meaning(
            text: BilingualText(id: 'Tengah malam', en: 'Midnight'),
          ),
        ],
        correctOptionIndex: 0,
        explanation: const BilingualText(
          id: 'ごぜん はちじ berarti jam 8 pagi.',
          en: 'ごぜん はちじ means 8 o\'clock in the morning.',
        ),
      ),
      LessonExercise(
        id: '${p}q9',
        unitId: 1,
        lessonId: 'greetings',
        starTier: starTier,
        type: LessonExerciseType.infoReading,
        jlptType: ExamQuestionType.infoRetrieval,
        skill: LessonSkill.reading,
        infoTable: const ExamInfoTable(
          headingJp: 'としょかん の じかん',
          rows: [
            ExamInfoRow(labelJp: 'あさ', valueJp: '9:00 から'),
            ExamInfoRow(labelJp: 'よる', valueJp: '5:00 まで'),
          ],
        ),
        promptText: const BilingualText(
          id: 'Jam berapa perpustakaan buka di pagi hari?',
          en: 'What time does the library open in the morning?',
        ),
        options: const [
          LessonChoiceOption.meaning(
            text: BilingualText(id: 'Jam 9:00', en: '9:00'),
          ),
          LessonChoiceOption.meaning(
            text: BilingualText(id: 'Jam 5:00', en: '5:00'),
          ),
          LessonChoiceOption.meaning(
            text: BilingualText(id: 'Jam 7:00', en: '7:00'),
          ),
          LessonChoiceOption.meaning(
            text: BilingualText(id: 'Jam 10:00', en: '10:00'),
          ),
        ],
        correctOptionIndex: 0,
        explanation: const BilingualText(
          id: 'Pada baris あさ tertulis 9:00 から (mulai jam 9:00).',
          en: 'The あさ row states 9:00 から (from 9:00).',
        ),
      ),
      LessonExercise(
        id: '${p}q10',
        unitId: 1,
        lessonId: 'greetings',
        starTier: starTier,
        type: LessonExerciseType.chooseMeaning,
        jlptType: ExamQuestionType.paraphrase,
        skill: LessonSkill.vocab,
        promptJp: 'いただきます',
        promptRomaji: 'itadakimasu',
        options: const [
          LessonChoiceOption.meaning(
            text: BilingualText(
              id: 'Selamat makan (sebelum makan)',
              en: 'Let\'s eat (before a meal)',
            ),
          ),
          LessonChoiceOption.meaning(
            text: BilingualText(
              id: 'Selamat tidur',
              en: 'Good night',
            ),
          ),
          LessonChoiceOption.meaning(
            text: BilingualText(
              id: 'Saya berangkat',
              en: 'I\'m leaving',
            ),
          ),
          LessonChoiceOption.meaning(
            text: BilingualText(
              id: 'Permisi',
              en: 'Excuse me',
            ),
          ),
        ],
        correctOptionIndex: 0,
        explanation: const BilingualText(
          id: 'いただきます diucapkan sebelum mulai makan.',
          en: 'いただきます is said before starting a meal.',
        ),
      ),
    ],
  );
}

UnitQuizDefinition _buildSampleUnitQuiz() {
  const passage = ExamPassage(
    id: 'p_u1_info',
    type: ExamPassageType.infoRetrieval,
    bodyJp: 'にほんご クラス の じかん',
    infoTable: ExamInfoTable(
      headingJp: 'にほんご クラス',
      rows: [
        ExamInfoRow(labelJp: 'クラス A', valueJp: '9:00 - 10:30'),
        ExamInfoRow(labelJp: 'クラス B', valueJp: '13:00 - 14:30'),
      ],
    ),
    needsReview: true,
  );

  final List<ExamQuestion> questions = [
    for (int i = 1; i <= 8; i++)
      ExamQuestion(
        id: 'uq_s_$i',
        section: ExamSectionId.vocab,
        type: i.isEven
            ? ExamQuestionType.contextVocab
            : ExamQuestionType.kanjiReading,
        stemJp: 'テスト もんだい $i',
        options: ['A$i', 'B$i', 'C$i', 'D$i'],
        correctAnswerIndex: 0,
        explanationId: 'Penjelasan $i',
        explanationEn: 'Explanation $i',
        topicTag: 'unit1',
        needsReview: true,
      ),
    const ExamQuestion(
      id: 'uq_p_1',
      section: ExamSectionId.grammarReading,
      type: ExamQuestionType.infoRetrieval,
      passageId: 'p_u1_info',
      passageOrder: 1,
      stemJp: 'クラス A は なんじ から ですか。',
      options: ['9:00', '10:30', '13:00', '14:30'],
      correctAnswerIndex: 0,
      explanationId: 'Kelas A mulai pukul 9:00.',
      explanationEn: 'Class A starts at 9:00.',
      topicTag: 'unit1',
      needsReview: true,
    ),
    const ExamQuestion(
      id: 'uq_p_2',
      section: ExamSectionId.grammarReading,
      type: ExamQuestionType.infoRetrieval,
      passageId: 'p_u1_info',
      passageOrder: 2,
      stemJp: 'クラス B は なんじ まで ですか。',
      options: ['14:30', '9:00', '10:30', '13:00'],
      correctAnswerIndex: 0,
      explanationId: 'Kelas B selesai pukul 14:30.',
      explanationEn: 'Class B ends at 14:30.',
      topicTag: 'unit1',
      needsReview: true,
    ),
  ];

  return UnitQuizDefinition(
    unitId: 1,
    quizId: 'u1_test',
    progressKey: 'u1_test_stars',
    title: const BilingualText(id: 'Kuis Unit 1', en: 'Unit 1 Quiz'),
    passages: const {'p_u1_info': passage},
    questions: questions,
  );
}

void main() {
  group('LessonContentValidator', () {
    test('accepts a valid 3-star lesson covering all 11 exercise types', () {
      final lesson = LessonDefinition(
        unitId: 1,
        lessonId: 'greetings',
        progressKey: 'u1_greet_stars',
        title: const BilingualText(
          id: 'Salam Sehari-hari',
          en: 'Daily Greetings',
        ),
        starSessions: [
          _buildValidSampleStarSession(starTier: 1),
          _buildValidSampleStarSession(starTier: 2),
          _buildValidSampleStarSession(starTier: 3),
        ],
      );

      final errors = LessonContentValidator.validateLesson(lesson);
      expect(errors, isEmpty);
    });

    test('rejects >5 intro items, reading spoilers, and non-JP options', () {
      final tooManyIntro = LessonExercise(
        id: 'bad_intro',
        unitId: 1,
        lessonId: 'greetings',
        type: LessonExerciseType.introCard,
        skill: LessonSkill.vocab,
        introItems: List.generate(
          6,
          (i) => VocabIntroItem(
            kana: 'かな$i',
            romaji: 'kana$i',
            meaning: BilingualText(id: 'Arti $i', en: 'Meaning $i'),
          ),
        ),
      );
      expect(LessonContentValidator.validateExercise(tooManyIntro), isNotEmpty);

      const spoilerKanji = LessonExercise(
        id: 'bad_kanji',
        unitId: 3,
        lessonId: 'kanji_numbers',
        type: LessonExerciseType.kanjiReading,
        jlptType: ExamQuestionType.kanjiReading,
        skill: LessonSkill.kanji,
        promptJp: '山',
        promptRomaji: 'yama', // forbidden reading spoiler!
        options: [
          LessonChoiceOption.jp(text: 'やま'),
          LessonChoiceOption.jp(text: 'かわ'),
          LessonChoiceOption.jp(text: 'うみ'),
          LessonChoiceOption.jp(text: 'そら'),
        ],
        correctOptionIndex: 0,
        explanation: BilingualText(id: 'やま', en: 'yama'),
      );
      expect(
        LessonContentValidator.validateExercise(spoilerKanji).join(' '),
        contains('spoils reading'),
      );

      const nonJpFillBlank = LessonExercise(
        id: 'bad_fb',
        unitId: 4,
        lessonId: 'grammar_particles',
        type: LessonExerciseType.fillBlank,
        jlptType: ExamQuestionType.grammarForm,
        skill: LessonSkill.grammar,
        promptJp: 'わたし（　　）がくせいです。',
        options: [
          LessonChoiceOption.meaning(
            text: BilingualText(id: 'は', en: 'wa'), // legacy romaji bug!
          ),
          LessonChoiceOption.jp(text: 'を'),
          LessonChoiceOption.jp(text: 'に'),
          LessonChoiceOption.jp(text: 'で'),
        ],
        correctOptionIndex: 0,
        explanation: BilingualText(id: 'Partikel は', en: 'Particle wa'),
      );
      expect(
        LessonContentValidator.validateExercise(nonJpFillBlank).join(' '),
        contains('LessonChoiceOption.jp'),
      );
    });

    test('validates UnitQuizDefinition schema and passage links', () {
      final quiz = _buildSampleUnitQuiz();
      expect(LessonContentValidator.validateUnitQuiz(quiz), isEmpty);
    });
  });

  group('LessonSessionController', () {
    test(
      'preserves scaffolded order, skips without heart loss, and caps retries at 1',
      () {
        final session = _buildValidSampleStarSession();
        final controller = LessonSessionController(
          exercises: session.exercises,
          random: Random(42),
        );

        expect(controller.originalGradedCount, 10);
        expect(controller.learnedVocab.length, 2);

        // Step 0 & 1 are introCard and grammarTip (ungraded, no skip button)
        expect(controller.currentExercise.type, LessonExerciseType.introCard);
        expect(controller.canSkip, isFalse);
        expect(controller.canCheck, isTrue);
        expect(controller.submitOrAdvance(), isNull);

        expect(controller.currentExercise.type, LessonExerciseType.grammarTip);
        expect(controller.canSkip, isFalse);
        expect(controller.submitOrAdvance(), isNull);

        // Step 2: q1 (chooseMeaning) -> Skip ('Lompati'): wrong, 0 heart loss, 1 retry queued
        expect(controller.currentExercise.id, 't1_q1');
        expect(controller.canCheck, isFalse);
        expect(controller.canSkip, isTrue);
        final skipSnap = controller.skipCurrent()!;
        expect(skipSnap.isCorrect, isFalse);
        expect(skipSnap.wasSkipped, isTrue);
        expect(skipSnap.shouldDeductHeart, isFalse);
        expect(skipSnap.queuedForRetry, isTrue);
        expect(skipSnap.correctAnswerForLang('id'), 'Selamat pagi');
        controller.continueAfterFeedback();

        // Step 3: q2 (kanjiReading) -> Wrong answer: deducts heart, 1 retry queued
        expect(controller.currentExercise.id, 't1_q2');
        final int wrongIdx =
            (controller.currentStep.displayedCorrectOptionIndex! + 1) % 4;
        controller.selectOption(wrongIdx);
        final wrongSnap = controller.submitOrAdvance()!;
        expect(wrongSnap.isCorrect, isFalse);
        expect(wrongSnap.wasSkipped, isFalse);
        expect(wrongSnap.shouldDeductHeart, isTrue);
        expect(wrongSnap.queuedForRetry, isTrue);
        controller.continueAfterFeedback();

        // Answer remaining 8 original questions (q3..q10) correctly
        for (int i = 0; i < 8; i++) {
          final step = controller.currentStep;
          final ex = step.exercise;
          if (ex.type.usesFourOptions) {
            controller.selectOption(step.displayedCorrectOptionIndex!);
          } else if (ex.type == LessonExerciseType.wordBank) {
            // Star word bank requires all 4 tokens selected before canCheck
            for (final token in ex.wordBank!.correctSequence) {
              expect(controller.canCheck, isFalse);
              controller.tapWordPoolToken(token);
            }
            expect(controller.canCheck, isTrue);
          } else if (ex.type == LessonExerciseType.matchPairs) {
            for (final pair in step.leftMatchItems) {
              expect(controller.canCheck, isFalse);
              controller.tapLeftMatchItem(pair.id);
              controller.tapRightMatchItem(pair.id);
            }
            expect(controller.canCheck, isTrue);
          }
          final snap = controller.submitOrAdvance()!;
          expect(snap.isCorrect, isTrue);
          expect(snap.shouldDeductHeart, isFalse);
          controller.continueAfterFeedback();
        }

        // Now at Retry #1 (t1_q1) -> solve on retry!
        expect(controller.currentStep.isRetry, isTrue);
        expect(controller.currentExercise.id, 't1_q1');
        controller.selectOption(
          controller.currentStep.displayedCorrectOptionIndex!,
        );
        final retry1Snap = controller.submitOrAdvance()!;
        expect(retry1Snap.isCorrect, isTrue);
        controller.continueAfterFeedback();

        // Now at Retry #2 (t1_q2) -> fail AGAIN; must NOT queue a 2nd retry!
        expect(controller.currentStep.isRetry, isTrue);
        expect(controller.currentExercise.id, 't1_q2');
        final int retryWrongIdx =
            (controller.currentStep.displayedCorrectOptionIndex! + 1) % 4;
        controller.selectOption(retryWrongIdx);
        final retry2Snap = controller.submitOrAdvance()!;
        expect(retry2Snap.isCorrect, isFalse);
        expect(retry2Snap.queuedForRetry, isFalse);
        controller.continueAfterFeedback();

        // Session is now completed!
        expect(controller.isCompleted, isTrue);
        expect(controller.progress, 1.0);
        expect(controller.score, 9); // 8 first-try + 1 solved retry
        expect(controller.firstTryCorrectCount, 8);
        expect(controller.xpEarned, 9 * 25);
        // 9 correct out of 12 total graded attempts = 75%
        expect(controller.accuracyPercent, 75);
      },
    );
  });

  group('UnitQuizSessionController', () {
    test('materializes 10 mixed questions with contiguous passage order', () {
      final quiz = _buildSampleUnitQuiz();
      final controller = UnitQuizSessionController(
        definition: quiz,
        random: Random(7),
      );

      expect(controller.totalQuestions, 10);

      // Find the two infoRetrieval questions and verify contiguous passageOrder 1, 2
      final pIndices = <int>[];
      for (int i = 0; i < controller.questions.length; i++) {
        if (controller.questions[i].passageId == 'p_u1_info') {
          pIndices.add(i);
        }
      }
      expect(pIndices.length, 2);
      expect(pIndices[1], pIndices[0] + 1);
      expect(controller.questions[pIndices[0]].question.passageOrder, 1);
      expect(controller.questions[pIndices[1]].question.passageOrder, 2);

      // Test skip + correct answer flow
      final skipFeedback = controller.skipCurrent()!;
      expect(skipFeedback.wasSkipped, isTrue);
      expect(skipFeedback.shouldDeductHeart, isFalse);
      controller.continueAfterFeedback();

      controller.selectOption(controller.currentQuestion.correctAnswerIndex);
      final correctFeedback = controller.submitAnswer()!;
      expect(correctFeedback.isCorrect, isTrue);
      expect(correctFeedback.shouldDeductHeart, isFalse);
      expect(controller.score, 1);
    });
  });

  group('RomajiPolicy & LessonRepository gating', () {
    test('resolves gradual romaji modes across units, quiz, and setting', () {
      expect(
        RomajiPolicy.resolve(
          unitId: 1,
          isUnitQuiz: false,
          forceShowRomajiSetting: false,
        ),
        RomajiDisplayMode.visible,
      );
      expect(
        RomajiPolicy.resolve(
          unitId: 2,
          isUnitQuiz: false,
          forceShowRomajiSetting: false,
        ),
        RomajiDisplayMode.dimmed,
      );
      expect(
        RomajiPolicy.resolve(
          unitId: 3,
          isUnitQuiz: false,
          forceShowRomajiSetting: false,
        ),
        RomajiDisplayMode.tapToPeek,
      );
      expect(
        RomajiPolicy.resolve(
          unitId: 4,
          isUnitQuiz: false,
          forceShowRomajiSetting: false,
        ),
        RomajiDisplayMode.tapToPeek,
      );
      expect(
        RomajiPolicy.resolve(
          unitId: 1,
          isUnitQuiz: true,
          forceShowRomajiSetting: false,
        ),
        RomajiDisplayMode.hidden,
      );
      expect(
        RomajiPolicy.resolve(
          unitId: 4,
          isUnitQuiz: true,
          forceShowRomajiSetting: true,
        ),
        RomajiDisplayMode.visible,
      );
      expect(
        RomajiPolicy.allowPromptRomaji(LessonExerciseType.kanjiReading),
        isFalse,
      );
    });

    test('gates needsReview=true items out when includeNeedsReview is false', () {
      LessonRepository.clearRegistryForTest();
      final lesson = LessonDefinition(
        unitId: 1,
        lessonId: 'greetings',
        progressKey: 'u1_greet_stars',
        title: const BilingualText(id: 'Salam', en: 'Greetings'),
        starSessions: [_buildValidSampleStarSession()],
      );
      LessonRepository.registerLesson(lesson);
      LessonRepository.registerUnitQuiz(_buildSampleUnitQuiz());

      // Kana lessons always bypass
      expect(
        LessonRepository.resolveLessonExercises(
          'hiragana_1',
          currentStars: 0,
          includeNeedsReview: true,
        ),
        isNull,
      );

      // Debug mode (includeNeedsReview: true) returns the new session
      expect(
        LessonRepository.resolveLessonExercises(
          'greetings',
          currentStars: 0,
          includeNeedsReview: true,
        ),
        isNotNull,
      );
      expect(
        LessonRepository.resolveUnitQuiz('u1_test', includeNeedsReview: true),
        isNotNull,
      );

      // Release mode before review approval (includeNeedsReview: false) hides unapproved items
      expect(
        LessonRepository.resolveLessonExercises(
          'greetings',
          currentStars: 0,
          includeNeedsReview: false,
        ),
        isNull,
      );
      expect(
        LessonRepository.resolveUnitQuiz('u1_test', includeNeedsReview: false),
        isNull,
      );

      LessonRepository.resetBootstrapForTest();
    });
  });
}
