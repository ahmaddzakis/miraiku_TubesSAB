import '../../simulation/simulation_models.dart';
import '../lesson_models.dart';

/// Unit 4 Lesson 4: Adjectives (`grammar_adjectives`, `u4_adjectives_stars`).
///
/// Pure JLPT N5 い-adjectives & な-adjectives (present, negative `〜くない` /
/// `〜じゃない`, past `〜かった`, irregular `いい -> よくない/よかった`,
/// noun modification `〜な + 名詞`) + `miniReading` + `infoReading`.
/// All items are 100% original and marked `needsReview: true`.
const LessonDefinition unit4AdjectivesLesson = LessonDefinition(
  unitId: 4,
  lessonId: 'grammar_adjectives',
  progressKey: 'u4_adjectives_stars',
  title: BilingualText(
    id: 'Kata Sifat',
    en: 'Adjectives',
  ),
  starSessions: [
    _adjectivesStar1,
    _adjectivesStar2,
    _adjectivesStar3,
  ],
);

// =============================================================================
// STAR 1: Core い-Adjectives (おいしい, 高い, 安い, 大きい, 小さい) + 〜くない です
// =============================================================================
const LessonStarSession _adjectivesStar1 = LessonStarSession(
  starTier: 1,
  exercises: [
    LessonExercise(
      id: 'u4_adj_s1_intro',
      unitId: 4,
      lessonId: 'grammar_adjectives',
      starTier: 1,
      type: LessonExerciseType.introCard,
      skill: LessonSkill.vocab,
      introItems: [
        VocabIntroItem(
          kana: 'おいしい',
          romaji: 'oishii',
          meaning: BilingualText(id: 'Enak / Lezat', en: 'Delicious'),
          exampleJp: 'この カレー は おいしい です。',
          exampleRomaji: 'kono karee wa oishii desu.',
          exampleMeaning: BilingualText(id: 'Kari ini enak.', en: 'This curry is delicious.'),
        ),
        VocabIntroItem(
          kanji: '高い',
          kana: 'たかい',
          romaji: 'takai',
          meaning: BilingualText(id: 'Mahal / Tinggi', en: 'Expensive / Tall'),
        ),
        VocabIntroItem(
          kanji: '安い',
          kana: 'やすい',
          romaji: 'yasui',
          meaning: BilingualText(id: 'Murah', en: 'Cheap / Inexpensive'),
        ),
        VocabIntroItem(
          kanji: '大きい',
          kana: 'おおきい',
          romaji: 'ookii',
          meaning: BilingualText(id: 'Besar', en: 'Big / Large'),
        ),
        VocabIntroItem(
          kanji: '小さい',
          kana: 'ちいさい',
          romaji: 'chiisai',
          meaning: BilingualText(id: 'Kecil', en: 'Small'),
        ),
      ],
      needsReview: true,
    ),
    LessonExercise(
      id: 'u4_adj_s1_tip',
      unitId: 4,
      lessonId: 'grammar_adjectives',
      starTier: 1,
      type: LessonExerciseType.grammarTip,
      skill: LessonSkill.grammar,
      grammarTip: GrammarTipContent(
        title: BilingualText(
          id: 'Negatif Kata Sifat -い: Ganti い → くない です',
          en: 'い-Adjective Negative: Replace い → くない です',
        ),
        summary: BilingualText(
          id: 'Untuk membentuk negatif kata sifat -い, hilangkan い terakhir lalu tambah くない です: 高い → 高くない です (tidak mahal).',
          en: 'To negate an い-adjective, drop the final い and add くない です: 高い → 高くない です (not expensive).',
        ),
        exampleJp: 'この かばん は あまり 高くない です。',
        exampleRomaji: 'kono kaban wa amari takakunai desu.',
        exampleMeaning: BilingualText(
          id: 'Tas ini tidak terlalu mahal.',
          en: 'This bag is not very expensive.',
        ),
      ),
      needsReview: true,
    ),
    // 1. kanjiReading (安い)
    LessonExercise(
      id: 'u4_adj_s1_q1',
      unitId: 4,
      lessonId: 'grammar_adjectives',
      starTier: 1,
      type: LessonExerciseType.kanjiReading,
      jlptType: ExamQuestionType.kanjiReading,
      skill: LessonSkill.kanji,
      promptJp: 'この みせ の パン は 安い です。',
      highlightTargetJp: '安い',
      options: [
        LessonChoiceOption.jp(text: 'やすい'),
        LessonChoiceOption.jp(text: 'たかい'),
        LessonChoiceOption.jp(text: 'おおきい'),
        LessonChoiceOption.jp(text: 'ちいさい'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: '安い dibaca やすい (murah).',
        en: '安い is read やすい (inexpensive).',
      ),
      needsReview: true,
    ),
    // 2. fillBlank (grammar 〜くない)
    LessonExercise(
      id: 'u4_adj_s1_q2',
      unitId: 4,
      lessonId: 'grammar_adjectives',
      starTier: 1,
      type: LessonExerciseType.fillBlank,
      jlptType: ExamQuestionType.grammarForm,
      skill: LessonSkill.grammar,
      promptJp: 'わたし の へや は あまり（　　）です。',
      promptRomaji: 'watashi no heya wa amari (  ) desu.',
      options: [
        LessonChoiceOption.jp(text: '大きくない', romaji: 'ookikunai'),
        LessonChoiceOption.jp(text: '大きい', romaji: 'ookii'),
        LessonChoiceOption.jp(text: '大きいじゃない', romaji: 'ookii ja nai'),
        LessonChoiceOption.jp(text: '大きく', romaji: 'ookiku'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'あまり berpasangan dengan bentuk negatif kata sifat -い: 大きい → 大きくない です.',
        en: 'あまり pairs with the い-adjective negative: 大きい → 大きくない です.',
      ),
      needsReview: true,
    ),
    // 3. chooseMeaning
    LessonExercise(
      id: 'u4_adj_s1_q3',
      unitId: 4,
      lessonId: 'grammar_adjectives',
      starTier: 1,
      type: LessonExerciseType.chooseMeaning,
      jlptType: ExamQuestionType.paraphrase,
      skill: LessonSkill.vocab,
      promptJp: '高くない です',
      promptRomaji: 'takakunai desu',
      options: [
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Tidak mahal / Tidak tinggi', en: 'Not expensive / Not tall'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Sangat mahal', en: 'Very expensive'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Tidak enak', en: 'Not delicious'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Tidak kecil', en: 'Not small'),
        ),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: '高い (mahal/tinggi) dalam bentuk negatif menjadi 高くない です.',
        en: '高い (expensive/tall) becomes 高くない です in the negative.',
      ),
      needsReview: true,
    ),
    // 4. matchPairs
    LessonExercise(
      id: 'u4_adj_s1_q4',
      unitId: 4,
      lessonId: 'grammar_adjectives',
      starTier: 1,
      type: LessonExerciseType.matchPairs,
      jlptType: ExamQuestionType.paraphrase,
      skill: LessonSkill.vocab,
      matchPairs: [
        MatchPairItem.wordMeaning(
          id: 'p1',
          leftJp: '高い',
          leftRomaji: 'takai',
          meaning: BilingualText(id: 'Mahal / Tinggi', en: 'Expensive / Tall'),
        ),
        MatchPairItem.wordMeaning(
          id: 'p2',
          leftJp: '安い',
          leftRomaji: 'yasui',
          meaning: BilingualText(id: 'Murah', en: 'Cheap'),
        ),
        MatchPairItem.wordMeaning(
          id: 'p3',
          leftJp: '大きい',
          leftRomaji: 'ookii',
          meaning: BilingualText(id: 'Besar', en: 'Big'),
        ),
        MatchPairItem.wordMeaning(
          id: 'p4',
          leftJp: '小さい',
          leftRomaji: 'chiisai',
          meaning: BilingualText(id: 'Kecil', en: 'Small'),
        ),
      ],
      explanation: BilingualText(
        id: 'Pasangan antonim 高い/安い dan 大きい/小さい sering diuji di JLPT N5.',
        en: 'The antonym pairs 高い/安い and 大きい/小さい are classic JLPT N5 items.',
      ),
      needsReview: true,
    ),
    // 5. orthography
    LessonExercise(
      id: 'u4_adj_s1_q5',
      unitId: 4,
      lessonId: 'grammar_adjectives',
      starTier: 1,
      type: LessonExerciseType.orthography,
      jlptType: ExamQuestionType.orthography,
      skill: LessonSkill.kanji,
      promptJp: 'ちいさい',
      promptText: BilingualText(id: 'Kecil (chiisai)', en: 'Small (chiisai)'),
      options: [
        LessonChoiceOption.jp(text: '小さい'),
        LessonChoiceOption.jp(text: '大きい'),
        LessonChoiceOption.jp(text: '安い'),
        LessonChoiceOption.jp(text: '高い'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'ちいさい (kecil) ditulis 小さい.',
        en: 'ちいさい (small) is written 小さい.',
      ),
      needsReview: true,
    ),
    // 6. dialogBlank
    LessonExercise(
      id: 'u4_adj_s1_q6',
      unitId: 4,
      lessonId: 'grammar_adjectives',
      starTier: 1,
      type: LessonExerciseType.dialogBlank,
      jlptType: ExamQuestionType.contextVocab,
      skill: LessonSkill.vocab,
      dialogTurns: [
        DialogTurn(
          speaker: 'Mochi',
          isMochi: true,
          textJp: 'この レストラン の カレー は どう です か。',
          romaji: 'kono resutoran no karee wa dou desu ka.',
        ),
        DialogTurn(
          speaker: 'Ren',
          textJp: '安くて、とても（　　）です よ。',
          romaji: 'yasukute, totemo (  ) desu yo.',
        ),
      ],
      options: [
        LessonChoiceOption.jp(text: 'おいしい', romaji: 'oishii'),
        LessonChoiceOption.jp(text: '小さい', romaji: 'chiisai'),
        LessonChoiceOption.jp(text: '高い', romaji: 'takai'),
        LessonChoiceOption.jp(text: '大きくない', romaji: 'ookikunai'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Memuji makanan yang murah dan enak menggunakan おいしい (lezat).',
        en: 'Praising inexpensive food pairs 安くて with おいしい (delicious).',
      ),
      needsReview: true,
    ),
    // 7. fillBlank (vocab)
    LessonExercise(
      id: 'u4_adj_s1_q7',
      unitId: 4,
      lessonId: 'grammar_adjectives',
      starTier: 1,
      type: LessonExerciseType.fillBlank,
      jlptType: ExamQuestionType.contextVocab,
      skill: LessonSkill.vocab,
      promptJp: 'ふじさん は にほん で いちばん（　　）山 です。',
      promptRomaji: 'fujisan wa nihon de ichiban (  ) yama desu.',
      options: [
        LessonChoiceOption.jp(text: '高い', romaji: 'takai'),
        LessonChoiceOption.jp(text: '安い', romaji: 'yasui'),
        LessonChoiceOption.jp(text: 'おいしい', romaji: 'oishii'),
        LessonChoiceOption.jp(text: '小さい', romaji: 'chiisai'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Gunung Fuji adalah gunung paling tinggi (高い 山) di Jepang.',
        en: 'Mt. Fuji is the tallest mountain (高い 山) in Japan.',
      ),
      needsReview: true,
    ),
    // 8. wordBank (★ slot)
    LessonExercise(
      id: 'u4_adj_s1_q8',
      unitId: 4,
      lessonId: 'grammar_adjectives',
      starTier: 1,
      type: LessonExerciseType.wordBank,
      jlptType: ExamQuestionType.sentenceStar,
      skill: LessonSkill.grammar,
      wordBank: WordBankConfig(
        promptMeaning: BilingualText(
          id: 'Kamera ini tidak mahal.',
          en: 'This camera is not expensive.',
        ),
        suffixJp: '。',
        starSlotIndex: 2,
        correctSequence: [
          WordBankToken(id: 't1', surfaceJp: 'この カメラ', romaji: 'kono kamera'),
          WordBankToken(id: 't2', surfaceJp: 'は', romaji: 'wa'),
          WordBankToken(id: 't3', surfaceJp: '高くない', romaji: 'takakunai'),
          WordBankToken(id: 't4', surfaceJp: 'です', romaji: 'desu'),
        ],
        distractors: [
          WordBankToken(id: 'd1', surfaceJp: '高い', romaji: 'takai'),
        ],
      ),
      explanation: BilingualText(
        id: 'Susunan tepat: この カメラ は 高くない です (★ = 高くない).',
        en: 'Correct order: この カメラ は 高くない です (★ = 高くない).',
      ),
      needsReview: true,
    ),
    // 9. miniReading
    LessonExercise(
      id: 'u4_adj_s1_q9',
      unitId: 4,
      lessonId: 'grammar_adjectives',
      starTier: 1,
      type: LessonExerciseType.miniReading,
      jlptType: ExamQuestionType.shortReading,
      skill: LessonSkill.reading,
      readingPassage: MiniReadingPassage(
        titleJp: 'えき の ちかく の パンや',
        bodyJp: '駅 の ちかく に 小さい パンや が あります。みせ は 大きくない です が、パン は 安くて おいしい です。',
      ),
      promptText: BilingualText(
        id: 'Bagaimana roti di toko dekat stasiun itu?',
        en: 'How is the bread at the shop near the station?',
      ),
      options: [
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Murah dan enak', en: 'Cheap and delicious'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Mahal tapi enak', en: 'Expensive but delicious'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Besar dan mahal', en: 'Big and expensive'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Murah tapi tidak enak', en: 'Cheap but not delicious'),
        ),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Teks menyebut パン は 安くて おいしい です (rotinya murah dan enak).',
        en: 'The text says パン は 安くて おいしい です (the bread is cheap and delicious).',
      ),
      needsReview: true,
    ),
    // 10. infoReading
    LessonExercise(
      id: 'u4_adj_s1_q10',
      unitId: 4,
      lessonId: 'grammar_adjectives',
      starTier: 1,
      type: LessonExerciseType.infoReading,
      jlptType: ExamQuestionType.infoRetrieval,
      skill: LessonSkill.reading,
      infoTable: ExamInfoTable(
        headingJp: 'かばん の ねだん',
        rows: [
          ExamInfoRow(labelJp: '大きい かばん', valueJp: '4,500円'),
          ExamInfoRow(labelJp: '小さい かばん', valueJp: '2,800円'),
        ],
      ),
      promptText: BilingualText(
        id: 'Berapa harga tas kecil?',
        en: 'How much is the small bag?',
      ),
      options: [
        LessonChoiceOption.jp(text: '2,800円'),
        LessonChoiceOption.jp(text: '4,500円'),
        LessonChoiceOption.jp(text: '7,300円'),
        LessonChoiceOption.jp(text: '1,700円'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Pada baris 小さい かばん, harganya 2,800円.',
        en: 'On the 小さい かばん row, the price is 2,800円.',
      ),
      needsReview: true,
    ),
  ],
);

// =============================================================================
// STAR 2: More い-Adjectives (新しい, 古い, いい, 忙しい, 楽しい) + Past 〜かった
// =============================================================================
const LessonStarSession _adjectivesStar2 = LessonStarSession(
  starTier: 2,
  exercises: [
    LessonExercise(
      id: 'u4_adj_s2_intro',
      unitId: 4,
      lessonId: 'grammar_adjectives',
      starTier: 2,
      type: LessonExerciseType.introCard,
      skill: LessonSkill.vocab,
      introItems: [
        VocabIntroItem(
          kanji: '新しい',
          kana: 'あたらしい',
          romaji: 'atarashii',
          meaning: BilingualText(id: 'Baru', en: 'New'),
        ),
        VocabIntroItem(
          kanji: '古い',
          kana: 'ふるい',
          romaji: 'furui',
          meaning: BilingualText(id: 'Lama / Tua (benda)', en: 'Old (objects)'),
        ),
        VocabIntroItem(
          kana: 'いい',
          romaji: 'ii',
          meaning: BilingualText(id: 'Bagus / Baik (neg: よくない, lampau: よかった)', en: 'Good (neg: よくない, past: よかった)'),
        ),
        VocabIntroItem(
          kanji: '忙しい',
          kana: 'いそがしい',
          romaji: 'isogashii',
          meaning: BilingualText(id: 'Sibuk', en: 'Busy'),
        ),
        VocabIntroItem(
          kanji: '楽しい',
          kana: 'たのしい',
          romaji: 'tanoshii',
          meaning: BilingualText(id: 'Menyenangkan / Seru', en: 'Fun / Enjoyable'),
          exampleJp: 'きのう の パーティー は 楽しかった です。',
          exampleRomaji: 'kinou no paatii wa tanoshikatta desu.',
          exampleMeaning: BilingualText(
            id: 'Pesta kemarin sangat menyenangkan.',
            en: 'Yesterday\'s party was fun.',
          ),
        ),
      ],
      needsReview: true,
    ),
    LessonExercise(
      id: 'u4_adj_s2_tip',
      unitId: 4,
      lessonId: 'grammar_adjectives',
      starTier: 2,
      type: LessonExerciseType.grammarTip,
      skill: LessonSkill.grammar,
      grammarTip: GrammarTipContent(
        title: BilingualText(
          id: 'Lampau 〜かった です & Bentuk Khusus いい',
          en: 'Past 〜かった です & Irregular いい',
        ),
        summary: BilingualText(
          id: 'Ganti い → かった です untuk masa lalu (楽しかった です). Kata いい berubah dari akar よい: よくない です (tidak bagus), よかった です (bagus [lampau]).',
          en: 'Replace い → かった です for past tense (楽しかった です). いい conjugates from よい: よくない です (not good), よかった です (was good).',
        ),
        exampleJp: 'きのう は 天気 が よかった です。',
        exampleRomaji: 'kinou wa tenki ga yokatta desu.',
        exampleMeaning: BilingualText(
          id: 'Kemarin cuacanya bagus.',
          en: 'The weather was good yesterday.',
        ),
      ),
      needsReview: true,
    ),
    // 1. kanjiReading (新しい)
    LessonExercise(
      id: 'u4_adj_s2_q1',
      unitId: 4,
      lessonId: 'grammar_adjectives',
      starTier: 2,
      type: LessonExerciseType.kanjiReading,
      jlptType: ExamQuestionType.kanjiReading,
      skill: LessonSkill.kanji,
      promptJp: '新しい シャツ を 買いました。',
      highlightTargetJp: '新しい',
      options: [
        LessonChoiceOption.jp(text: 'あたらしい'),
        LessonChoiceOption.jp(text: 'ふるい'),
        LessonChoiceOption.jp(text: 'たのしい'),
        LessonChoiceOption.jp(text: 'いそがしい'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: '新しい dibaca あたらしい (baru).',
        en: '新しい is read あたらしい (new).',
      ),
      needsReview: true,
    ),
    // 2. fillBlank (grammar irregular いい -> よかった)
    LessonExercise(
      id: 'u4_adj_s2_q2',
      unitId: 4,
      lessonId: 'grammar_adjectives',
      starTier: 2,
      type: LessonExerciseType.fillBlank,
      jlptType: ExamQuestionType.grammarForm,
      skill: LessonSkill.grammar,
      promptJp: 'きのう は 天気 が とても（　　）です。',
      promptRomaji: 'kinou wa tenki ga totemo (  ) desu.',
      options: [
        LessonChoiceOption.jp(text: 'よかった', romaji: 'yokatta'),
        LessonChoiceOption.jp(text: 'いかった', romaji: 'ikatta'),
        LessonChoiceOption.jp(text: 'いいでした', romaji: 'ii deshita'),
        LessonChoiceOption.jp(text: 'いいかった', romaji: 'iikatta'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Bentuk lampau いい adalah tidak beraturan: よかった です (bukan いかった).',
        en: 'The past tense of いい is irregular: よかった です (never いかった).',
      ),
      needsReview: true,
    ),
    // 3. fillBlank (grammar past かった)
    LessonExercise(
      id: 'u4_adj_s2_q3',
      unitId: 4,
      lessonId: 'grammar_adjectives',
      starTier: 2,
      type: LessonExerciseType.fillBlank,
      jlptType: ExamQuestionType.grammarForm,
      skill: LessonSkill.grammar,
      promptJp: '先週 は しごと が とても（　　）です。',
      promptRomaji: 'senshuu wa shigoto ga totemo (  ) desu.',
      options: [
        LessonChoiceOption.jp(text: '忙しかった', romaji: 'isogashikatta'),
        LessonChoiceOption.jp(text: '忙しい', romaji: 'isogashii'),
        LessonChoiceOption.jp(text: '忙しいでした', romaji: 'isogashii deshita'),
        LessonChoiceOption.jp(text: '忙しく', romaji: 'isogashiku'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: '先週 (minggu lalu) memerlukan bentuk lampau -い: 忙しかった です.',
        en: '先週 (last week) requires the past い-adjective form: 忙しかった です.',
      ),
      needsReview: true,
    ),
    // 4. matchPairs
    LessonExercise(
      id: 'u4_adj_s2_q4',
      unitId: 4,
      lessonId: 'grammar_adjectives',
      starTier: 2,
      type: LessonExerciseType.matchPairs,
      jlptType: ExamQuestionType.paraphrase,
      skill: LessonSkill.vocab,
      matchPairs: [
        MatchPairItem.wordMeaning(
          id: 'p1',
          leftJp: '新しい',
          leftRomaji: 'atarashii',
          meaning: BilingualText(id: 'Baru', en: 'New'),
        ),
        MatchPairItem.wordMeaning(
          id: 'p2',
          leftJp: '古い',
          leftRomaji: 'furui',
          meaning: BilingualText(id: 'Lama / Tua', en: 'Old'),
        ),
        MatchPairItem.wordMeaning(
          id: 'p3',
          leftJp: '忙しい',
          leftRomaji: 'isogashii',
          meaning: BilingualText(id: 'Sibuk', en: 'Busy'),
        ),
        MatchPairItem.wordMeaning(
          id: 'p4',
          leftJp: '楽しい',
          leftRomaji: 'tanoshii',
          meaning: BilingualText(id: 'Menyenangkan', en: 'Fun'),
        ),
      ],
      explanation: BilingualText(
        id: 'Hafalkan bentuk kamus dan perubahan 〜かった dari kata sifat ini.',
        en: 'Remember both the dictionary and 〜かった forms of these adjectives.',
      ),
      needsReview: true,
    ),
    // 5. dialogBlank (よくない)
    LessonExercise(
      id: 'u4_adj_s2_q5',
      unitId: 4,
      lessonId: 'grammar_adjectives',
      starTier: 2,
      type: LessonExerciseType.dialogBlank,
      jlptType: ExamQuestionType.grammarForm,
      skill: LessonSkill.grammar,
      dialogTurns: [
        DialogTurn(
          speaker: 'Mochi',
          isMochi: true,
          textJp: '今日 の 天気 は いい です か。',
          romaji: 'kyou no tenki wa ii desu ka.',
        ),
        DialogTurn(
          speaker: 'Sora',
          textJp: 'いいえ、あまり（　　）です。雨 が ふって います。',
          romaji: 'iie, amari (  ) desu. ame ga futte imasu.',
        ),
      ],
      options: [
        LessonChoiceOption.jp(text: 'よくない', romaji: 'yokunai'),
        LessonChoiceOption.jp(text: 'いくない', romaji: 'ikunai'),
        LessonChoiceOption.jp(text: 'いいじゃない', romaji: 'ii ja nai'),
        LessonChoiceOption.jp(text: 'よかった', romaji: 'yokatta'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Bentuk negatif tidak beraturan dari いい adalah よくない です.',
        en: 'The irregular negative of いい is よくない です.',
      ),
      needsReview: true,
    ),
    // 6. orthography
    LessonExercise(
      id: 'u4_adj_s2_q6',
      unitId: 4,
      lessonId: 'grammar_adjectives',
      starTier: 2,
      type: LessonExerciseType.orthography,
      jlptType: ExamQuestionType.orthography,
      skill: LessonSkill.kanji,
      promptJp: 'ふるい',
      promptText: BilingualText(id: 'Lama / Tua (furui)', en: 'Old (furui)'),
      options: [
        LessonChoiceOption.jp(text: '古い'),
        LessonChoiceOption.jp(text: '新しい'),
        LessonChoiceOption.jp(text: '楽しい'),
        LessonChoiceOption.jp(text: '高い'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'ふるい (lama/tua untuk benda) ditulis 古い.',
        en: 'ふるい (old for things) is written 古い.',
      ),
      needsReview: true,
    ),
    // 7. chooseMeaning
    LessonExercise(
      id: 'u4_adj_s2_q7',
      unitId: 4,
      lessonId: 'grammar_adjectives',
      starTier: 2,
      type: LessonExerciseType.chooseMeaning,
      jlptType: ExamQuestionType.paraphrase,
      skill: LessonSkill.grammar,
      promptJp: '楽しかった です',
      promptRomaji: 'tanoshikatta desu',
      options: [
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Tadi menyenangkan (lampau)', en: 'It was fun'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Tidak menyenangkan', en: 'Not fun'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Tadi sibuk', en: 'It was busy'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Sangat baru', en: 'Very new'),
        ),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: '楽しかった です adalah bentuk lampau dari 楽しい (menyenangkan).',
        en: '楽しかった です is the past tense of 楽しい (fun).',
      ),
      needsReview: true,
    ),
    // 8. wordBank (★ slot)
    LessonExercise(
      id: 'u4_adj_s2_q8',
      unitId: 4,
      lessonId: 'grammar_adjectives',
      starTier: 2,
      type: LessonExerciseType.wordBank,
      jlptType: ExamQuestionType.sentenceStar,
      skill: LessonSkill.grammar,
      wordBank: WordBankConfig(
        promptMeaning: BilingualText(
          id: 'Pesta kemarin sangat menyenangkan.',
          en: 'Yesterday\'s party was very fun.',
        ),
        suffixJp: '。',
        starSlotIndex: 2,
        correctSequence: [
          WordBankToken(id: 't1', surfaceJp: 'きのう の', romaji: 'kinou no'),
          WordBankToken(id: 't2', surfaceJp: 'パーティー は', romaji: 'paatii wa'),
          WordBankToken(id: 't3', surfaceJp: 'とても', romaji: 'totemo'),
          WordBankToken(id: 't4', surfaceJp: '楽しかった です', romaji: 'tanoshikatta desu'),
        ],
        distractors: [
          WordBankToken(id: 'd1', surfaceJp: '楽しい です', romaji: 'tanoshii desu'),
        ],
      ),
      explanation: BilingualText(
        id: 'Susunan tepat: きのう の パーティー は とても 楽しかった です (★ = とても).',
        en: 'Correct order: きのう の パーティー は とても 楽しかった です (★ = とても).',
      ),
      needsReview: true,
    ),
    // 9. miniReading
    LessonExercise(
      id: 'u4_adj_s2_q9',
      unitId: 4,
      lessonId: 'grammar_adjectives',
      starTier: 2,
      type: LessonExerciseType.miniReading,
      jlptType: ExamQuestionType.shortReading,
      skill: LessonSkill.reading,
      readingPassage: MiniReadingPassage(
        titleJp: 'きょうと の りょこう',
        bodyJp: '先週、友だち と きょうと へ 行きました。古い おてら を たくさん 見ました。天気 も よくて、とても 楽しかった です。',
      ),
      promptText: BilingualText(
        id: 'Bagaimana cuaca saat perjalanan ke Kyoto?',
        en: 'How was the weather during the Kyoto trip?',
      ),
      options: [
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Bagus / cerah', en: 'Good / nice'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Tidak bagus', en: 'Not good'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Hujan deras', en: 'Heavy rain'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Sangat dingin', en: 'Very cold'),
        ),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Teks menyatakan 天気 も よくて (cuacanya juga bagus).',
        en: 'The text states 天気 も よくて (the weather was also good).',
      ),
      needsReview: true,
    ),
    // 10. infoReading
    LessonExercise(
      id: 'u4_adj_s2_q10',
      unitId: 4,
      lessonId: 'grammar_adjectives',
      starTier: 2,
      type: LessonExerciseType.infoReading,
      jlptType: ExamQuestionType.infoRetrieval,
      skill: LessonSkill.reading,
      infoTable: ExamInfoTable(
        headingJp: 'ホテル の へや',
        rows: [
          ExamInfoRow(labelJp: 'A ルーム（新しい・大きい）', valueJp: '9,000円'),
          ExamInfoRow(labelJp: 'B ルーム（古い・安い）', valueJp: '5,000円'),
        ],
      ),
      promptText: BilingualText(
        id: 'Kamar mana yang lebih baru dan besar?',
        en: 'Which room is newer and larger?',
      ),
      options: [
        LessonChoiceOption.jp(text: 'A ルーム（9,000円）'),
        LessonChoiceOption.jp(text: 'B ルーム（5,000円）'),
        LessonChoiceOption.jp(text: 'A と B の 両方'),
        LessonChoiceOption.jp(text: 'どちら も 古い'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'A ルーム bertuliskan 新しい・大きい (baru dan besar) seharga 9,000円.',
        en: 'A ルーム is described as 新しい・大きい (new and big) for 9,000円.',
      ),
      needsReview: true,
    ),
  ],
);

// =============================================================================
// STAR 3: な-Adjectives (きれい, 静か, 元気, 好き, 便利) + 〜な / 〜じゃない
// =============================================================================
const LessonStarSession _adjectivesStar3 = LessonStarSession(
  starTier: 3,
  exercises: [
    LessonExercise(
      id: 'u4_adj_s3_intro',
      unitId: 4,
      lessonId: 'grammar_adjectives',
      starTier: 3,
      type: LessonExerciseType.introCard,
      skill: LessonSkill.vocab,
      introItems: [
        VocabIntroItem(
          kana: 'きれい',
          romaji: 'kirei',
          meaning: BilingualText(id: 'Indah / Bersih (kata sifat -な!)', en: 'Pretty / Clean (な-adjective!)'),
          exampleJp: 'きれいな 花 が さいて います。',
          exampleRomaji: 'kirei na hana ga saite imasu.',
          exampleMeaning: BilingualText(id: 'Bunga yang indah sedang mekar.', en: 'Pretty flowers are blooming.'),
        ),
        VocabIntroItem(
          kanji: '静か',
          kana: 'しずか',
          romaji: 'shizuka',
          meaning: BilingualText(id: 'Tenang / Sepi', en: 'Quiet'),
        ),
        VocabIntroItem(
          kanji: '元気',
          kana: 'げんき',
          romaji: 'genki',
          meaning: BilingualText(id: 'Sehat / Bersemangat', en: 'Healthy / Energetic'),
        ),
        VocabIntroItem(
          kanji: '好き',
          kana: 'すき',
          romaji: 'suki',
          meaning: BilingualText(id: 'Suka (〜が 好き です)', en: 'Like (〜が 好き です)'),
        ),
        VocabIntroItem(
          kanji: '便利',
          kana: 'べんり',
          romaji: 'benri',
          meaning: BilingualText(id: 'Praktis / Nyaman', en: 'Convenient'),
        ),
      ],
      needsReview: true,
    ),
    LessonExercise(
      id: 'u4_adj_s3_tip',
      unitId: 4,
      lessonId: 'grammar_adjectives',
      starTier: 3,
      type: LessonExerciseType.grammarTip,
      skill: LessonSkill.grammar,
      grammarTip: GrammarTipContent(
        title: BilingualText(
          id: 'Aturan Kata Sifat -な (Termasuk きれい!)',
          en: 'な-Adjective Rules (Including きれい!)',
        ),
        summary: BilingualText(
          id: 'Tambahkan な sebelum kata benda (静かな まち, きれいな へや), dan gunakan じゃない です untuk bentuk negatif (便利じゃない です). Ingat: きれい adalah kata sifat -な!',
          en: 'Add な before a noun (静かな まち, きれいな へや), and use じゃない です for negative (便利じゃない です). Note: きれい is a な-adjective!',
        ),
        exampleJp: 'この まち は 静かで 便利 です。',
        exampleRomaji: 'kono machi wa shizuka de benri desu.',
        exampleMeaning: BilingualText(
          id: 'Kota ini tenang dan praktis.',
          en: 'This town is quiet and convenient.',
        ),
      ),
      needsReview: true,
    ),
    // 1. fillBlank (grammar きれいな + noun — classic JLPT trap!)
    LessonExercise(
      id: 'u4_adj_s3_q1',
      unitId: 4,
      lessonId: 'grammar_adjectives',
      starTier: 3,
      type: LessonExerciseType.fillBlank,
      jlptType: ExamQuestionType.grammarForm,
      skill: LessonSkill.grammar,
      promptJp: 'こうえん で きれい（　　）花 を 見ました。',
      promptRomaji: 'kouen de kirei (  ) hana o mimashita.',
      options: [
        LessonChoiceOption.jp(text: 'な', romaji: 'na'),
        LessonChoiceOption.jp(text: 'の', romaji: 'no'),
        LessonChoiceOption.jp(text: 'に', romaji: 'ni'),
        LessonChoiceOption.jp(text: 'を', romaji: 'o'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'きれい adalah kata sifat -な, sehingga sebelum kata benda 花 wajib memakai な.',
        en: 'きれい is a な-adjective, so before noun 花 it requires な.',
      ),
      needsReview: true,
    ),
    // 2. kanjiReading (元気)
    LessonExercise(
      id: 'u4_adj_s3_q2',
      unitId: 4,
      lessonId: 'grammar_adjectives',
      starTier: 3,
      type: LessonExerciseType.kanjiReading,
      jlptType: ExamQuestionType.kanjiReading,
      skill: LessonSkill.kanji,
      promptJp: 'おばあさん は とても 元気 です。',
      highlightTargetJp: '元気',
      options: [
        LessonChoiceOption.jp(text: 'げんき'),
        LessonChoiceOption.jp(text: 'てんき'),
        LessonChoiceOption.jp(text: 'でんき'),
        LessonChoiceOption.jp(text: 'しずか'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: '元気 dibaca げんき (sehat/bersemangat).',
        en: '元気 is read げんき (healthy/energetic).',
      ),
      needsReview: true,
    ),
    // 3. fillBlank (grammar な-adj negative じゃない)
    LessonExercise(
      id: 'u4_adj_s3_q3',
      unitId: 4,
      lessonId: 'grammar_adjectives',
      starTier: 3,
      type: LessonExerciseType.fillBlank,
      jlptType: ExamQuestionType.grammarForm,
      skill: LessonSkill.grammar,
      promptJp: 'この まち は 駅 から とおい です から、あまり 便利（　　）。',
      promptRomaji: 'kono machi wa eki kara tooi desu kara, amari benri (  ).',
      options: [
        LessonChoiceOption.jp(text: 'じゃない です', romaji: 'ja nai desu'),
        LessonChoiceOption.jp(text: 'くない です', romaji: 'kunai desu'),
        LessonChoiceOption.jp(text: 'な です', romaji: 'na desu'),
        LessonChoiceOption.jp(text: 'かった です', romaji: 'katta desu'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Negatif kata sifat -な (便利) menggunakan じゃない です (atau じゃありません).',
        en: 'Negative of な-adjectives (便利) uses じゃない です (or じゃありません).',
      ),
      needsReview: true,
    ),
    // 4. matchPairs
    LessonExercise(
      id: 'u4_adj_s3_q4',
      unitId: 4,
      lessonId: 'grammar_adjectives',
      starTier: 3,
      type: LessonExerciseType.matchPairs,
      jlptType: ExamQuestionType.paraphrase,
      skill: LessonSkill.vocab,
      matchPairs: [
        MatchPairItem.wordMeaning(
          id: 'p1',
          leftJp: 'きれい',
          leftRomaji: 'kirei',
          meaning: BilingualText(id: 'Indah / Bersih', en: 'Pretty / Clean'),
        ),
        MatchPairItem.wordMeaning(
          id: 'p2',
          leftJp: '静か',
          leftRomaji: 'shizuka',
          meaning: BilingualText(id: 'Tenang / Sepi', en: 'Quiet'),
        ),
        MatchPairItem.wordMeaning(
          id: 'p3',
          leftJp: '好き',
          leftRomaji: 'suki',
          meaning: BilingualText(id: 'Suka', en: 'Like'),
        ),
        MatchPairItem.wordMeaning(
          id: 'p4',
          leftJp: '便利',
          leftRomaji: 'benri',
          meaning: BilingualText(id: 'Praktis', en: 'Convenient'),
        ),
      ],
      explanation: BilingualText(
        id: 'Keempat kata sifat -な ini sangat sering diuji pada tata bahasa JLPT N5.',
        en: 'These four な-adjectives are heavily tested in JLPT N5 grammar.',
      ),
      needsReview: true,
    ),
    // 5. dialogBlank
    LessonExercise(
      id: 'u4_adj_s3_q5',
      unitId: 4,
      lessonId: 'grammar_adjectives',
      starTier: 3,
      type: LessonExerciseType.dialogBlank,
      jlptType: ExamQuestionType.contextVocab,
      skill: LessonSkill.vocab,
      dialogTurns: [
        DialogTurn(
          speaker: 'Mochi',
          isMochi: true,
          textJp: 'としょかん は どんな ところ です か。',
          romaji: 'toshokan wa donna tokoro desu ka.',
        ),
        DialogTurn(
          speaker: 'Aoi',
          textJp: 'とても（　　）ところ です よ。',
          romaji: 'totemo (  ) tokoro desu yo.',
        ),
      ],
      options: [
        LessonChoiceOption.jp(text: '静かな', romaji: 'shizuka na'),
        LessonChoiceOption.jp(text: '静か', romaji: 'shizuka'),
        LessonChoiceOption.jp(text: 'おいしいな', romaji: 'oishii na'),
        LessonChoiceOption.jp(text: '高いな', romaji: 'takai na'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Sebelum kata benda ところ (tempat), kata sifat -な 静か memerlukan な -> 静かな ところ.',
        en: 'Before noun ところ (place), な-adjective 静か requires な -> 静かな ところ.',
      ),
      needsReview: true,
    ),
    // 6. chooseMeaning
    LessonExercise(
      id: 'u4_adj_s3_q6',
      unitId: 4,
      lessonId: 'grammar_adjectives',
      starTier: 3,
      type: LessonExerciseType.chooseMeaning,
      jlptType: ExamQuestionType.paraphrase,
      skill: LessonSkill.vocab,
      promptJp: '便利',
      promptRomaji: 'benri',
      options: [
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Praktis / Nyaman', en: 'Convenient'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Tenang / Sepi', en: 'Quiet'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Sehat', en: 'Healthy'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Mahal', en: 'Expensive'),
        ),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: '便利 (べんり) berarti praktis atau mudah dijangkau.',
        en: '便利 (べんり) means convenient or handy.',
      ),
      needsReview: true,
    ),
    // 7. fillBlank (grammar が with 好き)
    LessonExercise(
      id: 'u4_adj_s3_q7',
      unitId: 4,
      lessonId: 'grammar_adjectives',
      starTier: 3,
      type: LessonExerciseType.fillBlank,
      jlptType: ExamQuestionType.grammarForm,
      skill: LessonSkill.grammar,
      promptJp: 'わたし は にほん の りょうり（　　）好き です。',
      promptRomaji: 'watashi wa nihon no ryouri (  ) suki desu.',
      options: [
        LessonChoiceOption.jp(text: 'が', romaji: 'ga'),
        LessonChoiceOption.jp(text: 'を', romaji: 'o'),
        LessonChoiceOption.jp(text: 'で', romaji: 'de'),
        LessonChoiceOption.jp(text: 'へ', romaji: 'e'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Hal yang disukai bersama 好き です memakai partikel が.',
        en: 'The object of 好き です always takes particle が.',
      ),
      needsReview: true,
    ),
    // 8. wordBank (★ slot)
    LessonExercise(
      id: 'u4_adj_s3_q8',
      unitId: 4,
      lessonId: 'grammar_adjectives',
      starTier: 3,
      type: LessonExerciseType.wordBank,
      jlptType: ExamQuestionType.sentenceStar,
      skill: LessonSkill.grammar,
      wordBank: WordBankConfig(
        promptMeaning: BilingualText(
          id: 'Kota ini adalah tempat yang tenang.',
          en: 'This town is a quiet place.',
        ),
        suffixJp: '。',
        starSlotIndex: 2,
        correctSequence: [
          WordBankToken(id: 't1', surfaceJp: 'この まち は', romaji: 'kono machi wa'),
          WordBankToken(id: 't2', surfaceJp: '静か', romaji: 'shizuka'),
          WordBankToken(id: 't3', surfaceJp: 'な', romaji: 'na'),
          WordBankToken(id: 't4', surfaceJp: 'ところ です', romaji: 'tokoro desu'),
        ],
        distractors: [
          WordBankToken(id: 'd1', surfaceJp: 'の', romaji: 'no'),
        ],
      ),
      explanation: BilingualText(
        id: 'Susunan tepat: この まち は 静か な ところ です (★ = な).',
        en: 'Correct order: この まち は 静か な ところ です (★ = な).',
      ),
      needsReview: true,
    ),
    // 9. miniReading
    LessonExercise(
      id: 'u4_adj_s3_q9',
      unitId: 4,
      lessonId: 'grammar_adjectives',
      starTier: 3,
      type: LessonExerciseType.miniReading,
      jlptType: ExamQuestionType.shortReading,
      skill: LessonSkill.reading,
      readingPassage: MiniReadingPassage(
        titleJp: 'わたし の まち',
        bodyJp: 'わたし の まち は 小さい です が、駅 の ちかく に スーパー も コンビニ も あって、とても 便利 です。よる も 静か です。',
      ),
      promptText: BilingualText(
        id: 'Mengapa kota penulis sangat praktis (便利)?',
        en: 'Why is the writer\'s town very convenient (便利)?',
      ),
      options: [
        LessonChoiceOption.meaning(
          text: BilingualText(
            id: 'Ada supermarket dan minimarket dekat stasiun',
            en: 'There is a supermarket and convenience store near the station',
          ),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(
            id: 'Kotanya sangat besar dan ramai',
            en: 'The town is huge and crowded',
          ),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(
            id: 'Ada banyak hotel mahal di sana',
            en: 'There are many expensive hotels there',
          ),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(
            id: 'Semuanya gratis pada malam hari',
            en: 'Everything is free at night',
          ),
        ),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Teks menjelaskan: 駅 の ちかく に スーパー も コンビニ も あって、とても 便利 です.',
        en: 'The text explains: 駅 の ちかく に スーパー も コンビニ も あって、とても 便利 です.',
      ),
      needsReview: true,
    ),
    // 10. infoReading
    LessonExercise(
      id: 'u4_adj_s3_q10',
      unitId: 4,
      lessonId: 'grammar_adjectives',
      starTier: 3,
      type: LessonExerciseType.infoReading,
      jlptType: ExamQuestionType.infoRetrieval,
      skill: LessonSkill.reading,
      infoTable: ExamInfoTable(
        headingJp: 'アパート の あんない',
        rows: [
          ExamInfoRow(labelJp: 'さくら アパート', valueJp: '駅 から 5分・便利・高い'),
          ExamInfoRow(labelJp: 'みどり アパート', valueJp: '駅 から 15分・静か・安い'),
        ],
      ),
      promptText: BilingualText(
        id: 'Apartemen mana yang tenang dan murah?',
        en: 'Which apartment is quiet and inexpensive?',
      ),
      options: [
        LessonChoiceOption.jp(text: 'みどり アパート'),
        LessonChoiceOption.jp(text: 'さくら アパート'),
        LessonChoiceOption.jp(text: '駅 の 中 の へや'),
        LessonChoiceOption.jp(text: 'どちら も 高い'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Pada tabel, みどり アパート memiliki ciri 静か・安い (tenang dan murah).',
        en: 'In the table, みどり アパート is listed as 静か・安い (quiet and cheap).',
      ),
      needsReview: true,
    ),
  ],
);
