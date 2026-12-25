import '../../simulation/simulation_models.dart';
import '../lesson_models.dart';

/// Pilot Unit 1 Lesson 5: Daily Greetings (`greetings`, `u1_greet_stars`).
///
/// Pure JLPT N5 greetings & everyday expressions (all original, marked
/// `needsReview: true` for debug-only preview until user review).
const LessonDefinition unit1GreetingsLesson = LessonDefinition(
  unitId: 1,
  lessonId: 'greetings',
  progressKey: 'u1_greet_stars',
  title: BilingualText(
    id: 'Salam Sehari-hari',
    en: 'Daily Greetings',
  ),
  starSessions: [
    _greetingsStar1,
    _greetingsStar2,
    _greetingsStar3,
  ],
);

// =============================================================================
// STAR 1: Time-of-Day Greetings & Thank You
// =============================================================================
const LessonStarSession _greetingsStar1 = LessonStarSession(
  starTier: 1,
  exercises: [
    LessonExercise(
      id: 'u1_gr_s1_intro',
      unitId: 1,
      lessonId: 'greetings',
      starTier: 1,
      type: LessonExerciseType.introCard,
      skill: LessonSkill.vocab,
      introItems: [
        VocabIntroItem(
          kana: 'おはよう',
          romaji: 'ohayou',
          meaning: BilingualText(
            id: 'Selamat pagi (akrab)',
            en: 'Good morning (casual)',
          ),
          exampleJp: 'おはようございます。',
          exampleRomaji: 'ohayou gozaimasu.',
          exampleMeaning: BilingualText(
            id: 'Selamat pagi (sopan).',
            en: 'Good morning (polite).',
          ),
        ),
        VocabIntroItem(
          kana: 'こんにちは',
          romaji: 'konnichiwa',
          meaning: BilingualText(
            id: 'Selamat siang / Halo',
            en: 'Good afternoon / Hello',
          ),
          exampleJp: 'せんせい、こんにちは。',
          exampleRomaji: 'sensei, konnichiwa.',
          exampleMeaning: BilingualText(
            id: 'Halo, Guru.',
            en: 'Hello, Teacher.',
          ),
        ),
        VocabIntroItem(
          kana: 'こんばんは',
          romaji: 'konbanwa',
          meaning: BilingualText(
            id: 'Selamat malam',
            en: 'Good evening',
          ),
        ),
        VocabIntroItem(
          kana: 'おやすみなさい',
          romaji: 'oyasuminasai',
          meaning: BilingualText(
            id: 'Selamat tidur',
            en: 'Good night',
          ),
        ),
        VocabIntroItem(
          kana: 'ありがとう',
          romaji: 'arigatou',
          meaning: BilingualText(
            id: 'Terima kasih',
            en: 'Thank you',
          ),
          exampleJp: 'ありがとうございます。',
          exampleRomaji: 'arigatou gozaimasu.',
          exampleMeaning: BilingualText(
            id: 'Terima kasih banyak (sopan).',
            en: 'Thank you very much (polite).',
          ),
        ),
      ],
      needsReview: true,
    ),
    LessonExercise(
      id: 'u1_gr_s1_tip',
      unitId: 1,
      lessonId: 'greetings',
      starTier: 1,
      type: LessonExerciseType.grammarTip,
      skill: LessonSkill.grammar,
      grammarTip: GrammarTipContent(
        title: BilingualText(
          id: 'Menambahkan ございます agar Sopan',
          en: 'Adding ございます for Politeness',
        ),
        summary: BilingualText(
          id: 'Tambahkan ございます setelah おはよう atau ありがとう saat berbicara kepada guru atau orang yang lebih tua.',
          en: 'Add ございます after おはよう or ありがとう when speaking to teachers or elders.',
        ),
        exampleJp: 'おはようございます。ありがとうございます。',
        exampleRomaji: 'ohayou gozaimasu. arigatou gozaimasu.',
        exampleMeaning: BilingualText(
          id: 'Selamat pagi. Terima kasih banyak.',
          en: 'Good morning. Thank you very much.',
        ),
      ),
      needsReview: true,
    ),
    LessonExercise(
      id: 'u1_gr_s1_q1',
      unitId: 1,
      lessonId: 'greetings',
      starTier: 1,
      type: LessonExerciseType.chooseMeaning,
      jlptType: ExamQuestionType.paraphrase,
      skill: LessonSkill.vocab,
      promptJp: 'おはようございます',
      promptRomaji: 'ohayou gozaimasu',
      options: [
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Selamat pagi (sopan)', en: 'Good morning (polite)'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Selamat tidur', en: 'Good night'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Selamat malam', en: 'Good evening'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Terima kasih', en: 'Thank you'),
        ),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'おはようございます adalah sapaan pagi hari yang sopan.',
        en: 'おはようございます is the polite morning greeting.',
      ),
      needsReview: true,
    ),
    LessonExercise(
      id: 'u1_gr_s1_q2',
      unitId: 1,
      lessonId: 'greetings',
      starTier: 1,
      type: LessonExerciseType.orthography,
      jlptType: ExamQuestionType.orthography,
      skill: LessonSkill.vocab,
      promptText: BilingualText(
        id: 'Selamat siang / Halo',
        en: 'Good afternoon / Hello',
      ),
      options: [
        LessonChoiceOption.jp(text: 'こんにちは'),
        LessonChoiceOption.jp(text: 'こんばんは'),
        LessonChoiceOption.jp(text: 'おはよう'),
        LessonChoiceOption.jp(text: 'ありがとう'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'こんにちは ditulis dengan akhiran は yang dibaca "wa".',
        en: 'こんにちは ends with は, pronounced "wa".',
      ),
      needsReview: true,
    ),
    LessonExercise(
      id: 'u1_gr_s1_q3',
      unitId: 1,
      lessonId: 'greetings',
      starTier: 1,
      type: LessonExerciseType.fillBlank,
      jlptType: ExamQuestionType.contextVocab,
      skill: LessonSkill.vocab,
      promptJp: 'よる、ねる まえ に「（　　）」と いいます。',
      promptRomaji: 'yoru, neru mae ni "(    )" to iimasu.',
      options: [
        LessonChoiceOption.jp(text: 'おやすみなさい', romaji: 'oyasuminasai'),
        LessonChoiceOption.jp(text: 'おはようございます', romaji: 'ohayou gozaimasu'),
        LessonChoiceOption.jp(text: 'こんにちは', romaji: 'konnichiwa'),
        LessonChoiceOption.jp(text: 'ありがとうございます', romaji: 'arigatou gozaimasu'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Sebelum tidur malam (ねる まえ に), ucapkan おやすみなさい.',
        en: 'Before going to sleep at night (ねる まえ に), say おやすみなさい.',
      ),
      needsReview: true,
    ),
    LessonExercise(
      id: 'u1_gr_s1_q4',
      unitId: 1,
      lessonId: 'greetings',
      starTier: 1,
      type: LessonExerciseType.matchPairs,
      jlptType: ExamQuestionType.paraphrase,
      skill: LessonSkill.vocab,
      matchPairs: [
        MatchPairItem.wordMeaning(
          id: 'p_morning',
          leftJp: 'おはよう',
          leftRomaji: 'ohayou',
          meaning: BilingualText(id: 'Selamat pagi', en: 'Good morning'),
        ),
        MatchPairItem.wordMeaning(
          id: 'p_noon',
          leftJp: 'こんにちは',
          leftRomaji: 'konnichiwa',
          meaning: BilingualText(id: 'Selamat siang', en: 'Good afternoon'),
        ),
        MatchPairItem.wordMeaning(
          id: 'p_evening',
          leftJp: 'こんばんは',
          leftRomaji: 'konbanwa',
          meaning: BilingualText(id: 'Selamat malam', en: 'Good evening'),
        ),
        MatchPairItem.wordMeaning(
          id: 'p_thanks',
          leftJp: 'ありがとう',
          leftRomaji: 'arigatou',
          meaning: BilingualText(id: 'Terima kasih', en: 'Thank you'),
        ),
      ],
      explanation: BilingualText(
        id: 'Cocokkan sapaan pagi, siang, malam, dan terima kasih.',
        en: 'Match morning, afternoon, evening greetings, and thank you.',
      ),
      needsReview: true,
    ),
    LessonExercise(
      id: 'u1_gr_s1_q5',
      unitId: 1,
      lessonId: 'greetings',
      starTier: 1,
      type: LessonExerciseType.dialogBlank,
      jlptType: ExamQuestionType.textGrammar,
      skill: LessonSkill.grammar,
      dialogTurns: [
        DialogTurn(
          speaker: 'Mochi',
          isMochi: true,
          textJp: 'これ、どうぞ。',
          romaji: 'kore, douzo.',
          contextHint: BilingualText(
            id: 'Ini, silakan.',
            en: 'Here you go.',
          ),
        ),
        DialogTurn(
          speaker: 'ユキ',
          textJp: 'わあ、（　　）。',
          romaji: 'waa, (    ).',
        ),
      ],
      options: [
        LessonChoiceOption.jp(
          text: 'ありがとうございます',
          romaji: 'arigatou gozaimasu',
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
          text: 'おはようございます',
          romaji: 'ohayou gozaimasu',
        ),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Saat menerima sesuatu (どうぞ), balas dengan ありがとうございます.',
        en: 'When receiving something (どうぞ), reply with ありがとうございます.',
      ),
      needsReview: true,
    ),
    LessonExercise(
      id: 'u1_gr_s1_q6',
      unitId: 1,
      lessonId: 'greetings',
      starTier: 1,
      type: LessonExerciseType.wordBank,
      jlptType: ExamQuestionType.sentenceStar,
      skill: LessonSkill.grammar,
      wordBank: WordBankConfig(
        promptMeaning: BilingualText(
          id: 'Guru, selamat pagi (sopan).',
          en: 'Teacher, good morning (polite).',
        ),
        correctSequence: [
          WordBankToken(id: 't1', surfaceJp: 'せんせい、', romaji: 'sensei,'),
          WordBankToken(id: 't2', surfaceJp: 'おはよう', romaji: 'ohayou'),
          WordBankToken(id: 't3', surfaceJp: 'ございます', romaji: 'gozaimasu'),
        ],
        distractors: [
          WordBankToken(id: 'd1', surfaceJp: 'こんばんは', romaji: 'konbanwa'),
        ],
      ),
      explanation: BilingualText(
        id: 'Sapaan sopan kepada guru: せんせい、おはようございます.',
        en: 'Polite morning greeting to a teacher: せんせい、おはようございます.',
      ),
      needsReview: true,
    ),
    LessonExercise(
      id: 'u1_gr_s1_q7',
      unitId: 1,
      lessonId: 'greetings',
      starTier: 1,
      type: LessonExerciseType.chooseMeaning,
      jlptType: ExamQuestionType.paraphrase,
      skill: LessonSkill.vocab,
      promptJp: 'こんばんは',
      promptRomaji: 'konbanwa',
      options: [
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Selamat malam (bertemu)', en: 'Good evening'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Selamat pagi', en: 'Good morning'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Terima kasih', en: 'Thank you'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Selamat siang', en: 'Good afternoon'),
        ),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'こんばんは dipakai saat menyapa seseorang pada malam hari.',
        en: 'こんばんは is used when greeting someone in the evening.',
      ),
      needsReview: true,
    ),
    LessonExercise(
      id: 'u1_gr_s1_q8',
      unitId: 1,
      lessonId: 'greetings',
      starTier: 1,
      type: LessonExerciseType.orthography,
      jlptType: ExamQuestionType.orthography,
      skill: LessonSkill.vocab,
      promptText: BilingualText(
        id: 'Selamat tidur',
        en: 'Good night',
      ),
      options: [
        LessonChoiceOption.jp(text: 'おやすみなさい'),
        LessonChoiceOption.jp(text: 'おはよう'),
        LessonChoiceOption.jp(text: 'こんにちは'),
        LessonChoiceOption.jp(text: 'ありがとうございます'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'おやすみなさい berarti selamat tidur / selamat beristirahat.',
        en: 'おやすみなさい means good night.',
      ),
      needsReview: true,
    ),
    LessonExercise(
      id: 'u1_gr_s1_q9',
      unitId: 1,
      lessonId: 'greetings',
      starTier: 1,
      type: LessonExerciseType.fillBlank,
      jlptType: ExamQuestionType.contextVocab,
      skill: LessonSkill.vocab,
      promptJp: 'あさ、ともだち に「（　　）！」と いいます。',
      promptRomaji: 'asa, tomodachi ni "(    )!" to iimasu.',
      options: [
        LessonChoiceOption.jp(text: 'おはよう', romaji: 'ohayou'),
        LessonChoiceOption.jp(text: 'こんばんは', romaji: 'konbanwa'),
        LessonChoiceOption.jp(text: 'おやすみなさい', romaji: 'oyasuminasai'),
        LessonChoiceOption.jp(text: 'ありがとう', romaji: 'arigatou'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Kepada teman akrab di pagi hari (あさ), cukup ucapkan おはよう.',
        en: 'To a close friend in the morning (あさ), casual おはよう is natural.',
      ),
      needsReview: true,
    ),
    LessonExercise(
      id: 'u1_gr_s1_q10',
      unitId: 1,
      lessonId: 'greetings',
      starTier: 1,
      type: LessonExerciseType.miniReading,
      jlptType: ExamQuestionType.shortReading,
      skill: LessonSkill.reading,
      readingPassage: MiniReadingPassage(
        bodyJp: 'いま よる です。わたし は ともだち に あいました。「こんばんは」と いいました。',
        bodyRomaji:
            'ima yoru desu. watashi wa tomodachi ni aimashita. "konbanwa" to iimashita.',
      ),
      promptText: BilingualText(
        id: 'Kapan pembicara bertemu temannya?',
        en: 'When did the speaker meet their friend?',
      ),
      options: [
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Malam hari', en: 'In the evening / night'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Pagi hari', en: 'In the morning'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Siang hari', en: 'At noon'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Saat bangun tidur', en: 'When waking up'),
        ),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'いま よる です berarti "sekarang malam", sesuai dengan sapaan こんばんは.',
        en: 'いま よる です means "it is night now", matching こんばんは.',
      ),
      needsReview: true,
    ),
  ],
);

// =============================================================================
// STAR 2: Self-Introduction, Excuse Me, Sorry & Goodbye
// =============================================================================
const LessonStarSession _greetingsStar2 = LessonStarSession(
  starTier: 2,
  exercises: [
    LessonExercise(
      id: 'u1_gr_s2_intro',
      unitId: 1,
      lessonId: 'greetings',
      starTier: 2,
      type: LessonExerciseType.introCard,
      skill: LessonSkill.vocab,
      introItems: [
        VocabIntroItem(
          kana: 'はじめまして',
          romaji: 'hajimemashite',
          meaning: BilingualText(
            id: 'Salam kenal (pertama bertemu)',
            en: 'Nice to meet you (first meeting)',
          ),
        ),
        VocabIntroItem(
          kana: 'よろしく おねがいします',
          romaji: 'yoroshiku onegaishimasu',
          meaning: BilingualText(
            id: 'Mohon bantuannya / Senang berkenalan',
            en: 'Pleased to meet you / Please treat me well',
          ),
        ),
        VocabIntroItem(
          kana: 'すみません',
          romaji: 'sumimasen',
          meaning: BilingualText(
            id: 'Permisi / Maaf (sopan)',
            en: 'Excuse me / I\'m sorry (polite)',
          ),
        ),
        VocabIntroItem(
          kana: 'ごめんなさい',
          romaji: 'gomennasai',
          meaning: BilingualText(
            id: 'Maaf',
            en: 'I am sorry',
          ),
        ),
        VocabIntroItem(
          kana: 'さようなら',
          romaji: 'sayounara',
          meaning: BilingualText(
            id: 'Sampai jumpa / Selamat tinggal',
            en: 'Goodbye',
          ),
        ),
      ],
      needsReview: true,
    ),
    LessonExercise(
      id: 'u1_gr_s2_tip',
      unitId: 1,
      lessonId: 'greetings',
      starTier: 2,
      type: LessonExerciseType.grammarTip,
      skill: LessonSkill.grammar,
      grammarTip: GrammarTipContent(
        title: BilingualText(
          id: 'Pola Perkenalan Dasar N5',
          en: 'Basic N5 Self-Introduction',
        ),
        summary: BilingualText(
          id: 'Mulai dengan はじめまして, sebutkan namamu ([Nama] です), lalu tutup dengan よろしく おねがいします.',
          en: 'Start with はじめまして, say your name ([Name] です), and close with よろしく おねがいします.',
        ),
        exampleJp: 'はじめまして。もち です。よろしく おねがいします。',
        exampleRomaji: 'hajimemashite. mochi desu. yoroshiku onegaishimasu.',
        exampleMeaning: BilingualText(
          id: 'Salam kenal. Saya Mochi. Senang berkenalan denganmu.',
          en: 'Nice to meet you. I am Mochi. Pleased to meet you.',
        ),
      ),
      needsReview: true,
    ),
    LessonExercise(
      id: 'u1_gr_s2_q1',
      unitId: 1,
      lessonId: 'greetings',
      starTier: 2,
      type: LessonExerciseType.chooseMeaning,
      jlptType: ExamQuestionType.paraphrase,
      skill: LessonSkill.vocab,
      promptJp: 'はじめまして',
      promptRomaji: 'hajimemashite',
      options: [
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Salam kenal', en: 'Nice to meet you'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Sampai jumpa', en: 'Goodbye'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Selamat makan', en: 'Let\'s eat'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Selamat tidur', en: 'Good night'),
        ),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'はじめまして diucapkan saat pertama kali berkenalan.',
        en: 'はじめまして is said when meeting someone for the first time.',
      ),
      needsReview: true,
    ),
    LessonExercise(
      id: 'u1_gr_s2_q2',
      unitId: 1,
      lessonId: 'greetings',
      starTier: 2,
      type: LessonExerciseType.fillBlank,
      jlptType: ExamQuestionType.contextVocab,
      skill: LessonSkill.vocab,
      promptJp: 'みせ の ひと を よぶ とき、「（　　）」と いいます。',
      promptRomaji: 'mise no hito wo yobu toki, "(    )" to iimasu.',
      options: [
        LessonChoiceOption.jp(text: 'すみません', romaji: 'sumimasen'),
        LessonChoiceOption.jp(text: 'さようなら', romaji: 'sayounara'),
        LessonChoiceOption.jp(text: 'はじめまして', romaji: 'hajimemashite'),
        LessonChoiceOption.jp(text: 'おやすみなさい', romaji: 'oyasuminasai'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'すみません dipakai untuk memanggil pegawai toko atau meminta izin ("permisi").',
        en: 'すみません is used to call a shop clerk or say "excuse me".',
      ),
      needsReview: true,
    ),
    LessonExercise(
      id: 'u1_gr_s2_q3',
      unitId: 1,
      lessonId: 'greetings',
      starTier: 2,
      type: LessonExerciseType.wordBank,
      jlptType: ExamQuestionType.sentenceStar,
      skill: LessonSkill.grammar,
      wordBank: WordBankConfig(
        promptMeaning: BilingualText(
          id: 'Salam kenal. Saya Mochi.',
          en: 'Nice to meet you. I am Mochi.',
        ),
        correctSequence: [
          WordBankToken(id: 'w1', surfaceJp: 'はじめまして。', romaji: 'hajimemashite.'),
          WordBankToken(id: 'w2', surfaceJp: 'わたし は', romaji: 'watashi wa'),
          WordBankToken(id: 'w3', surfaceJp: 'もち', romaji: 'mochi'),
          WordBankToken(id: 'w4', surfaceJp: 'です。', romaji: 'desu.'),
        ],
        distractors: [
          WordBankToken(id: 'd1', surfaceJp: 'か', romaji: 'ka'),
        ],
        starSlotIndex: 2,
      ),
      explanation: BilingualText(
        id: 'Urutan perkenalan: はじめまして。わたし は もち です。 (posisi ★ = もち).',
        en: 'Order: はじめまして。わたし は もち です。 (★ slot = もち).',
      ),
      needsReview: true,
    ),
    LessonExercise(
      id: 'u1_gr_s2_q4',
      unitId: 1,
      lessonId: 'greetings',
      starTier: 2,
      type: LessonExerciseType.dialogBlank,
      jlptType: ExamQuestionType.textGrammar,
      skill: LessonSkill.grammar,
      dialogTurns: [
        DialogTurn(
          speaker: 'Mochi',
          isMochi: true,
          textJp: 'はじめまして。もち です。',
          romaji: 'hajimemashite. mochi desu.',
        ),
        DialogTurn(
          speaker: 'リナ',
          textJp: 'リナ です。（　　）。',
          romaji: 'rina desu. (    ).',
        ),
      ],
      options: [
        LessonChoiceOption.jp(
          text: 'よろしく おねがいします',
          romaji: 'yoroshiku onegaishimasu',
        ),
        LessonChoiceOption.jp(
          text: 'おやすみなさい',
          romaji: 'oyasuminasai',
        ),
        LessonChoiceOption.jp(
          text: 'さようなら',
          romaji: 'sayounara',
        ),
        LessonChoiceOption.jp(
          text: 'ごめんなさい',
          romaji: 'gomennasai',
        ),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Setelah menyebutkan nama, tutup perkenalan dengan よろしく おねがいします.',
        en: 'After stating your name, close with よろしく おねがいします.',
      ),
      needsReview: true,
    ),
    LessonExercise(
      id: 'u1_gr_s2_q5',
      unitId: 1,
      lessonId: 'greetings',
      starTier: 2,
      type: LessonExerciseType.matchPairs,
      jlptType: ExamQuestionType.paraphrase,
      skill: LessonSkill.vocab,
      matchPairs: [
        MatchPairItem.wordMeaning(
          id: 'p_intro',
          leftJp: 'はじめまして',
          leftRomaji: 'hajimemashite',
          meaning: BilingualText(id: 'Salam kenal', en: 'Nice to meet you'),
        ),
        MatchPairItem.wordMeaning(
          id: 'p_excuse',
          leftJp: 'すみません',
          leftRomaji: 'sumimasen',
          meaning: BilingualText(id: 'Permisi', en: 'Excuse me'),
        ),
        MatchPairItem.wordMeaning(
          id: 'p_sorry',
          leftJp: 'ごめんなさい',
          leftRomaji: 'gomennasai',
          meaning: BilingualText(id: 'Maaf', en: 'I am sorry'),
        ),
        MatchPairItem.wordMeaning(
          id: 'p_bye',
          leftJp: 'さようなら',
          leftRomaji: 'sayounara',
          meaning: BilingualText(id: 'Sampai jumpa', en: 'Goodbye'),
        ),
      ],
      explanation: BilingualText(
        id: 'Cocokkan salam kenal, permisi, maaf, dan perpisahan.',
        en: 'Match introduction, excuse me, apology, and farewell.',
      ),
      needsReview: true,
    ),
    LessonExercise(
      id: 'u1_gr_s2_q6',
      unitId: 1,
      lessonId: 'greetings',
      starTier: 2,
      type: LessonExerciseType.orthography,
      jlptType: ExamQuestionType.orthography,
      skill: LessonSkill.vocab,
      promptText: BilingualText(
        id: 'Maaf (saat berbuat salah)',
        en: 'I am sorry',
      ),
      options: [
        LessonChoiceOption.jp(text: 'ごめんなさい'),
        LessonChoiceOption.jp(text: 'はじめまして'),
        LessonChoiceOption.jp(text: 'さようなら'),
        LessonChoiceOption.jp(text: 'おはよう'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'ごめんなさい dipakai untuk meminta maaf secara langsung.',
        en: 'ごめんなさい is used to apologize directly.',
      ),
      needsReview: true,
    ),
    LessonExercise(
      id: 'u1_gr_s2_q7',
      unitId: 1,
      lessonId: 'greetings',
      starTier: 2,
      type: LessonExerciseType.chooseMeaning,
      jlptType: ExamQuestionType.paraphrase,
      skill: LessonSkill.vocab,
      promptJp: 'さようなら',
      promptRomaji: 'sayounara',
      options: [
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Sampai jumpa / Selamat tinggal', en: 'Goodbye'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Permisi', en: 'Excuse me'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Terima kasih', en: 'Thank you'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Salam kenal', en: 'Nice to meet you'),
        ),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'さようなら adalah ungkapan perpisahan standar.',
        en: 'さようなら is the standard farewell greeting.',
      ),
      needsReview: true,
    ),
    LessonExercise(
      id: 'u1_gr_s2_q8',
      unitId: 1,
      lessonId: 'greetings',
      starTier: 2,
      type: LessonExerciseType.fillBlank,
      jlptType: ExamQuestionType.contextVocab,
      skill: LessonSkill.vocab,
      promptJp: 'がっこう が おわりました。せんせい に「（　　）」と いいます。',
      promptRomaji: 'gakkou ga owarimashita. sensei ni "(    )" to iimasu.',
      options: [
        LessonChoiceOption.jp(text: 'さようなら', romaji: 'sayounara'),
        LessonChoiceOption.jp(text: 'はじめまして', romaji: 'hajimemashite'),
        LessonChoiceOption.jp(text: 'おはようございます', romaji: 'ohayou gozaimasu'),
        LessonChoiceOption.jp(text: 'ごめんなさい', romaji: 'gomennasai'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Saat sekolah selesai (おわりました), ucapkan さようなら kepada guru.',
        en: 'When school finishes (おわりました), say さようなら to the teacher.',
      ),
      needsReview: true,
    ),
    LessonExercise(
      id: 'u1_gr_s2_q9',
      unitId: 1,
      lessonId: 'greetings',
      starTier: 2,
      type: LessonExerciseType.dialogBlank,
      jlptType: ExamQuestionType.textGrammar,
      skill: LessonSkill.grammar,
      dialogTurns: [
        DialogTurn(
          speaker: 'ケン',
          textJp: 'あ、（　　）！',
          romaji: 'a, (    )!',
          contextHint: BilingualText(
            id: 'Ken tidak sengaja menjatuhkan pensil Mochi.',
            en: 'Ken accidentally dropped Mochi\'s pencil.',
          ),
        ),
        DialogTurn(
          speaker: 'Mochi',
          isMochi: true,
          textJp: 'だいじょうぶ です よ。',
          romaji: 'daijoubu desu yo.',
          contextHint: BilingualText(
            id: 'Tidak apa-apa kok.',
            en: 'It\'s totally fine.',
          ),
        ),
      ],
      options: [
        LessonChoiceOption.jp(text: 'ごめんなさい', romaji: 'gomennasai'),
        LessonChoiceOption.jp(text: 'はじめまして', romaji: 'hajimemashite'),
        LessonChoiceOption.jp(text: 'こんにちは', romaji: 'konnichiwa'),
        LessonChoiceOption.jp(text: 'さようなら', romaji: 'sayounara'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Saat berbuat salah kecil lalu dibalas だいじょうぶ, ucapkan ごめんなさい.',
        en: 'When apologizing for a mistake answered with だいじょうぶ, say ごめんなさい.',
      ),
      needsReview: true,
    ),
    LessonExercise(
      id: 'u1_gr_s2_q10',
      unitId: 1,
      lessonId: 'greetings',
      starTier: 2,
      type: LessonExerciseType.miniReading,
      jlptType: ExamQuestionType.shortReading,
      skill: LessonSkill.reading,
      readingPassage: MiniReadingPassage(
        bodyJp: 'はじめまして。わたし は たなか です。にほんご の がくせい です。よろしく おねがいします。',
        bodyRomaji:
            'hajimemashite. watashi wa tanaka desu. nihongo no gakusei desu. yoroshiku onegaishimasu.',
      ),
      promptText: BilingualText(
        id: 'Siapa nama orang yang memperkenalkan diri?',
        en: 'What is the name of the person introducing themselves?',
      ),
      options: [
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Tanaka', en: 'Tanaka'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Mochi', en: 'Mochi'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Rina', en: 'Rina'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Yuki', en: 'Yuki'),
        ),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Kalimat わたし は たなか です menyatakan nama pembicara adalah Tanaka.',
        en: 'The sentence わたし は たなか です states the speaker is Tanaka.',
      ),
      needsReview: true,
    ),
  ],
);

// =============================================================================
// STAR 3: Home & Meal Expressions + Daily Situations
// =============================================================================
const LessonStarSession _greetingsStar3 = LessonStarSession(
  starTier: 3,
  exercises: [
    LessonExercise(
      id: 'u1_gr_s3_intro',
      unitId: 1,
      lessonId: 'greetings',
      starTier: 3,
      type: LessonExerciseType.introCard,
      skill: LessonSkill.vocab,
      introItems: [
        VocabIntroItem(
          kana: 'いただきます',
          romaji: 'itadakimasu',
          meaning: BilingualText(
            id: 'Selamat makan (sebelum makan)',
            en: 'Let\'s eat (before a meal)',
          ),
        ),
        VocabIntroItem(
          kana: 'ごちそうさまでした',
          romaji: 'gochisousama deshita',
          meaning: BilingualText(
            id: 'Terima kasih atas makanannya (setelah makan)',
            en: 'Thank you for the meal (after eating)',
          ),
        ),
        VocabIntroItem(
          kana: 'いってきます',
          romaji: 'ittekimasu',
          meaning: BilingualText(
            id: 'Saya berangkat (keluar rumah)',
            en: 'I\'m heading out (leaving home)',
          ),
        ),
        VocabIntroItem(
          kana: 'ただいま',
          romaji: 'tadaima',
          meaning: BilingualText(
            id: 'Saya pulang (tiba di rumah)',
            en: 'I\'m home (arriving home)',
          ),
        ),
        VocabIntroItem(
          kana: 'おかえりなさい',
          romaji: 'okaerinasai',
          meaning: BilingualText(
            id: 'Selamat datang kembali (di rumah)',
            en: 'Welcome home',
          ),
        ),
      ],
      needsReview: true,
    ),
    LessonExercise(
      id: 'u1_gr_s3_tip',
      unitId: 1,
      lessonId: 'greetings',
      starTier: 3,
      type: LessonExerciseType.grammarTip,
      skill: LessonSkill.grammar,
      grammarTip: GrammarTipContent(
        title: BilingualText(
          id: 'Pasangan Ungkapan di Rumah',
          en: 'Home Greeting Pairs',
        ),
        summary: BilingualText(
          id: 'Di Jepang, ungkapan rumah selalu berpasangan: ただいま dibalas おかえりなさい, dan sebelum/sesudah makan memakai いただきます / ごちそうさまでした.',
          en: 'Home expressions come in pairs: ただいま is answered with おかえりなさい, and meals are framed by いただきます / ごちそうさまでした.',
        ),
        exampleJp: '「ただいま！」「おかえりなさい！」',
        exampleRomaji: '"tadaima!" "okaerinasai!"',
        exampleMeaning: BilingualText(
          id: '"Saya pulang!" — "Selamat datang kembali!"',
          en: '"I\'m home!" — "Welcome home!"',
        ),
      ),
      needsReview: true,
    ),
    LessonExercise(
      id: 'u1_gr_s3_q1',
      unitId: 1,
      lessonId: 'greetings',
      starTier: 3,
      type: LessonExerciseType.chooseMeaning,
      jlptType: ExamQuestionType.paraphrase,
      skill: LessonSkill.vocab,
      promptJp: 'いただきます',
      promptRomaji: 'itadakimasu',
      options: [
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Ucapan sebelum makan', en: 'Said before eating'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Ucapan setelah makan', en: 'Said after eating'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Saya berangkat', en: 'I\'m leaving'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Selamat tidur', en: 'Good night'),
        ),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'いただきます diucapkan tepat sebelum mulai makan.',
        en: 'いただきます is said right before beginning a meal.',
      ),
      needsReview: true,
    ),
    LessonExercise(
      id: 'u1_gr_s3_q2',
      unitId: 1,
      lessonId: 'greetings',
      starTier: 3,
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
          speaker: 'おかあさん',
          textJp: '（　　）。',
          romaji: '(    ).',
        ),
      ],
      options: [
        LessonChoiceOption.jp(text: 'おかえりなさい', romaji: 'okaerinasai'),
        LessonChoiceOption.jp(text: 'いってきます', romaji: 'ittekimasu'),
        LessonChoiceOption.jp(text: 'いただきます', romaji: 'itadakimasu'),
        LessonChoiceOption.jp(text: 'はじめまして', romaji: 'hajimemashite'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Balasan tetap untuk ただいま (saya pulang) adalah おかえりなさい.',
        en: 'The set reply to ただいま (I\'m home) is おかえりなさい.',
      ),
      needsReview: true,
    ),
    LessonExercise(
      id: 'u1_gr_s3_q3',
      unitId: 1,
      lessonId: 'greetings',
      starTier: 3,
      type: LessonExerciseType.fillBlank,
      jlptType: ExamQuestionType.contextVocab,
      skill: LessonSkill.vocab,
      promptJp: 'ごはん を たべた あと で、「（　　）」と いいます。',
      promptRomaji: 'gohan wo tabeta ato de, "(    )" to iimasu.',
      options: [
        LessonChoiceOption.jp(
          text: 'ごちそうさまでした',
          romaji: 'gochisousama deshita',
        ),
        LessonChoiceOption.jp(text: 'いただきます', romaji: 'itadakimasu'),
        LessonChoiceOption.jp(text: 'いってきます', romaji: 'ittekimasu'),
        LessonChoiceOption.jp(text: 'ただいま', romaji: 'tadaima'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Setelah selesai makan (たべた あと で), ucapkan ごちそうさまでした.',
        en: 'After finishing a meal (たべた あと で), say ごちそうさまでした.',
      ),
      needsReview: true,
    ),
    LessonExercise(
      id: 'u1_gr_s3_q4',
      unitId: 1,
      lessonId: 'greetings',
      starTier: 3,
      type: LessonExerciseType.matchPairs,
      jlptType: ExamQuestionType.paraphrase,
      skill: LessonSkill.vocab,
      matchPairs: [
        MatchPairItem.wordMeaning(
          id: 'p_before_meal',
          leftJp: 'いただきます',
          leftRomaji: 'itadakimasu',
          meaning: BilingualText(id: 'Sebelum makan', en: 'Before eating'),
        ),
        MatchPairItem.wordMeaning(
          id: 'p_after_meal',
          leftJp: 'ごちそうさまでした',
          leftRomaji: 'gochisousama deshita',
          meaning: BilingualText(id: 'Setelah makan', en: 'After eating'),
        ),
        MatchPairItem.wordMeaning(
          id: 'p_leave',
          leftJp: 'いってきます',
          leftRomaji: 'ittekimasu',
          meaning: BilingualText(id: 'Saya berangkat', en: 'I\'m heading out'),
        ),
        MatchPairItem.wordMeaning(
          id: 'p_home',
          leftJp: 'ただいま',
          leftRomaji: 'tadaima',
          meaning: BilingualText(id: 'Saya pulang', en: 'I\'m home'),
        ),
      ],
      explanation: BilingualText(
        id: 'Cocokkan ucapan makan serta berangkat dan pulang rumah.',
        en: 'Match meal greetings and leaving/arriving home phrases.',
      ),
      needsReview: true,
    ),
    LessonExercise(
      id: 'u1_gr_s3_q5',
      unitId: 1,
      lessonId: 'greetings',
      starTier: 3,
      type: LessonExerciseType.orthography,
      jlptType: ExamQuestionType.orthography,
      skill: LessonSkill.vocab,
      promptText: BilingualText(
        id: 'Saya berangkat (saat keluar rumah)',
        en: 'I\'m heading out (leaving home)',
      ),
      options: [
        LessonChoiceOption.jp(text: 'いってきます'),
        LessonChoiceOption.jp(text: 'おかえりなさい'),
        LessonChoiceOption.jp(text: 'ただいま'),
        LessonChoiceOption.jp(text: 'いただきます'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'いってきます diucapkan oleh orang yang akan keluar rumah.',
        en: 'いってきます is said by the person leaving home.',
      ),
      needsReview: true,
    ),
    LessonExercise(
      id: 'u1_gr_s3_q6',
      unitId: 1,
      lessonId: 'greetings',
      starTier: 3,
      type: LessonExerciseType.wordBank,
      jlptType: ExamQuestionType.sentenceStar,
      skill: LessonSkill.grammar,
      wordBank: WordBankConfig(
        promptMeaning: BilingualText(
          id: 'Sampai jumpa besok, ya.',
          en: 'See you tomorrow.',
        ),
        correctSequence: [
          WordBankToken(id: 'w1', surfaceJp: 'また', romaji: 'mata'),
          WordBankToken(id: 'w2', surfaceJp: 'あした', romaji: 'ashita'),
          WordBankToken(id: 'w3', surfaceJp: 'ね', romaji: 'ne'),
        ],
        distractors: [
          WordBankToken(id: 'd1', surfaceJp: 'きのう', romaji: 'kinou'),
        ],
        starSlotIndex: 1,
      ),
      explanation: BilingualText(
        id: 'また あした ね berarti "sampai jumpa besok ya" (posisi ★ = あした).',
        en: 'また あした ね means "see you tomorrow" (★ slot = あした).',
      ),
      needsReview: true,
    ),
    LessonExercise(
      id: 'u1_gr_s3_q7',
      unitId: 1,
      lessonId: 'greetings',
      starTier: 3,
      type: LessonExerciseType.dialogBlank,
      jlptType: ExamQuestionType.textGrammar,
      skill: LessonSkill.grammar,
      dialogTurns: [
        DialogTurn(
          speaker: 'ハナ',
          textJp: 'おげんき ですか。',
          romaji: 'ogenki desu ka.',
          contextHint: BilingualText(
            id: 'Apa kabar?',
            en: 'How are you?',
          ),
        ),
        DialogTurn(
          speaker: 'Mochi',
          isMochi: true,
          textJp: 'はい、（　　）。',
          romaji: 'hai, (    ).',
        ),
      ],
      options: [
        LessonChoiceOption.jp(text: 'げんき です', romaji: 'genki desu'),
        LessonChoiceOption.jp(text: 'さようなら', romaji: 'sayounara'),
        LessonChoiceOption.jp(text: 'ただいま', romaji: 'tadaima'),
        LessonChoiceOption.jp(text: 'いただきます', romaji: 'itadakimasu'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Pertanyaan おげんき ですか dijawab dengan はい、げんき です (Ya, sehat).',
        en: 'Answer おげんき ですか with はい、げんき です (Yes, I am well).',
      ),
      needsReview: true,
    ),
    LessonExercise(
      id: 'u1_gr_s3_q8',
      unitId: 1,
      lessonId: 'greetings',
      starTier: 3,
      type: LessonExerciseType.chooseMeaning,
      jlptType: ExamQuestionType.paraphrase,
      skill: LessonSkill.vocab,
      promptJp: 'おかえりなさい',
      promptRomaji: 'okaerinasai',
      options: [
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Selamat datang kembali', en: 'Welcome home'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Saya berangkat', en: 'I\'m leaving'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Terima kasih atas makanannya', en: 'Thank you for the meal'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Permisi', en: 'Excuse me'),
        ),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'おかえりなさい diucapkan untuk menyambut anggota keluarga yang pulang.',
        en: 'おかえりなさい welcomes someone returning home.',
      ),
      needsReview: true,
    ),
    LessonExercise(
      id: 'u1_gr_s3_q9',
      unitId: 1,
      lessonId: 'greetings',
      starTier: 3,
      type: LessonExerciseType.miniReading,
      jlptType: ExamQuestionType.shortReading,
      skill: LessonSkill.reading,
      readingPassage: MiniReadingPassage(
        bodyJp: 'あさ、けん は いえ を でます。「いってきます！」と いいました。',
        bodyRomaji: 'asa, ken wa ie wo demasu. "ittekimasu!" to iimashita.',
      ),
      promptText: BilingualText(
        id: 'Apa yang sedang dilakukan Ken?',
        en: 'What is Ken doing?',
      ),
      options: [
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Berangkat keluar rumah', en: 'Leaving home'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Baru pulang ke rumah', en: 'Returning home'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Mulai makan malam', en: 'Starting dinner'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Akan tidur malam', en: 'Going to sleep'),
        ),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'いえ を でます dan ucapan いってきます menandakan Ken sedang berangkat dari rumah.',
        en: 'いえ を でます and いってきます show Ken is leaving home.',
      ),
      needsReview: true,
    ),
    LessonExercise(
      id: 'u1_gr_s3_q10',
      unitId: 1,
      lessonId: 'greetings',
      starTier: 3,
      type: LessonExerciseType.infoReading,
      jlptType: ExamQuestionType.infoRetrieval,
      skill: LessonSkill.reading,
      infoTable: ExamInfoTable(
        headingJp: 'クラス の あいさつ',
        rows: [
          ExamInfoRow(labelJp: 'はじまる とき', valueJp: 'よろしく おねがいします'),
          ExamInfoRow(labelJp: 'おわる とき', valueJp: 'ありがとうございました'),
        ],
      ),
      promptText: BilingualText(
        id: 'Apa yang diucapkan saat kelas selesai (おわる とき)?',
        en: 'What is said when class ends (おわる とき)?',
      ),
      options: [
        LessonChoiceOption.jp(
          text: 'ありがとうございました',
          romaji: 'arigatou gozaimashita',
        ),
        LessonChoiceOption.jp(
          text: 'よろしく おねがいします',
          romaji: 'yoroshiku onegaishimasu',
        ),
        LessonChoiceOption.jp(
          text: 'おやすみなさい',
          romaji: 'oyasuminasai',
        ),
        LessonChoiceOption.jp(
          text: 'いってきます',
          romaji: 'ittekimasu',
        ),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Pada baris おわる とき (saat selesai) tertera ありがとうございました.',
        en: 'The おわる とき (when ending) row lists ありがとうございました.',
      ),
      needsReview: true,
    ),
  ],
);
