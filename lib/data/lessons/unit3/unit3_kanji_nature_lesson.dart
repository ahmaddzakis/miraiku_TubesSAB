import '../../simulation/simulation_models.dart';
import '../lesson_models.dart';

/// Unit 3 Lesson 2: Nature & Elements (`kanji_nature`, `u3_nature_stars`).
///
/// Pure JLPT N5 Kanji for elements, days of the week, nature, weather, and
/// everyday transit. All original, `needsReview: true`.
const LessonDefinition unit3KanjiNatureLesson = LessonDefinition(
  unitId: 3,
  lessonId: 'kanji_nature',
  progressKey: 'u3_nature_stars',
  title: BilingualText(
    id: 'Alam & Elemen',
    en: 'Nature & Elements',
  ),
  starSessions: [
    _kanjiNatureStar1,
    _kanjiNatureStar2,
    _kanjiNatureStar3,
  ],
);

// =============================================================================
// STAR 1: Five Elements & Weekdays (火, 水, 木, 金, 土)
// =============================================================================
const LessonStarSession _kanjiNatureStar1 = LessonStarSession(
  starTier: 1,
  exercises: [
    LessonExercise(
      id: 'u3_na_s1_intro',
      unitId: 3,
      lessonId: 'kanji_nature',
      starTier: 1,
      type: LessonExerciseType.introCard,
      skill: LessonSkill.kanji,
      introItems: [
        VocabIntroItem(
          kanji: '火',
          kana: 'ひ / か',
          romaji: 'hi / ka',
          meaning: BilingualText(id: 'Api (Selasa: 火曜日)', en: 'Fire (Tuesday: 火曜日)'),
        ),
        VocabIntroItem(
          kanji: '水',
          kana: 'みず / すい',
          romaji: 'mizu / sui',
          meaning: BilingualText(id: 'Air (Rabu: 水曜日)', en: 'Water (Wednesday: 水曜日)'),
          exampleJp: 'つめたい 水 を のみます。',
          exampleRomaji: 'tsumetai mizu o nomimasu.',
          exampleMeaning: BilingualText(
            id: 'Minum air dingin.',
            en: 'Drink cold water.',
          ),
        ),
        VocabIntroItem(
          kanji: '木',
          kana: 'き / もく',
          romaji: 'ki / moku',
          meaning: BilingualText(id: 'Pohon / Kayu (Kamis: 木曜日)', en: 'Tree / Wood (Thursday: 木曜日)'),
        ),
        VocabIntroItem(
          kanji: '金',
          kana: 'かね / きん',
          romaji: 'kane / kin',
          meaning: BilingualText(id: 'Uang / Emas (Jumat: 金曜日)', en: 'Money / Gold (Friday: 金曜日)'),
        ),
        VocabIntroItem(
          kanji: '土',
          kana: 'つち / ど',
          romaji: 'tsuchi / do',
          meaning: BilingualText(id: 'Tanah (Sabtu: 土曜日)', en: 'Earth / Soil (Saturday: 土曜日)'),
        ),
      ],
      needsReview: true,
    ),
    LessonExercise(
      id: 'u3_na_s1_tip',
      unitId: 3,
      lessonId: 'kanji_nature',
      starTier: 1,
      type: LessonExerciseType.grammarTip,
      skill: LessonSkill.kanji,
      grammarTip: GrammarTipContent(
        title: BilingualText(
          id: 'Elemen Alam sebagai Nama Hari',
          en: 'Nature Elements as Days of the Week',
        ),
        summary: BilingualText(
          id: 'Lima kanji elemen membentuk hari Selasa–Sabtu: 火(Selasa), 水(Rabu), 木(Kamis), 金(Jumat), 土(Sabtu) + ようび.',
          en: 'These five kanji form Tuesday–Saturday: 火(Tue), 水(Wed), 木(Thu), 金(Fri), 土(Sat) + ようび.',
        ),
        exampleJp: '水ようび に にほんご の クラス が あります。',
        exampleRomaji: 'suiyoubi ni nihongo no kurasu ga arimasu.',
        exampleMeaning: BilingualText(
          id: 'Pada hari Rabu ada kelas bahasa Jepang.',
          en: 'There is a Japanese class on Wednesday.',
        ),
      ),
      needsReview: true,
    ),
    // 1. kanjiReading
    LessonExercise(
      id: 'u3_na_s1_q1',
      unitId: 3,
      lessonId: 'kanji_nature',
      starTier: 1,
      type: LessonExerciseType.kanjiReading,
      jlptType: ExamQuestionType.kanjiReading,
      skill: LessonSkill.kanji,
      promptJp: '水 を いっぱい ください。',
      highlightTargetJp: '水',
      options: [
        LessonChoiceOption.jp(text: 'みず'),
        LessonChoiceOption.jp(text: 'ひ'),
        LessonChoiceOption.jp(text: 'き'),
        LessonChoiceOption.jp(text: 'つち'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Saat berdiri sendiri berarti air, 水 dibaca みず.',
        en: 'Standing alone as "water", 水 is read みず.',
      ),
      needsReview: true,
    ),
    // 2. chooseMeaning
    LessonExercise(
      id: 'u3_na_s1_q2',
      unitId: 3,
      lessonId: 'kanji_nature',
      starTier: 1,
      type: LessonExerciseType.chooseMeaning,
      jlptType: ExamQuestionType.paraphrase,
      skill: LessonSkill.kanji,
      promptJp: '木',
      promptRomaji: 'ki',
      options: [
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Pohon / Kayu', en: 'Tree / Wood'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Api', en: 'Fire'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Tanah', en: 'Soil / Earth'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Emas / Uang', en: 'Gold / Money'),
        ),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Kanji 木 menyerupai bentuk pohon dan berarti pohon/kayu.',
        en: 'Kanji 木 resembles a tree and means tree/wood.',
      ),
      needsReview: true,
    ),
    // 3. orthography
    LessonExercise(
      id: 'u3_na_s1_q3',
      unitId: 3,
      lessonId: 'kanji_nature',
      starTier: 1,
      type: LessonExerciseType.orthography,
      jlptType: ExamQuestionType.orthography,
      skill: LessonSkill.kanji,
      promptJp: 'おかね',
      promptText: BilingualText(id: 'Uang (okane)', en: 'Money (okane)'),
      options: [
        LessonChoiceOption.jp(text: 'お金'),
        LessonChoiceOption.jp(text: 'お水'),
        LessonChoiceOption.jp(text: 'お木'),
        LessonChoiceOption.jp(text: 'お火'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'おかね (uang) ditulis お金 dengan kanji 金.',
        en: 'おかね (money) is written お金 using kanji 金.',
      ),
      needsReview: true,
    ),
    // 4. matchPairs
    LessonExercise(
      id: 'u3_na_s1_q4',
      unitId: 3,
      lessonId: 'kanji_nature',
      starTier: 1,
      type: LessonExerciseType.matchPairs,
      jlptType: ExamQuestionType.kanjiReading,
      skill: LessonSkill.kanji,
      matchPairs: [
        MatchPairItem.kanjiReading(id: 'p1', leftJp: '火', readingKana: 'ひ'),
        MatchPairItem.kanjiReading(id: 'p2', leftJp: '水', readingKana: 'みず'),
        MatchPairItem.kanjiReading(id: 'p3', leftJp: '木', readingKana: 'き'),
        MatchPairItem.kanjiReading(id: 'p4', leftJp: '土', readingKana: 'つち'),
      ],
      explanation: BilingualText(
        id: 'Kenali bacaan kun-yomi dasar keempat elemen alam.',
        en: 'Master the basic kun-yomi readings of these nature elements.',
      ),
      needsReview: true,
    ),
    // 5. kanjiReading (金ようび)
    LessonExercise(
      id: 'u3_na_s1_q5',
      unitId: 3,
      lessonId: 'kanji_nature',
      starTier: 1,
      type: LessonExerciseType.kanjiReading,
      jlptType: ExamQuestionType.kanjiReading,
      skill: LessonSkill.kanji,
      promptJp: '金ようび の よる に パーティー が あります。',
      highlightTargetJp: '金ようび',
      options: [
        LessonChoiceOption.jp(text: 'きんようび'),
        LessonChoiceOption.jp(text: 'かねようび'),
        LessonChoiceOption.jp(text: 'どようび'),
        LessonChoiceOption.jp(text: 'もくようび'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Hari Jumat (金ようび) memakai bacaan on-yomi きん -> きんようび.',
        en: 'Friday (金ようび) uses the on-yomi きん -> きんようび.',
      ),
      needsReview: true,
    ),
    // 6. fillBlank (vocab)
    LessonExercise(
      id: 'u3_na_s1_q6',
      unitId: 3,
      lessonId: 'kanji_nature',
      starTier: 1,
      type: LessonExerciseType.fillBlank,
      jlptType: ExamQuestionType.contextVocab,
      skill: LessonSkill.vocab,
      promptJp: 'こうえん に おおきい（　　）が たくさん あります。',
      promptRomaji: 'kouen ni ookii (  ) ga takusan arimasu.',
      options: [
        LessonChoiceOption.jp(text: '木', romaji: 'ki'),
        LessonChoiceOption.jp(text: '火', romaji: 'hi'),
        LessonChoiceOption.jp(text: 'お金', romaji: 'okane'),
        LessonChoiceOption.jp(text: '円', romaji: 'en'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Di taman (こうえん) banyak terdapat 木 (pohon) yang besar.',
        en: 'In a park (こうえん), there are many big 木 (trees).',
      ),
      needsReview: true,
    ),
    // 7. dialogBlank
    LessonExercise(
      id: 'u3_na_s1_q7',
      unitId: 3,
      lessonId: 'kanji_nature',
      starTier: 1,
      type: LessonExerciseType.dialogBlank,
      jlptType: ExamQuestionType.contextVocab,
      skill: LessonSkill.vocab,
      dialogTurns: [
        DialogTurn(
          speaker: 'Mochi',
          isMochi: true,
          textJp: 'なに を のみます か。',
          romaji: 'nani o nomimasu ka.',
        ),
        DialogTurn(
          speaker: 'Yumi',
          textJp: 'つめたい（　　）を おねがいします。',
          romaji: 'tsumetai (  ) o onegaishimasu.',
        ),
      ],
      options: [
        LessonChoiceOption.jp(text: '水', romaji: 'mizu'),
        LessonChoiceOption.jp(text: '木', romaji: 'ki'),
        LessonChoiceOption.jp(text: '土', romaji: 'tsuchi'),
        LessonChoiceOption.jp(text: '火', romaji: 'hi'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Yang diminum dingin (つめたい ... を のみます) adalah 水 (air).',
        en: 'What you drink cold (つめたい ... を のみます) is 水 (water).',
      ),
      needsReview: true,
    ),
    // 8. kanjiReading (土ようび)
    LessonExercise(
      id: 'u3_na_s1_q8',
      unitId: 3,
      lessonId: 'kanji_nature',
      starTier: 1,
      type: LessonExerciseType.kanjiReading,
      jlptType: ExamQuestionType.kanjiReading,
      skill: LessonSkill.kanji,
      promptJp: '土ようび に デパート へ いきます。',
      highlightTargetJp: '土ようび',
      options: [
        LessonChoiceOption.jp(text: 'どようび'),
        LessonChoiceOption.jp(text: 'つちようび'),
        LessonChoiceOption.jp(text: 'かようび'),
        LessonChoiceOption.jp(text: 'すいようび'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: '土ようび (hari Sabtu) dibaca どようび.',
        en: '土ようび (Saturday) is read どようび.',
      ),
      needsReview: true,
    ),
    // 9. wordBank (★ slot)
    LessonExercise(
      id: 'u3_na_s1_q9',
      unitId: 3,
      lessonId: 'kanji_nature',
      starTier: 1,
      type: LessonExerciseType.wordBank,
      jlptType: ExamQuestionType.sentenceStar,
      skill: LessonSkill.grammar,
      wordBank: WordBankConfig(
        promptMeaning: BilingualText(
          id: 'Saya minum air dingin.',
          en: 'I drink cold water.',
        ),
        suffixJp: '。',
        starSlotIndex: 1,
        correctSequence: [
          WordBankToken(id: 't1', surfaceJp: 'つめたい', romaji: 'tsumetai'),
          WordBankToken(id: 't2', surfaceJp: '水', romaji: 'mizu'),
          WordBankToken(id: 't3', surfaceJp: 'を', romaji: 'o'),
          WordBankToken(id: 't4', surfaceJp: 'のみます', romaji: 'nomimasu'),
        ],
        distractors: [
          WordBankToken(id: 'd1', surfaceJp: 'で', romaji: 'de'),
        ],
      ),
      explanation: BilingualText(
        id: 'Susunan tepat: つめたい 水 を のみます (posisi ★ = 水).',
        en: 'Correct order: つめたい 水 を のみます (★ slot = 水).',
      ),
      needsReview: true,
    ),
    // 10. miniReading
    LessonExercise(
      id: 'u3_na_s1_q10',
      unitId: 3,
      lessonId: 'kanji_nature',
      starTier: 1,
      type: LessonExerciseType.miniReading,
      jlptType: ExamQuestionType.shortReading,
      skill: LessonSkill.reading,
      readingPassage: MiniReadingPassage(
        titleJp: 'クラス の ひ',
        bodyJp: '火ようび と 木ようび に にほんご の クラス が あります。土ようび は やすみ です。',
      ),
      promptText: BilingualText(
        id: 'Hari apa kelas bahasa Jepang libur?',
        en: 'On which day is there no Japanese class?',
      ),
      options: [
        LessonChoiceOption.jp(text: '土ようび'),
        LessonChoiceOption.jp(text: '火ようび'),
        LessonChoiceOption.jp(text: '木ようび'),
        LessonChoiceOption.jp(text: '水ようび'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Di teks tertulis 土ようび は やすみ です (Sabtu libur).',
        en: 'The text says 土ようび は やすみ です (Saturday is a day off).',
      ),
      needsReview: true,
    ),
  ],
);

// =============================================================================
// STAR 2: Landscape & Weather (山, 川, 天, 気, 雨)
// =============================================================================
const LessonStarSession _kanjiNatureStar2 = LessonStarSession(
  starTier: 2,
  exercises: [
    LessonExercise(
      id: 'u3_na_s2_intro',
      unitId: 3,
      lessonId: 'kanji_nature',
      starTier: 2,
      type: LessonExerciseType.introCard,
      skill: LessonSkill.kanji,
      introItems: [
        VocabIntroItem(
          kanji: '山',
          kana: 'やま',
          romaji: 'yama',
          meaning: BilingualText(id: 'Gunung', en: 'Mountain'),
          exampleJp: 'あそこ に たかい 山 が あります。',
          exampleRomaji: 'asoko ni takai yama ga arimasu.',
          exampleMeaning: BilingualText(
            id: 'Di sana ada gunung yang tinggi.',
            en: 'There is a tall mountain over there.',
          ),
        ),
        VocabIntroItem(
          kanji: '川',
          kana: 'かわ',
          romaji: 'kawa',
          meaning: BilingualText(id: 'Sungai', en: 'River'),
        ),
        VocabIntroItem(
          kanji: '天',
          kana: 'てん',
          romaji: 'ten',
          meaning: BilingualText(id: 'Langit / Surga (dalam 天気)', en: 'Heaven / Sky (in 天気)'),
        ),
        VocabIntroItem(
          kanji: '気',
          kana: 'き',
          romaji: 'ki',
          meaning: BilingualText(id: 'Semangat / Udara (dalam 元気・天気)', en: 'Spirit / Air (in 元気・天気)'),
          exampleJp: '今日 は いい 天気 です。',
          exampleRomaji: 'kyou wa ii tenki desu.',
          exampleMeaning: BilingualText(
            id: 'Hari ini cuacanya bagus.',
            en: 'Today is nice weather.',
          ),
        ),
        VocabIntroItem(
          kanji: '雨',
          kana: 'あめ',
          romaji: 'ame',
          meaning: BilingualText(id: 'Hujan', en: 'Rain'),
        ),
      ],
      needsReview: true,
    ),
    LessonExercise(
      id: 'u3_na_s2_tip',
      unitId: 3,
      lessonId: 'kanji_nature',
      starTier: 2,
      type: LessonExerciseType.grammarTip,
      skill: LessonSkill.kanji,
      grammarTip: GrammarTipContent(
        title: BilingualText(
          id: 'Gabungan Kanji Cuaca (天気) & Ungkapan Hujan',
          en: 'Weather Compound (天気) & Rain Expression',
        ),
        summary: BilingualText(
          id: '天 + 気 membentuk 天気 (てんき = cuaca). Untuk mengatakan "turun hujan", bahasa Jepang memakai 雨 が ふります.',
          en: '天 + 気 forms 天気 (てんき = weather). To say "it rains", Japanese uses 雨 が ふります.',
        ),
        exampleJp: 'あした は 雨 が ふります。',
        exampleRomaji: 'ashita wa ame ga furimasu.',
        exampleMeaning: BilingualText(
          id: 'Besok akan turun hujan.',
          en: 'It will rain tomorrow.',
        ),
      ),
      needsReview: true,
    ),
    // 1. kanjiReading (天気)
    LessonExercise(
      id: 'u3_na_s2_q1',
      unitId: 3,
      lessonId: 'kanji_nature',
      starTier: 2,
      type: LessonExerciseType.kanjiReading,
      jlptType: ExamQuestionType.kanjiReading,
      skill: LessonSkill.kanji,
      promptJp: '今日 は いい 天気 です ね。',
      highlightTargetJp: '天気',
      options: [
        LessonChoiceOption.jp(text: 'てんき'),
        LessonChoiceOption.jp(text: 'げんき'),
        LessonChoiceOption.jp(text: 'でんき'),
        LessonChoiceOption.jp(text: 'あめき'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: '天気 dibaca てんき (cuaca); jangan tertukar dengan げんき (sehat).',
        en: '天気 is read てんき (weather); do not confuse it with げんき (healthy).',
      ),
      needsReview: true,
    ),
    // 2. chooseMeaning
    LessonExercise(
      id: 'u3_na_s2_q2',
      unitId: 3,
      lessonId: 'kanji_nature',
      starTier: 2,
      type: LessonExerciseType.chooseMeaning,
      jlptType: ExamQuestionType.paraphrase,
      skill: LessonSkill.kanji,
      promptJp: '川',
      promptRomaji: 'kawa',
      options: [
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Sungai', en: 'River'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Gunung', en: 'Mountain'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Hujan', en: 'Rain'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Pohon', en: 'Tree'),
        ),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Tiga garis mengalir pada 川 melambangkan sungai (かわ).',
        en: 'The three flowing strokes of 川 represent a river (かわ).',
      ),
      needsReview: true,
    ),
    // 3. orthography
    LessonExercise(
      id: 'u3_na_s2_q3',
      unitId: 3,
      lessonId: 'kanji_nature',
      starTier: 2,
      type: LessonExerciseType.orthography,
      jlptType: ExamQuestionType.orthography,
      skill: LessonSkill.kanji,
      promptJp: 'あめ',
      promptText: BilingualText(id: 'Hujan (ame)', en: 'Rain (ame)'),
      options: [
        LessonChoiceOption.jp(text: '雨'),
        LessonChoiceOption.jp(text: '山'),
        LessonChoiceOption.jp(text: '川'),
        LessonChoiceOption.jp(text: '天'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Hujan (あめ) ditulis dengan kanji 雨 (tampak seperti tetesan air).',
        en: 'Rain (あめ) is written with kanji 雨 (resembling raindrops).',
      ),
      needsReview: true,
    ),
    // 4. matchPairs
    LessonExercise(
      id: 'u3_na_s2_q4',
      unitId: 3,
      lessonId: 'kanji_nature',
      starTier: 2,
      type: LessonExerciseType.matchPairs,
      jlptType: ExamQuestionType.kanjiReading,
      skill: LessonSkill.kanji,
      matchPairs: [
        MatchPairItem.kanjiReading(id: 'p1', leftJp: '山', readingKana: 'やま'),
        MatchPairItem.kanjiReading(id: 'p2', leftJp: '川', readingKana: 'かわ'),
        MatchPairItem.kanjiReading(id: 'p3', leftJp: '雨', readingKana: 'あめ'),
        MatchPairItem.kanjiReading(id: 'p4', leftJp: '天気', readingKana: 'てんき'),
      ],
      explanation: BilingualText(
        id: 'Pasangkan setiap kanji alam dengan bacaan hiragananya.',
        en: 'Match each nature kanji with its hiragana reading.',
      ),
      needsReview: true,
    ),
    // 5. fillBlank (grammar が with 雨)
    LessonExercise(
      id: 'u3_na_s2_q5',
      unitId: 3,
      lessonId: 'kanji_nature',
      starTier: 2,
      type: LessonExerciseType.fillBlank,
      jlptType: ExamQuestionType.grammarForm,
      skill: LessonSkill.grammar,
      promptJp: 'そと は 雨（　　）ふっています。',
      promptRomaji: 'soto wa ame (  ) futte imasu.',
      options: [
        LessonChoiceOption.jp(text: 'が', romaji: 'ga'),
        LessonChoiceOption.jp(text: 'を', romaji: 'o'),
        LessonChoiceOption.jp(text: 'へ', romaji: 'e'),
        LessonChoiceOption.jp(text: 'の', romaji: 'no'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Fenomena alam memakai partikel subjek が: 雨 が ふっています.',
        en: 'Natural phenomena take subject particle が: 雨 が ふっています.',
      ),
      needsReview: true,
    ),
    // 6. dialogBlank
    LessonExercise(
      id: 'u3_na_s2_q6',
      unitId: 3,
      lessonId: 'kanji_nature',
      starTier: 2,
      type: LessonExerciseType.dialogBlank,
      jlptType: ExamQuestionType.contextVocab,
      skill: LessonSkill.vocab,
      dialogTurns: [
        DialogTurn(
          speaker: 'Mochi',
          isMochi: true,
          textJp: 'にちようび は どこ へ いきます か。',
          romaji: 'nichiyoubi wa doko e ikimasu ka.',
        ),
        DialogTurn(
          speaker: 'Kaito',
          textJp: 'おおきい（　　）へ のぼりに いきます。',
          romaji: 'ookii (  ) e nobori ni ikimasu.',
        ),
      ],
      options: [
        LessonChoiceOption.jp(text: '山', romaji: 'yama'),
        LessonChoiceOption.jp(text: '雨', romaji: 'ame'),
        LessonChoiceOption.jp(text: '天気', romaji: 'tenki'),
        LessonChoiceOption.jp(text: '気', romaji: 'ki'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'のぼりに いきます (pergi mendaki) cocok dengan 山 (gunung).',
        en: 'のぼりに いきます (go to climb) pairs with 山 (mountain).',
      ),
      needsReview: true,
    ),
    // 7. kanjiReading (山)
    LessonExercise(
      id: 'u3_na_s2_q7',
      unitId: 3,
      lessonId: 'kanji_nature',
      starTier: 2,
      type: LessonExerciseType.kanjiReading,
      jlptType: ExamQuestionType.kanjiReading,
      skill: LessonSkill.kanji,
      promptJp: 'まど から 白い 山 が みえます。',
      highlightTargetJp: '山',
      options: [
        LessonChoiceOption.jp(text: 'やま'),
        LessonChoiceOption.jp(text: 'かわ'),
        LessonChoiceOption.jp(text: 'あめ'),
        LessonChoiceOption.jp(text: 'き'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: '山 dibaca やま (gunung).',
        en: '山 is read やま (mountain).',
      ),
      needsReview: true,
    ),
    // 8. fillBlank (vocab)
    LessonExercise(
      id: 'u3_na_s2_q8',
      unitId: 3,
      lessonId: 'kanji_nature',
      starTier: 2,
      type: LessonExerciseType.fillBlank,
      jlptType: ExamQuestionType.contextVocab,
      skill: LessonSkill.vocab,
      promptJp: 'なつ に きれいな（　　）で およぎます。',
      promptRomaji: 'natsu ni kirei na (  ) de oyogimasu.',
      options: [
        LessonChoiceOption.jp(text: '川', romaji: 'kawa'),
        LessonChoiceOption.jp(text: '山', romaji: 'yama'),
        LessonChoiceOption.jp(text: '雨', romaji: 'ame'),
        LessonChoiceOption.jp(text: '天気', romaji: 'tenki'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'およぎます (berenang) dilakukan di 川 (sungai).',
        en: 'およぎます (swim) takes place in a 川 (river).',
      ),
      needsReview: true,
    ),
    // 9. wordBank (★ slot)
    LessonExercise(
      id: 'u3_na_s2_q9',
      unitId: 3,
      lessonId: 'kanji_nature',
      starTier: 2,
      type: LessonExerciseType.wordBank,
      jlptType: ExamQuestionType.sentenceStar,
      skill: LessonSkill.grammar,
      wordBank: WordBankConfig(
        promptMeaning: BilingualText(
          id: 'Hari ini cuacanya bagus.',
          en: 'Today is nice weather.',
        ),
        suffixJp: '。',
        starSlotIndex: 2,
        correctSequence: [
          WordBankToken(id: 't1', surfaceJp: '今日', romaji: 'kyou'),
          WordBankToken(id: 't2', surfaceJp: 'は', romaji: 'wa'),
          WordBankToken(id: 't3', surfaceJp: 'いい', romaji: 'ii'),
          WordBankToken(id: 't4', surfaceJp: '天気', romaji: 'tenki'),
          WordBankToken(id: 't5', surfaceJp: 'です', romaji: 'desu'),
        ],
        distractors: [
          WordBankToken(id: 'd1', surfaceJp: 'を', romaji: 'o'),
        ],
      ),
      explanation: BilingualText(
        id: 'Susunan tepat: 今日 は いい 天気 です (posisi ★ = いい).',
        en: 'Correct order: 今日 は いい 天気 です (★ slot = いい).',
      ),
      needsReview: true,
    ),
    // 10. miniReading
    LessonExercise(
      id: 'u3_na_s2_q10',
      unitId: 3,
      lessonId: 'kanji_nature',
      starTier: 2,
      type: LessonExerciseType.miniReading,
      jlptType: ExamQuestionType.shortReading,
      skill: LessonSkill.reading,
      readingPassage: MiniReadingPassage(
        titleJp: 'やま と かわ',
        bodyJp: 'きのう は 雨 でした。今日 は いい 天気 です。わたし は ともだち と 川 の ちかく で パン を たべました。',
      ),
      promptText: BilingualText(
        id: 'Bagaimana cuaca kemarin?',
        en: 'How was the weather yesterday?',
      ),
      options: [
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Hujan', en: 'Rainy'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Cerah / bagus', en: 'Sunny / nice'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Bersalju', en: 'Snowy'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Berangin kencang', en: 'Very windy'),
        ),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Kalimat pertama: きのう は 雨 でした (kemarin hujan).',
        en: 'The first sentence states: きのう は 雨 でした (yesterday was rainy).',
      ),
      needsReview: true,
    ),
  ],
);

// =============================================================================
// STAR 3: Everyday Environment & Transit (花, 空, 電, 車, 駅)
// =============================================================================
const LessonStarSession _kanjiNatureStar3 = LessonStarSession(
  starTier: 3,
  exercises: [
    LessonExercise(
      id: 'u3_na_s3_intro',
      unitId: 3,
      lessonId: 'kanji_nature',
      starTier: 3,
      type: LessonExerciseType.introCard,
      skill: LessonSkill.kanji,
      introItems: [
        VocabIntroItem(
          kanji: '花',
          kana: 'はな',
          romaji: 'hana',
          meaning: BilingualText(id: 'Bunga', en: 'Flower'),
          exampleJp: 'こうえん に きれいな 花 が あります。',
          exampleRomaji: 'kouen ni kirei na hana ga arimasu.',
          exampleMeaning: BilingualText(
            id: 'Di taman ada bunga yang indah.',
            en: 'There are pretty flowers in the park.',
          ),
        ),
        VocabIntroItem(
          kanji: '空',
          kana: 'そら',
          romaji: 'sora',
          meaning: BilingualText(id: 'Langit', en: 'Sky'),
        ),
        VocabIntroItem(
          kanji: '電',
          kana: 'でん',
          romaji: 'den',
          meaning: BilingualText(id: 'Listrik (dalam 電車・電気)', en: 'Electricity (in 電車・電気)'),
        ),
        VocabIntroItem(
          kanji: '車',
          kana: 'くるま / しゃ',
          romaji: 'kuruma / sha',
          meaning: BilingualText(id: 'Mobil / Kendaraan', en: 'Car / Vehicle'),
          exampleJp: '毎日 電車 で がっこう へ いきます。',
          exampleRomaji: 'mainichi densha de gakkou e ikimasu.',
          exampleMeaning: BilingualText(
            id: 'Setiap hari pergi ke sekolah naik kereta.',
            en: 'Go to school by train every day.',
          ),
        ),
        VocabIntroItem(
          kanji: '駅',
          kana: 'えき',
          romaji: 'eki',
          meaning: BilingualText(id: 'Stasiun', en: 'Station'),
        ),
      ],
      needsReview: true,
    ),
    LessonExercise(
      id: 'u3_na_s3_tip',
      unitId: 3,
      lessonId: 'kanji_nature',
      starTier: 3,
      type: LessonExerciseType.grammarTip,
      skill: LessonSkill.kanji,
      grammarTip: GrammarTipContent(
        title: BilingualText(
          id: 'Gabungan Kanji 電車 (Kereta) & 電気 (Listrik/Lampu)',
          en: 'Compounds 電車 (Train) & 電気 (Electricity/Light)',
        ),
        summary: BilingualText(
          id: '電 (listrik) + 車 (kendaraan) = 電車 (でんしゃ = kereta listrik). 電 + 気 = 電気 (でんき = listrik/lampu).',
          en: '電 (electricity) + 車 (vehicle) = 電車 (でんしゃ = train). 電 + 気 = 電気 (でんき = electricity/light).',
        ),
        exampleJp: '駅 で 電車 に のります。',
        exampleRomaji: 'eki de densha ni norimasu.',
        exampleMeaning: BilingualText(
          id: 'Naik kereta di stasiun.',
          en: 'Board the train at the station.',
        ),
      ),
      needsReview: true,
    ),
    // 1. kanjiReading (電車)
    LessonExercise(
      id: 'u3_na_s3_q1',
      unitId: 3,
      lessonId: 'kanji_nature',
      starTier: 3,
      type: LessonExerciseType.kanjiReading,
      jlptType: ExamQuestionType.kanjiReading,
      skill: LessonSkill.kanji,
      promptJp: '電車 で 東京 へ いきます。',
      highlightTargetJp: '電車',
      options: [
        LessonChoiceOption.jp(text: 'でんしゃ'),
        LessonChoiceOption.jp(text: 'でんくるま'),
        LessonChoiceOption.jp(text: 'てんしゃ'),
        LessonChoiceOption.jp(text: 'でんき'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: '電車 dibaca でんしゃ (kereta listrik).',
        en: '電車 is read でんしゃ (train).',
      ),
      needsReview: true,
    ),
    // 2. chooseMeaning
    LessonExercise(
      id: 'u3_na_s3_q2',
      unitId: 3,
      lessonId: 'kanji_nature',
      starTier: 3,
      type: LessonExerciseType.chooseMeaning,
      jlptType: ExamQuestionType.paraphrase,
      skill: LessonSkill.kanji,
      promptJp: '駅',
      promptRomaji: 'eki',
      options: [
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Stasiun', en: 'Station'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Langit', en: 'Sky'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Bunga', en: 'Flower'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Mobil', en: 'Car'),
        ),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: '駅 (えき) berarti stasiun kereta.',
        en: '駅 (えき) means train station.',
      ),
      needsReview: true,
    ),
    // 3. orthography
    LessonExercise(
      id: 'u3_na_s3_q3',
      unitId: 3,
      lessonId: 'kanji_nature',
      starTier: 3,
      type: LessonExerciseType.orthography,
      jlptType: ExamQuestionType.orthography,
      skill: LessonSkill.kanji,
      promptJp: 'はな',
      promptText: BilingualText(id: 'Bunga (hana)', en: 'Flower (hana)'),
      options: [
        LessonChoiceOption.jp(text: '花'),
        LessonChoiceOption.jp(text: '空'),
        LessonChoiceOption.jp(text: '木'),
        LessonChoiceOption.jp(text: '雨'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Bunga (はな) ditulis 花 (memiliki radikal rumput 艹 di atas).',
        en: 'Flower (はな) is written 花 (with the grass radical 艹 on top).',
      ),
      needsReview: true,
    ),
    // 4. matchPairs
    LessonExercise(
      id: 'u3_na_s3_q4',
      unitId: 3,
      lessonId: 'kanji_nature',
      starTier: 3,
      type: LessonExerciseType.matchPairs,
      jlptType: ExamQuestionType.kanjiReading,
      skill: LessonSkill.kanji,
      matchPairs: [
        MatchPairItem.kanjiReading(id: 'p1', leftJp: '花', readingKana: 'はな'),
        MatchPairItem.kanjiReading(id: 'p2', leftJp: '空', readingKana: 'そら'),
        MatchPairItem.kanjiReading(id: 'p3', leftJp: '車', readingKana: 'くるま'),
        MatchPairItem.kanjiReading(id: 'p4', leftJp: '駅', readingKana: 'えき'),
      ],
      explanation: BilingualText(
        id: 'Latih bacaan empat kanji N5 yang sangat umum di bacaan.',
        en: 'Practice reading these four common JLPT N5 kanji.',
      ),
      needsReview: true,
    ),
    // 5. kanjiReading (電気)
    LessonExercise(
      id: 'u3_na_s3_q5',
      unitId: 3,
      lessonId: 'kanji_nature',
      starTier: 3,
      type: LessonExerciseType.kanjiReading,
      jlptType: ExamQuestionType.kanjiReading,
      skill: LessonSkill.kanji,
      promptJp: 'へや の 電気 を つけて ください。',
      highlightTargetJp: '電気',
      options: [
        LessonChoiceOption.jp(text: 'でんき'),
        LessonChoiceOption.jp(text: 'てんき'),
        LessonChoiceOption.jp(text: 'でんしゃ'),
        LessonChoiceOption.jp(text: 'げんき'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: '電気 dibaca でんき (lampu / listrik); 天気 dibaca てんき (cuaca).',
        en: '電気 is read でんき (light / electricity); 天気 is てんき (weather).',
      ),
      needsReview: true,
    ),
    // 6. fillBlank (vocab)
    LessonExercise(
      id: 'u3_na_s3_q6',
      unitId: 3,
      lessonId: 'kanji_nature',
      starTier: 3,
      type: LessonExerciseType.fillBlank,
      jlptType: ExamQuestionType.contextVocab,
      skill: LessonSkill.vocab,
      promptJp: '今日 は あおい（　　）が とても きれい です。',
      promptRomaji: 'kyou wa aoi (  ) ga totemo kirei desu.',
      options: [
        LessonChoiceOption.jp(text: '空', romaji: 'sora'),
        LessonChoiceOption.jp(text: '駅', romaji: 'eki'),
        LessonChoiceOption.jp(text: '車', romaji: 'kuruma'),
        LessonChoiceOption.jp(text: '電気', romaji: 'denki'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'あおい (biru) cocok dengan 空 (langit): langit biru yang indah.',
        en: 'あおい (blue) naturally describes 空 (sky): a beautiful blue sky.',
      ),
      needsReview: true,
    ),
    // 7. dialogBlank
    LessonExercise(
      id: 'u3_na_s3_q7',
      unitId: 3,
      lessonId: 'kanji_nature',
      starTier: 3,
      type: LessonExerciseType.dialogBlank,
      jlptType: ExamQuestionType.grammarForm,
      skill: LessonSkill.grammar,
      dialogTurns: [
        DialogTurn(
          speaker: 'Mochi',
          isMochi: true,
          textJp: 'どうやって がっこう へ いきます か。',
          romaji: 'douyatte gakkou e ikimasu ka.',
        ),
        DialogTurn(
          speaker: 'Riku',
          textJp: '電車（　　）いきます。',
          romaji: 'densha (  ) ikimasu.',
        ),
      ],
      options: [
        LessonChoiceOption.jp(text: 'で', romaji: 'de'),
        LessonChoiceOption.jp(text: 'を', romaji: 'o'),
        LessonChoiceOption.jp(text: 'の', romaji: 'no'),
        LessonChoiceOption.jp(text: 'は', romaji: 'wa'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Menyatakan naik transportasi memakai partikel で: 電車 で いきます.',
        en: 'Means of transport takes particle で: 電車 で いきます.',
      ),
      needsReview: true,
    ),
    // 8. orthography
    LessonExercise(
      id: 'u3_na_s3_q8',
      unitId: 3,
      lessonId: 'kanji_nature',
      starTier: 3,
      type: LessonExerciseType.orthography,
      jlptType: ExamQuestionType.orthography,
      skill: LessonSkill.kanji,
      promptJp: 'くるま',
      promptText: BilingualText(id: 'Mobil (kuruma)', en: 'Car (kuruma)'),
      options: [
        LessonChoiceOption.jp(text: '車'),
        LessonChoiceOption.jp(text: '駅'),
        LessonChoiceOption.jp(text: '電'),
        LessonChoiceOption.jp(text: '空'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Mobil (くるま) ditulis dengan kanji 車.',
        en: 'Car (くるま) is written with kanji 車.',
      ),
      needsReview: true,
    ),
    // 9. wordBank (★ slot)
    LessonExercise(
      id: 'u3_na_s3_q9',
      unitId: 3,
      lessonId: 'kanji_nature',
      starTier: 3,
      type: LessonExerciseType.wordBank,
      jlptType: ExamQuestionType.sentenceStar,
      skill: LessonSkill.grammar,
      wordBank: WordBankConfig(
        promptMeaning: BilingualText(
          id: 'Saya berjalan ke stasiun.',
          en: 'I walk to the station.',
        ),
        suffixJp: '。',
        starSlotIndex: 1,
        correctSequence: [
          WordBankToken(id: 't1', surfaceJp: '駅', romaji: 'eki'),
          WordBankToken(id: 't2', surfaceJp: 'まで', romaji: 'made'),
          WordBankToken(id: 't3', surfaceJp: 'あるきます', romaji: 'arukimasu'),
        ],
        distractors: [
          WordBankToken(id: 'd1', surfaceJp: 'を', romaji: 'o'),
        ],
      ),
      explanation: BilingualText(
        id: 'Susunan tepat: 駅 まで あるきます (berjalan sampai stasiun; ★ = まで).',
        en: 'Correct order: 駅 まで あるきます (walk to the station; ★ = まで).',
      ),
      needsReview: true,
    ),
    // 10. miniReading
    LessonExercise(
      id: 'u3_na_s3_q10',
      unitId: 3,
      lessonId: 'kanji_nature',
      starTier: 3,
      type: LessonExerciseType.miniReading,
      jlptType: ExamQuestionType.shortReading,
      skill: LessonSkill.reading,
      readingPassage: MiniReadingPassage(
        titleJp: 'はる の こうえん',
        bodyJp: 'わたし は 駅 から あるいて こうえん へ いきました。空 は あおく て、しろい 花 が たくさん さいて いました。',
      ),
      promptText: BilingualText(
        id: 'Bagaimana cara penulis pergi dari stasiun ke taman?',
        en: 'How did the writer go from the station to the park?',
      ),
      options: [
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Berjalan kaki', en: 'On foot / walked'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Naik kereta', en: 'By train'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Naik mobil', en: 'By car'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Naik bus', en: 'By bus'),
        ),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Teks menulis 駅 から あるいて こうえん へ いきました (berjalan kaki dari stasiun).',
        en: 'The text states 駅 から あるいて こうえん へ いきました (walked from the station).',
      ),
      needsReview: true,
    ),
  ],
);
