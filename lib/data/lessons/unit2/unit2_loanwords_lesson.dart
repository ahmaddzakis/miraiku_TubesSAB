import '../../simulation/simulation_models.dart';
import '../lesson_models.dart';

/// Unit 2 Lesson 6: Katakana Words 2 / Loanwords (`loanwords`, `u2_words2_stars`).
///
/// Pure JLPT N5 food, shopping, and lifestyle Katakana loanwords + basic
/// particles (`を`, `で`, `と`). All items are 100% original and marked
/// `needsReview: true` until user approval.
const LessonDefinition unit2LoanwordsLesson = LessonDefinition(
  unitId: 2,
  lessonId: 'loanwords',
  progressKey: 'u2_words2_stars',
  title: BilingualText(
    id: 'Kosakata Katakana 2',
    en: 'Katakana Words 2',
  ),
  starSessions: [
    _loanwordsStar1,
    _loanwordsStar2,
    _loanwordsStar3,
  ],
);

// =============================================================================
// STAR 1: Food & Drinks (コーヒー, パン, カレー, ケーキ, ジュース)
// =============================================================================
const LessonStarSession _loanwordsStar1 = LessonStarSession(
  starTier: 1,
  exercises: [
    LessonExercise(
      id: 'u2_lw_s1_intro',
      unitId: 2,
      lessonId: 'loanwords',
      starTier: 1,
      type: LessonExerciseType.introCard,
      skill: LessonSkill.vocab,
      introItems: [
        VocabIntroItem(
          kana: 'コーヒー',
          romaji: 'koohii',
          meaning: BilingualText(id: 'Kopi', en: 'Coffee'),
          exampleJp: 'あさ コーヒー を のみます。',
          exampleRomaji: 'asa koohii o nomimasu.',
          exampleMeaning: BilingualText(
            id: 'Di pagi hari saya minum kopi.',
            en: 'In the morning I drink coffee.',
          ),
        ),
        VocabIntroItem(
          kana: 'パン',
          romaji: 'pan',
          meaning: BilingualText(id: 'Roti', en: 'Bread'),
          exampleJp: 'パン を たべます。',
          exampleRomaji: 'pan o tabemasu.',
          exampleMeaning: BilingualText(
            id: 'Makan roti.',
            en: 'Eat bread.',
          ),
        ),
        VocabIntroItem(
          kana: 'カレー',
          romaji: 'karee',
          meaning: BilingualText(id: 'Kari', en: 'Curry'),
        ),
        VocabIntroItem(
          kana: 'ケーキ',
          romaji: 'keeki',
          meaning: BilingualText(id: 'Kue', en: 'Cake'),
        ),
        VocabIntroItem(
          kana: 'ジュース',
          romaji: 'juusu',
          meaning: BilingualText(id: 'Jus', en: 'Juice'),
        ),
      ],
      needsReview: true,
    ),
    LessonExercise(
      id: 'u2_lw_s1_tip',
      unitId: 2,
      lessonId: 'loanwords',
      starTier: 1,
      type: LessonExerciseType.grammarTip,
      skill: LessonSkill.grammar,
      grammarTip: GrammarTipContent(
        title: BilingualText(
          id: 'Makan (たべます) vs Minum (のみます)',
          en: 'Eat (たべます) vs Drink (のみます)',
        ),
        summary: BilingualText(
          id: 'Pasangkan makanan dengan 〜を たべます (パン を たべます) dan minuman dengan 〜を のみます (コーヒー を のみます).',
          en: 'Pair food with 〜を たべます (パン を たべます) and drinks with 〜を のみます (コーヒー を のみます).',
        ),
        exampleJp: 'パン を たべて、ジュース を のみます。',
        exampleRomaji: 'pan o tabete, juusu o nomimasu.',
        exampleMeaning: BilingualText(
          id: 'Makan roti lalu minum jus.',
          en: 'Eat bread and drink juice.',
        ),
      ),
      needsReview: true,
    ),
    // 1. chooseMeaning
    LessonExercise(
      id: 'u2_lw_s1_q1',
      unitId: 2,
      lessonId: 'loanwords',
      starTier: 1,
      type: LessonExerciseType.chooseMeaning,
      jlptType: ExamQuestionType.paraphrase,
      skill: LessonSkill.vocab,
      promptJp: 'コーヒー',
      promptRomaji: 'koohii',
      options: [
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Kopi', en: 'Coffee'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Roti', en: 'Bread'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Kue', en: 'Cake'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Jus', en: 'Juice'),
        ),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'コーヒー (koohii) berarti kopi.',
        en: 'コーヒー (koohii) means coffee.',
      ),
      needsReview: true,
    ),
    // 2. fillBlank (vocab drink)
    LessonExercise(
      id: 'u2_lw_s1_q2',
      unitId: 2,
      lessonId: 'loanwords',
      starTier: 1,
      type: LessonExerciseType.fillBlank,
      jlptType: ExamQuestionType.contextVocab,
      skill: LessonSkill.vocab,
      promptJp: 'つめたい（　　）を のみます。',
      promptRomaji: 'tsumetai (  ) o nomimasu.',
      options: [
        LessonChoiceOption.jp(text: 'ジュース', romaji: 'juusu'),
        LessonChoiceOption.jp(text: 'パン', romaji: 'pan'),
        LessonChoiceOption.jp(text: 'カレー', romaji: 'karee'),
        LessonChoiceOption.jp(text: 'ケーキ', romaji: 'keeki'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'のみます (minum) cocok dengan minuman ジュース (jus).',
        en: 'のみます (drink) pairs with a beverage: ジュース (juice).',
      ),
      needsReview: true,
    ),
    // 3. orthography
    LessonExercise(
      id: 'u2_lw_s1_q3',
      unitId: 2,
      lessonId: 'loanwords',
      starTier: 1,
      type: LessonExerciseType.orthography,
      jlptType: ExamQuestionType.orthography,
      skill: LessonSkill.vocab,
      promptJp: 'けーき',
      promptText: BilingualText(id: 'Kue (keeki)', en: 'Cake (keeki)'),
      options: [
        LessonChoiceOption.jp(text: 'ケーキ'),
        LessonChoiceOption.jp(text: 'ケキ'),
        LessonChoiceOption.jp(text: 'ゲーキ'),
        LessonChoiceOption.jp(text: 'ケーギ'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Kue ditulis ケーキ dengan tanda bunyi panjang ー.',
        en: 'Cake is written ケーキ with the long vowel mark ー.',
      ),
      needsReview: true,
    ),
    // 4. fillBlank (grammar を)
    LessonExercise(
      id: 'u2_lw_s1_q4',
      unitId: 2,
      lessonId: 'loanwords',
      starTier: 1,
      type: LessonExerciseType.fillBlank,
      jlptType: ExamQuestionType.grammarForm,
      skill: LessonSkill.grammar,
      promptJp: 'ひるごはん に カレー（　　）たべました。',
      promptRomaji: 'hirugohan ni karee (  ) tabemashita.',
      options: [
        LessonChoiceOption.jp(text: 'を', romaji: 'o'),
        LessonChoiceOption.jp(text: 'へ', romaji: 'e'),
        LessonChoiceOption.jp(text: 'の', romaji: 'no'),
        LessonChoiceOption.jp(text: 'で', romaji: 'de'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'カレー adalah objek langsung dari たべました (makan), memakai を.',
        en: 'カレー is the direct object of たべました (ate), using を.',
      ),
      needsReview: true,
    ),
    // 5. matchPairs
    LessonExercise(
      id: 'u2_lw_s1_q5',
      unitId: 2,
      lessonId: 'loanwords',
      starTier: 1,
      type: LessonExerciseType.matchPairs,
      jlptType: ExamQuestionType.paraphrase,
      skill: LessonSkill.vocab,
      matchPairs: [
        MatchPairItem.wordMeaning(
          id: 'p1',
          leftJp: 'パン',
          leftRomaji: 'pan',
          meaning: BilingualText(id: 'Roti', en: 'Bread'),
        ),
        MatchPairItem.wordMeaning(
          id: 'p2',
          leftJp: 'カレー',
          leftRomaji: 'karee',
          meaning: BilingualText(id: 'Kari', en: 'Curry'),
        ),
        MatchPairItem.wordMeaning(
          id: 'p3',
          leftJp: 'ケーキ',
          leftRomaji: 'keeki',
          meaning: BilingualText(id: 'Kue', en: 'Cake'),
        ),
        MatchPairItem.wordMeaning(
          id: 'p4',
          leftJp: 'ジュース',
          leftRomaji: 'juusu',
          meaning: BilingualText(id: 'Jus', en: 'Juice'),
        ),
      ],
      explanation: BilingualText(
        id: 'Kosakata makanan dan minuman Katakana sangat sering muncul di N5.',
        en: 'Katakana food and drink words appear frequently on JLPT N5.',
      ),
      needsReview: true,
    ),
    // 6. dialogBlank
    LessonExercise(
      id: 'u2_lw_s1_q6',
      unitId: 2,
      lessonId: 'loanwords',
      starTier: 1,
      type: LessonExerciseType.dialogBlank,
      jlptType: ExamQuestionType.contextVocab,
      skill: LessonSkill.vocab,
      dialogTurns: [
        DialogTurn(
          speaker: 'Mochi',
          isMochi: true,
          textJp: 'まいあさ なに を のみます か。',
          romaji: 'maiasa nani o nomimasu ka.',
        ),
        DialogTurn(
          speaker: 'Aoi',
          textJp: 'あたたかい（　　）を のみます。',
          romaji: 'atatakai (  ) o nomimasu.',
        ),
      ],
      options: [
        LessonChoiceOption.jp(text: 'コーヒー', romaji: 'koohii'),
        LessonChoiceOption.jp(text: 'パン', romaji: 'pan'),
        LessonChoiceOption.jp(text: 'ケーキ', romaji: 'keeki'),
        LessonChoiceOption.jp(text: 'カレー', romaji: 'karee'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Minuman hangat (あたたかい ... を のみます) adalah コーヒー (kopi).',
        en: 'A warm drink (あたたかい ... を のみます) is コーヒー (coffee).',
      ),
      needsReview: true,
    ),
    // 7. orthography
    LessonExercise(
      id: 'u2_lw_s1_q7',
      unitId: 2,
      lessonId: 'loanwords',
      starTier: 1,
      type: LessonExerciseType.orthography,
      jlptType: ExamQuestionType.orthography,
      skill: LessonSkill.vocab,
      promptJp: 'じゅーす',
      promptText: BilingualText(id: 'Jus (juusu)', en: 'Juice (juusu)'),
      options: [
        LessonChoiceOption.jp(text: 'ジュース'),
        LessonChoiceOption.jp(text: 'ジユース'),
        LessonChoiceOption.jp(text: 'シュース'),
        LessonChoiceOption.jp(text: 'ジュス'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Jus ditulis ジュース dengan ジ, ュ kecil, dan tanda panjang ー.',
        en: 'Juice is written ジュース with ジ, small ュ, and long mark ー.',
      ),
      needsReview: true,
    ),
    // 8. chooseMeaning
    LessonExercise(
      id: 'u2_lw_s1_q8',
      unitId: 2,
      lessonId: 'loanwords',
      starTier: 1,
      type: LessonExerciseType.chooseMeaning,
      jlptType: ExamQuestionType.paraphrase,
      skill: LessonSkill.vocab,
      promptJp: 'パン',
      promptRomaji: 'pan',
      options: [
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Roti', en: 'Bread'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Pena', en: 'Pen'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Kari', en: 'Curry'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Kopi', en: 'Coffee'),
        ),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'パン (pan) diserap dari bahasa Portugis "pão" yang berarti roti.',
        en: 'パン (pan) comes from Portuguese "pão", meaning bread.',
      ),
      needsReview: true,
    ),
    // 9. fillBlank (vocab)
    LessonExercise(
      id: 'u2_lw_s1_q9',
      unitId: 2,
      lessonId: 'loanwords',
      starTier: 1,
      type: LessonExerciseType.fillBlank,
      jlptType: ExamQuestionType.contextVocab,
      skill: LessonSkill.vocab,
      promptJp: 'たんじょうび に あまい（　　）を たべます。',
      promptRomaji: 'tanjoubi ni amai (  ) o tabemasu.',
      options: [
        LessonChoiceOption.jp(text: 'ケーキ', romaji: 'keeki'),
        LessonChoiceOption.jp(text: 'コーヒー', romaji: 'koohii'),
        LessonChoiceOption.jp(text: 'ジュース', romaji: 'juusu'),
        LessonChoiceOption.jp(text: 'カメラ', romaji: 'kamera'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Makanan manis di hari ulang tahun (たんじょうび) adalah ケーキ (kue).',
        en: 'A sweet food eaten on a birthday (たんじょうび) is ケーキ (cake).',
      ),
      needsReview: true,
    ),
    // 10. wordBank
    LessonExercise(
      id: 'u2_lw_s1_q10',
      unitId: 2,
      lessonId: 'loanwords',
      starTier: 1,
      type: LessonExerciseType.wordBank,
      jlptType: ExamQuestionType.sentenceStar,
      skill: LessonSkill.grammar,
      wordBank: WordBankConfig(
        promptMeaning: BilingualText(
          id: 'Saya minum kopi di pagi hari.',
          en: 'I drink coffee in the morning.',
        ),
        suffixJp: '。',
        correctSequence: [
          WordBankToken(id: 't1', surfaceJp: 'あさ', romaji: 'asa'),
          WordBankToken(id: 't2', surfaceJp: 'コーヒー', romaji: 'koohii'),
          WordBankToken(id: 't3', surfaceJp: 'を', romaji: 'o'),
          WordBankToken(id: 't4', surfaceJp: 'のみます', romaji: 'nomimasu'),
        ],
        distractors: [
          WordBankToken(id: 'd1', surfaceJp: 'で', romaji: 'de'),
        ],
      ),
      explanation: BilingualText(
        id: 'Susunan tepat: あさ コーヒー を のみます。',
        en: 'Correct order: あさ コーヒー を のみます。',
      ),
      needsReview: true,
    ),
  ],
);

// =============================================================================
// STAR 2: Shops & Dining (レストラン, スーパー, デパート, コンビニ, メニュー) + で
// =============================================================================
const LessonStarSession _loanwordsStar2 = LessonStarSession(
  starTier: 2,
  exercises: [
    LessonExercise(
      id: 'u2_lw_s2_intro',
      unitId: 2,
      lessonId: 'loanwords',
      starTier: 2,
      type: LessonExerciseType.introCard,
      skill: LessonSkill.vocab,
      introItems: [
        VocabIntroItem(
          kana: 'レストラン',
          romaji: 'resutoran',
          meaning: BilingualText(id: 'Restoran', en: 'Restaurant'),
          exampleJp: 'レストラン で ひるごはん を たべます。',
          exampleRomaji: 'resutoran de hirugohan o tabemasu.',
          exampleMeaning: BilingualText(
            id: 'Makan siang di restoran.',
            en: 'Eat lunch at a restaurant.',
          ),
        ),
        VocabIntroItem(
          kana: 'スーパー',
          romaji: 'suupaa',
          meaning: BilingualText(id: 'Supermarket', en: 'Supermarket'),
        ),
        VocabIntroItem(
          kana: 'デパート',
          romaji: 'depaato',
          meaning: BilingualText(id: 'Toserba / Department store', en: 'Department store'),
        ),
        VocabIntroItem(
          kana: 'コンビニ',
          romaji: 'konbini',
          meaning: BilingualText(id: 'Minimarket', en: 'Convenience store'),
        ),
        VocabIntroItem(
          kana: 'メニュー',
          romaji: 'menyuu',
          meaning: BilingualText(id: 'Menu', en: 'Menu'),
          exampleJp: 'メニュー を ください。',
          exampleRomaji: 'menyuu o kudasai.',
          exampleMeaning: BilingualText(
            id: 'Tolong berikan menunya.',
            en: 'Please give me the menu.',
          ),
        ),
      ],
      needsReview: true,
    ),
    LessonExercise(
      id: 'u2_lw_s2_tip',
      unitId: 2,
      lessonId: 'loanwords',
      starTier: 2,
      type: LessonExerciseType.grammarTip,
      skill: LessonSkill.grammar,
      grammarTip: GrammarTipContent(
        title: BilingualText(
          id: 'Partikel で untuk Lokasi Aktivitas',
          en: 'Particle で for Place of Action',
        ),
        summary: BilingualText(
          id: 'Gunakan で setelah tempat ketika terjadi tindakan di sana, misalnya スーパー で パン を かいます (membeli roti di supermarket).',
          en: 'Use で after a place where an action happens, e.g., スーパー で パン を かいます (buy bread at the supermarket).',
        ),
        exampleJp: 'スーパー で パン を かいます。',
        exampleRomaji: 'suupaa de pan o kaimasu.',
        exampleMeaning: BilingualText(
          id: 'Membeli roti di supermarket.',
          en: 'Buy bread at the supermarket.',
        ),
      ),
      needsReview: true,
    ),
    // 1. chooseMeaning
    LessonExercise(
      id: 'u2_lw_s2_q1',
      unitId: 2,
      lessonId: 'loanwords',
      starTier: 2,
      type: LessonExerciseType.chooseMeaning,
      jlptType: ExamQuestionType.paraphrase,
      skill: LessonSkill.vocab,
      promptJp: 'デパート',
      promptRomaji: 'depaato',
      options: [
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Toserba / Department store', en: 'Department store'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Restoran', en: 'Restaurant'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Minimarket', en: 'Convenience store'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Menu', en: 'Menu'),
        ),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'デパート (depaato) adalah kependekan dari "department store".',
        en: 'デパート (depaato) is short for "department store".',
      ),
      needsReview: true,
    ),
    // 2. fillBlank (grammar で)
    LessonExercise(
      id: 'u2_lw_s2_q2',
      unitId: 2,
      lessonId: 'loanwords',
      starTier: 2,
      type: LessonExerciseType.fillBlank,
      jlptType: ExamQuestionType.grammarForm,
      skill: LessonSkill.grammar,
      promptJp: 'スーパー（　　）ジュース を かいます。',
      promptRomaji: 'suupaa (  ) juusu o kaimasu.',
      options: [
        LessonChoiceOption.jp(text: 'で', romaji: 'de'),
        LessonChoiceOption.jp(text: 'へ', romaji: 'e'),
        LessonChoiceOption.jp(text: 'を', romaji: 'o'),
        LessonChoiceOption.jp(text: 'の', romaji: 'no'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Lokasi kegiatan membeli (かいます) ditandai dengan partikel で.',
        en: 'The location where buying (かいます) takes place uses particle で.',
      ),
      needsReview: true,
    ),
    // 3. orthography
    LessonExercise(
      id: 'u2_lw_s2_q3',
      unitId: 2,
      lessonId: 'loanwords',
      starTier: 2,
      type: LessonExerciseType.orthography,
      jlptType: ExamQuestionType.orthography,
      skill: LessonSkill.vocab,
      promptJp: 'れすとらん',
      promptText: BilingualText(
        id: 'Restoran (resutoran)',
        en: 'Restaurant (resutoran)',
      ),
      options: [
        LessonChoiceOption.jp(text: 'レストラン'),
        LessonChoiceOption.jp(text: 'レスドラン'),
        LessonChoiceOption.jp(text: 'レストワン'),
        LessonChoiceOption.jp(text: 'レストラソ'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Restoran ditulis レストラン dengan akhiran ン (bukan ソ).',
        en: 'Restaurant is written レストラン ending with ン (not ソ).',
      ),
      needsReview: true,
    ),
    // 4. dialogBlank
    LessonExercise(
      id: 'u2_lw_s2_q4',
      unitId: 2,
      lessonId: 'loanwords',
      starTier: 2,
      type: LessonExerciseType.dialogBlank,
      jlptType: ExamQuestionType.contextVocab,
      skill: LessonSkill.vocab,
      dialogTurns: [
        DialogTurn(
          speaker: 'Staff',
          textJp: 'いらっしゃいませ。',
          romaji: 'irasshaimase.',
        ),
        DialogTurn(
          speaker: 'Mochi',
          isMochi: true,
          textJp: 'すみません、（　　）を みせて ください。',
          romaji: 'sumimasen, (  ) o misete kudasai.',
        ),
      ],
      options: [
        LessonChoiceOption.jp(text: 'メニュー', romaji: 'menyuu'),
        LessonChoiceOption.jp(text: 'スーパー', romaji: 'suupaa'),
        LessonChoiceOption.jp(text: 'コンビニ', romaji: 'konbini'),
        LessonChoiceOption.jp(text: 'デパート', romaji: 'depaato'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Di restoran, kita meminta melihat メニュー (menu).',
        en: 'At a restaurant, you ask to see the メニュー (menu).',
      ),
      needsReview: true,
    ),
    // 5. matchPairs
    LessonExercise(
      id: 'u2_lw_s2_q5',
      unitId: 2,
      lessonId: 'loanwords',
      starTier: 2,
      type: LessonExerciseType.matchPairs,
      jlptType: ExamQuestionType.paraphrase,
      skill: LessonSkill.vocab,
      matchPairs: [
        MatchPairItem.wordMeaning(
          id: 'p1',
          leftJp: 'レストラン',
          leftRomaji: 'resutoran',
          meaning: BilingualText(id: 'Restoran', en: 'Restaurant'),
        ),
        MatchPairItem.wordMeaning(
          id: 'p2',
          leftJp: 'スーパー',
          leftRomaji: 'suupaa',
          meaning: BilingualText(id: 'Supermarket', en: 'Supermarket'),
        ),
        MatchPairItem.wordMeaning(
          id: 'p3',
          leftJp: 'コンビニ',
          leftRomaji: 'konbini',
          meaning: BilingualText(id: 'Minimarket', en: 'Convenience store'),
        ),
        MatchPairItem.wordMeaning(
          id: 'p4',
          leftJp: 'メニュー',
          leftRomaji: 'menyuu',
          meaning: BilingualText(id: 'Menu', en: 'Menu'),
        ),
      ],
      explanation: BilingualText(
        id: 'Kenali tempat belanja dan makan dalam Katakana.',
        en: 'Recognize common shopping and dining Katakana terms.',
      ),
      needsReview: true,
    ),
    // 6. fillBlank (vocab)
    LessonExercise(
      id: 'u2_lw_s2_q6',
      unitId: 2,
      lessonId: 'loanwords',
      starTier: 2,
      type: LessonExerciseType.fillBlank,
      jlptType: ExamQuestionType.contextVocab,
      skill: LessonSkill.vocab,
      promptJp: 'よる は えき の ちかく の（　　）で パン を かいます。',
      promptRomaji: 'yoru wa eki no chikaku no (  ) de pan o kaimasu.',
      options: [
        LessonChoiceOption.jp(text: 'コンビニ', romaji: 'konbini'),
        LessonChoiceOption.jp(text: 'メニュー', romaji: 'menyuu'),
        LessonChoiceOption.jp(text: 'テーブル', romaji: 'teeburu'),
        LessonChoiceOption.jp(text: 'トイレ', romaji: 'toire'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Membeli roti di malam hari dekat stasiun cocok di コンビニ (minimarket).',
        en: 'Buying bread at night near the station fits コンビニ (convenience store).',
      ),
      needsReview: true,
    ),
    // 7. orthography
    LessonExercise(
      id: 'u2_lw_s2_q7',
      unitId: 2,
      lessonId: 'loanwords',
      starTier: 2,
      type: LessonExerciseType.orthography,
      jlptType: ExamQuestionType.orthography,
      skill: LessonSkill.vocab,
      promptJp: 'めにゅー',
      promptText: BilingualText(id: 'Menu (menyuu)', en: 'Menu (menyuu)'),
      options: [
        LessonChoiceOption.jp(text: 'メニュー'),
        LessonChoiceOption.jp(text: 'メニユー'),
        LessonChoiceOption.jp(text: 'メニュ'),
        LessonChoiceOption.jp(text: 'ヌニュー'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Menu ditulis メニュー dengan ュ kecil dan tanda panjang ー.',
        en: 'Menu is written メニュー with small ュ and long vowel mark ー.',
      ),
      needsReview: true,
    ),
    // 8. chooseMeaning
    LessonExercise(
      id: 'u2_lw_s2_q8',
      unitId: 2,
      lessonId: 'loanwords',
      starTier: 2,
      type: LessonExerciseType.chooseMeaning,
      jlptType: ExamQuestionType.paraphrase,
      skill: LessonSkill.vocab,
      promptJp: 'スーパー',
      promptRomaji: 'suupaa',
      options: [
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Supermarket', en: 'Supermarket'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Toserba', en: 'Department store'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Restoran', en: 'Restaurant'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Hotel', en: 'Hotel'),
        ),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'スーパー (suupaa) adalah singkatan dari "supermarket".',
        en: 'スーパー (suupaa) is short for "supermarket".',
      ),
      needsReview: true,
    ),
    // 9. fillBlank (grammar で)
    LessonExercise(
      id: 'u2_lw_s2_q9',
      unitId: 2,
      lessonId: 'loanwords',
      starTier: 2,
      type: LessonExerciseType.fillBlank,
      jlptType: ExamQuestionType.grammarForm,
      skill: LessonSkill.grammar,
      promptJp: 'デパート（　　）シャツ を かいました。',
      promptRomaji: 'depaato (  ) shatsu o kaimashita.',
      options: [
        LessonChoiceOption.jp(text: 'で', romaji: 'de'),
        LessonChoiceOption.jp(text: 'を', romaji: 'o'),
        LessonChoiceOption.jp(text: 'へ', romaji: 'e'),
        LessonChoiceOption.jp(text: 'は', romaji: 'wa'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Kegiatan berbelanja di デパート menggunakan partikel lokasi で.',
        en: 'Shopping at デパート uses the action-location particle で.',
      ),
      needsReview: true,
    ),
    // 10. wordBank
    LessonExercise(
      id: 'u2_lw_s2_q10',
      unitId: 2,
      lessonId: 'loanwords',
      starTier: 2,
      type: LessonExerciseType.wordBank,
      jlptType: ExamQuestionType.sentenceStar,
      skill: LessonSkill.grammar,
      wordBank: WordBankConfig(
        promptMeaning: BilingualText(
          id: 'Saya makan kari di restoran.',
          en: 'I eat curry at the restaurant.',
        ),
        suffixJp: '。',
        starSlotIndex: 2,
        correctSequence: [
          WordBankToken(id: 't1', surfaceJp: 'レストラン', romaji: 'resutoran'),
          WordBankToken(id: 't2', surfaceJp: 'で', romaji: 'de'),
          WordBankToken(id: 't3', surfaceJp: 'カレー', romaji: 'karee'),
          WordBankToken(id: 't4', surfaceJp: 'を', romaji: 'o'),
          WordBankToken(id: 't5', surfaceJp: 'たべます', romaji: 'tabemasu'),
        ],
        distractors: [
          WordBankToken(id: 'd1', surfaceJp: 'へ', romaji: 'e'),
        ],
      ),
      explanation: BilingualText(
        id: 'Susunan tepat: レストラン で カレー を たべます (posisi ★ = カレー).',
        en: 'Correct order: レストラン で カレー を たべます (★ slot = カレー).',
      ),
      needsReview: true,
    ),
  ],
);

// =============================================================================
// STAR 3: Hobbies & Events (スポーツ, テニス, パーティー, プレゼント, クラス) + と
// =============================================================================
const LessonStarSession _loanwordsStar3 = LessonStarSession(
  starTier: 3,
  exercises: [
    LessonExercise(
      id: 'u2_lw_s3_intro',
      unitId: 2,
      lessonId: 'loanwords',
      starTier: 3,
      type: LessonExerciseType.introCard,
      skill: LessonSkill.vocab,
      introItems: [
        VocabIntroItem(
          kana: 'スポーツ',
          romaji: 'supootsu',
          meaning: BilingualText(id: 'Olahraga', en: 'Sports'),
          exampleJp: 'わたし は スポーツ が すき です。',
          exampleRomaji: 'watashi wa supootsu ga suki desu.',
          exampleMeaning: BilingualText(
            id: 'Saya suka olahraga.',
            en: 'I like sports.',
          ),
        ),
        VocabIntroItem(
          kana: 'テニス',
          romaji: 'tenisu',
          meaning: BilingualText(id: 'Tenis', en: 'Tennis'),
          exampleJp: 'ともだち と テニス を します。',
          exampleRomaji: 'tomodachi to tenisu o shimasu.',
          exampleMeaning: BilingualText(
            id: 'Bermain tenis bersama teman.',
            en: 'Play tennis with a friend.',
          ),
        ),
        VocabIntroItem(
          kana: 'パーティー',
          romaji: 'paatii',
          meaning: BilingualText(id: 'Pesta', en: 'Party'),
        ),
        VocabIntroItem(
          kana: 'プレゼント',
          romaji: 'purezento',
          meaning: BilingualText(id: 'Hadiah / Kado', en: 'Present / Gift'),
        ),
        VocabIntroItem(
          kana: 'クラス',
          romaji: 'kurasu',
          meaning: BilingualText(id: 'Kelas', en: 'Class'),
        ),
      ],
      needsReview: true,
    ),
    LessonExercise(
      id: 'u2_lw_s3_tip',
      unitId: 2,
      lessonId: 'loanwords',
      starTier: 3,
      type: LessonExerciseType.grammarTip,
      skill: LessonSkill.grammar,
      grammarTip: GrammarTipContent(
        title: BilingualText(
          id: 'Partikel と ("dan" / "bersama")',
          en: 'Particle と ("and" / "with")',
        ),
        summary: BilingualText(
          id: 'Partikel と menghubungkan dua benda (パン と コーヒー) atau menyatakan melakukan sesuatu bersama seseorang (ともだち と テニス を します).',
          en: 'Particle と connects nouns (パン と コーヒー) or means doing something with someone (ともだち と テニス を します).',
        ),
        exampleJp: 'ともだち と テニス を します。',
        exampleRomaji: 'tomodachi to tenisu o shimasu.',
        exampleMeaning: BilingualText(
          id: 'Bermain tenis bersama teman.',
          en: 'Play tennis with a friend.',
        ),
      ),
      needsReview: true,
    ),
    // 1. chooseMeaning
    LessonExercise(
      id: 'u2_lw_s3_q1',
      unitId: 2,
      lessonId: 'loanwords',
      starTier: 3,
      type: LessonExerciseType.chooseMeaning,
      jlptType: ExamQuestionType.paraphrase,
      skill: LessonSkill.vocab,
      promptJp: 'プレゼント',
      promptRomaji: 'purezento',
      options: [
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Hadiah / Kado', en: 'Present / Gift'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Pesta', en: 'Party'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Kelas', en: 'Class'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Olahraga', en: 'Sports'),
        ),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'プレゼント (purezento) berarti hadiah/kado.',
        en: 'プレゼント (purezento) means present/gift.',
      ),
      needsReview: true,
    ),
    // 2. fillBlank (grammar と)
    LessonExercise(
      id: 'u2_lw_s3_q2',
      unitId: 2,
      lessonId: 'loanwords',
      starTier: 3,
      type: LessonExerciseType.fillBlank,
      jlptType: ExamQuestionType.grammarForm,
      skill: LessonSkill.grammar,
      promptJp: 'にちようび に ともだち（　　）テニス を します。',
      promptRomaji: 'nichiyoubi ni tomodachi (  ) tenisu o shimasu.',
      options: [
        LessonChoiceOption.jp(text: 'と', romaji: 'to'),
        LessonChoiceOption.jp(text: 'を', romaji: 'o'),
        LessonChoiceOption.jp(text: 'へ', romaji: 'e'),
        LessonChoiceOption.jp(text: 'の', romaji: 'no'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Partikel と setelah orang berarti "bersama": ともだち と (bersama teman).',
        en: 'Particle と after a person means "with": ともだち と (with a friend).',
      ),
      needsReview: true,
    ),
    // 3. orthography
    LessonExercise(
      id: 'u2_lw_s3_q3',
      unitId: 2,
      lessonId: 'loanwords',
      starTier: 3,
      type: LessonExerciseType.orthography,
      jlptType: ExamQuestionType.orthography,
      skill: LessonSkill.vocab,
      promptJp: 'すぽーつ',
      promptText: BilingualText(
        id: 'Olahraga (supootsu)',
        en: 'Sports (supootsu)',
      ),
      options: [
        LessonChoiceOption.jp(text: 'スポーツ'),
        LessonChoiceOption.jp(text: 'スボーツ'),
        LessonChoiceOption.jp(text: 'スポツ'),
        LessonChoiceOption.jp(text: 'スポーシ'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Olahraga ditulis スポーツ dengan ポ (handakuten) dan ー.',
        en: 'Sports is written スポーツ with ポ (handakuten) and ー.',
      ),
      needsReview: true,
    ),
    // 4. fillBlank (vocab)
    LessonExercise(
      id: 'u2_lw_s3_q4',
      unitId: 2,
      lessonId: 'loanwords',
      starTier: 3,
      type: LessonExerciseType.fillBlank,
      jlptType: ExamQuestionType.contextVocab,
      skill: LessonSkill.vocab,
      promptJp: 'ともだち の たんじょうび に（　　）を あげます。',
      promptRomaji: 'tomodachi no tanjoubi ni (  ) o agemasu.',
      options: [
        LessonChoiceOption.jp(text: 'プレゼント', romaji: 'purezento'),
        LessonChoiceOption.jp(text: 'クラス', romaji: 'kurasu'),
        LessonChoiceOption.jp(text: 'スポーツ', romaji: 'supootsu'),
        LessonChoiceOption.jp(text: 'テニス', romaji: 'tenisu'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Pada hari ulang tahun teman, kita memberi プレゼント (hadiah).',
        en: 'On a friend\'s birthday, you give a プレゼント (present).',
      ),
      needsReview: true,
    ),
    // 5. matchPairs
    LessonExercise(
      id: 'u2_lw_s3_q5',
      unitId: 2,
      lessonId: 'loanwords',
      starTier: 3,
      type: LessonExerciseType.matchPairs,
      jlptType: ExamQuestionType.paraphrase,
      skill: LessonSkill.vocab,
      matchPairs: [
        MatchPairItem.wordMeaning(
          id: 'p1',
          leftJp: 'スポーツ',
          leftRomaji: 'supootsu',
          meaning: BilingualText(id: 'Olahraga', en: 'Sports'),
        ),
        MatchPairItem.wordMeaning(
          id: 'p2',
          leftJp: 'テニス',
          leftRomaji: 'tenisu',
          meaning: BilingualText(id: 'Tenis', en: 'Tennis'),
        ),
        MatchPairItem.wordMeaning(
          id: 'p3',
          leftJp: 'パーティー',
          leftRomaji: 'paatii',
          meaning: BilingualText(id: 'Pesta', en: 'Party'),
        ),
        MatchPairItem.wordMeaning(
          id: 'p4',
          leftJp: 'クラス',
          leftRomaji: 'kurasu',
          meaning: BilingualText(id: 'Kelas', en: 'Class'),
        ),
      ],
      explanation: BilingualText(
        id: 'Cocokkan kosakata hobi dan aktivitas Katakana.',
        en: 'Match Katakana hobby and activity words.',
      ),
      needsReview: true,
    ),
    // 6. dialogBlank
    LessonExercise(
      id: 'u2_lw_s3_q6',
      unitId: 2,
      lessonId: 'loanwords',
      starTier: 3,
      type: LessonExerciseType.dialogBlank,
      jlptType: ExamQuestionType.contextVocab,
      skill: LessonSkill.vocab,
      dialogTurns: [
        DialogTurn(
          speaker: 'Mochi',
          isMochi: true,
          textJp: 'どんな（　　）が すき です か。',
          romaji: 'donna (  ) ga suki desu ka.',
        ),
        DialogTurn(
          speaker: 'Ren',
          textJp: 'テニス が すき です。',
          romaji: 'tenisu ga suki desu.',
        ),
      ],
      options: [
        LessonChoiceOption.jp(text: 'スポーツ', romaji: 'supootsu'),
        LessonChoiceOption.jp(text: 'パーティー', romaji: 'paatii'),
        LessonChoiceOption.jp(text: 'プレゼント', romaji: 'purezento'),
        LessonChoiceOption.jp(text: 'メニュー', romaji: 'menyuu'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Karena jawabannya テニス (tenis), pertanyaannya tentang スポーツ (olahraga).',
        en: 'Since the answer is テニス (tennis), the question asks about スポーツ (sports).',
      ),
      needsReview: true,
    ),
    // 7. orthography
    LessonExercise(
      id: 'u2_lw_s3_q7',
      unitId: 2,
      lessonId: 'loanwords',
      starTier: 3,
      type: LessonExerciseType.orthography,
      jlptType: ExamQuestionType.orthography,
      skill: LessonSkill.vocab,
      promptJp: 'ぱーてぃー',
      promptText: BilingualText(id: 'Pesta (paatii)', en: 'Party (paatii)'),
      options: [
        LessonChoiceOption.jp(text: 'パーティー'),
        LessonChoiceOption.jp(text: 'バーティー'),
        LessonChoiceOption.jp(text: 'パーテイ'),
        LessonChoiceOption.jp(text: 'パティ'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Pesta ditulis パーティー dengan パ, ティ (テ + ィ kecil), dan dua ー.',
        en: 'Party is written パーティー with パ, ティ (テ + small ィ), and two ー.',
      ),
      needsReview: true,
    ),
    // 8. chooseMeaning
    LessonExercise(
      id: 'u2_lw_s3_q8',
      unitId: 2,
      lessonId: 'loanwords',
      starTier: 3,
      type: LessonExerciseType.chooseMeaning,
      jlptType: ExamQuestionType.paraphrase,
      skill: LessonSkill.vocab,
      promptJp: 'クラス',
      promptRomaji: 'kurasu',
      options: [
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Kelas', en: 'Class'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Kopi', en: 'Coffee'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Kari', en: 'Curry'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Kamera', en: 'Camera'),
        ),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'クラス (kurasu) berarti kelas.',
        en: 'クラス (kurasu) means class.',
      ),
      needsReview: true,
    ),
    // 9. fillBlank (grammar と connecting nouns)
    LessonExercise(
      id: 'u2_lw_s3_q9',
      unitId: 2,
      lessonId: 'loanwords',
      starTier: 3,
      type: LessonExerciseType.fillBlank,
      jlptType: ExamQuestionType.grammarForm,
      skill: LessonSkill.grammar,
      promptJp: 'パーティー で ケーキ（　　）ジュース を たのしみました。',
      promptRomaji: 'paatii de keeki (  ) juusu o tanoshimimashita.',
      options: [
        LessonChoiceOption.jp(text: 'と', romaji: 'to'),
        LessonChoiceOption.jp(text: 'へ', romaji: 'e'),
        LessonChoiceOption.jp(text: 'を', romaji: 'o'),
        LessonChoiceOption.jp(text: 'は', romaji: 'wa'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Partikel と menghubungkan dua kata benda: ケーキ と ジュース (kue dan jus).',
        en: 'Particle と connects two nouns: ケーキ と ジュース (cake and juice).',
      ),
      needsReview: true,
    ),
    // 10. wordBank (star slot)
    LessonExercise(
      id: 'u2_lw_s3_q10',
      unitId: 2,
      lessonId: 'loanwords',
      starTier: 3,
      type: LessonExerciseType.wordBank,
      jlptType: ExamQuestionType.sentenceStar,
      skill: LessonSkill.grammar,
      wordBank: WordBankConfig(
        promptMeaning: BilingualText(
          id: 'Saya bermain tenis bersama teman.',
          en: 'I play tennis with a friend.',
        ),
        suffixJp: '。',
        starSlotIndex: 2,
        correctSequence: [
          WordBankToken(id: 't1', surfaceJp: 'ともだち', romaji: 'tomodachi'),
          WordBankToken(id: 't2', surfaceJp: 'と', romaji: 'to'),
          WordBankToken(id: 't3', surfaceJp: 'テニス', romaji: 'tenisu'),
          WordBankToken(id: 't4', surfaceJp: 'を', romaji: 'o'),
          WordBankToken(id: 't5', surfaceJp: 'します', romaji: 'shimasu'),
        ],
        distractors: [
          WordBankToken(id: 'd1', surfaceJp: 'の', romaji: 'no'),
        ],
      ),
      explanation: BilingualText(
        id: 'Susunan tepat: ともだち と テニス を します (posisi ★ = テニス).',
        en: 'Correct order: ともだち と テニス を します (★ slot = テニス).',
      ),
      needsReview: true,
    ),
  ],
);
