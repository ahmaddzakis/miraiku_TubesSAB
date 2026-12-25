import '../../simulation/simulation_models.dart';
import '../lesson_models.dart';

/// Pilot Unit 1 Lesson 6: Numbers & Time (`numbers`, `u1_num_stars`).
///
/// Pure JLPT N5 numbers (`一..十, 百, 千`) and beginner time expressions
/// (`いま, 〜時, 〜半, ごぜん, ごご`), all original and marked `needsReview: true`.
const LessonDefinition unit1NumbersLesson = LessonDefinition(
  unitId: 1,
  lessonId: 'numbers',
  progressKey: 'u1_num_stars',
  title: BilingualText(
    id: 'Angka & Waktu',
    en: 'Numbers & Time',
  ),
  starSessions: [
    _numbersStar1,
    _numbersStar2,
    _numbersStar3,
  ],
);

// =============================================================================
// STAR 1: Numbers 1–5 (Hiragana & Basic Kanji)
// =============================================================================
const LessonStarSession _numbersStar1 = LessonStarSession(
  starTier: 1,
  exercises: [
    LessonExercise(
      id: 'u1_num_s1_intro',
      unitId: 1,
      lessonId: 'numbers',
      starTier: 1,
      type: LessonExerciseType.introCard,
      skill: LessonSkill.kanji,
      introItems: [
        VocabIntroItem(
          kanji: '一',
          kana: 'いち',
          romaji: 'ichi',
          meaning: BilingualText(id: 'Satu (1)', en: 'One (1)'),
        ),
        VocabIntroItem(
          kanji: '二',
          kana: 'に',
          romaji: 'ni',
          meaning: BilingualText(id: 'Dua (2)', en: 'Two (2)'),
        ),
        VocabIntroItem(
          kanji: '三',
          kana: 'さん',
          romaji: 'san',
          meaning: BilingualText(id: 'Tiga (3)', en: 'Three (3)'),
        ),
        VocabIntroItem(
          kanji: '四',
          kana: 'よん',
          romaji: 'yon',
          meaning: BilingualText(id: 'Empat (4)', en: 'Four (4)'),
        ),
        VocabIntroItem(
          kanji: '五',
          kana: 'ご',
          romaji: 'go',
          meaning: BilingualText(id: 'Lima (5)', en: 'Five (5)'),
        ),
      ],
      needsReview: true,
    ),
    LessonExercise(
      id: 'u1_num_s1_tip',
      unitId: 1,
      lessonId: 'numbers',
      starTier: 1,
      type: LessonExerciseType.grammarTip,
      skill: LessonSkill.kanji,
      grammarTip: GrammarTipContent(
        title: BilingualText(
          id: 'Kanji Angka 1–5 Mudah Diingat',
          en: 'Easy-to-Remember Kanji 1–5',
        ),
        summary: BilingualText(
          id: '一, 二, dan 三 berupa 1, 2, dan 3 garis horizontal. Untuk angka 4, bacaan yang paling umum dipakai di N5 adalah よん (yon).',
          en: '一, 二, and 三 are 1, 2, and 3 horizontal lines. For 4, よん (yon) is the most common N5 reading.',
        ),
        exampleJp: '一・二・三・四・五',
        exampleRomaji: 'ichi · ni · san · yon · go',
        exampleMeaning: BilingualText(
          id: '1 · 2 · 3 · 4 · 5',
          en: '1 · 2 · 3 · 4 · 5',
        ),
      ),
      needsReview: true,
    ),
    LessonExercise(
      id: 'u1_num_s1_q1',
      unitId: 1,
      lessonId: 'numbers',
      starTier: 1,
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
      explanation: BilingualText(
        id: 'Kanji 三 (tiga garis) dibaca さん.',
        en: 'Kanji 三 (three strokes) is read さん.',
      ),
      needsReview: true,
    ),
    LessonExercise(
      id: 'u1_num_s1_q2',
      unitId: 1,
      lessonId: 'numbers',
      starTier: 1,
      type: LessonExerciseType.chooseMeaning,
      jlptType: ExamQuestionType.paraphrase,
      skill: LessonSkill.vocab,
      promptJp: 'よん',
      promptRomaji: 'yon',
      options: [
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Empat (4)', en: 'Four (4)'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Satu (1)', en: 'One (1)'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Tiga (3)', en: 'Three (3)'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Lima (5)', en: 'Five (5)'),
        ),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'よん berarti angka empat (4).',
        en: 'よん means the number four (4).',
      ),
      needsReview: true,
    ),
    LessonExercise(
      id: 'u1_num_s1_q3',
      unitId: 1,
      lessonId: 'numbers',
      starTier: 1,
      type: LessonExerciseType.orthography,
      jlptType: ExamQuestionType.orthography,
      skill: LessonSkill.kanji,
      promptText: BilingualText(
        id: 'Kanji untuk angka Lima (5)',
        en: 'Kanji for Five (5)',
      ),
      options: [
        LessonChoiceOption.jp(text: '五'),
        LessonChoiceOption.jp(text: '四'),
        LessonChoiceOption.jp(text: '三'),
        LessonChoiceOption.jp(text: '二'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: '五 adalah kanji untuk angka 5 (ご).',
        en: '五 is the kanji for 5 (ご).',
      ),
      needsReview: true,
    ),
    LessonExercise(
      id: 'u1_num_s1_q4',
      unitId: 1,
      lessonId: 'numbers',
      starTier: 1,
      type: LessonExerciseType.matchPairs,
      jlptType: ExamQuestionType.kanjiReading,
      skill: LessonSkill.kanji,
      matchPairs: [
        MatchPairItem.kanjiReading(id: 'k1', leftJp: '一', readingKana: 'いち'),
        MatchPairItem.kanjiReading(id: 'k2', leftJp: '二', readingKana: 'に'),
        MatchPairItem.kanjiReading(id: 'k3', leftJp: '四', readingKana: 'よん'),
        MatchPairItem.kanjiReading(id: 'k4', leftJp: '五', readingKana: 'ご'),
      ],
      explanation: BilingualText(
        id: 'Cocokkan setiap kanji angka 1, 2, 4, dan 5 dengan bacaan hiragananya.',
        en: 'Match kanji 1, 2, 4, and 5 to their hiragana readings.',
      ),
      needsReview: true,
    ),
    LessonExercise(
      id: 'u1_num_s1_q5',
      unitId: 1,
      lessonId: 'numbers',
      starTier: 1,
      type: LessonExerciseType.kanjiReading,
      jlptType: ExamQuestionType.kanjiReading,
      skill: LessonSkill.kanji,
      promptJp: '四',
      options: [
        LessonChoiceOption.jp(text: 'よん'),
        LessonChoiceOption.jp(text: 'ご'),
        LessonChoiceOption.jp(text: 'さん'),
        LessonChoiceOption.jp(text: 'いち'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Kanji 四 dibaca よん (atau し).',
        en: 'Kanji 四 is read よん (or し).',
      ),
      needsReview: true,
    ),
    LessonExercise(
      id: 'u1_num_s1_q6',
      unitId: 1,
      lessonId: 'numbers',
      starTier: 1,
      type: LessonExerciseType.fillBlank,
      jlptType: ExamQuestionType.contextVocab,
      skill: LessonSkill.vocab,
      promptJp: 'いち、に、（　　）、よん、ご。',
      promptRomaji: 'ichi, ni, (    ), yon, go.',
      options: [
        LessonChoiceOption.jp(text: 'さん', romaji: 'san'),
        LessonChoiceOption.jp(text: 'ご', romaji: 'go'),
        LessonChoiceOption.jp(text: 'いち', romaji: 'ichi'),
        LessonChoiceOption.jp(text: 'に', romaji: 'ni'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Setelah いち (1) dan に (2) adalah さん (3).',
        en: 'After いち (1) and に (2) comes さん (3).',
      ),
      needsReview: true,
    ),
    LessonExercise(
      id: 'u1_num_s1_q7',
      unitId: 1,
      lessonId: 'numbers',
      starTier: 1,
      type: LessonExerciseType.orthography,
      jlptType: ExamQuestionType.orthography,
      skill: LessonSkill.kanji,
      promptText: BilingualText(
        id: 'Kanji untuk angka Dua (2)',
        en: 'Kanji for Two (2)',
      ),
      options: [
        LessonChoiceOption.jp(text: '二'),
        LessonChoiceOption.jp(text: '一'),
        LessonChoiceOption.jp(text: '三'),
        LessonChoiceOption.jp(text: '五'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: '二 terdiri dari dua garis horizontal dan dibaca に.',
        en: '二 has two horizontal strokes and is read に.',
      ),
      needsReview: true,
    ),
    LessonExercise(
      id: 'u1_num_s1_q8',
      unitId: 1,
      lessonId: 'numbers',
      starTier: 1,
      type: LessonExerciseType.wordBank,
      jlptType: ExamQuestionType.sentenceStar,
      skill: LessonSkill.grammar,
      wordBank: WordBankConfig(
        promptMeaning: BilingualText(
          id: 'Nomor tiga, silakan.',
          en: 'Number three, please.',
        ),
        correctSequence: [
          WordBankToken(id: 'w1', surfaceJp: 'さんばん', romaji: 'sanban'),
          WordBankToken(id: 'w2', surfaceJp: 'を', romaji: 'wo'),
          WordBankToken(id: 'w3', surfaceJp: 'ください', romaji: 'kudasai'),
        ],
        distractors: [
          WordBankToken(id: 'd1', surfaceJp: 'にばん', romaji: 'niban'),
        ],
      ),
      explanation: BilingualText(
        id: 'さんばん berarti "nomor 3", lalu を ください untuk meminta dengan sopan.',
        en: 'さんばん means "number 3", followed by を ください ("please").',
      ),
      needsReview: true,
    ),
    LessonExercise(
      id: 'u1_num_s1_q9',
      unitId: 1,
      lessonId: 'numbers',
      starTier: 1,
      type: LessonExerciseType.chooseMeaning,
      jlptType: ExamQuestionType.paraphrase,
      skill: LessonSkill.vocab,
      promptJp: 'ごばん',
      promptRomaji: 'goban',
      options: [
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Nomor 5', en: 'Number 5'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Nomor 2', en: 'Number 2'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Nomor 4', en: 'Number 4'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Nomor 1', en: 'Number 1'),
        ),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'ご (5) + ばん (nomor) = nomor 5.',
        en: 'ご (5) + ばん (number) = number 5.',
      ),
      needsReview: true,
    ),
    LessonExercise(
      id: 'u1_num_s1_q10',
      unitId: 1,
      lessonId: 'numbers',
      starTier: 1,
      type: LessonExerciseType.miniReading,
      jlptType: ExamQuestionType.shortReading,
      skill: LessonSkill.reading,
      readingPassage: MiniReadingPassage(
        bodyJp: 'わたし の へや は 二ばん です。けん の へや は 四ばん です。',
        bodyRomaji: 'watashi no heya wa niban desu. ken no heya wa yonban desu.',
      ),
      promptText: BilingualText(
        id: 'Kamar Ken nomor berapa?',
        en: 'Which room number is Ken\'s?',
      ),
      options: [
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Nomor 4', en: 'Number 4'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Nomor 2', en: 'Number 2'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Nomor 3', en: 'Number 3'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Nomor 5', en: 'Number 5'),
        ),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'けん の へや は 四ばん です berarti kamar Ken nomor 4.',
        en: 'けん の へや は 四ばん です means Ken\'s room is number 4.',
      ),
      needsReview: true,
    ),
  ],
);

// =============================================================================
// STAR 2: Numbers 6–10, Tens & Hundreds
// =============================================================================
const LessonStarSession _numbersStar2 = LessonStarSession(
  starTier: 2,
  exercises: [
    LessonExercise(
      id: 'u1_num_s2_intro',
      unitId: 1,
      lessonId: 'numbers',
      starTier: 2,
      type: LessonExerciseType.introCard,
      skill: LessonSkill.kanji,
      introItems: [
        VocabIntroItem(
          kanji: '六',
          kana: 'ろく',
          romaji: 'roku',
          meaning: BilingualText(id: 'Enam (6)', en: 'Six (6)'),
        ),
        VocabIntroItem(
          kanji: '七',
          kana: 'なな',
          romaji: 'nana',
          meaning: BilingualText(id: 'Tujuh (7)', en: 'Seven (7)'),
        ),
        VocabIntroItem(
          kanji: '八',
          kana: 'はち',
          romaji: 'hachi',
          meaning: BilingualText(id: 'Delapan (8)', en: 'Eight (8)'),
        ),
        VocabIntroItem(
          kanji: '九',
          kana: 'きゅう',
          romaji: 'kyuu',
          meaning: BilingualText(id: 'Sembilan (9)', en: 'Nine (9)'),
        ),
        VocabIntroItem(
          kanji: '十',
          kana: 'じゅう',
          romaji: 'juu',
          meaning: BilingualText(id: 'Sepuluh (10)', en: 'Ten (10)'),
        ),
      ],
      needsReview: true,
    ),
    LessonExercise(
      id: 'u1_num_s2_tip',
      unitId: 1,
      lessonId: 'numbers',
      starTier: 2,
      type: LessonExerciseType.grammarTip,
      skill: LessonSkill.vocab,
      grammarTip: GrammarTipContent(
        title: BilingualText(
          id: 'Belasan, Puluhan, & Ratusan',
          en: 'Teens, Tens & Hundreds',
        ),
        summary: BilingualText(
          id: 'Gabungkan angka dengan 十 (じゅう = 10) dan 百 (ひゃく = 100): 十一 = 11, 二十 = 20, 二百 = 200.',
          en: 'Combine digits with 十 (じゅう = 10) and 百 (ひゃく = 100): 十一 = 11, 二十 = 20, 二百 = 200.',
        ),
        exampleJp: 'じゅういち (11) ・ にじゅう (20) ・ ひゃく (100)',
        exampleRomaji: 'juuichi (11) · nijuu (20) · hyaku (100)',
        exampleMeaning: BilingualText(
          id: '11 · 20 · 100',
          en: '11 · 20 · 100',
        ),
      ),
      needsReview: true,
    ),
    LessonExercise(
      id: 'u1_num_s2_q1',
      unitId: 1,
      lessonId: 'numbers',
      starTier: 2,
      type: LessonExerciseType.kanjiReading,
      jlptType: ExamQuestionType.kanjiReading,
      skill: LessonSkill.kanji,
      promptJp: '八',
      options: [
        LessonChoiceOption.jp(text: 'はち'),
        LessonChoiceOption.jp(text: 'ろく'),
        LessonChoiceOption.jp(text: 'なな'),
        LessonChoiceOption.jp(text: 'きゅう'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Kanji 八 (delapan) dibaca はち.',
        en: 'Kanji 八 (eight) is read はち.',
      ),
      needsReview: true,
    ),
    LessonExercise(
      id: 'u1_num_s2_q2',
      unitId: 1,
      lessonId: 'numbers',
      starTier: 2,
      type: LessonExerciseType.chooseMeaning,
      jlptType: ExamQuestionType.paraphrase,
      skill: LessonSkill.vocab,
      promptJp: 'にじゅう',
      promptRomaji: 'nijuu',
      options: [
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Dua puluh (20)', en: 'Twenty (20)'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Dua belas (12)', en: 'Twelve (12)'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Dua ratus (200)', en: 'Two hundred (200)'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Sepuluh (10)', en: 'Ten (10)'),
        ),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'に (2) + じゅう (10) = 20 (dua puluh).',
        en: 'に (2) + じゅう (10) = 20 (twenty).',
      ),
      needsReview: true,
    ),
    LessonExercise(
      id: 'u1_num_s2_q3',
      unitId: 1,
      lessonId: 'numbers',
      starTier: 2,
      type: LessonExerciseType.orthography,
      jlptType: ExamQuestionType.orthography,
      skill: LessonSkill.kanji,
      promptText: BilingualText(
        id: 'Kanji untuk angka Sembilan (9)',
        en: 'Kanji for Nine (9)',
      ),
      options: [
        LessonChoiceOption.jp(text: '九'),
        LessonChoiceOption.jp(text: '七'),
        LessonChoiceOption.jp(text: '六'),
        LessonChoiceOption.jp(text: '十'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: '九 adalah kanji untuk angka 9 (きゅう).',
        en: '九 is the kanji for 9 (きゅう).',
      ),
      needsReview: true,
    ),
    LessonExercise(
      id: 'u1_num_s2_q4',
      unitId: 1,
      lessonId: 'numbers',
      starTier: 2,
      type: LessonExerciseType.matchPairs,
      jlptType: ExamQuestionType.kanjiReading,
      skill: LessonSkill.kanji,
      matchPairs: [
        MatchPairItem.kanjiReading(id: 'k6', leftJp: '六', readingKana: 'ろく'),
        MatchPairItem.kanjiReading(id: 'k7', leftJp: '七', readingKana: 'なな'),
        MatchPairItem.kanjiReading(id: 'k9', leftJp: '九', readingKana: 'きゅう'),
        MatchPairItem.kanjiReading(id: 'k10', leftJp: '十', readingKana: 'じゅう'),
      ],
      explanation: BilingualText(
        id: 'Cocokkan kanji 6, 7, 9, dan 10 dengan bacaan hiragananya.',
        en: 'Match kanji 6, 7, 9, and 10 with their hiragana readings.',
      ),
      needsReview: true,
    ),
    LessonExercise(
      id: 'u1_num_s2_q5',
      unitId: 1,
      lessonId: 'numbers',
      starTier: 2,
      type: LessonExerciseType.fillBlank,
      jlptType: ExamQuestionType.contextVocab,
      skill: LessonSkill.vocab,
      promptJp: 'この ペン は （　　）えん です。（100円）',
      promptRomaji: 'kono pen wa (    ) en desu. (100 yen)',
      options: [
        LessonChoiceOption.jp(text: 'ひゃく', romaji: 'hyaku'),
        LessonChoiceOption.jp(text: 'じゅう', romaji: 'juu'),
        LessonChoiceOption.jp(text: 'せん', romaji: 'sen'),
        LessonChoiceOption.jp(text: 'にじゅう', romaji: 'nijuu'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: '100 dibaca ひゃく (100 yen = ひゃくえん).',
        en: '100 is read ひゃく (100 yen = ひゃくえん).',
      ),
      needsReview: true,
    ),
    LessonExercise(
      id: 'u1_num_s2_q6',
      unitId: 1,
      lessonId: 'numbers',
      starTier: 2,
      type: LessonExerciseType.kanjiReading,
      jlptType: ExamQuestionType.kanjiReading,
      skill: LessonSkill.kanji,
      promptJp: '十二',
      options: [
        LessonChoiceOption.jp(text: 'じゅうに'),
        LessonChoiceOption.jp(text: 'にじゅう'),
        LessonChoiceOption.jp(text: 'じゅういち'),
        LessonChoiceOption.jp(text: 'じゅうさん'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: '十 (10) + 二 (2) = じゅうに (12).',
        en: '十 (10) + 二 (2) = じゅうに (12).',
      ),
      needsReview: true,
    ),
    LessonExercise(
      id: 'u1_num_s2_q7',
      unitId: 1,
      lessonId: 'numbers',
      starTier: 2,
      type: LessonExerciseType.wordBank,
      jlptType: ExamQuestionType.sentenceStar,
      skill: LessonSkill.grammar,
      wordBank: WordBankConfig(
        promptMeaning: BilingualText(
          id: 'Air ini 100 yen.',
          en: 'This water is 100 yen.',
        ),
        correctSequence: [
          WordBankToken(id: 'w1', surfaceJp: 'この', romaji: 'kono'),
          WordBankToken(id: 'w2', surfaceJp: 'みず は', romaji: 'mizu wa'),
          WordBankToken(id: 'w3', surfaceJp: 'ひゃくえん', romaji: 'hyakuen'),
          WordBankToken(id: 'w4', surfaceJp: 'です', romaji: 'desu'),
        ],
        distractors: [
          WordBankToken(id: 'd1', surfaceJp: 'か', romaji: 'ka'),
        ],
        starSlotIndex: 2,
      ),
      explanation: BilingualText(
        id: 'Urutan: この みず は ひゃくえん です (posisi ★ = ひゃくえん).',
        en: 'Order: この みず は ひゃくえん です (★ slot = ひゃくえん).',
      ),
      needsReview: true,
    ),
    LessonExercise(
      id: 'u1_num_s2_q8',
      unitId: 1,
      lessonId: 'numbers',
      starTier: 2,
      type: LessonExerciseType.chooseMeaning,
      jlptType: ExamQuestionType.paraphrase,
      skill: LessonSkill.vocab,
      promptJp: 'せんえん',
      promptRomaji: 'senen',
      options: [
        LessonChoiceOption.meaning(
          text: BilingualText(id: '1.000 yen', en: '1,000 yen'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: '100 yen', en: '100 yen'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: '10 yen', en: '10 yen'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: '10.000 yen', en: '10,000 yen'),
        ),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'せん berarti 1.000, sehingga せんえん adalah 1.000 yen.',
        en: 'せん means 1,000, so せんえん is 1,000 yen.',
      ),
      needsReview: true,
    ),
    LessonExercise(
      id: 'u1_num_s2_q9',
      unitId: 1,
      lessonId: 'numbers',
      starTier: 2,
      type: LessonExerciseType.dialogBlank,
      jlptType: ExamQuestionType.textGrammar,
      skill: LessonSkill.grammar,
      dialogTurns: [
        DialogTurn(
          speaker: 'Mochi',
          isMochi: true,
          textJp: 'すみません、この パン は （　　）ですか。',
          romaji: 'sumimasen, kono pan wa (    ) desu ka.',
        ),
        DialogTurn(
          speaker: 'てんいん',
          textJp: '二百えん です。',
          romaji: 'nihyakuen desu.',
          contextHint: BilingualText(
            id: '200 yen.',
            en: 'It is 200 yen.',
          ),
        ),
      ],
      options: [
        LessonChoiceOption.jp(text: 'いくら', romaji: 'ikura'),
        LessonChoiceOption.jp(text: 'なんじ', romaji: 'nanji'),
        LessonChoiceOption.jp(text: 'だれ', romaji: 'dare'),
        LessonChoiceOption.jp(text: 'どこ', romaji: 'doko'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'いくら dipakai untuk menanyakan harga ("berapa harganya?").',
        en: 'いくら asks for the price ("how much is it?").',
      ),
      needsReview: true,
    ),
    LessonExercise(
      id: 'u1_num_s2_q10',
      unitId: 1,
      lessonId: 'numbers',
      starTier: 2,
      type: LessonExerciseType.infoReading,
      jlptType: ExamQuestionType.infoRetrieval,
      skill: LessonSkill.reading,
      infoTable: ExamInfoTable(
        headingJp: 'のみもの メニュー',
        rows: [
          ExamInfoRow(labelJp: 'みず', valueJp: '100えん'),
          ExamInfoRow(labelJp: 'おちゃ', valueJp: '150えん'),
          ExamInfoRow(labelJp: 'コーヒー', valueJp: '300えん'),
        ],
      ),
      promptText: BilingualText(
        id: 'Berapa harga teh (おちゃ)?',
        en: 'How much is tea (おちゃ)?',
      ),
      options: [
        LessonChoiceOption.meaning(
          text: BilingualText(id: '150 yen', en: '150 yen'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: '100 yen', en: '100 yen'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: '300 yen', en: '300 yen'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: '200 yen', en: '200 yen'),
        ),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Pada baris おちゃ tertulis harga 150えん.',
        en: 'The おちゃ row lists the price as 150えん.',
      ),
      needsReview: true,
    ),
  ],
);

// =============================================================================
// STAR 3: Basic Telling Time (〜時, 〜半, ごぜん / ごご)
// =============================================================================
const LessonStarSession _numbersStar3 = LessonStarSession(
  starTier: 3,
  exercises: [
    LessonExercise(
      id: 'u1_num_s3_intro',
      unitId: 1,
      lessonId: 'numbers',
      starTier: 3,
      type: LessonExerciseType.introCard,
      skill: LessonSkill.vocab,
      introItems: [
        VocabIntroItem(
          kana: 'いま',
          romaji: 'ima',
          meaning: BilingualText(id: 'Sekarang', en: 'Now'),
        ),
        VocabIntroItem(
          kanji: '時',
          kana: 'じ',
          romaji: 'ji',
          meaning: BilingualText(id: 'Jam / Pukul', en: 'O\'clock / Hour'),
          exampleJp: 'いま 三時 です。',
          exampleRomaji: 'ima sanji desu.',
          exampleMeaning: BilingualText(
            id: 'Sekarang jam 3.',
            en: 'It is 3 o\'clock now.',
          ),
        ),
        VocabIntroItem(
          kanji: '半',
          kana: 'はん',
          romaji: 'han',
          meaning: BilingualText(id: 'Setengah (:30)', en: 'Half past (:30)'),
          exampleJp: '七時半 です。',
          exampleRomaji: 'shichiji han desu.',
          exampleMeaning: BilingualText(
            id: 'Jam 7:30.',
            en: 'It is 7:30.',
          ),
        ),
        VocabIntroItem(
          kana: 'ごぜん',
          romaji: 'gozen',
          meaning: BilingualText(id: 'Pagi / AM', en: 'AM / Morning'),
        ),
        VocabIntroItem(
          kana: 'ごご',
          romaji: 'gogo',
          meaning: BilingualText(id: 'Siang–Malam / PM', en: 'PM / Afternoon–Evening'),
        ),
      ],
      needsReview: true,
    ),
    LessonExercise(
      id: 'u1_num_s3_tip',
      unitId: 1,
      lessonId: 'numbers',
      starTier: 3,
      type: LessonExerciseType.grammarTip,
      skill: LessonSkill.grammar,
      grammarTip: GrammarTipContent(
        title: BilingualText(
          id: 'Menyebutkan Jam & 3 Pengecualian',
          en: 'Telling Time & 3 Special Readings',
        ),
        summary: BilingualText(
          id: 'Tambahkan 時 (じ) setelah angka, dan 半 (はん) untuk lewat 30 menit. Ingat 3 bacaan khusus: 4時 = よじ, 7時 = しちじ, 9時 = くじ.',
          en: 'Add 時 (じ) after a number, and 半 (はん) for :30. Remember 3 special readings: 4時 = よじ, 7時 = しちじ, 9時 = くじ.',
        ),
        exampleJp: 'いま ごぜん 八時半 です。',
        exampleRomaji: 'ima gozen hachiji han desu.',
        exampleMeaning: BilingualText(
          id: 'Sekarang jam 8:30 pagi.',
          en: 'It is 8:30 AM now.',
        ),
      ),
      needsReview: true,
    ),
    LessonExercise(
      id: 'u1_num_s3_q1',
      unitId: 1,
      lessonId: 'numbers',
      starTier: 3,
      type: LessonExerciseType.chooseMeaning,
      jlptType: ExamQuestionType.paraphrase,
      skill: LessonSkill.vocab,
      promptJp: 'いま なんじ ですか。',
      promptRomaji: 'ima nanji desu ka.',
      options: [
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Sekarang jam berapa?', en: 'What time is it now?'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Berapa harganya?', en: 'How much is it?'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Apa kabar?', en: 'How are you?'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Nomor berapa?', en: 'What number is it?'),
        ),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'いま (sekarang) + なんじ (jam berapa) + ですか.',
        en: 'いま (now) + なんじ (what time) + ですか.',
      ),
      needsReview: true,
    ),
    LessonExercise(
      id: 'u1_num_s3_q2',
      unitId: 1,
      lessonId: 'numbers',
      starTier: 3,
      type: LessonExerciseType.kanjiReading,
      jlptType: ExamQuestionType.kanjiReading,
      skill: LessonSkill.kanji,
      promptJp: '四時',
      options: [
        LessonChoiceOption.jp(text: 'よじ'),
        LessonChoiceOption.jp(text: 'よんじ'),
        LessonChoiceOption.jp(text: 'しじ'),
        LessonChoiceOption.jp(text: 'ごじ'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Jam 4 (四時) memiliki bacaan khusus よじ, bukan よんじ.',
        en: '4 o\'clock (四時) has the special reading よじ, not よんじ.',
      ),
      needsReview: true,
    ),
    LessonExercise(
      id: 'u1_num_s3_q3',
      unitId: 1,
      lessonId: 'numbers',
      starTier: 3,
      type: LessonExerciseType.fillBlank,
      jlptType: ExamQuestionType.contextVocab,
      skill: LessonSkill.vocab,
      promptJp: 'いま 五時（　　）です。（5:30）',
      promptRomaji: 'ima goji (    ) desu. (5:30)',
      options: [
        LessonChoiceOption.jp(text: 'はん', romaji: 'han'),
        LessonChoiceOption.jp(text: 'ばん', romaji: 'ban'),
        LessonChoiceOption.jp(text: 'えん', romaji: 'en'),
        LessonChoiceOption.jp(text: 'せん', romaji: 'sen'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'はん (半) menyatakan lewat 30 menit (5:30 = ごじはん).',
        en: 'はん (半) means half past (:30), so 5:30 is ごじはん.',
      ),
      needsReview: true,
    ),
    LessonExercise(
      id: 'u1_num_s3_q4',
      unitId: 1,
      lessonId: 'numbers',
      starTier: 3,
      type: LessonExerciseType.kanjiReading,
      jlptType: ExamQuestionType.kanjiReading,
      skill: LessonSkill.kanji,
      promptJp: '九時',
      options: [
        LessonChoiceOption.jp(text: 'くじ'),
        LessonChoiceOption.jp(text: 'きゅうじ'),
        LessonChoiceOption.jp(text: 'はちじ'),
        LessonChoiceOption.jp(text: 'ろくじ'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Jam 9 (九時) memiliki bacaan khusus くじ.',
        en: '9 o\'clock (九時) has the special reading くじ.',
      ),
      needsReview: true,
    ),
    LessonExercise(
      id: 'u1_num_s3_q5',
      unitId: 1,
      lessonId: 'numbers',
      starTier: 3,
      type: LessonExerciseType.matchPairs,
      jlptType: ExamQuestionType.paraphrase,
      skill: LessonSkill.vocab,
      matchPairs: [
        MatchPairItem.wordMeaning(
          id: 't_now',
          leftJp: 'いま',
          leftRomaji: 'ima',
          meaning: BilingualText(id: 'Sekarang', en: 'Now'),
        ),
        MatchPairItem.wordMeaning(
          id: 't_am',
          leftJp: 'ごぜん',
          leftRomaji: 'gozen',
          meaning: BilingualText(id: 'AM / Pagi', en: 'AM / Morning'),
        ),
        MatchPairItem.wordMeaning(
          id: 't_pm',
          leftJp: 'ごご',
          leftRomaji: 'gogo',
          meaning: BilingualText(id: 'PM / Siang–Malam', en: 'PM'),
        ),
        MatchPairItem.wordMeaning(
          id: 't_half',
          leftJp: 'はん',
          leftRomaji: 'han',
          meaning: BilingualText(id: 'Lewat 30 menit', en: 'Half past (:30)'),
        ),
      ],
      explanation: BilingualText(
        id: 'Cocokkan kosakata dasar penunjuk waktu N5.',
        en: 'Match essential N5 time expressions.',
      ),
      needsReview: true,
    ),
    LessonExercise(
      id: 'u1_num_s3_q6',
      unitId: 1,
      lessonId: 'numbers',
      starTier: 3,
      type: LessonExerciseType.wordBank,
      jlptType: ExamQuestionType.sentenceStar,
      skill: LessonSkill.grammar,
      wordBank: WordBankConfig(
        promptMeaning: BilingualText(
          id: 'Sekarang jam 7:30 pagi.',
          en: 'It is 7:30 AM now.',
        ),
        correctSequence: [
          WordBankToken(id: 'w1', surfaceJp: 'いま', romaji: 'ima'),
          WordBankToken(id: 'w2', surfaceJp: 'ごぜん', romaji: 'gozen'),
          WordBankToken(id: 'w3', surfaceJp: 'しちじはん', romaji: 'shichiji han'),
          WordBankToken(id: 'w4', surfaceJp: 'です', romaji: 'desu'),
        ],
        distractors: [
          WordBankToken(id: 'd1', surfaceJp: 'ごご', romaji: 'gogo'),
        ],
        starSlotIndex: 2,
      ),
      explanation: BilingualText(
        id: 'ごぜん selalu diletakkan sebelum angka jam (posisi ★ = しちじはん).',
        en: 'ごぜん always comes before the hour (★ slot = しちじはん).',
      ),
      needsReview: true,
    ),
    LessonExercise(
      id: 'u1_num_s3_q7',
      unitId: 1,
      lessonId: 'numbers',
      starTier: 3,
      type: LessonExerciseType.dialogBlank,
      jlptType: ExamQuestionType.textGrammar,
      skill: LessonSkill.grammar,
      dialogTurns: [
        DialogTurn(
          speaker: 'Mochi',
          isMochi: true,
          textJp: 'すみません、いま （　　）ですか。',
          romaji: 'sumimasen, ima (    ) desu ka.',
        ),
        DialogTurn(
          speaker: 'リナ',
          textJp: 'ごご 三時 です。',
          romaji: 'gogo sanji desu.',
          contextHint: BilingualText(
            id: 'Jam 3 sore.',
            en: 'It is 3:00 PM.',
          ),
        ),
      ],
      options: [
        LessonChoiceOption.jp(text: 'なんじ', romaji: 'nanji'),
        LessonChoiceOption.jp(text: 'いくら', romaji: 'ikura'),
        LessonChoiceOption.jp(text: 'おはよう', romaji: 'ohayou'),
        LessonChoiceOption.jp(text: 'さようなら', romaji: 'sayounara'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Karena jawabannya waktu (ごご 三時), pertanyaannya adalah なんじ.',
        en: 'Because the reply gives a time (ごご 三時), the question is なんじ.',
      ),
      needsReview: true,
    ),
    LessonExercise(
      id: 'u1_num_s3_q8',
      unitId: 1,
      lessonId: 'numbers',
      starTier: 3,
      type: LessonExerciseType.orthography,
      jlptType: ExamQuestionType.orthography,
      skill: LessonSkill.kanji,
      promptText: BilingualText(
        id: 'Penulisan untuk "Jam 10:30"',
        en: 'Writing for "10:30"',
      ),
      options: [
        LessonChoiceOption.jp(text: '十時半'),
        LessonChoiceOption.jp(text: '十時'),
        LessonChoiceOption.jp(text: '一時半'),
        LessonChoiceOption.jp(text: '九時半'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: '十 (10) + 時 (jam) + 半 (:30) = 十時半.',
        en: '十 (10) + 時 (o\'clock) + 半 (:30) = 十時半.',
      ),
      needsReview: true,
    ),
    LessonExercise(
      id: 'u1_num_s3_q9',
      unitId: 1,
      lessonId: 'numbers',
      starTier: 3,
      type: LessonExerciseType.miniReading,
      jlptType: ExamQuestionType.shortReading,
      skill: LessonSkill.reading,
      readingPassage: MiniReadingPassage(
        bodyJp: 'にほんご の クラス は ごぜん 九時 から 十時半 まで です。',
        bodyRomaji:
            'nihongo no kurasu wa gozen kuji kara juuji han made desu.',
      ),
      promptText: BilingualText(
        id: 'Jam berapa kelas bahasa Jepang selesai?',
        en: 'What time does the Japanese class end?',
      ),
      options: [
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Jam 10:30 pagi', en: '10:30 AM'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Jam 9:00 pagi', en: '9:00 AM'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Jam 10:00 malam', en: '10:00 PM'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Jam 9:30 pagi', en: '9:30 AM'),
        ),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: '十時半 まで berarti "sampai jam 10:30".',
        en: '十時半 まで means "until 10:30".',
      ),
      needsReview: true,
    ),
    LessonExercise(
      id: 'u1_num_s3_q10',
      unitId: 1,
      lessonId: 'numbers',
      starTier: 3,
      type: LessonExerciseType.infoReading,
      jlptType: ExamQuestionType.infoRetrieval,
      skill: LessonSkill.reading,
      infoTable: ExamInfoTable(
        headingJp: 'としょかん の じかん',
        rows: [
          ExamInfoRow(labelJp: 'あさ（ひらく）', valueJp: 'ごぜん 9:00'),
          ExamInfoRow(labelJp: 'ゆうがた（しまる）', valueJp: 'ごご 5:30'),
        ],
      ),
      promptText: BilingualText(
        id: 'Jam berapa perpustakaan tutup (しまる)?',
        en: 'What time does the library close (しまる)?',
      ),
      options: [
        LessonChoiceOption.meaning(
          text: BilingualText(id: '5:30 sore', en: '5:30 PM'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: '9:00 pagi', en: '9:00 AM'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: '5:00 sore', en: '5:00 PM'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: '9:30 pagi', en: '9:30 AM'),
        ),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Baris しまる (tutup) menunjukkan ごご 5:30.',
        en: 'The しまる (close) row states ごご 5:30.',
      ),
      needsReview: true,
    ),
  ],
);
