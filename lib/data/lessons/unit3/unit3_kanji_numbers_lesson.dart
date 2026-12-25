import '../../simulation/simulation_models.dart';
import '../lesson_models.dart';

/// Unit 3 Lesson 1: Kanji Numbers & Time (`kanji_numbers`, `u3_num_stars`).
///
/// Pure JLPT N5 Kanji for big numbers, money, calendar, and time, introducing
/// `miniReading` and `★` word-bank construction. All original, `needsReview: true`.
const LessonDefinition unit3KanjiNumbersLesson = LessonDefinition(
  unitId: 3,
  lessonId: 'kanji_numbers',
  progressKey: 'u3_num_stars',
  title: BilingualText(
    id: 'Kanji Angka',
    en: 'Kanji Numbers',
  ),
  starSessions: [
    _kanjiNumbersStar1,
    _kanjiNumbersStar2,
    _kanjiNumbersStar3,
  ],
);

// =============================================================================
// STAR 1: Large Numbers & Money (百, 千, 万, 円, 半)
// =============================================================================
const LessonStarSession _kanjiNumbersStar1 = LessonStarSession(
  starTier: 1,
  exercises: [
    LessonExercise(
      id: 'u3_kn_s1_intro',
      unitId: 3,
      lessonId: 'kanji_numbers',
      starTier: 1,
      type: LessonExerciseType.introCard,
      skill: LessonSkill.kanji,
      introItems: [
        VocabIntroItem(
          kanji: '百',
          kana: 'ひゃく',
          romaji: 'hyaku',
          meaning: BilingualText(id: 'Seratus (100)', en: 'Hundred (100)'),
          exampleJp: 'この ペン は 百円 です。',
          exampleRomaji: 'kono pen wa hyakuen desu.',
          exampleMeaning: BilingualText(
            id: 'Pena ini harganya 100 yen.',
            en: 'This pen is 100 yen.',
          ),
        ),
        VocabIntroItem(
          kanji: '千',
          kana: 'せん',
          romaji: 'sen',
          meaning: BilingualText(id: 'Seribu (1.000)', en: 'Thousand (1,000)'),
        ),
        VocabIntroItem(
          kanji: '万',
          kana: 'まん',
          romaji: 'man',
          meaning: BilingualText(id: 'Sepuluh ribu (10.000)', en: 'Ten thousand (10,000)'),
          exampleJp: 'この カメラ は 一万円 です。',
          exampleRomaji: 'kono kamera wa ichiman-en desu.',
          exampleMeaning: BilingualText(
            id: 'Kamera ini harganya 10.000 yen.',
            en: 'This camera is 10,000 yen.',
          ),
        ),
        VocabIntroItem(
          kanji: '円',
          kana: 'えん',
          romaji: 'en',
          meaning: BilingualText(id: 'Yen (mata uang Jepang)', en: 'Yen (Japanese currency)'),
        ),
        VocabIntroItem(
          kanji: '半',
          kana: 'はん',
          romaji: 'han',
          meaning: BilingualText(id: 'Setengah', en: 'Half'),
        ),
      ],
      needsReview: true,
    ),
    LessonExercise(
      id: 'u3_kn_s1_tip',
      unitId: 3,
      lessonId: 'kanji_numbers',
      starTier: 1,
      type: LessonExerciseType.grammarTip,
      skill: LessonSkill.kanji,
      grammarTip: GrammarTipContent(
        title: BilingualText(
          id: 'Bacaan Khusus Angka Ratusan & Ribuan',
          en: 'Special Readings for Hundreds & Thousands',
        ),
        summary: BilingualText(
          id: 'Perhatikan perubahan bunyi N5: 三百 (さんびゃく), 六百 (ろっぴゃく), 八百 (はっぴゃく), dan 三千 (さんぜん).',
          en: 'Watch key N5 sound changes: 三百 (さんびゃく), 六百 (ろっぴゃく), 八百 (はっぴゃく), and 三千 (さんぜん).',
        ),
        exampleJp: 'この 本 は 八百円 です。',
        exampleRomaji: 'kono hon wa happyaku-en desu.',
        exampleMeaning: BilingualText(
          id: 'Buku ini harganya 800 yen.',
          en: 'This book is 800 yen.',
        ),
      ),
      needsReview: true,
    ),
    // 1. kanjiReading
    LessonExercise(
      id: 'u3_kn_s1_q1',
      unitId: 3,
      lessonId: 'kanji_numbers',
      starTier: 1,
      type: LessonExerciseType.kanjiReading,
      jlptType: ExamQuestionType.kanjiReading,
      skill: LessonSkill.kanji,
      promptJp: 'この コーヒー は 三百円 です。',
      highlightTargetJp: '三百円',
      options: [
        LessonChoiceOption.jp(text: 'さんびゃくえん'),
        LessonChoiceOption.jp(text: 'さんひゃくえん'),
        LessonChoiceOption.jp(text: 'さんぴゃくえん'),
        LessonChoiceOption.jp(text: 'さんぜんえん'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: '三百 dibaca さんびゃく, sehingga 三百円 = さんびゃくえん.',
        en: '三百 is read さんびゃく, so 三百円 = さんびゃくえん.',
      ),
      needsReview: true,
    ),
    // 2. chooseMeaning
    LessonExercise(
      id: 'u3_kn_s1_q2',
      unitId: 3,
      lessonId: 'kanji_numbers',
      starTier: 1,
      type: LessonExerciseType.chooseMeaning,
      jlptType: ExamQuestionType.paraphrase,
      skill: LessonSkill.kanji,
      promptJp: '一万円',
      promptRomaji: 'ichiman-en',
      options: [
        LessonChoiceOption.meaning(
          text: BilingualText(id: '10.000 yen', en: '10,000 yen'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: '1.000 yen', en: '1,000 yen'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: '100 yen', en: '100 yen'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: '10 yen', en: '10 yen'),
        ),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: '万 bernilai 10.000, jadi 一万円 = 10.000 yen.',
        en: '万 means 10,000, so 一万円 = 10,000 yen.',
      ),
      needsReview: true,
    ),
    // 3. orthography
    LessonExercise(
      id: 'u3_kn_s1_q3',
      unitId: 3,
      lessonId: 'kanji_numbers',
      starTier: 1,
      type: LessonExerciseType.orthography,
      jlptType: ExamQuestionType.orthography,
      skill: LessonSkill.kanji,
      promptJp: 'せんえん',
      promptText: BilingualText(id: '1.000 yen', en: '1,000 yen'),
      options: [
        LessonChoiceOption.jp(text: '千円'),
        LessonChoiceOption.jp(text: '百円'),
        LessonChoiceOption.jp(text: '十円'),
        LessonChoiceOption.jp(text: '万円'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'せん (1.000) ditulis 千 dan えん ditulis 円 -> 千円.',
        en: 'せん (1,000) is 千 and えん is 円 -> 千円.',
      ),
      needsReview: true,
    ),
    // 4. matchPairs (kanji <-> reading)
    LessonExercise(
      id: 'u3_kn_s1_q4',
      unitId: 3,
      lessonId: 'kanji_numbers',
      starTier: 1,
      type: LessonExerciseType.matchPairs,
      jlptType: ExamQuestionType.kanjiReading,
      skill: LessonSkill.kanji,
      matchPairs: [
        MatchPairItem.kanjiReading(id: 'p1', leftJp: '百', readingKana: 'ひゃく'),
        MatchPairItem.kanjiReading(id: 'p2', leftJp: '千', readingKana: 'せん'),
        MatchPairItem.kanjiReading(id: 'p3', leftJp: '万', readingKana: 'まん'),
        MatchPairItem.kanjiReading(id: 'p4', leftJp: '円', readingKana: 'えん'),
        MatchPairItem.kanjiReading(id: 'p5', leftJp: '半', readingKana: 'はん'),
      ],
      explanation: BilingualText(
        id: 'Lima kanji inti untuk harga dan waktu pada level N5.',
        en: 'Five core N5 kanji for prices and time.',
      ),
      needsReview: true,
    ),
    // 5. kanjiReading (三千)
    LessonExercise(
      id: 'u3_kn_s1_q5',
      unitId: 3,
      lessonId: 'kanji_numbers',
      starTier: 1,
      type: LessonExerciseType.kanjiReading,
      jlptType: ExamQuestionType.kanjiReading,
      skill: LessonSkill.kanji,
      promptJp: 'この シャツ は 三千円 です。',
      highlightTargetJp: '三千',
      options: [
        LessonChoiceOption.jp(text: 'さんぜん'),
        LessonChoiceOption.jp(text: 'さんせん'),
        LessonChoiceOption.jp(text: 'さんびゃく'),
        LessonChoiceOption.jp(text: 'さんまん'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: '三千 mengalami perubahan bunyi menjadi さんぜん.',
        en: '三千 undergoes voicing to become さんぜん.',
      ),
      needsReview: true,
    ),
    // 6. fillBlank (vocab)
    LessonExercise(
      id: 'u3_kn_s1_q6',
      unitId: 3,
      lessonId: 'kanji_numbers',
      starTier: 1,
      type: LessonExerciseType.fillBlank,
      jlptType: ExamQuestionType.contextVocab,
      skill: LessonSkill.vocab,
      promptJp: 'すみません、この ケーキ は（　　）です か。 — 五百円 です。',
      promptRomaji: 'sumimasen, kono keeki wa (  ) desu ka. — gohyaku-en desu.',
      options: [
        LessonChoiceOption.jp(text: 'いくら', romaji: 'ikura'),
        LessonChoiceOption.jp(text: 'なんじ', romaji: 'nanji'),
        LessonChoiceOption.jp(text: 'どこ', romaji: 'doko'),
        LessonChoiceOption.jp(text: 'だれ', romaji: 'dare'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Untuk menanyakan harga (五百円), gunakan いくら (berapa).',
        en: 'To ask the price (五百円), use いくら (how much).',
      ),
      needsReview: true,
    ),
    // 7. dialogBlank
    LessonExercise(
      id: 'u3_kn_s1_q7',
      unitId: 3,
      lessonId: 'kanji_numbers',
      starTier: 1,
      type: LessonExerciseType.dialogBlank,
      jlptType: ExamQuestionType.contextVocab,
      skill: LessonSkill.vocab,
      dialogTurns: [
        DialogTurn(
          speaker: 'Mochi',
          isMochi: true,
          textJp: 'この ノート は いくら です か。',
          romaji: 'kono nooto wa ikura desu ka.',
        ),
        DialogTurn(
          speaker: 'Staff',
          textJp: '二百（　　）です。',
          romaji: 'nihyaku (  ) desu.',
        ),
      ],
      options: [
        LessonChoiceOption.jp(text: '円', romaji: 'en'),
        LessonChoiceOption.jp(text: '半', romaji: 'han'),
        LessonChoiceOption.jp(text: '時', romaji: 'ji'),
        LessonChoiceOption.jp(text: '万', romaji: 'man'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Satuan harga dalam mata uang Jepang adalah 円 (えん).',
        en: 'The Japanese currency unit is 円 (えん).',
      ),
      needsReview: true,
    ),
    // 8. kanjiReading (六百)
    LessonExercise(
      id: 'u3_kn_s1_q8',
      unitId: 3,
      lessonId: 'kanji_numbers',
      starTier: 1,
      type: LessonExerciseType.kanjiReading,
      jlptType: ExamQuestionType.kanjiReading,
      skill: LessonSkill.kanji,
      promptJp: 'カレー は 六百円 です。',
      highlightTargetJp: '六百',
      options: [
        LessonChoiceOption.jp(text: 'ろっぴゃく'),
        LessonChoiceOption.jp(text: 'ろくひゃく'),
        LessonChoiceOption.jp(text: 'ろくびゃく'),
        LessonChoiceOption.jp(text: 'はっぴゃく'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: '六百 dibaca ろっぴゃく (dengan っ kecil dan ぴゃ).',
        en: '六百 is read ろっぴゃく (small っ and ぴゃ).',
      ),
      needsReview: true,
    ),
    // 9. wordBank (★ slot)
    LessonExercise(
      id: 'u3_kn_s1_q9',
      unitId: 3,
      lessonId: 'kanji_numbers',
      starTier: 1,
      type: LessonExerciseType.wordBank,
      jlptType: ExamQuestionType.sentenceStar,
      skill: LessonSkill.grammar,
      wordBank: WordBankConfig(
        promptMeaning: BilingualText(
          id: 'Pena ini harganya 200 yen.',
          en: 'This pen is 200 yen.',
        ),
        suffixJp: '。',
        starSlotIndex: 2,
        correctSequence: [
          WordBankToken(id: 't1', surfaceJp: 'この', romaji: 'kono'),
          WordBankToken(id: 't2', surfaceJp: 'ペン', romaji: 'pen'),
          WordBankToken(id: 't3', surfaceJp: 'は', romaji: 'wa'),
          WordBankToken(id: 't4', surfaceJp: '二百円', romaji: 'nihyaku-en'),
          WordBankToken(id: 't5', surfaceJp: 'です', romaji: 'desu'),
        ],
        distractors: [
          WordBankToken(id: 'd1', surfaceJp: 'を', romaji: 'o'),
        ],
      ),
      explanation: BilingualText(
        id: 'Susunan tepat: この ペン は 二百円 です (posisi ★ = は).',
        en: 'Correct order: この ペン は 二百円 です (★ slot = は).',
      ),
      needsReview: true,
    ),
    // 10. miniReading
    LessonExercise(
      id: 'u3_kn_s1_q10',
      unitId: 3,
      lessonId: 'kanji_numbers',
      starTier: 1,
      type: LessonExerciseType.miniReading,
      jlptType: ExamQuestionType.shortReading,
      skill: LessonSkill.reading,
      readingPassage: MiniReadingPassage(
        titleJp: 'みせ の メモ',
        bodyJp: 'パン は 二百円 です。コーヒー は 三百円 です。あわせて 五百円 です。',
      ),
      promptText: BilingualText(
        id: 'Berapa harga total roti dan kopi?',
        en: 'What is the total price of bread and coffee?',
      ),
      options: [
        LessonChoiceOption.jp(text: '五百円'),
        LessonChoiceOption.jp(text: '二百円'),
        LessonChoiceOption.jp(text: '三百円'),
        LessonChoiceOption.jp(text: '千円'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Di teks tertulis あわせて 五百円 です (totalnya 500 yen).',
        en: 'The note states あわせて 五百円 です (500 yen in total).',
      ),
      needsReview: true,
    ),
  ],
);

// =============================================================================
// STAR 2: Calendar & Clock Kanji (年, 月, 日, 時, 分)
// =============================================================================
const LessonStarSession _kanjiNumbersStar2 = LessonStarSession(
  starTier: 2,
  exercises: [
    LessonExercise(
      id: 'u3_kn_s2_intro',
      unitId: 3,
      lessonId: 'kanji_numbers',
      starTier: 2,
      type: LessonExerciseType.introCard,
      skill: LessonSkill.kanji,
      introItems: [
        VocabIntroItem(
          kanji: '年',
          kana: 'ねん / とし',
          romaji: 'nen / toshi',
          meaning: BilingualText(id: 'Tahun', en: 'Year'),
        ),
        VocabIntroItem(
          kanji: '月',
          kana: 'がつ / つき',
          romaji: 'gatsu / tsuki',
          meaning: BilingualText(id: 'Bulan', en: 'Month / Moon'),
          exampleJp: '四月 に にほん へ いきます。',
          exampleRomaji: 'shigatsu ni nihon e ikimasu.',
          exampleMeaning: BilingualText(
            id: 'Pergi ke Jepang pada bulan April.',
            en: 'Go to Japan in April.',
          ),
        ),
        VocabIntroItem(
          kanji: '日',
          kana: 'にち / ひ',
          romaji: 'nichi / hi',
          meaning: BilingualText(id: 'Hari / Matahari', en: 'Day / Sun'),
        ),
        VocabIntroItem(
          kanji: '時',
          kana: 'じ',
          romaji: 'ji',
          meaning: BilingualText(id: 'Jam / Pukul', en: 'Hour / O\'clock'),
        ),
        VocabIntroItem(
          kanji: '分',
          kana: 'ふん / ぷん',
          romaji: 'fun / pun',
          meaning: BilingualText(id: 'Menit', en: 'Minute'),
          exampleJp: 'いま 七時十五分 です。',
          exampleRomaji: 'ima shichiji juugofun desu.',
          exampleMeaning: BilingualText(
            id: 'Sekarang pukul 7:15.',
            en: 'It is 7:15 now.',
          ),
        ),
      ],
      needsReview: true,
    ),
    LessonExercise(
      id: 'u3_kn_s2_tip',
      unitId: 3,
      lessonId: 'kanji_numbers',
      starTier: 2,
      type: LessonExerciseType.grammarTip,
      skill: LessonSkill.kanji,
      grammarTip: GrammarTipContent(
        title: BilingualText(
          id: 'Bacaan Bulan (〜月) & Menit (〜分)',
          en: 'Readings for Months (〜月) & Minutes (〜分)',
        ),
        summary: BilingualText(
          id: 'Bulan April = 四月 (しがつ), Juli = 七月 (しちがつ), September = 九月 (くがつ). Untuk menit: 五分 (ごふん), 十分 (じゅっぷん).',
          en: 'April = 四月 (しがつ), July = 七月 (しちがつ), September = 九月 (くがつ). For minutes: 五分 (ごふん), 十分 (じゅっぷん).',
        ),
        exampleJp: '九月 の クラス は 九時十分 から です。',
        exampleRomaji: 'kugatsu no kurasu wa kuji juppun kara desu.',
        exampleMeaning: BilingualText(
          id: 'Kelas bulan September mulai pukul 9:10.',
          en: 'September\'s class starts at 9:10.',
        ),
      ),
      needsReview: true,
    ),
    // 1. kanjiReading (四月)
    LessonExercise(
      id: 'u3_kn_s2_q1',
      unitId: 3,
      lessonId: 'kanji_numbers',
      starTier: 2,
      type: LessonExerciseType.kanjiReading,
      jlptType: ExamQuestionType.kanjiReading,
      skill: LessonSkill.kanji,
      promptJp: '四月 に がっこう が はじまります。',
      highlightTargetJp: '四月',
      options: [
        LessonChoiceOption.jp(text: 'しがつ'),
        LessonChoiceOption.jp(text: 'よんがつ'),
        LessonChoiceOption.jp(text: 'よがつ'),
        LessonChoiceOption.jp(text: 'しちがつ'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Bulan April (四月) selalu dibaca しがつ.',
        en: 'April (四月) is always read しがつ.',
      ),
      needsReview: true,
    ),
    // 2. kanjiReading (十分)
    LessonExercise(
      id: 'u3_kn_s2_q2',
      unitId: 3,
      lessonId: 'kanji_numbers',
      starTier: 2,
      type: LessonExerciseType.kanjiReading,
      jlptType: ExamQuestionType.kanjiReading,
      skill: LessonSkill.kanji,
      promptJp: 'えき まで 十分 です。',
      highlightTargetJp: '十分',
      options: [
        LessonChoiceOption.jp(text: 'じゅっぷん'),
        LessonChoiceOption.jp(text: 'じゅうふん'),
        LessonChoiceOption.jp(text: 'じゅうぶん'),
        LessonChoiceOption.jp(text: 'ごふん'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: '十分 (10 menit) dibaca じゅっぷん.',
        en: '十分 (10 minutes) is read じゅっぷん.',
      ),
      needsReview: true,
    ),
    // 3. orthography
    LessonExercise(
      id: 'u3_kn_s2_q3',
      unitId: 3,
      lessonId: 'kanji_numbers',
      starTier: 2,
      type: LessonExerciseType.orthography,
      jlptType: ExamQuestionType.orthography,
      skill: LessonSkill.kanji,
      promptJp: 'くがつ',
      promptText: BilingualText(id: 'September (kugatsu)', en: 'September (kugatsu)'),
      options: [
        LessonChoiceOption.jp(text: '九月'),
        LessonChoiceOption.jp(text: '七月'),
        LessonChoiceOption.jp(text: '九日'),
        LessonChoiceOption.jp(text: '九時'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Bulan September ditulis 九月 (dibaca くがつ).',
        en: 'September is written 九月 (read くがつ).',
      ),
      needsReview: true,
    ),
    // 4. matchPairs
    LessonExercise(
      id: 'u3_kn_s2_q4',
      unitId: 3,
      lessonId: 'kanji_numbers',
      starTier: 2,
      type: LessonExerciseType.matchPairs,
      jlptType: ExamQuestionType.paraphrase,
      skill: LessonSkill.kanji,
      matchPairs: [
        MatchPairItem.wordMeaning(
          id: 'p1',
          leftJp: '年',
          meaning: BilingualText(id: 'Tahun', en: 'Year'),
        ),
        MatchPairItem.wordMeaning(
          id: 'p2',
          leftJp: '月',
          meaning: BilingualText(id: 'Bulan', en: 'Month'),
        ),
        MatchPairItem.wordMeaning(
          id: 'p3',
          leftJp: '日',
          meaning: BilingualText(id: 'Hari', en: 'Day'),
        ),
        MatchPairItem.wordMeaning(
          id: 'p4',
          leftJp: '分',
          meaning: BilingualText(id: 'Menit', en: 'Minute'),
        ),
      ],
      explanation: BilingualText(
        id: 'Kanji 年・月・日・分 adalah dasar membaca tanggal dan jam.',
        en: 'Kanji 年・月・日・分 form the foundation for dates and time.',
      ),
      needsReview: true,
    ),
    // 5. fillBlank (grammar に for specific time)
    LessonExercise(
      id: 'u3_kn_s2_q5',
      unitId: 3,
      lessonId: 'kanji_numbers',
      starTier: 2,
      type: LessonExerciseType.fillBlank,
      jlptType: ExamQuestionType.grammarForm,
      skill: LessonSkill.grammar,
      promptJp: 'あさ 七時（　　）おきます。',
      promptRomaji: 'asa shichiji (  ) okimasu.',
      options: [
        LessonChoiceOption.jp(text: 'に', romaji: 'ni'),
        LessonChoiceOption.jp(text: 'を', romaji: 'o'),
        LessonChoiceOption.jp(text: 'で', romaji: 'de'),
        LessonChoiceOption.jp(text: 'へ', romaji: 'e'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Waktu spesifik (七時 = pukul 7) memakai partikel に.',
        en: 'Specific points in time (七時 = 7 o\'clock) take particle に.',
      ),
      needsReview: true,
    ),
    // 6. dialogBlank
    LessonExercise(
      id: 'u3_kn_s2_q6',
      unitId: 3,
      lessonId: 'kanji_numbers',
      starTier: 2,
      type: LessonExerciseType.dialogBlank,
      jlptType: ExamQuestionType.contextVocab,
      skill: LessonSkill.vocab,
      dialogTurns: [
        DialogTurn(
          speaker: 'Mochi',
          isMochi: true,
          textJp: 'たんじょうび は なんがつ なんにち です か。',
          romaji: 'tanjoubi wa nangatsu nannichi desu ka.',
        ),
        DialogTurn(
          speaker: 'Hana',
          textJp: '五月 五（　　）です。',
          romaji: 'gogatsu itsu(  ) desu.',
        ),
      ],
      options: [
        LessonChoiceOption.jp(text: '日', romaji: 'ka'),
        LessonChoiceOption.jp(text: '時', romaji: 'ji'),
        LessonChoiceOption.jp(text: '円', romaji: 'en'),
        LessonChoiceOption.jp(text: '分', romaji: 'fun'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Tanggal memakai kanji 日 (五月五日 = 5 Mei, dibaca ごがつ いつか).',
        en: 'Dates use kanji 日 (五月五日 = May 5, read ごがつ いつか).',
      ),
      needsReview: true,
    ),
    // 7. kanjiReading (三日)
    LessonExercise(
      id: 'u3_kn_s2_q7',
      unitId: 3,
      lessonId: 'kanji_numbers',
      starTier: 2,
      type: LessonExerciseType.kanjiReading,
      jlptType: ExamQuestionType.kanjiReading,
      skill: LessonSkill.kanji,
      promptJp: 'テスト は 三月 三日 です。',
      highlightTargetJp: '三日',
      options: [
        LessonChoiceOption.jp(text: 'みっか'),
        LessonChoiceOption.jp(text: 'さんにち'),
        LessonChoiceOption.jp(text: 'ふつか'),
        LessonChoiceOption.jp(text: 'よっか'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Tanggal 3 (三日) memiliki bacaan khusus N5: みっか.',
        en: 'The 3rd of the month (三日) has the special N5 reading みっか.',
      ),
      needsReview: true,
    ),
    // 8. chooseMeaning
    LessonExercise(
      id: 'u3_kn_s2_q8',
      unitId: 3,
      lessonId: 'kanji_numbers',
      starTier: 2,
      type: LessonExerciseType.chooseMeaning,
      jlptType: ExamQuestionType.paraphrase,
      skill: LessonSkill.kanji,
      promptJp: '五分',
      promptRomaji: 'gofun',
      options: [
        LessonChoiceOption.meaning(
          text: BilingualText(id: '5 menit', en: '5 minutes'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Pukul 5', en: '5 o\'clock'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: '5 tahun', en: '5 years'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Bulan Mei', en: 'May'),
        ),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: '五 (5) + 分 (menit) = 5 menit (ごふん).',
        en: '五 (5) + 分 (minutes) = 5 minutes (ごふん).',
      ),
      needsReview: true,
    ),
    // 9. wordBank (★ slot)
    LessonExercise(
      id: 'u3_kn_s2_q9',
      unitId: 3,
      lessonId: 'kanji_numbers',
      starTier: 2,
      type: LessonExerciseType.wordBank,
      jlptType: ExamQuestionType.sentenceStar,
      skill: LessonSkill.grammar,
      wordBank: WordBankConfig(
        promptMeaning: BilingualText(
          id: 'Saya bangun pada pukul 6:30.',
          en: 'I wake up at 6:30.',
        ),
        suffixJp: '。',
        starSlotIndex: 1,
        correctSequence: [
          WordBankToken(id: 't1', surfaceJp: '六時半', romaji: 'rokujihan'),
          WordBankToken(id: 't2', surfaceJp: 'に', romaji: 'ni'),
          WordBankToken(id: 't3', surfaceJp: 'おきます', romaji: 'okimasu'),
        ],
        distractors: [
          WordBankToken(id: 'd1', surfaceJp: 'を', romaji: 'o'),
        ],
      ),
      explanation: BilingualText(
        id: 'Susunan tepat: 六時半 に おきます (posisi ★ = に).',
        en: 'Correct order: 六時半 に おきます (★ slot = に).',
      ),
      needsReview: true,
    ),
    // 10. miniReading
    LessonExercise(
      id: 'u3_kn_s2_q10',
      unitId: 3,
      lessonId: 'kanji_numbers',
      starTier: 2,
      type: LessonExerciseType.miniReading,
      jlptType: ExamQuestionType.shortReading,
      skill: LessonSkill.reading,
      readingPassage: MiniReadingPassage(
        titleJp: 'テスト の しらせ',
        bodyJp: 'にほんご の テスト は 七月 十日 です。じかん は 九時 から 十時 まで です。',
      ),
      promptText: BilingualText(
        id: 'Kapan tes bahasa Jepang dilaksanakan?',
        en: 'When is the Japanese test held?',
      ),
      options: [
        LessonChoiceOption.jp(text: '七月 十日'),
        LessonChoiceOption.jp(text: '九月 十日'),
        LessonChoiceOption.jp(text: '七月 九日'),
        LessonChoiceOption.jp(text: '十月 七日'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Kalimat pertama menyebutkan 七月 十日 (10 Juli).',
        en: 'The first sentence states 七月 十日 (July 10).',
      ),
      needsReview: true,
    ),
  ],
);

// =============================================================================
// STAR 3: Schedule & Sequence Kanji (今, 先, 来, 毎, 週)
// =============================================================================
const LessonStarSession _kanjiNumbersStar3 = LessonStarSession(
  starTier: 3,
  exercises: [
    LessonExercise(
      id: 'u3_kn_s3_intro',
      unitId: 3,
      lessonId: 'kanji_numbers',
      starTier: 3,
      type: LessonExerciseType.introCard,
      skill: LessonSkill.kanji,
      introItems: [
        VocabIntroItem(
          kanji: '今',
          kana: 'いま / こん',
          romaji: 'ima / kon',
          meaning: BilingualText(id: 'Sekarang / Ini', en: 'Now / This'),
          exampleJp: '今日 は いいてんき です。',
          exampleRomaji: 'kyou wa ii tenki desu.',
          exampleMeaning: BilingualText(
            id: 'Hari ini cuacanya cerah.',
            en: 'Today is nice weather.',
          ),
        ),
        VocabIntroItem(
          kanji: '先',
          kana: 'せん / さき',
          romaji: 'sen / saki',
          meaning: BilingualText(id: 'Sebelumnya / Depan', en: 'Previous / Ahead'),
          exampleJp: '先週 ホテル へ いきました。',
          exampleRomaji: 'senshuu hoteru e ikimashita.',
          exampleMeaning: BilingualText(
            id: 'Minggu lalu saya pergi ke hotel.',
            en: 'Last week I went to a hotel.',
          ),
        ),
        VocabIntroItem(
          kanji: '来',
          kana: 'らい / く(る)',
          romaji: 'rai / ku(ru)',
          meaning: BilingualText(id: 'Berikutnya / Datang', en: 'Next / Come'),
        ),
        VocabIntroItem(
          kanji: '毎',
          kana: 'まい',
          romaji: 'mai',
          meaning: BilingualText(id: 'Setiap', en: 'Every'),
          exampleJp: '毎日 にほんご を べんきょう します。',
          exampleRomaji: 'mainichi nihongo o benkyou shimasu.',
          exampleMeaning: BilingualText(
            id: 'Setiap hari belajar bahasa Jepang.',
            en: 'Study Japanese every day.',
          ),
        ),
        VocabIntroItem(
          kanji: '週',
          kana: 'しゅう',
          romaji: 'shuu',
          meaning: BilingualText(id: 'Minggu / Pekan', en: 'Week'),
        ),
      ],
      needsReview: true,
    ),
    LessonExercise(
      id: 'u3_kn_s3_tip',
      unitId: 3,
      lessonId: 'kanji_numbers',
      starTier: 3,
      type: LessonExerciseType.grammarTip,
      skill: LessonSkill.kanji,
      grammarTip: GrammarTipContent(
        title: BilingualText(
          id: 'Pola Gabungan 先・今・来・毎',
          en: 'Compound Pattern: 先・今・来・毎',
        ),
        summary: BilingualText(
          id: 'Gabungkan dengan 週 (pekan), 月 (bulan), atau 日 (hari): 先週 (minggu lalu), 今週 (minggu ini), 来週 (minggu depan), 毎日 (setiap hari).',
          en: 'Combine with 週 (week), 月 (month), or 日 (day): 先週 (last week), 今週 (this week), 来週 (next week), 毎日 (every day).',
        ),
        exampleJp: '来週 ともだち と あいます。',
        exampleRomaji: 'raishuu tomodachi to aimasu.',
        exampleMeaning: BilingualText(
          id: 'Minggu depan bertemu teman.',
          en: 'Meet a friend next week.',
        ),
      ),
      needsReview: true,
    ),
    // 1. kanjiReading (毎日)
    LessonExercise(
      id: 'u3_kn_s3_q1',
      unitId: 3,
      lessonId: 'kanji_numbers',
      starTier: 3,
      type: LessonExerciseType.kanjiReading,
      jlptType: ExamQuestionType.kanjiReading,
      skill: LessonSkill.kanji,
      promptJp: '毎日 コーヒー を のみます。',
      highlightTargetJp: '毎日',
      options: [
        LessonChoiceOption.jp(text: 'まいにち'),
        LessonChoiceOption.jp(text: 'まいしゅう'),
        LessonChoiceOption.jp(text: 'きょう'),
        LessonChoiceOption.jp(text: 'らいしゅう'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: '毎 (まい) + 日 (にち) = まいにち (setiap hari).',
        en: '毎 (まい) + 日 (にち) = まいにち (every day).',
      ),
      needsReview: true,
    ),
    // 2. chooseMeaning
    LessonExercise(
      id: 'u3_kn_s3_q2',
      unitId: 3,
      lessonId: 'kanji_numbers',
      starTier: 3,
      type: LessonExerciseType.chooseMeaning,
      jlptType: ExamQuestionType.paraphrase,
      skill: LessonSkill.kanji,
      promptJp: '来週',
      promptRomaji: 'raishuu',
      options: [
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Minggu depan', en: 'Next week'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Minggu lalu', en: 'Last week'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Minggu ini', en: 'This week'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Setiap minggu', en: 'Every week'),
        ),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: '来 (berikutnya) + 週 (pekan) = 来週 (minggu depan).',
        en: '来 (next) + 週 (week) = 来週 (next week).',
      ),
      needsReview: true,
    ),
    // 3. orthography
    LessonExercise(
      id: 'u3_kn_s3_q3',
      unitId: 3,
      lessonId: 'kanji_numbers',
      starTier: 3,
      type: LessonExerciseType.orthography,
      jlptType: ExamQuestionType.orthography,
      skill: LessonSkill.kanji,
      promptJp: 'せんしゅう',
      promptText: BilingualText(id: 'Minggu lalu (senshuu)', en: 'Last week (senshuu)'),
      options: [
        LessonChoiceOption.jp(text: '先週'),
        LessonChoiceOption.jp(text: '今週'),
        LessonChoiceOption.jp(text: '来週'),
        LessonChoiceOption.jp(text: '毎週'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'せんしゅう (minggu lalu) ditulis 先週.',
        en: 'せんしゅう (last week) is written 先週.',
      ),
      needsReview: true,
    ),
    // 4. kanjiReading (今年)
    LessonExercise(
      id: 'u3_kn_s3_q4',
      unitId: 3,
      lessonId: 'kanji_numbers',
      starTier: 3,
      type: LessonExerciseType.kanjiReading,
      jlptType: ExamQuestionType.kanjiReading,
      skill: LessonSkill.kanji,
      promptJp: '今年 にほん へ いきたい です。',
      highlightTargetJp: '今年',
      options: [
        LessonChoiceOption.jp(text: 'ことし'),
        LessonChoiceOption.jp(text: 'こんねん'),
        LessonChoiceOption.jp(text: 'らいねん'),
        LessonChoiceOption.jp(text: 'まいとし'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: '今年 (tahun ini) memiliki bacaan khusus N5: ことし.',
        en: '今年 (this year) has the special N5 reading ことし.',
      ),
      needsReview: true,
    ),
    // 5. matchPairs
    LessonExercise(
      id: 'u3_kn_s3_q5',
      unitId: 3,
      lessonId: 'kanji_numbers',
      starTier: 3,
      type: LessonExerciseType.matchPairs,
      jlptType: ExamQuestionType.kanjiReading,
      skill: LessonSkill.kanji,
      matchPairs: [
        MatchPairItem.kanjiReading(id: 'p1', leftJp: '先週', readingKana: 'せんしゅう'),
        MatchPairItem.kanjiReading(id: 'p2', leftJp: '今週', readingKana: 'こんしゅう'),
        MatchPairItem.kanjiReading(id: 'p3', leftJp: '来週', readingKana: 'らいしゅう'),
        MatchPairItem.kanjiReading(id: 'p4', leftJp: '毎週', readingKana: 'まいしゅう'),
      ],
      explanation: BilingualText(
        id: 'Keempat gabungan kanji dengan 週 ini wajib dikuasai di JLPT N5.',
        en: 'All four compounds with 週 are essential for JLPT N5.',
      ),
      needsReview: true,
    ),
    // 6. fillBlank (grammar tense matching 先週)
    LessonExercise(
      id: 'u3_kn_s3_q6',
      unitId: 3,
      lessonId: 'kanji_numbers',
      starTier: 3,
      type: LessonExerciseType.fillBlank,
      jlptType: ExamQuestionType.grammarForm,
      skill: LessonSkill.grammar,
      promptJp: '先週 ともだち と テニス を（　　）。',
      promptRomaji: 'senshuu tomodachi to tenisu o (  ).',
      options: [
        LessonChoiceOption.jp(text: 'しました', romaji: 'shimashita'),
        LessonChoiceOption.jp(text: 'します', romaji: 'shimasu'),
        LessonChoiceOption.jp(text: 'しません', romaji: 'shimasen'),
        LessonChoiceOption.jp(text: 'しましょう', romaji: 'shimashou'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: '先週 (minggu lalu) menunjukkan waktu lampau, sehingga memakai しました.',
        en: '先週 (last week) refers to the past, so use しました.',
      ),
      needsReview: true,
    ),
    // 7. dialogBlank
    LessonExercise(
      id: 'u3_kn_s3_q7',
      unitId: 3,
      lessonId: 'kanji_numbers',
      starTier: 3,
      type: LessonExerciseType.dialogBlank,
      jlptType: ExamQuestionType.contextVocab,
      skill: LessonSkill.vocab,
      dialogTurns: [
        DialogTurn(
          speaker: 'Mochi',
          isMochi: true,
          textJp: 'いつ テスト が あります か。',
          romaji: 'itsu tesuto ga arimasu ka.',
        ),
        DialogTurn(
          speaker: 'Sora',
          textJp: '（　　）の げつようび です。',
          romaji: '(  ) no getsuyoubi desu.',
        ),
      ],
      options: [
        LessonChoiceOption.jp(text: '来週', romaji: 'raishuu'),
        LessonChoiceOption.jp(text: '先週', romaji: 'senshuu'),
        LessonChoiceOption.jp(text: '去年', romaji: 'kyonen'),
        LessonChoiceOption.jp(text: 'きのう', romaji: 'kinou'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'あります (akan ada) merujuk waktu mendatang, jadi 来週 (minggu depan).',
        en: 'あります (will be) points to the future, so 来週 (next week).',
      ),
      needsReview: true,
    ),
    // 8. kanjiReading (今日)
    LessonExercise(
      id: 'u3_kn_s3_q8',
      unitId: 3,
      lessonId: 'kanji_numbers',
      starTier: 3,
      type: LessonExerciseType.kanjiReading,
      jlptType: ExamQuestionType.kanjiReading,
      skill: LessonSkill.kanji,
      promptJp: '今日 は がっこう が やすみ です。',
      highlightTargetJp: '今日',
      options: [
        LessonChoiceOption.jp(text: 'きょう'),
        LessonChoiceOption.jp(text: 'いまひ'),
        LessonChoiceOption.jp(text: 'こんにち'),
        LessonChoiceOption.jp(text: 'あした'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: '今日 (hari ini) dibaca きょう (bacaan khusus N5).',
        en: '今日 (today) is read きょう (essential N5 reading).',
      ),
      needsReview: true,
    ),
    // 9. wordBank (★ slot)
    LessonExercise(
      id: 'u3_kn_s3_q9',
      unitId: 3,
      lessonId: 'kanji_numbers',
      starTier: 3,
      type: LessonExerciseType.wordBank,
      jlptType: ExamQuestionType.sentenceStar,
      skill: LessonSkill.grammar,
      wordBank: WordBankConfig(
        promptMeaning: BilingualText(
          id: 'Saya belajar bahasa Jepang setiap hari.',
          en: 'I study Japanese every day.',
        ),
        suffixJp: '。',
        starSlotIndex: 1,
        correctSequence: [
          WordBankToken(id: 't1', surfaceJp: '毎日', romaji: 'mainichi'),
          WordBankToken(id: 't2', surfaceJp: 'にほんご', romaji: 'nihongo'),
          WordBankToken(id: 't3', surfaceJp: 'を', romaji: 'o'),
          WordBankToken(id: 't4', surfaceJp: 'べんきょうします', romaji: 'benkyoushimasu'),
        ],
        distractors: [
          WordBankToken(id: 'd1', surfaceJp: 'に', romaji: 'ni'),
        ],
      ),
      explanation: BilingualText(
        id: 'Kata 毎日 tidak memakai に: 毎日 にほんご を べんきょうします (★ = にほんご).',
        en: '毎日 takes no に: 毎日 にほんご を べんきょうします (★ = にほんご).',
      ),
      needsReview: true,
    ),
    // 10. miniReading
    LessonExercise(
      id: 'u3_kn_s3_q10',
      unitId: 3,
      lessonId: 'kanji_numbers',
      starTier: 3,
      type: LessonExerciseType.miniReading,
      jlptType: ExamQuestionType.shortReading,
      skill: LessonSkill.reading,
      readingPassage: MiniReadingPassage(
        titleJp: 'けん の よてい',
        bodyJp: '先週 は いそがしかった です。今週 は まいにち にほんご を べんきょう します。来週 は ともだち と パーティー を します。',
      ),
      promptText: BilingualText(
        id: 'Apa rencana Ken minggu depan?',
        en: 'What is Ken\'s plan next week?',
      ),
      options: [
        LessonChoiceOption.meaning(
          text: BilingualText(
            id: 'Mengadakan pesta bersama teman',
            en: 'Have a party with friends',
          ),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(
            id: 'Sibuk bekerja di kantor',
            en: 'Be busy working at the office',
          ),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(
            id: 'Pergi ke hotel sendiri',
            en: 'Go to a hotel alone',
          ),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(
            id: 'Membeli kamera baru',
            en: 'Buy a new camera',
          ),
        ),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Kalimat terakhir: 来週 は ともだち と パーティー を します.',
        en: 'The final sentence says: 来週 は ともだち と パーティー を します.',
      ),
      needsReview: true,
    ),
  ],
);
