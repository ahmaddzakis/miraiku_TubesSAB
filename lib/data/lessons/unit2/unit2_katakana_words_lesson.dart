import '../../simulation/simulation_models.dart';
import '../lesson_models.dart';

/// Unit 2 Lesson 5: Katakana Words 1 (`katakana_words`, `u2_words1_stars`).
///
/// Pure JLPT N5 Katakana vocabulary + basic particles (`は`, `の`, `で`, `へ`, `を`).
/// All items are 100% original and marked `needsReview: true` until user approval.
const LessonDefinition unit2KatakanaWordsLesson = LessonDefinition(
  unitId: 2,
  lessonId: 'katakana_words',
  progressKey: 'u2_words1_stars',
  title: BilingualText(
    id: 'Kosakata Katakana 1',
    en: 'Katakana Words 1',
  ),
  starSessions: [
    _katakanaWordsStar1,
    _katakanaWordsStar2,
    _katakanaWordsStar3,
  ],
);

// =============================================================================
// STAR 1: Everyday Objects (カメラ, テレビ, ペン, ドア, テーブル) + Particles は / の
// =============================================================================
const LessonStarSession _katakanaWordsStar1 = LessonStarSession(
  starTier: 1,
  exercises: [
    LessonExercise(
      id: 'u2_kw_s1_intro',
      unitId: 2,
      lessonId: 'katakana_words',
      starTier: 1,
      type: LessonExerciseType.introCard,
      skill: LessonSkill.vocab,
      introItems: [
        VocabIntroItem(
          kana: 'カメラ',
          romaji: 'kamera',
          meaning: BilingualText(id: 'Kamera', en: 'Camera'),
          exampleJp: 'これ は わたし の カメラ です。',
          exampleRomaji: 'kore wa watashi no kamera desu.',
          exampleMeaning: BilingualText(
            id: 'Ini adalah kamera saya.',
            en: 'This is my camera.',
          ),
        ),
        VocabIntroItem(
          kana: 'テレビ',
          romaji: 'terebi',
          meaning: BilingualText(id: 'Televisi (TV)', en: 'Television (TV)'),
          exampleJp: 'へや に テレビ が あります。',
          exampleRomaji: 'heya ni terebi ga arimasu.',
          exampleMeaning: BilingualText(
            id: 'Ada TV di kamar.',
            en: 'There is a TV in the room.',
          ),
        ),
        VocabIntroItem(
          kana: 'ペン',
          romaji: 'pen',
          meaning: BilingualText(id: 'Pena / Pulpen', en: 'Pen'),
        ),
        VocabIntroItem(
          kana: 'ドア',
          romaji: 'doa',
          meaning: BilingualText(id: 'Pintu', en: 'Door'),
        ),
        VocabIntroItem(
          kana: 'テーブル',
          romaji: 'teeburu',
          meaning: BilingualText(id: 'Meja', en: 'Table'),
          exampleJp: 'テーブル の うえ に ペン が あります。',
          exampleRomaji: 'teeburu no ue ni pen ga arimasu.',
          exampleMeaning: BilingualText(
            id: 'Ada pena di atas meja.',
            en: 'There is a pen on the table.',
          ),
        ),
      ],
      needsReview: true,
    ),
    LessonExercise(
      id: 'u2_kw_s1_tip',
      unitId: 2,
      lessonId: 'katakana_words',
      starTier: 1,
      type: LessonExerciseType.grammarTip,
      skill: LessonSkill.grammar,
      grammarTip: GrammarTipContent(
        title: BilingualText(
          id: 'Partikel は (Topik) dan の (Milik)',
          en: 'Particles は (Topic) and の (Possession)',
        ),
        summary: BilingualText(
          id: 'Gunakan これ は 〜 です untuk menunjuk benda, dan の di antara pemilik dan benda (わたし の ペン).',
          en: 'Use これ は 〜 です to point out an object, and の between owner and item (わたし の ペン).',
        ),
        exampleJp: 'これ は わたし の カメラ です。',
        exampleRomaji: 'kore wa watashi no kamera desu.',
        exampleMeaning: BilingualText(
          id: 'Ini adalah kamera saya.',
          en: 'This is my camera.',
        ),
      ),
      needsReview: true,
    ),
    // 1. chooseMeaning
    LessonExercise(
      id: 'u2_kw_s1_q1',
      unitId: 2,
      lessonId: 'katakana_words',
      starTier: 1,
      type: LessonExerciseType.chooseMeaning,
      jlptType: ExamQuestionType.paraphrase,
      skill: LessonSkill.vocab,
      promptJp: 'カメラ',
      promptRomaji: 'kamera',
      options: [
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Kamera', en: 'Camera'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Televisi', en: 'Television'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Pintu', en: 'Door'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Meja', en: 'Table'),
        ),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'カメラ (kamera) adalah kata serapan untuk "kamera".',
        en: 'カメラ (kamera) is the loanword for "camera".',
      ),
      needsReview: true,
    ),
    // 2. orthography (Katakana)
    LessonExercise(
      id: 'u2_kw_s1_q2',
      unitId: 2,
      lessonId: 'katakana_words',
      starTier: 1,
      type: LessonExerciseType.orthography,
      jlptType: ExamQuestionType.orthography,
      skill: LessonSkill.vocab,
      promptJp: 'てれび',
      promptText: BilingualText(
        id: 'Televisi (terebi)',
        en: 'Television (terebi)',
      ),
      options: [
        LessonChoiceOption.jp(text: 'テレビ'),
        LessonChoiceOption.jp(text: 'テレピ'),
        LessonChoiceOption.jp(text: 'チレビ'),
        LessonChoiceOption.jp(text: 'デレビ'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Televisi ditulis テレビ dengan テ dan ビ (dakuten).',
        en: 'Television is written テレビ using テ and ビ (voiced).',
      ),
      needsReview: true,
    ),
    // 3. fillBlank (vocab)
    LessonExercise(
      id: 'u2_kw_s1_q3',
      unitId: 2,
      lessonId: 'katakana_words',
      starTier: 1,
      type: LessonExerciseType.fillBlank,
      jlptType: ExamQuestionType.contextVocab,
      skill: LessonSkill.vocab,
      promptJp: 'あつい です から、（　　）を あけて ください。',
      promptRomaji: 'atsui desu kara, (  ) o akete kudasai.',
      options: [
        LessonChoiceOption.jp(text: 'ドア', romaji: 'doa'),
        LessonChoiceOption.jp(text: 'ペン', romaji: 'pen'),
        LessonChoiceOption.jp(text: 'カメラ', romaji: 'kamera'),
        LessonChoiceOption.jp(text: 'テレビ', romaji: 'terebi'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'あけて ください (tolong buka) cocok dengan ドア (pintu).',
        en: 'あけて ください (please open) pairs naturally with ドア (door).',
      ),
      needsReview: true,
    ),
    // 4. fillBlank (grammar particle の)
    LessonExercise(
      id: 'u2_kw_s1_q4',
      unitId: 2,
      lessonId: 'katakana_words',
      starTier: 1,
      type: LessonExerciseType.fillBlank,
      jlptType: ExamQuestionType.grammarForm,
      skill: LessonSkill.grammar,
      promptJp: 'それ は わたし（　　）ペン です。',
      promptRomaji: 'sore wa watashi (  ) pen desu.',
      options: [
        LessonChoiceOption.jp(text: 'の', romaji: 'no'),
        LessonChoiceOption.jp(text: 'を', romaji: 'o'),
        LessonChoiceOption.jp(text: 'へ', romaji: 'e'),
        LessonChoiceOption.jp(text: 'で', romaji: 'de'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Partikel の menyatakan kepemilikan: わたし の ペン (pena saya).',
        en: 'Particle の shows possession: わたし の ペン (my pen).',
      ),
      needsReview: true,
    ),
    // 5. matchPairs
    LessonExercise(
      id: 'u2_kw_s1_q5',
      unitId: 2,
      lessonId: 'katakana_words',
      starTier: 1,
      type: LessonExerciseType.matchPairs,
      jlptType: ExamQuestionType.paraphrase,
      skill: LessonSkill.vocab,
      matchPairs: [
        MatchPairItem.wordMeaning(
          id: 'p1',
          leftJp: 'カメラ',
          leftRomaji: 'kamera',
          meaning: BilingualText(id: 'Kamera', en: 'Camera'),
        ),
        MatchPairItem.wordMeaning(
          id: 'p2',
          leftJp: 'ペン',
          leftRomaji: 'pen',
          meaning: BilingualText(id: 'Pena', en: 'Pen'),
        ),
        MatchPairItem.wordMeaning(
          id: 'p3',
          leftJp: 'ドア',
          leftRomaji: 'doa',
          meaning: BilingualText(id: 'Pintu', en: 'Door'),
        ),
        MatchPairItem.wordMeaning(
          id: 'p4',
          leftJp: 'テーブル',
          leftRomaji: 'teeburu',
          meaning: BilingualText(id: 'Meja', en: 'Table'),
        ),
      ],
      explanation: BilingualText(
        id: 'Cocokkan bunyi Katakana dengan benda sehari-hari.',
        en: 'Match each Katakana sound with its everyday object.',
      ),
      needsReview: true,
    ),
    // 6. orthography (long vowel ー in テーブル)
    LessonExercise(
      id: 'u2_kw_s1_q6',
      unitId: 2,
      lessonId: 'katakana_words',
      starTier: 1,
      type: LessonExerciseType.orthography,
      jlptType: ExamQuestionType.orthography,
      skill: LessonSkill.vocab,
      promptJp: 'てーぶる',
      promptText: BilingualText(
        id: 'Meja (teeburu)',
        en: 'Table (teeburu)',
      ),
      options: [
        LessonChoiceOption.jp(text: 'テーブル'),
        LessonChoiceOption.jp(text: 'テブル'),
        LessonChoiceOption.jp(text: 'テープル'),
        LessonChoiceOption.jp(text: 'デーブル'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Bunyi panjang pada Katakana memakai tanda ー: テーブル.',
        en: 'Long vowels in Katakana use ー: テーブル.',
      ),
      needsReview: true,
    ),
    // 7. dialogBlank
    LessonExercise(
      id: 'u2_kw_s1_q7',
      unitId: 2,
      lessonId: 'katakana_words',
      starTier: 1,
      type: LessonExerciseType.dialogBlank,
      jlptType: ExamQuestionType.grammarForm,
      skill: LessonSkill.grammar,
      dialogTurns: [
        DialogTurn(
          speaker: 'Mochi',
          isMochi: true,
          textJp: 'これ（　　）なん です か。',
          romaji: 'kore (  ) nan desu ka.',
        ),
        DialogTurn(
          speaker: 'Yuki',
          textJp: 'それ は わたし の カメラ です。',
          romaji: 'sore wa watashi no kamera desu.',
        ),
      ],
      options: [
        LessonChoiceOption.jp(text: 'は', romaji: 'wa'),
        LessonChoiceOption.jp(text: 'の', romaji: 'no'),
        LessonChoiceOption.jp(text: 'を', romaji: 'o'),
        LessonChoiceOption.jp(text: 'へ', romaji: 'e'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'これ は なん ですか menanyakan "Ini apa?" dengan partikel topik は.',
        en: 'これ は なん ですか asks "What is this?" using topic particle は.',
      ),
      needsReview: true,
    ),
    // 8. chooseMeaning
    LessonExercise(
      id: 'u2_kw_s1_q8',
      unitId: 2,
      lessonId: 'katakana_words',
      starTier: 1,
      type: LessonExerciseType.chooseMeaning,
      jlptType: ExamQuestionType.paraphrase,
      skill: LessonSkill.vocab,
      promptJp: 'テーブル',
      promptRomaji: 'teeburu',
      options: [
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Meja', en: 'Table'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Pena', en: 'Pen'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Kamera', en: 'Camera'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Televisi', en: 'Television'),
        ),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'テーブル berasal dari "table" yang berarti meja.',
        en: 'テーブル comes from "table".',
      ),
      needsReview: true,
    ),
    // 9. fillBlank (vocab)
    LessonExercise(
      id: 'u2_kw_s1_q9',
      unitId: 2,
      lessonId: 'katakana_words',
      starTier: 1,
      type: LessonExerciseType.fillBlank,
      jlptType: ExamQuestionType.contextVocab,
      skill: LessonSkill.vocab,
      promptJp: 'なまえ を かきます。（　　）を かして ください。',
      promptRomaji: 'namae o kakimasu. (  ) o kashite kudasai.',
      options: [
        LessonChoiceOption.jp(text: 'ペン', romaji: 'pen'),
        LessonChoiceOption.jp(text: 'ドア', romaji: 'doa'),
        LessonChoiceOption.jp(text: 'テレビ', romaji: 'terebi'),
        LessonChoiceOption.jp(text: 'テーブル', romaji: 'teeburu'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Untuk menulis nama (なまえ を かきます), benda yang dipinjam adalah ペン (pena).',
        en: 'To write a name (なまえ を かきます), you borrow a ペン (pen).',
      ),
      needsReview: true,
    ),
    // 10. wordBank
    LessonExercise(
      id: 'u2_kw_s1_q10',
      unitId: 2,
      lessonId: 'katakana_words',
      starTier: 1,
      type: LessonExerciseType.wordBank,
      jlptType: ExamQuestionType.sentenceStar,
      skill: LessonSkill.grammar,
      wordBank: WordBankConfig(
        promptMeaning: BilingualText(
          id: 'Ini adalah kamera saya.',
          en: 'This is my camera.',
        ),
        suffixJp: 'です。',
        suffixRomaji: 'desu.',
        correctSequence: [
          WordBankToken(id: 't1', surfaceJp: 'これ', romaji: 'kore'),
          WordBankToken(id: 't2', surfaceJp: 'は', romaji: 'wa'),
          WordBankToken(id: 't3', surfaceJp: 'わたし', romaji: 'watashi'),
          WordBankToken(id: 't4', surfaceJp: 'の', romaji: 'no'),
          WordBankToken(id: 't5', surfaceJp: 'カメラ', romaji: 'kamera'),
        ],
        distractors: [
          WordBankToken(id: 'd1', surfaceJp: 'を', romaji: 'o'),
        ],
      ),
      explanation: BilingualText(
        id: 'Susunan tepat: これ は わたし の カメラ です。',
        en: 'Correct order: これ は わたし の カメラ です。',
      ),
      needsReview: true,
    ),
  ],
);

// =============================================================================
// STAR 2: Places & Transport (ホテル, バス, タクシー, トイレ, エレベーター) + へ / で
// =============================================================================
const LessonStarSession _katakanaWordsStar2 = LessonStarSession(
  starTier: 2,
  exercises: [
    LessonExercise(
      id: 'u2_kw_s2_intro',
      unitId: 2,
      lessonId: 'katakana_words',
      starTier: 2,
      type: LessonExerciseType.introCard,
      skill: LessonSkill.vocab,
      introItems: [
        VocabIntroItem(
          kana: 'ホテル',
          romaji: 'hoteru',
          meaning: BilingualText(id: 'Hotel', en: 'Hotel'),
          exampleJp: 'バス で ホテル へ いきます。',
          exampleRomaji: 'basu de hoteru e ikimasu.',
          exampleMeaning: BilingualText(
            id: 'Pergi ke hotel naik bus.',
            en: 'Go to the hotel by bus.',
          ),
        ),
        VocabIntroItem(
          kana: 'バス',
          romaji: 'basu',
          meaning: BilingualText(id: 'Bus', en: 'Bus'),
        ),
        VocabIntroItem(
          kana: 'タクシー',
          romaji: 'takushii',
          meaning: BilingualText(id: 'Taksi', en: 'Taxi'),
        ),
        VocabIntroItem(
          kana: 'トイレ',
          romaji: 'toire',
          meaning: BilingualText(id: 'Toilet', en: 'Restroom / Toilet'),
          exampleJp: 'すみません、トイレ は どこ です か。',
          exampleRomaji: 'sumimasen, toire wa doko desu ka.',
          exampleMeaning: BilingualText(
            id: 'Permisi, di mana toiletnya?',
            en: 'Excuse me, where is the restroom?',
          ),
        ),
        VocabIntroItem(
          kana: 'エレベーター',
          romaji: 'erebeetaa',
          meaning: BilingualText(id: 'Lift / Elevator', en: 'Elevator'),
        ),
      ],
      needsReview: true,
    ),
    LessonExercise(
      id: 'u2_kw_s2_tip',
      unitId: 2,
      lessonId: 'katakana_words',
      starTier: 2,
      type: LessonExerciseType.grammarTip,
      skill: LessonSkill.grammar,
      grammarTip: GrammarTipContent(
        title: BilingualText(
          id: 'Partikel で (Transportasi) & へ (Arah)',
          en: 'Particles で (Transport) & へ (Direction)',
        ),
        summary: BilingualText(
          id: 'Gunakan で setelah kendaraan (バス で = naik bus) dan へ (dibaca "e") setelah tempat tujuan (ホテル へ = ke hotel).',
          en: 'Use で after transport (バス で = by bus) and へ (read "e") after destination (ホテル へ = to the hotel).',
        ),
        exampleJp: 'タクシー で ホテル へ いきます。',
        exampleRomaji: 'takushii de hoteru e ikimasu.',
        exampleMeaning: BilingualText(
          id: 'Pergi ke hotel dengan taksi.',
          en: 'Go to the hotel by taxi.',
        ),
      ),
      needsReview: true,
    ),
    // 1. chooseMeaning
    LessonExercise(
      id: 'u2_kw_s2_q1',
      unitId: 2,
      lessonId: 'katakana_words',
      starTier: 2,
      type: LessonExerciseType.chooseMeaning,
      jlptType: ExamQuestionType.paraphrase,
      skill: LessonSkill.vocab,
      promptJp: 'タクシー',
      promptRomaji: 'takushii',
      options: [
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Taksi', en: 'Taxi'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Bus', en: 'Bus'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Hotel', en: 'Hotel'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Lift', en: 'Elevator'),
        ),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'タクシー (takushii) berarti taksi.',
        en: 'タクシー (takushii) means taxi.',
      ),
      needsReview: true,
    ),
    // 2. fillBlank (grammar particle で)
    LessonExercise(
      id: 'u2_kw_s2_q2',
      unitId: 2,
      lessonId: 'katakana_words',
      starTier: 2,
      type: LessonExerciseType.fillBlank,
      jlptType: ExamQuestionType.grammarForm,
      skill: LessonSkill.grammar,
      promptJp: 'バス（　　）がっこう へ いきます。',
      promptRomaji: 'basu (  ) gakkou e ikimasu.',
      options: [
        LessonChoiceOption.jp(text: 'で', romaji: 'de'),
        LessonChoiceOption.jp(text: 'を', romaji: 'o'),
        LessonChoiceOption.jp(text: 'の', romaji: 'no'),
        LessonChoiceOption.jp(text: 'は', romaji: 'wa'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Partikel で menandai alat transportasi: バス で (naik bus).',
        en: 'Particle で marks means of transport: バス で (by bus).',
      ),
      needsReview: true,
    ),
    // 3. orthography
    LessonExercise(
      id: 'u2_kw_s2_q3',
      unitId: 2,
      lessonId: 'katakana_words',
      starTier: 2,
      type: LessonExerciseType.orthography,
      jlptType: ExamQuestionType.orthography,
      skill: LessonSkill.vocab,
      promptJp: 'ほてる',
      promptText: BilingualText(id: 'Hotel (hoteru)', en: 'Hotel (hoteru)'),
      options: [
        LessonChoiceOption.jp(text: 'ホテル'),
        LessonChoiceOption.jp(text: 'ホデル'),
        LessonChoiceOption.jp(text: 'ポテル'),
        LessonChoiceOption.jp(text: 'ボテル'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Hotel ditulis ホテル dengan ホ dan テ.',
        en: 'Hotel is written ホテル using ホ and テ.',
      ),
      needsReview: true,
    ),
    // 4. dialogBlank
    LessonExercise(
      id: 'u2_kw_s2_q4',
      unitId: 2,
      lessonId: 'katakana_words',
      starTier: 2,
      type: LessonExerciseType.dialogBlank,
      jlptType: ExamQuestionType.contextVocab,
      skill: LessonSkill.vocab,
      dialogTurns: [
        DialogTurn(
          speaker: 'Mochi',
          isMochi: true,
          textJp: 'すみません、（　　）は どこ です か。',
          romaji: 'sumimasen, (  ) wa doko desu ka.',
        ),
        DialogTurn(
          speaker: 'Staff',
          textJp: 'エレベーター の みぎ です。',
          romaji: 'erebeetaa no migi desu.',
        ),
      ],
      options: [
        LessonChoiceOption.jp(text: 'トイレ', romaji: 'toire'),
        LessonChoiceOption.jp(text: 'ペン', romaji: 'pen'),
        LessonChoiceOption.jp(text: 'カメラ', romaji: 'kamera'),
        LessonChoiceOption.jp(text: 'テレビ', romaji: 'terebi'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Menanyakan lokasi fasilitas umum di samping lift: トイレ (toilet).',
        en: 'Asking for a facility next to the elevator: トイレ (restroom).',
      ),
      needsReview: true,
    ),
    // 5. matchPairs
    LessonExercise(
      id: 'u2_kw_s2_q5',
      unitId: 2,
      lessonId: 'katakana_words',
      starTier: 2,
      type: LessonExerciseType.matchPairs,
      jlptType: ExamQuestionType.paraphrase,
      skill: LessonSkill.vocab,
      matchPairs: [
        MatchPairItem.wordMeaning(
          id: 'p1',
          leftJp: 'ホテル',
          leftRomaji: 'hoteru',
          meaning: BilingualText(id: 'Hotel', en: 'Hotel'),
        ),
        MatchPairItem.wordMeaning(
          id: 'p2',
          leftJp: 'バス',
          leftRomaji: 'basu',
          meaning: BilingualText(id: 'Bus', en: 'Bus'),
        ),
        MatchPairItem.wordMeaning(
          id: 'p3',
          leftJp: 'トイレ',
          leftRomaji: 'toire',
          meaning: BilingualText(id: 'Toilet', en: 'Restroom'),
        ),
        MatchPairItem.wordMeaning(
          id: 'p4',
          leftJp: 'エレベーター',
          leftRomaji: 'erebeetaa',
          meaning: BilingualText(id: 'Lift', en: 'Elevator'),
        ),
      ],
      explanation: BilingualText(
        id: 'Semua kata tempat dan transportasi ini sering muncul di N5.',
        en: 'All of these place and transport words frequently appear on JLPT N5.',
      ),
      needsReview: true,
    ),
    // 6. fillBlank (grammar particle へ)
    LessonExercise(
      id: 'u2_kw_s2_q6',
      unitId: 2,
      lessonId: 'katakana_words',
      starTier: 2,
      type: LessonExerciseType.fillBlank,
      jlptType: ExamQuestionType.grammarForm,
      skill: LessonSkill.grammar,
      promptJp: 'タクシー で ホテル（　　）いきます。',
      promptRomaji: 'takushii de hoteru (  ) ikimasu.',
      options: [
        LessonChoiceOption.jp(text: 'へ', romaji: 'e'),
        LessonChoiceOption.jp(text: 'を', romaji: 'o'),
        LessonChoiceOption.jp(text: 'の', romaji: 'no'),
        LessonChoiceOption.jp(text: 'は', romaji: 'wa'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Partikel へ (dibaca "e") menyatakan arah tujuan menuju ホテル.',
        en: 'Particle へ (pronounced "e") marks destination toward ホテル.',
      ),
      needsReview: true,
    ),
    // 7. orthography
    LessonExercise(
      id: 'u2_kw_s2_q7',
      unitId: 2,
      lessonId: 'katakana_words',
      starTier: 2,
      type: LessonExerciseType.orthography,
      jlptType: ExamQuestionType.orthography,
      skill: LessonSkill.vocab,
      promptJp: 'えれべーたー',
      promptText: BilingualText(
        id: 'Lift (erebeetaa)',
        en: 'Elevator (erebeetaa)',
      ),
      options: [
        LessonChoiceOption.jp(text: 'エレベーター'),
        LessonChoiceOption.jp(text: 'エレベータ'),
        LessonChoiceOption.jp(text: 'エレペーター'),
        LessonChoiceOption.jp(text: 'エレベルの'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'エレベーター memiliki dua bunyi panjang ー (べー dan たー).',
        en: 'エレベーター has two long vowel marks ー (べー and たー).',
      ),
      needsReview: true,
    ),
    // 8. chooseMeaning
    LessonExercise(
      id: 'u2_kw_s2_q8',
      unitId: 2,
      lessonId: 'katakana_words',
      starTier: 2,
      type: LessonExerciseType.chooseMeaning,
      jlptType: ExamQuestionType.paraphrase,
      skill: LessonSkill.vocab,
      promptJp: 'バス',
      promptRomaji: 'basu',
      options: [
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Bus', en: 'Bus'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Taksi', en: 'Taxi'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Toilet', en: 'Restroom'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Pintu', en: 'Door'),
        ),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'バス (basu) berarti bus.',
        en: 'バス (basu) means bus.',
      ),
      needsReview: true,
    ),
    // 9. fillBlank (vocab)
    LessonExercise(
      id: 'u2_kw_s2_q9',
      unitId: 2,
      lessonId: 'katakana_words',
      starTier: 2,
      type: LessonExerciseType.fillBlank,
      jlptType: ExamQuestionType.contextVocab,
      skill: LessonSkill.vocab,
      promptJp: 'へや は 五かい です。（　　）で いきます。',
      promptRomaji: 'heya wa gokai desu. (  ) de ikimasu.',
      options: [
        LessonChoiceOption.jp(text: 'エレベーター', romaji: 'erebeetaa'),
        LessonChoiceOption.jp(text: 'タクシー', romaji: 'takushii'),
        LessonChoiceOption.jp(text: 'バス', romaji: 'basu'),
        LessonChoiceOption.jp(text: 'トイレ', romaji: 'toire'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Naik ke lantai 5 (五かい) menggunakan エレベーター (lift).',
        en: 'To go up to the 5th floor (五かい), you take the エレベーター (elevator).',
      ),
      needsReview: true,
    ),
    // 10. wordBank
    LessonExercise(
      id: 'u2_kw_s2_q10',
      unitId: 2,
      lessonId: 'katakana_words',
      starTier: 2,
      type: LessonExerciseType.wordBank,
      jlptType: ExamQuestionType.sentenceStar,
      skill: LessonSkill.grammar,
      wordBank: WordBankConfig(
        promptMeaning: BilingualText(
          id: 'Pergi ke hotel naik bus.',
          en: 'Go to the hotel by bus.',
        ),
        suffixJp: '。',
        correctSequence: [
          WordBankToken(id: 't1', surfaceJp: 'バス', romaji: 'basu'),
          WordBankToken(id: 't2', surfaceJp: 'で', romaji: 'de'),
          WordBankToken(id: 't3', surfaceJp: 'ホテル', romaji: 'hoteru'),
          WordBankToken(id: 't4', surfaceJp: 'へ', romaji: 'e'),
          WordBankToken(id: 't5', surfaceJp: 'いきます', romaji: 'ikimasu'),
        ],
        distractors: [
          WordBankToken(id: 'd1', surfaceJp: 'を', romaji: 'o'),
        ],
      ),
      explanation: BilingualText(
        id: 'Susunan tepat: バス で ホテル へ いきます。',
        en: 'Correct order: バス で ホテル へ いきます。',
      ),
      needsReview: true,
    ),
  ],
);

// =============================================================================
// STAR 3: Daily Items & Clothes (ラジオ, ノート, カレンダー, シャツ, ネクタイ) + Particle を
// =============================================================================
const LessonStarSession _katakanaWordsStar3 = LessonStarSession(
  starTier: 3,
  exercises: [
    LessonExercise(
      id: 'u2_kw_s3_intro',
      unitId: 2,
      lessonId: 'katakana_words',
      starTier: 3,
      type: LessonExerciseType.introCard,
      skill: LessonSkill.vocab,
      introItems: [
        VocabIntroItem(
          kana: 'ラジオ',
          romaji: 'rajio',
          meaning: BilingualText(id: 'Radio', en: 'Radio'),
          exampleJp: 'あさ ラジオ を ききます。',
          exampleRomaji: 'asa rajio o kikimasu.',
          exampleMeaning: BilingualText(
            id: 'Di pagi hari saya mendengarkan radio.',
            en: 'In the morning I listen to the radio.',
          ),
        ),
        VocabIntroItem(
          kana: 'ノート',
          romaji: 'nooto',
          meaning: BilingualText(id: 'Buku catatan', en: 'Notebook'),
        ),
        VocabIntroItem(
          kana: 'カレンダー',
          romaji: 'karendaa',
          meaning: BilingualText(id: 'Kalender', en: 'Calendar'),
        ),
        VocabIntroItem(
          kana: 'シャツ',
          romaji: 'shatsu',
          meaning: BilingualText(id: 'Kemeja', en: 'Shirt'),
        ),
        VocabIntroItem(
          kana: 'ネクタイ',
          romaji: 'nekutai',
          meaning: BilingualText(id: 'Dasi', en: 'Necktie'),
          exampleJp: 'あたらしい ネクタイ を かいます。',
          exampleRomaji: 'atarashii nekutai o kaimasu.',
          exampleMeaning: BilingualText(
            id: 'Membeli dasi baru.',
            en: 'Buy a new necktie.',
          ),
        ),
      ],
      needsReview: true,
    ),
    LessonExercise(
      id: 'u2_kw_s3_tip',
      unitId: 2,
      lessonId: 'katakana_words',
      starTier: 3,
      type: LessonExerciseType.grammarTip,
      skill: LessonSkill.grammar,
      grammarTip: GrammarTipContent(
        title: BilingualText(
          id: 'Partikel を (Objek Langsung)',
          en: 'Particle を (Direct Object)',
        ),
        summary: BilingualText(
          id: 'Partikel を (dibaca "o") diletakkan setelah benda yang dikenai tindakan, seperti ノート を かいます (membeli buku catatan).',
          en: 'Particle を (read "o") follows the object of an action, such as ノート を かいます (buy a notebook).',
        ),
        exampleJp: 'あたらしい ノート を かいます。',
        exampleRomaji: 'atarashii nooto o kaimasu.',
        exampleMeaning: BilingualText(
          id: 'Membeli buku catatan baru.',
          en: 'Buy a new notebook.',
        ),
      ),
      needsReview: true,
    ),
    // 1. chooseMeaning
    LessonExercise(
      id: 'u2_kw_s3_q1',
      unitId: 2,
      lessonId: 'katakana_words',
      starTier: 3,
      type: LessonExerciseType.chooseMeaning,
      jlptType: ExamQuestionType.paraphrase,
      skill: LessonSkill.vocab,
      promptJp: 'ノート',
      promptRomaji: 'nooto',
      options: [
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Buku catatan', en: 'Notebook'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Radio', en: 'Radio'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Kemeja', en: 'Shirt'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Kalender', en: 'Calendar'),
        ),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'ノート (nooto) berasal dari "notebook" (buku catatan).',
        en: 'ノート (nooto) comes from "notebook".',
      ),
      needsReview: true,
    ),
    // 2. fillBlank (grammar を)
    LessonExercise(
      id: 'u2_kw_s3_q2',
      unitId: 2,
      lessonId: 'katakana_words',
      starTier: 3,
      type: LessonExerciseType.fillBlank,
      jlptType: ExamQuestionType.grammarForm,
      skill: LessonSkill.grammar,
      promptJp: 'まいあさ ラジオ（　　）ききます。',
      promptRomaji: 'maiasa rajio (  ) kikimasu.',
      options: [
        LessonChoiceOption.jp(text: 'を', romaji: 'o'),
        LessonChoiceOption.jp(text: 'へ', romaji: 'e'),
        LessonChoiceOption.jp(text: 'の', romaji: 'no'),
        LessonChoiceOption.jp(text: 'で', romaji: 'de'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'ラジオ adalah objek dari ききます (mendengarkan), jadi memakai を.',
        en: 'ラジオ is the direct object of ききます (listen), so it takes を.',
      ),
      needsReview: true,
    ),
    // 3. orthography
    LessonExercise(
      id: 'u2_kw_s3_q3',
      unitId: 2,
      lessonId: 'katakana_words',
      starTier: 3,
      type: LessonExerciseType.orthography,
      jlptType: ExamQuestionType.orthography,
      skill: LessonSkill.vocab,
      promptJp: 'しゃつ',
      promptText: BilingualText(id: 'Kemeja (shatsu)', en: 'Shirt (shatsu)'),
      options: [
        LessonChoiceOption.jp(text: 'シャツ'),
        LessonChoiceOption.jp(text: 'シヤツ'),
        LessonChoiceOption.jp(text: 'ジャツ'),
        LessonChoiceOption.jp(text: 'シャシ'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Kemeja ditulis シャツ dengan ャ kecil dan ツ (bukan シ).',
        en: 'Shirt is written シャツ using small ャ and ツ (not シ).',
      ),
      needsReview: true,
    ),
    // 4. fillBlank (vocab)
    LessonExercise(
      id: 'u2_kw_s3_q4',
      unitId: 2,
      lessonId: 'katakana_words',
      starTier: 3,
      type: LessonExerciseType.fillBlank,
      jlptType: ExamQuestionType.contextVocab,
      skill: LessonSkill.vocab,
      promptJp: 'ペン で（　　）に かんじ を かきます。',
      promptRomaji: 'pen de (  ) ni kanji o kakimasu.',
      options: [
        LessonChoiceOption.jp(text: 'ノート', romaji: 'nooto'),
        LessonChoiceOption.jp(text: 'ネクタイ', romaji: 'nekutai'),
        LessonChoiceOption.jp(text: 'ラジオ', romaji: 'rajio'),
        LessonChoiceOption.jp(text: 'シャツ', romaji: 'shatsu'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Menulis kanji dengan pena dilakukan di ノート (buku catatan).',
        en: 'You write kanji with a pen in a ノート (notebook).',
      ),
      needsReview: true,
    ),
    // 5. matchPairs
    LessonExercise(
      id: 'u2_kw_s3_q5',
      unitId: 2,
      lessonId: 'katakana_words',
      starTier: 3,
      type: LessonExerciseType.matchPairs,
      jlptType: ExamQuestionType.paraphrase,
      skill: LessonSkill.vocab,
      matchPairs: [
        MatchPairItem.wordMeaning(
          id: 'p1',
          leftJp: 'ラジオ',
          leftRomaji: 'rajio',
          meaning: BilingualText(id: 'Radio', en: 'Radio'),
        ),
        MatchPairItem.wordMeaning(
          id: 'p2',
          leftJp: 'カレンダー',
          leftRomaji: 'karendaa',
          meaning: BilingualText(id: 'Kalender', en: 'Calendar'),
        ),
        MatchPairItem.wordMeaning(
          id: 'p3',
          leftJp: 'シャツ',
          leftRomaji: 'shatsu',
          meaning: BilingualText(id: 'Kemeja', en: 'Shirt'),
        ),
        MatchPairItem.wordMeaning(
          id: 'p4',
          leftJp: 'ネクタイ',
          leftRomaji: 'nekutai',
          meaning: BilingualText(id: 'Dasi', en: 'Necktie'),
        ),
      ],
      explanation: BilingualText(
        id: 'Latih membaca kombinasi bunyi Katakana seperti シャ dan レンダー.',
        en: 'Practice reading Katakana combinations like シャ and レンダー.',
      ),
      needsReview: true,
    ),
    // 6. dialogBlank
    LessonExercise(
      id: 'u2_kw_s3_q6',
      unitId: 2,
      lessonId: 'katakana_words',
      starTier: 3,
      type: LessonExerciseType.dialogBlank,
      jlptType: ExamQuestionType.contextVocab,
      skill: LessonSkill.vocab,
      dialogTurns: [
        DialogTurn(
          speaker: 'Mochi',
          isMochi: true,
          textJp: 'きょう は なんにち です か。',
          romaji: 'kyou wa nannichi desu ka.',
        ),
        DialogTurn(
          speaker: 'Ken',
          textJp: '（　　）を みましょう。',
          romaji: '(  ) o mimashou.',
        ),
      ],
      options: [
        LessonChoiceOption.jp(text: 'カレンダー', romaji: 'karendaa'),
        LessonChoiceOption.jp(text: 'ネクタイ', romaji: 'nekutai'),
        LessonChoiceOption.jp(text: 'シャツ', romaji: 'shatsu'),
        LessonChoiceOption.jp(text: 'バス', romaji: 'basu'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Untuk mengecek tanggal (なんにち), kita melihat カレンダー (kalender).',
        en: 'To check the date (なんにち), you look at a カレンダー (calendar).',
      ),
      needsReview: true,
    ),
    // 7. orthography
    LessonExercise(
      id: 'u2_kw_s3_q7',
      unitId: 2,
      lessonId: 'katakana_words',
      starTier: 3,
      type: LessonExerciseType.orthography,
      jlptType: ExamQuestionType.orthography,
      skill: LessonSkill.vocab,
      promptJp: 'ねくたい',
      promptText: BilingualText(
        id: 'Dasi (nekutai)',
        en: 'Necktie (nekutai)',
      ),
      options: [
        LessonChoiceOption.jp(text: 'ネクタイ'),
        LessonChoiceOption.jp(text: 'ネグタイ'),
        LessonChoiceOption.jp(text: 'ネクダイ'),
        LessonChoiceOption.jp(text: 'ノクタイ'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Dasi ditulis ネクタイ (tanpa dakuten).',
        en: 'Necktie is written ネクタイ (no dakuten).',
      ),
      needsReview: true,
    ),
    // 8. chooseMeaning
    LessonExercise(
      id: 'u2_kw_s3_q8',
      unitId: 2,
      lessonId: 'katakana_words',
      starTier: 3,
      type: LessonExerciseType.chooseMeaning,
      jlptType: ExamQuestionType.paraphrase,
      skill: LessonSkill.vocab,
      promptJp: 'カレンダー',
      promptRomaji: 'karendaa',
      options: [
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Kalender', en: 'Calendar'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Kamera', en: 'Camera'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Buku catatan', en: 'Notebook'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Dasi', en: 'Necktie'),
        ),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'カレンダー (karendaa) berarti kalender.',
        en: 'カレンダー (karendaa) means calendar.',
      ),
      needsReview: true,
    ),
    // 9. fillBlank (grammar を)
    LessonExercise(
      id: 'u2_kw_s3_q9',
      unitId: 2,
      lessonId: 'katakana_words',
      starTier: 3,
      type: LessonExerciseType.fillBlank,
      jlptType: ExamQuestionType.grammarForm,
      skill: LessonSkill.grammar,
      promptJp: 'しろい シャツ（　　）かいました。',
      promptRomaji: 'shiroi shatsu (  ) kaimashita.',
      options: [
        LessonChoiceOption.jp(text: 'を', romaji: 'o'),
        LessonChoiceOption.jp(text: 'は', romaji: 'wa'),
        LessonChoiceOption.jp(text: 'へ', romaji: 'e'),
        LessonChoiceOption.jp(text: 'の', romaji: 'no'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'しろい シャツ (kemeja putih) adalah objek dari かいました (membeli), memakai を.',
        en: 'しろい シャツ (white shirt) is the object of かいました (bought), using を.',
      ),
      needsReview: true,
    ),
    // 10. wordBank (star slot preview!)
    LessonExercise(
      id: 'u2_kw_s3_q10',
      unitId: 2,
      lessonId: 'katakana_words',
      starTier: 3,
      type: LessonExerciseType.wordBank,
      jlptType: ExamQuestionType.sentenceStar,
      skill: LessonSkill.grammar,
      wordBank: WordBankConfig(
        promptMeaning: BilingualText(
          id: 'Saya mendengarkan radio di pagi hari.',
          en: 'I listen to the radio in the morning.',
        ),
        prefixJp: 'あさ ',
        prefixRomaji: 'asa ',
        suffixJp: '。',
        starSlotIndex: 1,
        correctSequence: [
          WordBankToken(id: 't1', surfaceJp: 'ラジオ', romaji: 'rajio'),
          WordBankToken(id: 't2', surfaceJp: 'を', romaji: 'o'),
          WordBankToken(id: 't3', surfaceJp: 'ききます', romaji: 'kikimasu'),
        ],
        distractors: [
          WordBankToken(id: 'd1', surfaceJp: 'へ', romaji: 'e'),
        ],
      ),
      explanation: BilingualText(
        id: 'Susunan tepat: あさ ラジオ を ききます (posisi ★ = を).',
        en: 'Correct order: あさ ラジオ を ききます (★ slot = を).',
      ),
      needsReview: true,
    ),
  ],
);
