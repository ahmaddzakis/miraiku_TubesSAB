import '../../simulation/simulation_models.dart';
import '../lesson_models.dart';

/// Unit 4 Lesson 2: Verb Basics 1 (`grammar_verbs_1`, `u4_verbs1_stars`).
///
/// Pure JLPT N5 core verbs (`食べる・飲む・買う・する・分かる`,
/// `行く・来る・帰る・出る・入る`, `起きる・寝る・働く・休む・勉強する`)
/// with ます / ません / ました / ませんでした / ましょう + `miniReading` +
/// `infoReading`. All original, `needsReview: true`.
const LessonDefinition unit4Verbs1Lesson = LessonDefinition(
  unitId: 4,
  lessonId: 'grammar_verbs_1',
  progressKey: 'u4_verbs1_stars',
  title: BilingualText(
    id: 'Kata Kerja 1',
    en: 'Verb Basics 1',
  ),
  starSessions: [
    _verbs1Star1,
    _verbs1Star2,
    _verbs1Star3,
  ],
);

// =============================================================================
// STAR 1: Daily Actions (食べる, 飲む, 買う, する, 分かる) + 〜ます / 〜ません
// =============================================================================
const LessonStarSession _verbs1Star1 = LessonStarSession(
  starTier: 1,
  exercises: [
    LessonExercise(
      id: 'u4_v1_s1_intro',
      unitId: 4,
      lessonId: 'grammar_verbs_1',
      starTier: 1,
      type: LessonExerciseType.introCard,
      skill: LessonSkill.vocab,
      introItems: [
        VocabIntroItem(
          kanji: '食べます',
          kana: 'たべます',
          romaji: 'tabemasu',
          meaning: BilingualText(id: 'Makan', en: 'Eat'),
          exampleJp: 'あさ パン を 食べます。',
          exampleRomaji: 'asa pan o tabemasu.',
          exampleMeaning: BilingualText(id: 'Makan roti di pagi hari.', en: 'Eat bread in the morning.'),
        ),
        VocabIntroItem(
          kanji: '飲みます',
          kana: 'のみます',
          romaji: 'nomimasu',
          meaning: BilingualText(id: 'Minum', en: 'Drink'),
        ),
        VocabIntroItem(
          kanji: '買います',
          kana: 'かいます',
          romaji: 'kaimasu',
          meaning: BilingualText(id: 'Membeli', en: 'Buy'),
        ),
        VocabIntroItem(
          kana: 'します',
          romaji: 'shimasu',
          meaning: BilingualText(id: 'Melakukan', en: 'Do'),
        ),
        VocabIntroItem(
          kanji: '分かります',
          kana: 'わかります',
          romaji: 'wakarimasu',
          meaning: BilingualText(id: 'Mengerti', en: 'Understand'),
        ),
      ],
      needsReview: true,
    ),
    LessonExercise(
      id: 'u4_v1_s1_tip',
      unitId: 4,
      lessonId: 'grammar_verbs_1',
      starTier: 1,
      type: LessonExerciseType.grammarTip,
      skill: LessonSkill.grammar,
      grammarTip: GrammarTipContent(
        title: BilingualText(
          id: 'Bentuk Positif 〜ます & Negatif 〜ません',
          en: 'Polite Positive 〜ます & Negative 〜ません',
        ),
        summary: BilingualText(
          id: 'Ubah akhiran 〜ます menjadi 〜ません untuk menyatakan tidak melakukan sesuatu: 飲みます (minum) → 飲みません (tidak minum).',
          en: 'Change 〜ます to 〜ません for the polite negative: 飲みます (drink) → 飲みません (do not drink).',
        ),
        exampleJp: 'わたし は コーヒー を 飲みません。',
        exampleRomaji: 'watashi wa koohii o nomimasen.',
        exampleMeaning: BilingualText(
          id: 'Saya tidak minum kopi.',
          en: 'I do not drink coffee.',
        ),
      ),
      needsReview: true,
    ),
    // 1. kanjiReading (食べます)
    LessonExercise(
      id: 'u4_v1_s1_q1',
      unitId: 4,
      lessonId: 'grammar_verbs_1',
      starTier: 1,
      type: LessonExerciseType.kanjiReading,
      jlptType: ExamQuestionType.kanjiReading,
      skill: LessonSkill.kanji,
      promptJp: '毎日 やさい を 食べます。',
      highlightTargetJp: '食べます',
      options: [
        LessonChoiceOption.jp(text: 'たべます'),
        LessonChoiceOption.jp(text: 'のみます'),
        LessonChoiceOption.jp(text: 'かいます'),
        LessonChoiceOption.jp(text: 'みます'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: '食べます dibaca たべます (makan).',
        en: '食べます is read たべます (eat).',
      ),
      needsReview: true,
    ),
    // 2. fillBlank (grammar negative ません)
    LessonExercise(
      id: 'u4_v1_s1_q2',
      unitId: 4,
      lessonId: 'grammar_verbs_1',
      starTier: 1,
      type: LessonExerciseType.fillBlank,
      jlptType: ExamQuestionType.grammarForm,
      skill: LessonSkill.grammar,
      promptJp: 'わたし は コーヒー を あまり（　　）。',
      promptRomaji: 'watashi wa koohii o amari (  ).',
      options: [
        LessonChoiceOption.jp(text: '飲みません', romaji: 'nomimasen'),
        LessonChoiceOption.jp(text: '飲みます', romaji: 'nomimasu'),
        LessonChoiceOption.jp(text: '飲みました', romaji: 'nomimashita'),
        LessonChoiceOption.jp(text: '飲みましょう', romaji: 'nomimashou'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Kata keterangan あまり (tidak terlalu) wajib berpasangan dengan bentuk negatif 〜ません.',
        en: 'The adverb あまり (not very much) always pairs with the negative 〜ません.',
      ),
      needsReview: true,
    ),
    // 3. chooseMeaning
    LessonExercise(
      id: 'u4_v1_s1_q3',
      unitId: 4,
      lessonId: 'grammar_verbs_1',
      starTier: 1,
      type: LessonExerciseType.chooseMeaning,
      jlptType: ExamQuestionType.paraphrase,
      skill: LessonSkill.vocab,
      promptJp: '買います',
      promptRomaji: 'kaimasu',
      options: [
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Membeli', en: 'Buy'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Makan', en: 'Eat'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Minum', en: 'Drink'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Mengerti', en: 'Understand'),
        ),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: '買います (かいます) berarti membeli.',
        en: '買います (かいます) means to buy.',
      ),
      needsReview: true,
    ),
    // 4. matchPairs
    LessonExercise(
      id: 'u4_v1_s1_q4',
      unitId: 4,
      lessonId: 'grammar_verbs_1',
      starTier: 1,
      type: LessonExerciseType.matchPairs,
      jlptType: ExamQuestionType.kanjiReading,
      skill: LessonSkill.kanji,
      matchPairs: [
        MatchPairItem.kanjiReading(id: 'p1', leftJp: '食べます', readingKana: 'たべます'),
        MatchPairItem.kanjiReading(id: 'p2', leftJp: '飲みます', readingKana: 'のみます'),
        MatchPairItem.kanjiReading(id: 'p3', leftJp: '買います', readingKana: 'かいます'),
        MatchPairItem.kanjiReading(id: 'p4', leftJp: '分かります', readingKana: 'わかります'),
      ],
      explanation: BilingualText(
        id: 'Cocokkan bentuk sopan 〜ます dari empat kata kerja N5.',
        en: 'Match the polite 〜ます forms of four N5 verbs.',
      ),
      needsReview: true,
    ),
    // 5. dialogBlank
    LessonExercise(
      id: 'u4_v1_s1_q5',
      unitId: 4,
      lessonId: 'grammar_verbs_1',
      starTier: 1,
      type: LessonExerciseType.dialogBlank,
      jlptType: ExamQuestionType.grammarForm,
      skill: LessonSkill.grammar,
      dialogTurns: [
        DialogTurn(
          speaker: 'Sensei',
          textJp: 'この かんじ が 分かります か。',
          romaji: 'kono kanji ga wakarimasu ka.',
        ),
        DialogTurn(
          speaker: 'Mochi',
          isMochi: true,
          textJp: 'いいえ、まだ（　　）。',
          romaji: 'iie, mada (  ).',
        ),
      ],
      options: [
        LessonChoiceOption.jp(text: '分かりません', romaji: 'wakarimasen'),
        LessonChoiceOption.jp(text: '分かります', romaji: 'wakarimasu'),
        LessonChoiceOption.jp(text: '食べません', romaji: 'tabemasen'),
        LessonChoiceOption.jp(text: '買いません', romaji: 'kaimasen'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'いいえ、まだ (belum) memakai bentuk negatif 分かりません.',
        en: 'いいえ、まだ (not yet) takes the negative form 分かりません.',
      ),
      needsReview: true,
    ),
    // 6. orthography
    LessonExercise(
      id: 'u4_v1_s1_q6',
      unitId: 4,
      lessonId: 'grammar_verbs_1',
      starTier: 1,
      type: LessonExerciseType.orthography,
      jlptType: ExamQuestionType.orthography,
      skill: LessonSkill.kanji,
      promptJp: 'のみます',
      promptText: BilingualText(id: 'Minum (nomimasu)', en: 'Drink (nomimasu)'),
      options: [
        LessonChoiceOption.jp(text: '飲みます'),
        LessonChoiceOption.jp(text: '食べます'),
        LessonChoiceOption.jp(text: '買います'),
        LessonChoiceOption.jp(text: '見ます'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'のみます (minum) ditulis 飲みます.',
        en: 'のみます (drink) is written 飲みます.',
      ),
      needsReview: true,
    ),
    // 7. fillBlank (vocab)
    LessonExercise(
      id: 'u4_v1_s1_q7',
      unitId: 4,
      lessonId: 'grammar_verbs_1',
      starTier: 1,
      type: LessonExerciseType.fillBlank,
      jlptType: ExamQuestionType.contextVocab,
      skill: LessonSkill.vocab,
      promptJp: 'デパート で あたらしい カメラ を（　　）。',
      promptRomaji: 'depaato de atarashii kamera o (  ).',
      options: [
        LessonChoiceOption.jp(text: '買います', romaji: 'kaimasu'),
        LessonChoiceOption.jp(text: '飲みます', romaji: 'nomimasu'),
        LessonChoiceOption.jp(text: '食べます', romaji: 'tabemasu'),
        LessonChoiceOption.jp(text: '分かります', romaji: 'wakarimasu'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Di toserba, kata kerja yang sesuai untuk kamera adalah 買います (membeli).',
        en: 'At a department store, the verb for a camera is 買います (buy).',
      ),
      needsReview: true,
    ),
    // 8. wordBank (★ slot)
    LessonExercise(
      id: 'u4_v1_s1_q8',
      unitId: 4,
      lessonId: 'grammar_verbs_1',
      starTier: 1,
      type: LessonExerciseType.wordBank,
      jlptType: ExamQuestionType.sentenceStar,
      skill: LessonSkill.grammar,
      wordBank: WordBankConfig(
        promptMeaning: BilingualText(
          id: 'Saya tidak makan roti di pagi hari.',
          en: 'I do not eat bread in the morning.',
        ),
        suffixJp: '。',
        starSlotIndex: 2,
        correctSequence: [
          WordBankToken(id: 't1', surfaceJp: 'あさ', romaji: 'asa'),
          WordBankToken(id: 't2', surfaceJp: 'パン', romaji: 'pan'),
          WordBankToken(id: 't3', surfaceJp: 'を', romaji: 'o'),
          WordBankToken(id: 't4', surfaceJp: '食べません', romaji: 'tabemasen'),
        ],
        distractors: [
          WordBankToken(id: 'd1', surfaceJp: '食べます', romaji: 'tabemasu'),
        ],
      ),
      explanation: BilingualText(
        id: 'Susunan tepat: あさ パン を 食べません (★ = を).',
        en: 'Correct order: あさ パン を 食べません (★ = を).',
      ),
      needsReview: true,
    ),
    // 9. miniReading
    LessonExercise(
      id: 'u4_v1_s1_q9',
      unitId: 4,
      lessonId: 'grammar_verbs_1',
      starTier: 1,
      type: LessonExerciseType.miniReading,
      jlptType: ExamQuestionType.shortReading,
      skill: LessonSkill.reading,
      readingPassage: MiniReadingPassage(
        titleJp: 'あさごはん',
        bodyJp: 'わたし は まいあさ パン を 食べます。コーヒー は 飲みません。つめたい 水 を 飲みます。',
      ),
      promptText: BilingualText(
        id: 'Apa yang diminum penulis setiap pagi?',
        en: 'What does the writer drink every morning?',
      ),
      options: [
        LessonChoiceOption.jp(text: 'つめたい 水'),
        LessonChoiceOption.jp(text: 'コーヒー'),
        LessonChoiceOption.jp(text: 'ジュース'),
        LessonChoiceOption.jp(text: 'パン'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Teks menulis コーヒー は 飲みません。つめたい 水 を 飲みます.',
        en: 'The text states コーヒー は 飲みません。つめたい 水 を 飲みます.',
      ),
      needsReview: true,
    ),
    // 10. infoReading
    LessonExercise(
      id: 'u4_v1_s1_q10',
      unitId: 4,
      lessonId: 'grammar_verbs_1',
      starTier: 1,
      type: LessonExerciseType.infoReading,
      jlptType: ExamQuestionType.infoRetrieval,
      skill: LessonSkill.reading,
      infoTable: ExamInfoTable(
        headingJp: 'スーパー の セール（土ようび）',
        rows: [
          ExamInfoRow(labelJp: 'パン', valueJp: '120円'),
          ExamInfoRow(labelJp: 'りんご（1こ）', valueJp: '100円'),
          ExamInfoRow(labelJp: 'ジュース', valueJp: '150円'),
        ],
      ),
      promptText: BilingualText(
        id: 'Barang apa yang paling murah pada promo hari Sabtu?',
        en: 'Which item is the cheapest during Saturday\'s sale?',
      ),
      options: [
        LessonChoiceOption.jp(text: 'りんご'),
        LessonChoiceOption.jp(text: 'パン'),
        LessonChoiceOption.jp(text: 'ジュース'),
        LessonChoiceOption.jp(text: 'コーヒー'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'りんご berharga 100円, paling murah dibanding パン (120円) dan ジュース (150円).',
        en: 'りんご is 100円, cheaper than パン (120円) and ジュース (150円).',
      ),
      needsReview: true,
    ),
  ],
);

// =============================================================================
// STAR 2: Movement Verbs (行く, 来る, 帰る, 出る, 入る) + Past 〜ました
// =============================================================================
const LessonStarSession _verbs1Star2 = LessonStarSession(
  starTier: 2,
  exercises: [
    LessonExercise(
      id: 'u4_v1_s2_intro',
      unitId: 4,
      lessonId: 'grammar_verbs_1',
      starTier: 2,
      type: LessonExerciseType.introCard,
      skill: LessonSkill.vocab,
      introItems: [
        VocabIntroItem(
          kanji: '行きます',
          kana: 'いきます',
          romaji: 'ikimasu',
          meaning: BilingualText(id: 'Pergi', en: 'Go'),
        ),
        VocabIntroItem(
          kanji: '来ます',
          kana: 'きます',
          romaji: 'kimasu',
          meaning: BilingualText(id: 'Datang', en: 'Come'),
        ),
        VocabIntroItem(
          kanji: '帰ります',
          kana: 'かえります',
          romaji: 'kaerimasu',
          meaning: BilingualText(id: 'Pulang', en: 'Return home'),
          exampleJp: '六時 に いえ へ 帰ります。',
          exampleRomaji: 'rokuji ni ie e kaerimasu.',
          exampleMeaning: BilingualText(id: 'Pulang ke rumah pukul 6.', en: 'Return home at 6 o\'clock.'),
        ),
        VocabIntroItem(
          kanji: '出ます',
          kana: 'でます',
          romaji: 'demasu',
          meaning: BilingualText(id: 'Keluar / Berangkat', en: 'Leave / Exit'),
        ),
        VocabIntroItem(
          kanji: '入ります',
          kana: 'はいります',
          romaji: 'hairimasu',
          meaning: BilingualText(id: 'Masuk', en: 'Enter'),
        ),
      ],
      needsReview: true,
    ),
    LessonExercise(
      id: 'u4_v1_s2_tip',
      unitId: 4,
      lessonId: 'grammar_verbs_1',
      starTier: 2,
      type: LessonExerciseType.grammarTip,
      skill: LessonSkill.grammar,
      grammarTip: GrammarTipContent(
        title: BilingualText(
          id: 'Bentuk Lampau 〜ました & Partikel Keluar/Masuk',
          en: 'Past Tense 〜ました & Exit/Enter Particles',
        ),
        summary: BilingualText(
          id: 'Ubah 〜ます menjadi 〜ました untuk kejadian lampau (きのう 行きました). Gunakan を dengan 出ます (いえ を 出ます) dan に dengan 入ります (へや に 入ります).',
          en: 'Change 〜ます to 〜ました for past events (きのう 行きました). Use を with 出ます (いえ を 出ます) and に with 入ります (へや に 入ります).',
        ),
        exampleJp: 'きのう 駅 へ 行きました。',
        exampleRomaji: 'kinou eki e ikimashita.',
        exampleMeaning: BilingualText(
          id: 'Kemarin saya pergi ke stasiun.',
          en: 'Yesterday I went to the station.',
        ),
      ),
      needsReview: true,
    ),
    // 1. kanjiReading (帰ります)
    LessonExercise(
      id: 'u4_v1_s2_q1',
      unitId: 4,
      lessonId: 'grammar_verbs_1',
      starTier: 2,
      type: LessonExerciseType.kanjiReading,
      jlptType: ExamQuestionType.kanjiReading,
      skill: LessonSkill.kanji,
      promptJp: '五時 に いえ へ 帰ります。',
      highlightTargetJp: '帰ります',
      options: [
        LessonChoiceOption.jp(text: 'かえります'),
        LessonChoiceOption.jp(text: 'はいります'),
        LessonChoiceOption.jp(text: 'いきます'),
        LessonChoiceOption.jp(text: 'きます'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: '帰ります dibaca かえります (pulang).',
        en: '帰ります is read かえります (return home).',
      ),
      needsReview: true,
    ),
    // 2. fillBlank (grammar past tense)
    LessonExercise(
      id: 'u4_v1_s2_q2',
      unitId: 4,
      lessonId: 'grammar_verbs_1',
      starTier: 2,
      type: LessonExerciseType.fillBlank,
      jlptType: ExamQuestionType.grammarForm,
      skill: LessonSkill.grammar,
      promptJp: 'きのう 友だち が わたし の いえ へ（　　）。',
      promptRomaji: 'kinou tomodachi ga watashi no ie e (  ).',
      options: [
        LessonChoiceOption.jp(text: '来ました', romaji: 'kimashita'),
        LessonChoiceOption.jp(text: '来ます', romaji: 'kimasu'),
        LessonChoiceOption.jp(text: '来ません', romaji: 'kimasen'),
        LessonChoiceOption.jp(text: '来ましょう', romaji: 'kimashou'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'きのう (kemarin) menunjukkan waktu lampau, sehingga memakai 来ました.',
        en: 'きのう (yesterday) indicates past tense, so use 来ました.',
      ),
      needsReview: true,
    ),
    // 3. fillBlank (particle を with 出ます)
    LessonExercise(
      id: 'u4_v1_s2_q3',
      unitId: 4,
      lessonId: 'grammar_verbs_1',
      starTier: 2,
      type: LessonExerciseType.fillBlank,
      jlptType: ExamQuestionType.grammarForm,
      skill: LessonSkill.grammar,
      promptJp: 'まいあさ 七時半 に いえ（　　）出ます。',
      promptRomaji: 'maiasa shichijihan ni ie (  ) demasu.',
      options: [
        LessonChoiceOption.jp(text: 'を', romaji: 'o'),
        LessonChoiceOption.jp(text: 'に', romaji: 'ni'),
        LessonChoiceOption.jp(text: 'へ', romaji: 'e'),
        LessonChoiceOption.jp(text: 'で', romaji: 'de'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Meninggalkan suatu tempat (出ます) memakai partikel を: いえ を 出ます.',
        en: 'Leaving a place (出ます) uses particle を: いえ を 出ます.',
      ),
      needsReview: true,
    ),
    // 4. matchPairs
    LessonExercise(
      id: 'u4_v1_s2_q4',
      unitId: 4,
      lessonId: 'grammar_verbs_1',
      starTier: 2,
      type: LessonExerciseType.matchPairs,
      jlptType: ExamQuestionType.paraphrase,
      skill: LessonSkill.vocab,
      matchPairs: [
        MatchPairItem.wordMeaning(
          id: 'p1',
          leftJp: '行きます',
          leftRomaji: 'ikimasu',
          meaning: BilingualText(id: 'Pergi', en: 'Go'),
        ),
        MatchPairItem.wordMeaning(
          id: 'p2',
          leftJp: '来ます',
          leftRomaji: 'kimasu',
          meaning: BilingualText(id: 'Datang', en: 'Come'),
        ),
        MatchPairItem.wordMeaning(
          id: 'p3',
          leftJp: '出ます',
          leftRomaji: 'demasu',
          meaning: BilingualText(id: 'Keluar', en: 'Exit / Leave'),
        ),
        MatchPairItem.wordMeaning(
          id: 'p4',
          leftJp: '入ります',
          leftRomaji: 'hairimasu',
          meaning: BilingualText(id: 'Masuk', en: 'Enter'),
        ),
      ],
      explanation: BilingualText(
        id: 'Kata kerja perpindahan berpasangan: 行く/来る dan 出る/入る.',
        en: 'Movement verbs form natural pairs: 行く/来る and 出る/入る.',
      ),
      needsReview: true,
    ),
    // 5. orthography
    LessonExercise(
      id: 'u4_v1_s2_q5',
      unitId: 4,
      lessonId: 'grammar_verbs_1',
      starTier: 2,
      type: LessonExerciseType.orthography,
      jlptType: ExamQuestionType.orthography,
      skill: LessonSkill.kanji,
      promptJp: 'はいります',
      promptText: BilingualText(id: 'Masuk (hairimasu)', en: 'Enter (hairimasu)'),
      options: [
        LessonChoiceOption.jp(text: '入ります'),
        LessonChoiceOption.jp(text: '出ます'),
        LessonChoiceOption.jp(text: '帰ります'),
        LessonChoiceOption.jp(text: '行きます'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'はいります (masuk) ditulis 入ります.',
        en: 'はいります (enter) is written 入ります.',
      ),
      needsReview: true,
    ),
    // 6. dialogBlank
    LessonExercise(
      id: 'u4_v1_s2_q6',
      unitId: 4,
      lessonId: 'grammar_verbs_1',
      starTier: 2,
      type: LessonExerciseType.dialogBlank,
      jlptType: ExamQuestionType.grammarForm,
      skill: LessonSkill.grammar,
      dialogTurns: [
        DialogTurn(
          speaker: 'Mochi',
          isMochi: true,
          textJp: 'きのう どこ へ 行きました か。',
          romaji: 'kinou doko e ikimashita ka.',
        ),
        DialogTurn(
          speaker: 'Rina',
          textJp: 'としょかん へ（　　）。',
          romaji: 'toshokan e (  ).',
        ),
      ],
      options: [
        LessonChoiceOption.jp(text: '行きました', romaji: 'ikimashita'),
        LessonChoiceOption.jp(text: '行きます', romaji: 'ikimasu'),
        LessonChoiceOption.jp(text: '入ります', romaji: 'hairimasu'),
        LessonChoiceOption.jp(text: '出ます', romaji: 'demasu'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Pertanyaan lampau (行きましたか) dijawab dalam bentuk lampau 行きました.',
        en: 'A past-tense question (行きましたか) is answered in the past tense 行きました.',
      ),
      needsReview: true,
    ),
    // 7. fillBlank (particle に with 入ります)
    LessonExercise(
      id: 'u4_v1_s2_q7',
      unitId: 4,
      lessonId: 'grammar_verbs_1',
      starTier: 2,
      type: LessonExerciseType.fillBlank,
      jlptType: ExamQuestionType.grammarForm,
      skill: LessonSkill.grammar,
      promptJp: 'おふろ（　　）入ります。',
      promptRomaji: 'ofuro (  ) hairimasu.',
      options: [
        LessonChoiceOption.jp(text: 'に', romaji: 'ni'),
        LessonChoiceOption.jp(text: 'を', romaji: 'o'),
        LessonChoiceOption.jp(text: 'で', romaji: 'de'),
        LessonChoiceOption.jp(text: 'の', romaji: 'no'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: '入ります (masuk) memakai partikel に: おふろ に 入ります (mandi berendam).',
        en: '入ります (enter) takes particle に: おふろ に 入ります (take a bath).',
      ),
      needsReview: true,
    ),
    // 8. wordBank (★ slot)
    LessonExercise(
      id: 'u4_v1_s2_q8',
      unitId: 4,
      lessonId: 'grammar_verbs_1',
      starTier: 2,
      type: LessonExerciseType.wordBank,
      jlptType: ExamQuestionType.sentenceStar,
      skill: LessonSkill.grammar,
      wordBank: WordBankConfig(
        promptMeaning: BilingualText(
          id: 'Kemarin saya pulang ke rumah pukul 6.',
          en: 'Yesterday I returned home at 6 o\'clock.',
        ),
        suffixJp: '。',
        starSlotIndex: 2,
        correctSequence: [
          WordBankToken(id: 't1', surfaceJp: 'きのう', romaji: 'kinou'),
          WordBankToken(id: 't2', surfaceJp: '六時 に', romaji: 'rokuji ni'),
          WordBankToken(id: 't3', surfaceJp: 'いえ へ', romaji: 'ie e'),
          WordBankToken(id: 't4', surfaceJp: '帰りました', romaji: 'kaerimashita'),
        ],
        distractors: [
          WordBankToken(id: 'd1', surfaceJp: '帰ります', romaji: 'kaerimasu'),
        ],
      ),
      explanation: BilingualText(
        id: 'Susunan tepat: きのう 六時 に いえ へ 帰りました (★ = いえ へ).',
        en: 'Correct order: きのう 六時 に いえ へ 帰りました (★ = いえ へ).',
      ),
      needsReview: true,
    ),
    // 9. miniReading
    LessonExercise(
      id: 'u4_v1_s2_q9',
      unitId: 4,
      lessonId: 'grammar_verbs_1',
      starTier: 2,
      type: LessonExerciseType.miniReading,
      jlptType: ExamQuestionType.shortReading,
      skill: LessonSkill.reading,
      readingPassage: MiniReadingPassage(
        titleJp: 'きのう の ごご',
        bodyJp: 'きのう は 四時 に がっこう を 出ました。スーパー で りんご を 買って、五時 に いえ へ 帰りました。',
      ),
      promptText: BilingualText(
        id: 'Jam berapa penulis pulang ke rumah kemarin?',
        en: 'What time did the writer return home yesterday?',
      ),
      options: [
        LessonChoiceOption.jp(text: '五時'),
        LessonChoiceOption.jp(text: '四時'),
        LessonChoiceOption.jp(text: '六時'),
        LessonChoiceOption.jp(text: '三時'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Teks menulis 五時 に いえ へ 帰りました (pulang jam 5).',
        en: 'The text states 五時 に いえ へ 帰りました (returned home at 5).',
      ),
      needsReview: true,
    ),
    // 10. infoReading
    LessonExercise(
      id: 'u4_v1_s2_q10',
      unitId: 4,
      lessonId: 'grammar_verbs_1',
      starTier: 2,
      type: LessonExerciseType.infoReading,
      jlptType: ExamQuestionType.infoRetrieval,
      skill: LessonSkill.reading,
      infoTable: ExamInfoTable(
        headingJp: '電車 の しゅっぱつ（あさ）',
        rows: [
          ExamInfoRow(labelJp: '東京 いき', valueJp: '7:10 / 7:40'),
          ExamInfoRow(labelJp: '大阪 いき', valueJp: '7:25 / 8:05'),
        ],
      ),
      promptText: BilingualText(
        id: 'Jam berapa kereta pertama menuju Osaka berangkat?',
        en: 'When does the first train bound for Osaka depart?',
      ),
      options: [
        LessonChoiceOption.jp(text: '7:25'),
        LessonChoiceOption.jp(text: '7:10'),
        LessonChoiceOption.jp(text: '7:40'),
        LessonChoiceOption.jp(text: '8:05'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Pada baris 大阪 いき, kereta pertama berangkat pukul 7:25.',
        en: 'On the 大阪 いき row, the first train leaves at 7:25.',
      ),
      needsReview: true,
    ),
  ],
);

// =============================================================================
// STAR 3: Daily Routine (起きる, 寝る, 働く, 休む, 勉強する) + ませんでした / ましょう
// =============================================================================
const LessonStarSession _verbs1Star3 = LessonStarSession(
  starTier: 3,
  exercises: [
    LessonExercise(
      id: 'u4_v1_s3_intro',
      unitId: 4,
      lessonId: 'grammar_verbs_1',
      starTier: 3,
      type: LessonExerciseType.introCard,
      skill: LessonSkill.vocab,
      introItems: [
        VocabIntroItem(
          kanji: '起きます',
          kana: 'おきます',
          romaji: 'okimasu',
          meaning: BilingualText(id: 'Bangun tidur', en: 'Wake up'),
        ),
        VocabIntroItem(
          kanji: '寝ます',
          kana: 'ねます',
          romaji: 'nemasu',
          meaning: BilingualText(id: 'Tidur', en: 'Sleep'),
        ),
        VocabIntroItem(
          kanji: '働きます',
          kana: 'はたらきます',
          romaji: 'hatarakimasu',
          meaning: BilingualText(id: 'Bekerja', en: 'Work'),
        ),
        VocabIntroItem(
          kanji: '休みます',
          kana: 'やすみます',
          romaji: 'yasumimasu',
          meaning: BilingualText(id: 'Beristirahat / Libur', en: 'Rest / Take a day off'),
          exampleJp: 'すこし 休みましょう。',
          exampleRomaji: 'sukoshi yasumimashou.',
          exampleMeaning: BilingualText(id: 'Ayo istirahat sebentar.', en: 'Let\'s rest a little.'),
        ),
        VocabIntroItem(
          kanji: '勉強します',
          kana: 'べんきょうします',
          romaji: 'benkyoushimasu',
          meaning: BilingualText(id: 'Belajar', en: 'Study'),
        ),
      ],
      needsReview: true,
    ),
    LessonExercise(
      id: 'u4_v1_s3_tip',
      unitId: 4,
      lessonId: 'grammar_verbs_1',
      starTier: 3,
      type: LessonExerciseType.grammarTip,
      skill: LessonSkill.grammar,
      grammarTip: GrammarTipContent(
        title: BilingualText(
          id: 'Negatif Lampau 〜ませんでした & Ajakan 〜ましょう',
          en: 'Past Negative 〜ませんでした & "Let\'s" 〜ましょう',
        ),
        summary: BilingualText(
          id: 'Gunakan 〜ませんでした untuk tidak melakukan sesuatu di masa lalu (勉強しませんでした), dan 〜ましょう untuk mengajak (いっしょに 勉強しましょう).',
          en: 'Use 〜ませんでした for past negative (勉強しませんでした), and 〜ましょう for invitations ("let\'s": いっしょに 勉強しましょう).',
        ),
        exampleJp: 'いっしょに 休みましょう。',
        exampleRomaji: 'issho ni yasumimashou.',
        exampleMeaning: BilingualText(
          id: 'Ayo istirahat bersama.',
          en: 'Let\'s rest together.',
        ),
      ),
      needsReview: true,
    ),
    // 1. kanjiReading (休みます)
    LessonExercise(
      id: 'u4_v1_s3_q1',
      unitId: 4,
      lessonId: 'grammar_verbs_1',
      starTier: 3,
      type: LessonExerciseType.kanjiReading,
      jlptType: ExamQuestionType.kanjiReading,
      skill: LessonSkill.kanji,
      promptJp: '今日 は がっこう を 休みます。',
      highlightTargetJp: '休みます',
      options: [
        LessonChoiceOption.jp(text: 'やすみます'),
        LessonChoiceOption.jp(text: 'はたらきます'),
        LessonChoiceOption.jp(text: 'おきます'),
        LessonChoiceOption.jp(text: 'ねます'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: '休みます dibaca やすみます (beristirahat / libur).',
        en: '休みます is read やすみます (rest / be absent).',
      ),
      needsReview: true,
    ),
    // 2. fillBlank (grammar ませんでした)
    LessonExercise(
      id: 'u4_v1_s3_q2',
      unitId: 4,
      lessonId: 'grammar_verbs_1',
      starTier: 3,
      type: LessonExerciseType.fillBlank,
      jlptType: ExamQuestionType.grammarForm,
      skill: LessonSkill.grammar,
      promptJp: 'きのう は 日ようび でした から、かいしゃ で（　　）。',
      promptRomaji: 'kinou wa nichiyoubi deshita kara, kaisha de (  ).',
      options: [
        LessonChoiceOption.jp(text: '働きませんでした', romaji: 'hatarakimasen deshita'),
        LessonChoiceOption.jp(text: '働きます', romaji: 'hatarakimasu'),
        LessonChoiceOption.jp(text: '働きましょう', romaji: 'hatarakimashou'),
        LessonChoiceOption.jp(text: '働きません', romaji: 'hatarakimasen'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Karena kemarin Minggu (きのう), bentuk negatif lampau yang tepat adalah 働きませんでした.',
        en: 'Because yesterday (きのう) was Sunday, use the past negative 働きませんでした.',
      ),
      needsReview: true,
    ),
    // 3. dialogBlank (ましょう)
    LessonExercise(
      id: 'u4_v1_s3_q3',
      unitId: 4,
      lessonId: 'grammar_verbs_1',
      starTier: 3,
      type: LessonExerciseType.dialogBlank,
      jlptType: ExamQuestionType.grammarForm,
      skill: LessonSkill.grammar,
      dialogTurns: [
        DialogTurn(
          speaker: 'Mochi',
          isMochi: true,
          textJp: 'つかれました ね。すこし（　　）。',
          romaji: 'tsukaremashita ne. sukoshi (  ).',
        ),
        DialogTurn(
          speaker: 'Yuki',
          textJp: 'はい、そう しましょう。',
          romaji: 'hai, sou shimashou.',
        ),
      ],
      options: [
        LessonChoiceOption.jp(text: '休みましょう', romaji: 'yasumimashou'),
        LessonChoiceOption.jp(text: '休みました', romaji: 'yasumimashita'),
        LessonChoiceOption.jp(text: '休みません', romaji: 'yasumimasen'),
        LessonChoiceOption.jp(text: '働きませんでした', romaji: 'hatarakimasen deshita'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Ajakan "ayo istirahat sebentar" memakai 〜ましょう: 休みましょう.',
        en: 'An invitation "let\'s rest a bit" uses 〜ましょう: 休みましょう.',
      ),
      needsReview: true,
    ),
    // 4. matchPairs
    LessonExercise(
      id: 'u4_v1_s3_q4',
      unitId: 4,
      lessonId: 'grammar_verbs_1',
      starTier: 3,
      type: LessonExerciseType.matchPairs,
      jlptType: ExamQuestionType.paraphrase,
      skill: LessonSkill.vocab,
      matchPairs: [
        MatchPairItem.wordMeaning(
          id: 'p1',
          leftJp: '起きます',
          leftRomaji: 'okimasu',
          meaning: BilingualText(id: 'Bangun tidur', en: 'Wake up'),
        ),
        MatchPairItem.wordMeaning(
          id: 'p2',
          leftJp: '寝ます',
          leftRomaji: 'nemasu',
          meaning: BilingualText(id: 'Tidur', en: 'Sleep'),
        ),
        MatchPairItem.wordMeaning(
          id: 'p3',
          leftJp: '働きます',
          leftRomaji: 'hatarakimasu',
          meaning: BilingualText(id: 'Bekerja', en: 'Work'),
        ),
        MatchPairItem.wordMeaning(
          id: 'p4',
          leftJp: '勉強します',
          leftRomaji: 'benkyoushimasu',
          meaning: BilingualText(id: 'Belajar', en: 'Study'),
        ),
      ],
      explanation: BilingualText(
        id: 'Empat kata kerja rutinitas harian yang sering muncul dalam bacaan N5.',
        en: 'Four daily-routine verbs frequently tested in N5 reading.',
      ),
      needsReview: true,
    ),
    // 5. chooseMeaning
    LessonExercise(
      id: 'u4_v1_s3_q5',
      unitId: 4,
      lessonId: 'grammar_verbs_1',
      starTier: 3,
      type: LessonExerciseType.chooseMeaning,
      jlptType: ExamQuestionType.paraphrase,
      skill: LessonSkill.grammar,
      promptJp: '勉強しませんでした',
      promptRomaji: 'benkyoushimasen deshita',
      options: [
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Tidak belajar (lampau)', en: 'Did not study'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Sudah belajar', en: 'Studied'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Ayo belajar', en: 'Let\'s study'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Sedang bekerja', en: 'Working now'),
        ),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: '〜ませんでした menyatakan bentuk negatif lampau ("tidak belajar").',
        en: '〜ませんでした expresses polite past negative ("did not study").',
      ),
      needsReview: true,
    ),
    // 6. fillBlank (vocab)
    LessonExercise(
      id: 'u4_v1_s3_q6',
      unitId: 4,
      lessonId: 'grammar_verbs_1',
      starTier: 3,
      type: LessonExerciseType.fillBlank,
      jlptType: ExamQuestionType.contextVocab,
      skill: LessonSkill.vocab,
      promptJp: 'まいばん 十一時 に（　　）。',
      promptRomaji: 'maiban juuichiji ni (  ).',
      options: [
        LessonChoiceOption.jp(text: '寝ます', romaji: 'nemasu'),
        LessonChoiceOption.jp(text: '起きます', romaji: 'okimasu'),
        LessonChoiceOption.jp(text: '働きます', romaji: 'hatarakimasu'),
        LessonChoiceOption.jp(text: '買います', romaji: 'kaimasu'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Setiap malam jam 11 (まいばん 十一時 に) cocok dengan 寝ます (tidur).',
        en: 'Every night at 11 o\'clock (まいばん 十一時 に) fits 寝ます (sleep).',
      ),
      needsReview: true,
    ),
    // 7. orthography
    LessonExercise(
      id: 'u4_v1_s3_q7',
      unitId: 4,
      lessonId: 'grammar_verbs_1',
      starTier: 3,
      type: LessonExerciseType.orthography,
      jlptType: ExamQuestionType.orthography,
      skill: LessonSkill.kanji,
      promptJp: 'やすみます',
      promptText: BilingualText(id: 'Beristirahat (yasumimasu)', en: 'Rest (yasumimasu)'),
      options: [
        LessonChoiceOption.jp(text: '休みます'),
        LessonChoiceOption.jp(text: '体みます'),
        LessonChoiceOption.jp(text: '見みます'),
        LessonChoiceOption.jp(text: '行みます'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: '休 (人 + 木 = orang bersandar di pohon) adalah kanji untuk beristirahat: 休みます.',
        en: '休 (person + tree) is the kanji for rest: 休みます.',
      ),
      needsReview: true,
    ),
    // 8. wordBank (★ slot)
    LessonExercise(
      id: 'u4_v1_s3_q8',
      unitId: 4,
      lessonId: 'grammar_verbs_1',
      starTier: 3,
      type: LessonExerciseType.wordBank,
      jlptType: ExamQuestionType.sentenceStar,
      skill: LessonSkill.grammar,
      wordBank: WordBankConfig(
        promptMeaning: BilingualText(
          id: 'Ayo belajar bahasa Jepang bersama.',
          en: 'Let\'s study Japanese together.',
        ),
        suffixJp: '。',
        starSlotIndex: 1,
        correctSequence: [
          WordBankToken(id: 't1', surfaceJp: 'いっしょに', romaji: 'issho ni'),
          WordBankToken(id: 't2', surfaceJp: 'にほんご を', romaji: 'nihongo o'),
          WordBankToken(id: 't3', surfaceJp: '勉強しましょう', romaji: 'benkyoushimashou'),
        ],
        distractors: [
          WordBankToken(id: 'd1', surfaceJp: '勉強しませんでした', romaji: 'benkyoushimasen deshita'),
        ],
      ),
      explanation: BilingualText(
        id: 'Susunan tepat: いっしょに にほんご を 勉強しましょう (★ = にほんご を).',
        en: 'Correct order: いっしょに にほんご を 勉強しましょう (★ = にほんご を).',
      ),
      needsReview: true,
    ),
    // 9. miniReading
    LessonExercise(
      id: 'u4_v1_s3_q9',
      unitId: 4,
      lessonId: 'grammar_verbs_1',
      starTier: 3,
      type: LessonExerciseType.miniReading,
      jlptType: ExamQuestionType.shortReading,
      skill: LessonSkill.reading,
      readingPassage: MiniReadingPassage(
        titleJp: 'きのう の よる',
        bodyJp: 'きのう は とても つかれました。ですから、よる テレビ を 見ませんでした。九時 に 寝ました。',
      ),
      promptText: BilingualText(
        id: 'Apa yang TIDAK dilakukan penulis tadi malam?',
        en: 'What did the writer NOT do last night?',
      ),
      options: [
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Menonton TV', en: 'Watch TV'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Tidur pukul 9', en: 'Sleep at 9 o\'clock'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Merasa lelah', en: 'Feel tired'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Beristirahat di rumah', en: 'Rest at home'),
        ),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Teks menyatakan テレビ を 見ませんでした (tidak menonton TV).',
        en: 'The text says テレビ を 見ませんでした (did not watch TV).',
      ),
      needsReview: true,
    ),
    // 10. infoReading
    LessonExercise(
      id: 'u4_v1_s3_q10',
      unitId: 4,
      lessonId: 'grammar_verbs_1',
      starTier: 3,
      type: LessonExerciseType.infoReading,
      jlptType: ExamQuestionType.infoRetrieval,
      skill: LessonSkill.reading,
      infoTable: ExamInfoTable(
        headingJp: 'にほんご きょうしつ の よてい',
        rows: [
          ExamInfoRow(labelJp: '月ようび', valueJp: 'ひらがな・カタカナ'),
          ExamInfoRow(labelJp: '水ようび', valueJp: 'かんじ の 勉強'),
          ExamInfoRow(labelJp: '金ようび', valueJp: 'かいわ れんしゅう'),
        ],
      ),
      promptText: BilingualText(
        id: 'Hari apa jadwal belajar Kanji?',
        en: 'On which day is Kanji study scheduled?',
      ),
      options: [
        LessonChoiceOption.jp(text: '水ようび'),
        LessonChoiceOption.jp(text: '月ようび'),
        LessonChoiceOption.jp(text: '金ようび'),
        LessonChoiceOption.jp(text: '土ようび'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Pada baris 水ようび tertulis かんじ の 勉強 (belajar Kanji).',
        en: 'The 水ようび row lists かんじ の 勉強 (Kanji study).',
      ),
      needsReview: true,
    ),
  ],
);
