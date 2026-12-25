import '../../simulation/simulation_models.dart';
import '../lesson_models.dart';

/// Unit 4 Lesson 3: Verb Basics 2 (`grammar_verbs_2`, `u4_verbs2_stars`).
///
/// Pure JLPT N5 verbs (`見る・聞く・読む・書く・話す`,
/// `泳ぐ・待つ・座る・立つ・会う`, `使う・作る・教える・習う・乗る`)
/// introducing polite requests (`〜てください`) and progressive (`〜ています`) +
/// `miniReading` + `infoReading`. All original, `needsReview: true`.
const LessonDefinition unit4Verbs2Lesson = LessonDefinition(
  unitId: 4,
  lessonId: 'grammar_verbs_2',
  progressKey: 'u4_verbs2_stars',
  title: BilingualText(
    id: 'Kata Kerja 2',
    en: 'Verb Basics 2',
  ),
  starSessions: [
    _verbs2Star1,
    _verbs2Star2,
    _verbs2Star3,
  ],
);

// =============================================================================
// STAR 1: Study & Communication (見る, 聞く, 読む, 書く, 話す)
// =============================================================================
const LessonStarSession _verbs2Star1 = LessonStarSession(
  starTier: 1,
  exercises: [
    LessonExercise(
      id: 'u4_v2_s1_intro',
      unitId: 4,
      lessonId: 'grammar_verbs_2',
      starTier: 1,
      type: LessonExerciseType.introCard,
      skill: LessonSkill.vocab,
      introItems: [
        VocabIntroItem(
          kanji: '見ます',
          kana: 'みます',
          romaji: 'mimasu',
          meaning: BilingualText(id: 'Melihat / Menonton', en: 'See / Watch'),
        ),
        VocabIntroItem(
          kanji: '聞きます',
          kana: 'ききます',
          romaji: 'kikimasu',
          meaning: BilingualText(id: 'Mendengarkan / Bertanya', en: 'Listen / Ask'),
        ),
        VocabIntroItem(
          kanji: '読みます',
          kana: 'よみます',
          romaji: 'yomimasu',
          meaning: BilingualText(id: 'Membaca', en: 'Read'),
          exampleJp: 'としょかん で 本 を 読みます。',
          exampleRomaji: 'toshokan de hon o yomimasu.',
          exampleMeaning: BilingualText(id: 'Membaca buku di perpustakaan.', en: 'Read a book at the library.'),
        ),
        VocabIntroItem(
          kanji: '書きます',
          kana: 'かきます',
          romaji: 'kakimasu',
          meaning: BilingualText(id: 'Menulis', en: 'Write'),
        ),
        VocabIntroItem(
          kanji: '話します',
          kana: 'はなします',
          romaji: 'hanashimasu',
          meaning: BilingualText(id: 'Berbicara', en: 'Speak / Talk'),
        ),
      ],
      needsReview: true,
    ),
    LessonExercise(
      id: 'u4_v2_s1_tip',
      unitId: 4,
      lessonId: 'grammar_verbs_2',
      starTier: 1,
      type: LessonExerciseType.grammarTip,
      skill: LessonSkill.grammar,
      grammarTip: GrammarTipContent(
        title: BilingualText(
          id: 'Partikel で untuk Alat & Bahasa Komunikasi',
          en: 'Particle で for Tools & Language of Communication',
        ),
        summary: BilingualText(
          id: 'Gunakan で setelah alat atau bahasa saat menulis atau berbicara: ペン で 書きます (menulis dengan pena), にほんご で 話します (berbicara dalam bahasa Jepang).',
          en: 'Use で after the tool or language used: ペン で 書きます (write with a pen), にほんご で 話します (speak in Japanese).',
        ),
        exampleJp: 'クラス で にほんご で 話します。',
        exampleRomaji: 'kurasu de nihongo de hanashimasu.',
        exampleMeaning: BilingualText(
          id: 'Berbicara dalam bahasa Jepang di kelas.',
          en: 'Speak in Japanese in class.',
        ),
      ),
      needsReview: true,
    ),
    // 1. kanjiReading (読みます)
    LessonExercise(
      id: 'u4_v2_s1_q1',
      unitId: 4,
      lessonId: 'grammar_verbs_2',
      starTier: 1,
      type: LessonExerciseType.kanjiReading,
      jlptType: ExamQuestionType.kanjiReading,
      skill: LessonSkill.kanji,
      promptJp: 'まいあさ しんぶん を 読みます。',
      highlightTargetJp: '読みます',
      options: [
        LessonChoiceOption.jp(text: 'よみます'),
        LessonChoiceOption.jp(text: 'かきます'),
        LessonChoiceOption.jp(text: 'ききます'),
        LessonChoiceOption.jp(text: 'みます'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: '読みます dibaca よみます (membaca).',
        en: '読みます is read よみます (read).',
      ),
      needsReview: true,
    ),
    // 2. fillBlank (vocab)
    LessonExercise(
      id: 'u4_v2_s1_q2',
      unitId: 4,
      lessonId: 'grammar_verbs_2',
      starTier: 1,
      type: LessonExerciseType.fillBlank,
      jlptType: ExamQuestionType.contextVocab,
      skill: LessonSkill.vocab,
      promptJp: 'へや で クラシック の おんがく を（　　）。',
      promptRomaji: 'heya de kurashikku no ongaku o (  ).',
      options: [
        LessonChoiceOption.jp(text: '聞きます', romaji: 'kikimasu'),
        LessonChoiceOption.jp(text: '書きます', romaji: 'kakimasu'),
        LessonChoiceOption.jp(text: '読みます', romaji: 'yomimasu'),
        LessonChoiceOption.jp(text: '食べます', romaji: 'tabemasu'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'おんがく (musik) berpasangan dengan 聞きます (mendengarkan).',
        en: 'おんがく (music) pairs with 聞きます (listen).',
      ),
      needsReview: true,
    ),
    // 3. orthography
    LessonExercise(
      id: 'u4_v2_s1_q3',
      unitId: 4,
      lessonId: 'grammar_verbs_2',
      starTier: 1,
      type: LessonExerciseType.orthography,
      jlptType: ExamQuestionType.orthography,
      skill: LessonSkill.kanji,
      promptJp: 'かきます',
      promptText: BilingualText(id: 'Menulis (kakimasu)', en: 'Write (kakimasu)'),
      options: [
        LessonChoiceOption.jp(text: '書きます'),
        LessonChoiceOption.jp(text: '読みます'),
        LessonChoiceOption.jp(text: '聞きます'),
        LessonChoiceOption.jp(text: '話します'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'かきます (menulis) ditulis 書きます.',
        en: 'かきます (write) is written 書きます.',
      ),
      needsReview: true,
    ),
    // 4. matchPairs
    LessonExercise(
      id: 'u4_v2_s1_q4',
      unitId: 4,
      lessonId: 'grammar_verbs_2',
      starTier: 1,
      type: LessonExerciseType.matchPairs,
      jlptType: ExamQuestionType.kanjiReading,
      skill: LessonSkill.kanji,
      matchPairs: [
        MatchPairItem.kanjiReading(id: 'p1', leftJp: '見ます', readingKana: 'みます'),
        MatchPairItem.kanjiReading(id: 'p2', leftJp: '聞きます', readingKana: 'ききます'),
        MatchPairItem.kanjiReading(id: 'p3', leftJp: '書きます', readingKana: 'かきます'),
        MatchPairItem.kanjiReading(id: 'p4', leftJp: '話します', readingKana: 'はなします'),
      ],
      explanation: BilingualText(
        id: 'Empat kanji kata kerja komunikasi inti JLPT N5.',
        en: 'Four core JLPT N5 study and communication verb kanji.',
      ),
      needsReview: true,
    ),
    // 5. fillBlank (grammar で language)
    LessonExercise(
      id: 'u4_v2_s1_q5',
      unitId: 4,
      lessonId: 'grammar_verbs_2',
      starTier: 1,
      type: LessonExerciseType.fillBlank,
      jlptType: ExamQuestionType.grammarForm,
      skill: LessonSkill.grammar,
      promptJp: 'せんせい と にほんご（　　）話しました。',
      promptRomaji: 'sensei to nihongo (  ) hanashimashita.',
      options: [
        LessonChoiceOption.jp(text: 'で', romaji: 'de'),
        LessonChoiceOption.jp(text: 'へ', romaji: 'e'),
        LessonChoiceOption.jp(text: 'の', romaji: 'no'),
        LessonChoiceOption.jp(text: 'に', romaji: 'ni'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Bahasa yang digunakan untuk berbicara memakai partikel で (にほんご で).',
        en: 'The language spoken in uses particle で (にほんご で).',
      ),
      needsReview: true,
    ),
    // 6. dialogBlank
    LessonExercise(
      id: 'u4_v2_s1_q6',
      unitId: 4,
      lessonId: 'grammar_verbs_2',
      starTier: 1,
      type: LessonExerciseType.dialogBlank,
      jlptType: ExamQuestionType.contextVocab,
      skill: LessonSkill.vocab,
      dialogTurns: [
        DialogTurn(
          speaker: 'Mochi',
          isMochi: true,
          textJp: 'きのう の よる、なに を しました か。',
          romaji: 'kinou no yoru, nani o shimashita ka.',
        ),
        DialogTurn(
          speaker: 'Ken',
          textJp: 'いえ で えいが を（　　）。',
          romaji: 'ie de eiga o (  ).',
        ),
      ],
      options: [
        LessonChoiceOption.jp(text: '見ました', romaji: 'mimashita'),
        LessonChoiceOption.jp(text: '書きました', romaji: 'kakimashita'),
        LessonChoiceOption.jp(text: '読みました', romaji: 'yomimashita'),
        LessonChoiceOption.jp(text: '話しました', romaji: 'hanashimashita'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'えいが (film) berpasangan dengan 見ました (menonton).',
        en: 'えいが (movie) pairs with 見ました (watched).',
      ),
      needsReview: true,
    ),
    // 7. chooseMeaning
    LessonExercise(
      id: 'u4_v2_s1_q7',
      unitId: 4,
      lessonId: 'grammar_verbs_2',
      starTier: 1,
      type: LessonExerciseType.chooseMeaning,
      jlptType: ExamQuestionType.paraphrase,
      skill: LessonSkill.vocab,
      promptJp: '話します',
      promptRomaji: 'hanashimasu',
      options: [
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Berbicara', en: 'Speak / Talk'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Membaca', en: 'Read'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Mendengar', en: 'Listen'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Menulis', en: 'Write'),
        ),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: '話します (はなします) berarti berbicara.',
        en: '話します (はなします) means to speak/talk.',
      ),
      needsReview: true,
    ),
    // 8. wordBank (★ slot)
    LessonExercise(
      id: 'u4_v2_s1_q8',
      unitId: 4,
      lessonId: 'grammar_verbs_2',
      starTier: 1,
      type: LessonExerciseType.wordBank,
      jlptType: ExamQuestionType.sentenceStar,
      skill: LessonSkill.grammar,
      wordBank: WordBankConfig(
        promptMeaning: BilingualText(
          id: 'Saya menulis nama dengan pena.',
          en: 'I write my name with a pen.',
        ),
        suffixJp: '。',
        starSlotIndex: 2,
        correctSequence: [
          WordBankToken(id: 't1', surfaceJp: 'ペン', romaji: 'pen'),
          WordBankToken(id: 't2', surfaceJp: 'で', romaji: 'de'),
          WordBankToken(id: 't3', surfaceJp: 'なまえ を', romaji: 'namae o'),
          WordBankToken(id: 't4', surfaceJp: '書きます', romaji: 'kakimasu'),
        ],
        distractors: [
          WordBankToken(id: 'd1', surfaceJp: 'に', romaji: 'ni'),
        ],
      ),
      explanation: BilingualText(
        id: 'Susunan tepat: ペン で なまえ を 書きます (★ = なまえ を).',
        en: 'Correct order: ペン で なまえ を 書きます (★ = なまえ を).',
      ),
      needsReview: true,
    ),
    // 9. miniReading
    LessonExercise(
      id: 'u4_v2_s1_q9',
      unitId: 4,
      lessonId: 'grammar_verbs_2',
      starTier: 1,
      type: LessonExerciseType.miniReading,
      jlptType: ExamQuestionType.shortReading,
      skill: LessonSkill.reading,
      readingPassage: MiniReadingPassage(
        titleJp: 'にほんご の クラス',
        bodyJp: 'クラス で みんな にほんご で 話します。せんせい の はなし を 聞いて、ノート に かんじ を 書きます。',
      ),
      promptText: BilingualText(
        id: 'Apa yang ditulis murid di buku catatan?',
        en: 'What do the students write in their notebooks?',
      ),
      options: [
        LessonChoiceOption.jp(text: 'かんじ'),
        LessonChoiceOption.jp(text: 'しんぶん'),
        LessonChoiceOption.jp(text: 'えいが'),
        LessonChoiceOption.jp(text: 'おんがく'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Kalimat kedua: ノート に かんじ を 書きます (menulis kanji di buku catatan).',
        en: 'The second sentence states: ノート に かんじ を 書きます (write kanji in notebooks).',
      ),
      needsReview: true,
    ),
    // 10. infoReading
    LessonExercise(
      id: 'u4_v2_s1_q10',
      unitId: 4,
      lessonId: 'grammar_verbs_2',
      starTier: 1,
      type: LessonExerciseType.infoReading,
      jlptType: ExamQuestionType.infoRetrieval,
      skill: LessonSkill.reading,
      infoTable: ExamInfoTable(
        headingJp: 'えいがかん の じかん',
        rows: [
          ExamInfoRow(labelJp: 'にほん の えいが', valueJp: '11:00 / 15:00'),
          ExamInfoRow(labelJp: 'アニメ の えいが', valueJp: '10:30 / 14:00'),
        ],
      ),
      promptText: BilingualText(
        id: 'Jam berapa film anime diputar pada siang hari?',
        en: 'What time does the anime movie play in the afternoon?',
      ),
      options: [
        LessonChoiceOption.jp(text: '14:00'),
        LessonChoiceOption.jp(text: '10:30'),
        LessonChoiceOption.jp(text: '11:00'),
        LessonChoiceOption.jp(text: '15:00'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Pada baris アニメ の えいが, jadwal siang adalah 14:00.',
        en: 'On the アニメ の えいが row, the afternoon showing is at 14:00.',
      ),
      needsReview: true,
    ),
  ],
);

// =============================================================================
// STAR 2: Everyday Actions (泳ぐ, 待つ, 座る, 立つ, 会う) + 〜てください
// =============================================================================
const LessonStarSession _verbs2Star2 = LessonStarSession(
  starTier: 2,
  exercises: [
    LessonExercise(
      id: 'u4_v2_s2_intro',
      unitId: 4,
      lessonId: 'grammar_verbs_2',
      starTier: 2,
      type: LessonExerciseType.introCard,
      skill: LessonSkill.vocab,
      introItems: [
        VocabIntroItem(
          kanji: '泳ぎます',
          kana: 'およぎます',
          romaji: 'oyogimasu',
          meaning: BilingualText(id: 'Berenang', en: 'Swim'),
        ),
        VocabIntroItem(
          kanji: '待ちます',
          kana: 'まちます',
          romaji: 'machimasu',
          meaning: BilingualText(id: 'Menunggu', en: 'Wait'),
          exampleJp: 'ちょっと 待って ください。',
          exampleRomaji: 'chotto matte kudasai.',
          exampleMeaning: BilingualText(id: 'Tolong tunggu sebentar.', en: 'Please wait a moment.'),
        ),
        VocabIntroItem(
          kanji: '座ります',
          kana: 'すわります',
          romaji: 'suwarimasu',
          meaning: BilingualText(id: 'Duduk', en: 'Sit down'),
        ),
        VocabIntroItem(
          kanji: '立ちます',
          kana: 'たちます',
          romaji: 'tachimasu',
          meaning: BilingualText(id: 'Berdiri', en: 'Stand up'),
        ),
        VocabIntroItem(
          kanji: '会います',
          kana: 'あいます',
          romaji: 'aimasu',
          meaning: BilingualText(id: 'Bertemu (〜に 会います)', en: 'Meet (〜に 会います)'),
        ),
      ],
      needsReview: true,
    ),
    LessonExercise(
      id: 'u4_v2_s2_tip',
      unitId: 4,
      lessonId: 'grammar_verbs_2',
      starTier: 2,
      type: LessonExerciseType.grammarTip,
      skill: LessonSkill.grammar,
      grammarTip: GrammarTipContent(
        title: BilingualText(
          id: 'Permintaan Sopan 〜てください & Partikel 〜に 会います',
          en: 'Polite Request 〜てください & 〜に 会います',
        ),
        summary: BilingualText(
          id: 'Gunakan bentuk て + ください untuk meminta dengan sopan (待って ください, 座って ください). Untuk "bertemu seseorang", gunakan に (友だち に 会います).',
          en: 'Use て-form + ください for polite requests (待って ください, 座って ください). "Meet someone" takes に (友だち に 会います).',
        ),
        exampleJp: 'ここ に 座って ください。',
        exampleRomaji: 'koko ni suwatte kudasai.',
        exampleMeaning: BilingualText(
          id: 'Silakan duduk di sini.',
          en: 'Please sit here.',
        ),
      ),
      needsReview: true,
    ),
    // 1. kanjiReading (会います)
    LessonExercise(
      id: 'u4_v2_s2_q1',
      unitId: 4,
      lessonId: 'grammar_verbs_2',
      starTier: 2,
      type: LessonExerciseType.kanjiReading,
      jlptType: ExamQuestionType.kanjiReading,
      skill: LessonSkill.kanji,
      promptJp: '駅 で 友だち に 会います。',
      highlightTargetJp: '会います',
      options: [
        LessonChoiceOption.jp(text: 'あいます'),
        LessonChoiceOption.jp(text: 'まちます'),
        LessonChoiceOption.jp(text: 'たちます'),
        LessonChoiceOption.jp(text: 'かいます'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: '会います dibaca あいます (bertemu).',
        en: '会います is read あいます (meet).',
      ),
      needsReview: true,
    ),
    // 2. fillBlank (grammar 〜てください)
    LessonExercise(
      id: 'u4_v2_s2_q2',
      unitId: 4,
      lessonId: 'grammar_verbs_2',
      starTier: 2,
      type: LessonExerciseType.fillBlank,
      jlptType: ExamQuestionType.grammarForm,
      skill: LessonSkill.grammar,
      promptJp: 'すみません、ちょっと（　　）ください。',
      promptRomaji: 'sumimasen, chotto (  ) kudasai.',
      options: [
        LessonChoiceOption.jp(text: '待って', romaji: 'matte'),
        LessonChoiceOption.jp(text: '待ちます', romaji: 'machimasu'),
        LessonChoiceOption.jp(text: '待った', romaji: 'matta'),
        LessonChoiceOption.jp(text: '待たない', romaji: 'matanai'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Sebelum ください wajib menggunakan bentuk て: 待って ください (tolong tunggu).',
        en: 'Before ください, always use the て-form: 待って ください (please wait).',
      ),
      needsReview: true,
    ),
    // 3. fillBlank (grammar に with 会います)
    LessonExercise(
      id: 'u4_v2_s2_q3',
      unitId: 4,
      lessonId: 'grammar_verbs_2',
      starTier: 2,
      type: LessonExerciseType.fillBlank,
      jlptType: ExamQuestionType.grammarForm,
      skill: LessonSkill.grammar,
      promptJp: 'あした 駅 の まえ で せんせい（　　）会います。',
      promptRomaji: 'ashita eki no mae de sensei (  ) aimasu.',
      options: [
        LessonChoiceOption.jp(text: 'に', romaji: 'ni'),
        LessonChoiceOption.jp(text: 'を', romaji: 'o'),
        LessonChoiceOption.jp(text: 'へ', romaji: 'e'),
        LessonChoiceOption.jp(text: 'で', romaji: 'de'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Orang yang ditemui dengan 会います ditandai partikel に (せんせい に 会います).',
        en: 'The person you meet with 会います takes particle に (せんせい に 会います).',
      ),
      needsReview: true,
    ),
    // 4. matchPairs
    LessonExercise(
      id: 'u4_v2_s2_q4',
      unitId: 4,
      lessonId: 'grammar_verbs_2',
      starTier: 2,
      type: LessonExerciseType.matchPairs,
      jlptType: ExamQuestionType.paraphrase,
      skill: LessonSkill.vocab,
      matchPairs: [
        MatchPairItem.wordMeaning(
          id: 'p1',
          leftJp: '泳ぎます',
          leftRomaji: 'oyogimasu',
          meaning: BilingualText(id: 'Berenang', en: 'Swim'),
        ),
        MatchPairItem.wordMeaning(
          id: 'p2',
          leftJp: '待ちます',
          leftRomaji: 'machimasu',
          meaning: BilingualText(id: 'Menunggu', en: 'Wait'),
        ),
        MatchPairItem.wordMeaning(
          id: 'p3',
          leftJp: '座ります',
          leftRomaji: 'suwarimasu',
          meaning: BilingualText(id: 'Duduk', en: 'Sit down'),
        ),
        MatchPairItem.wordMeaning(
          id: 'p4',
          leftJp: '立ちます',
          leftRomaji: 'tachimasu',
          meaning: BilingualText(id: 'Berdiri', en: 'Stand up'),
        ),
      ],
      explanation: BilingualText(
        id: 'Cocokkan empat kata kerja aktivitas harian N5.',
        en: 'Match four everyday N5 action verbs.',
      ),
      needsReview: true,
    ),
    // 5. dialogBlank
    LessonExercise(
      id: 'u4_v2_s2_q5',
      unitId: 4,
      lessonId: 'grammar_verbs_2',
      starTier: 2,
      type: LessonExerciseType.dialogBlank,
      jlptType: ExamQuestionType.grammarForm,
      skill: LessonSkill.grammar,
      dialogTurns: [
        DialogTurn(
          speaker: 'Mochi',
          isMochi: true,
          textJp: 'どうぞ、この いす に（　　）ください。',
          romaji: 'douzo, kono isu ni (  ) kudasai.',
        ),
        DialogTurn(
          speaker: 'Guest',
          textJp: 'ありがとうございます。',
          romaji: 'arigatou gozaimasu.',
        ),
      ],
      options: [
        LessonChoiceOption.jp(text: '座って', romaji: 'suwatte'),
        LessonChoiceOption.jp(text: '泳いで', romaji: 'oyoide'),
        LessonChoiceOption.jp(text: '会って', romaji: 'atte'),
        LessonChoiceOption.jp(text: '読んで', romaji: 'yonde'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'いす に (di kursi) berpasangan dengan 座って ください (silakan duduk).',
        en: 'いす に (on the chair) pairs with 座って ください (please sit down).',
      ),
      needsReview: true,
    ),
    // 6. orthography
    LessonExercise(
      id: 'u4_v2_s2_q6',
      unitId: 4,
      lessonId: 'grammar_verbs_2',
      starTier: 2,
      type: LessonExerciseType.orthography,
      jlptType: ExamQuestionType.orthography,
      skill: LessonSkill.kanji,
      promptJp: 'たちます',
      promptText: BilingualText(id: 'Berdiri (tachimasu)', en: 'Stand up (tachimasu)'),
      options: [
        LessonChoiceOption.jp(text: '立ちます'),
        LessonChoiceOption.jp(text: '座ります'),
        LessonChoiceOption.jp(text: '待ちます'),
        LessonChoiceOption.jp(text: '会います'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'たちます (berdiri) ditulis 立ちます.',
        en: 'たちます (stand up) is written 立ちます.',
      ),
      needsReview: true,
    ),
    // 7. chooseMeaning
    LessonExercise(
      id: 'u4_v2_s2_q7',
      unitId: 4,
      lessonId: 'grammar_verbs_2',
      starTier: 2,
      type: LessonExerciseType.chooseMeaning,
      jlptType: ExamQuestionType.paraphrase,
      skill: LessonSkill.vocab,
      promptJp: 'プール で 泳ぎます',
      promptRomaji: 'puuru de oyogimasu',
      options: [
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Berenang di kolam renang', en: 'Swim in the pool'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Duduk di dekat kolam', en: 'Sit by the pool'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Menunggu di kolam', en: 'Wait at the pool'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Berdiri di kolam', en: 'Stand in the pool'),
        ),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: '泳ぎます (およぎます) berarti berenang.',
        en: '泳ぎます (およぎます) means to swim.',
      ),
      needsReview: true,
    ),
    // 8. wordBank (★ slot)
    LessonExercise(
      id: 'u4_v2_s2_q8',
      unitId: 4,
      lessonId: 'grammar_verbs_2',
      starTier: 2,
      type: LessonExerciseType.wordBank,
      jlptType: ExamQuestionType.sentenceStar,
      skill: LessonSkill.grammar,
      wordBank: WordBankConfig(
        promptMeaning: BilingualText(
          id: 'Tolong tunggu di depan stasiun.',
          en: 'Please wait in front of the station.',
        ),
        suffixJp: '。',
        starSlotIndex: 1,
        correctSequence: [
          WordBankToken(id: 't1', surfaceJp: '駅 の まえ', romaji: 'eki no mae'),
          WordBankToken(id: 't2', surfaceJp: 'で', romaji: 'de'),
          WordBankToken(id: 't3', surfaceJp: '待って', romaji: 'matte'),
          WordBankToken(id: 't4', surfaceJp: 'ください', romaji: 'kudasai'),
        ],
        distractors: [
          WordBankToken(id: 'd1', surfaceJp: 'を', romaji: 'o'),
        ],
      ),
      explanation: BilingualText(
        id: 'Susunan tepat: 駅 の まえ で 待って ください (★ = で).',
        en: 'Correct order: 駅 の まえ で 待って ください (★ = で).',
      ),
      needsReview: true,
    ),
    // 9. miniReading
    LessonExercise(
      id: 'u4_v2_s2_q9',
      unitId: 4,
      lessonId: 'grammar_verbs_2',
      starTier: 2,
      type: LessonExerciseType.miniReading,
      jlptType: ExamQuestionType.shortReading,
      skill: LessonSkill.reading,
      readingPassage: MiniReadingPassage(
        titleJp: '土ようび の やくそく',
        bodyJp: '土ようび の ごご 一時 に、駅 の 出口 で さくらさん に 会います。そのあと、いっしょに コーヒー を 飲みます。',
      ),
      promptText: BilingualText(
        id: 'Jam berapa mereka bertemu di pintu keluar stasiun?',
        en: 'What time are they meeting at the station exit?',
      ),
      options: [
        LessonChoiceOption.jp(text: 'ごご 一時'),
        LessonChoiceOption.jp(text: 'ごぜん 一時'),
        LessonChoiceOption.jp(text: 'ごご 二時'),
        LessonChoiceOption.jp(text: 'ごご 三時'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Kalimat pertama: 土ようび の ごご 一時 に ... 会います.',
        en: 'The first sentence states: 土ようび の ごご 一時 に ... 会います.',
      ),
      needsReview: true,
    ),
    // 10. infoReading
    LessonExercise(
      id: 'u4_v2_s2_q10',
      unitId: 4,
      lessonId: 'grammar_verbs_2',
      starTier: 2,
      type: LessonExerciseType.infoReading,
      jlptType: ExamQuestionType.infoRetrieval,
      skill: LessonSkill.reading,
      infoTable: ExamInfoTable(
        headingJp: 'プール の あんない',
        rows: [
          ExamInfoRow(labelJp: 'あさ の じかん', valueJp: '9:00 - 12:00'),
          ExamInfoRow(labelJp: 'ごご の じかん', valueJp: '13:00 - 18:00'),
          ExamInfoRow(labelJp: 'おとな', valueJp: '500円'),
          ExamInfoRow(labelJp: '子ども', valueJp: '200円'),
        ],
      ),
      promptText: BilingualText(
        id: 'Berapa biaya masuk kolam renang untuk anak-anak?',
        en: 'How much is pool admission for children?',
      ),
      options: [
        LessonChoiceOption.jp(text: '200円'),
        LessonChoiceOption.jp(text: '500円'),
        LessonChoiceOption.jp(text: '700円'),
        LessonChoiceOption.jp(text: '300円'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Pada baris 子ども (anak-anak), biayanya 200円.',
        en: 'On the 子ども (children) row, admission is 200円.',
      ),
      needsReview: true,
    ),
  ],
);

// =============================================================================
// STAR 3: Using, Making, Teaching, Riding (使う, 作る, 教える, 習う, 乗る) + 〜ています
// =============================================================================
const LessonStarSession _verbs2Star3 = LessonStarSession(
  starTier: 3,
  exercises: [
    LessonExercise(
      id: 'u4_v2_s3_intro',
      unitId: 4,
      lessonId: 'grammar_verbs_2',
      starTier: 3,
      type: LessonExerciseType.introCard,
      skill: LessonSkill.vocab,
      introItems: [
        VocabIntroItem(
          kanji: '使います',
          kana: 'つかいます',
          romaji: 'tsukaimasu',
          meaning: BilingualText(id: 'Menggunakan / Memakai', en: 'Use'),
        ),
        VocabIntroItem(
          kanji: '作ります',
          kana: 'つくります',
          romaji: 'tsukurimasu',
          meaning: BilingualText(id: 'Membuat / Memasak', en: 'Make / Cook'),
          exampleJp: 'いま カレー を 作って います。',
          exampleRomaji: 'ima karee o tsukutte imasu.',
          exampleMeaning: BilingualText(id: 'Sekarang sedang memasak kari.', en: 'Currently cooking curry.'),
        ),
        VocabIntroItem(
          kanji: '教えます',
          kana: 'おしえます',
          romaji: 'oshiemasu',
          meaning: BilingualText(id: 'Mengajar / Memberi tahu', en: 'Teach / Tell'),
        ),
        VocabIntroItem(
          kanji: '習います',
          kana: 'ならいます',
          romaji: 'naraimasu',
          meaning: BilingualText(id: 'Belajar (dari guru)', en: 'Learn (from someone)'),
        ),
        VocabIntroItem(
          kanji: '乗ります',
          kana: 'のります',
          romaji: 'norimasu',
          meaning: BilingualText(id: 'Naik (kendaraan: 〜に 乗ります)', en: 'Ride / Board (〜に 乗ります)'),
        ),
      ],
      needsReview: true,
    ),
    LessonExercise(
      id: 'u4_v2_s3_tip',
      unitId: 4,
      lessonId: 'grammar_verbs_2',
      starTier: 3,
      type: LessonExerciseType.grammarTip,
      skill: LessonSkill.grammar,
      grammarTip: GrammarTipContent(
        title: BilingualText(
          id: 'Bentuk Sedang 〜ています & Naik Kendaraan 〜に 乗ります',
          en: 'Progressive 〜ています & Boarding 〜に 乗ります',
        ),
        summary: BilingualText(
          id: 'Bentuk て + います menyatakan aksi yang sedang berlangsung (いま 読んで います). Untuk naik bus/kereta, gunakan に (電車 に 乗ります).',
          en: 'て-form + います shows an ongoing action (いま 読んで います). Boarding a bus/train uses に (電車 に 乗ります).',
        ),
        exampleJp: 'わたし は 駅 で 電車 に 乗ります。',
        exampleRomaji: 'watashi wa eki de densha ni norimasu.',
        exampleMeaning: BilingualText(
          id: 'Saya naik kereta di stasiun.',
          en: 'I board the train at the station.',
        ),
      ),
      needsReview: true,
    ),
    // 1. kanjiReading (作ります)
    LessonExercise(
      id: 'u4_v2_s3_q1',
      unitId: 4,
      lessonId: 'grammar_verbs_2',
      starTier: 3,
      type: LessonExerciseType.kanjiReading,
      jlptType: ExamQuestionType.kanjiReading,
      skill: LessonSkill.kanji,
      promptJp: 'まいばん ばんごはん を 作ります。',
      highlightTargetJp: '作ります',
      options: [
        LessonChoiceOption.jp(text: 'つくります'),
        LessonChoiceOption.jp(text: 'つかいます'),
        LessonChoiceOption.jp(text: 'のります'),
        LessonChoiceOption.jp(text: 'ならいます'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: '作ります dibaca つくります (membuat/memasak).',
        en: '作ります is read つくります (make/cook).',
      ),
      needsReview: true,
    ),
    // 2. fillBlank (grammar 〜ています)
    LessonExercise(
      id: 'u4_v2_s3_q2',
      unitId: 4,
      lessonId: 'grammar_verbs_2',
      starTier: 3,
      type: LessonExerciseType.fillBlank,
      jlptType: ExamQuestionType.grammarForm,
      skill: LessonSkill.grammar,
      promptJp: 'いま はは は だいどころ で カレー を（　　）。',
      promptRomaji: 'ima haha wa daidokoro de karee o (  ).',
      options: [
        LessonChoiceOption.jp(text: '作って います', romaji: 'tsukutte imasu'),
        LessonChoiceOption.jp(text: '作りました', romaji: 'tsukurimashita'),
        LessonChoiceOption.jp(text: '作りません', romaji: 'tsukurimasen'),
        LessonChoiceOption.jp(text: '作りましょう', romaji: 'tsukurimashou'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'いま (sekarang) menandakan aksi sedang berlangsung: 作って います.',
        en: 'いま (right now) indicates an ongoing action: 作って います.',
      ),
      needsReview: true,
    ),
    // 3. fillBlank (grammar に with 乗ります)
    LessonExercise(
      id: 'u4_v2_s3_q3',
      unitId: 4,
      lessonId: 'grammar_verbs_2',
      starTier: 3,
      type: LessonExerciseType.fillBlank,
      jlptType: ExamQuestionType.grammarForm,
      skill: LessonSkill.grammar,
      promptJp: '駅 で バス（　　）乗ります。',
      promptRomaji: 'eki de basu (  ) norimasu.',
      options: [
        LessonChoiceOption.jp(text: 'に', romaji: 'ni'),
        LessonChoiceOption.jp(text: 'を', romaji: 'o'),
        LessonChoiceOption.jp(text: 'へ', romaji: 'e'),
        LessonChoiceOption.jp(text: 'の', romaji: 'no'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Kendaraan yang dinaiki dengan 乗ります selalu memakai partikel に.',
        en: 'The vehicle boarded with 乗ります always takes particle に.',
      ),
      needsReview: true,
    ),
    // 4. matchPairs
    LessonExercise(
      id: 'u4_v2_s3_q4',
      unitId: 4,
      lessonId: 'grammar_verbs_2',
      starTier: 3,
      type: LessonExerciseType.matchPairs,
      jlptType: ExamQuestionType.paraphrase,
      skill: LessonSkill.vocab,
      matchPairs: [
        MatchPairItem.wordMeaning(
          id: 'p1',
          leftJp: '使います',
          leftRomaji: 'tsukaimasu',
          meaning: BilingualText(id: 'Menggunakan', en: 'Use'),
        ),
        MatchPairItem.wordMeaning(
          id: 'p2',
          leftJp: '教えます',
          leftRomaji: 'oshiemasu',
          meaning: BilingualText(id: 'Mengajar', en: 'Teach'),
        ),
        MatchPairItem.wordMeaning(
          id: 'p3',
          leftJp: '習います',
          leftRomaji: 'naraimasu',
          meaning: BilingualText(id: 'Belajar (dari guru)', en: 'Learn (from teacher)'),
        ),
        MatchPairItem.wordMeaning(
          id: 'p4',
          leftJp: '乗ります',
          leftRomaji: 'norimasu',
          meaning: BilingualText(id: 'Naik kendaraan', en: 'Ride / Board'),
        ),
      ],
      explanation: BilingualText(
        id: 'Perhatikan pasangan berlawanan 教えます (mengajar) dan 習います (belajar dari guru).',
        en: 'Notice the pair 教えます (teach) and 習います (learn from someone).',
      ),
      needsReview: true,
    ),
    // 5. dialogBlank
    LessonExercise(
      id: 'u4_v2_s3_q5',
      unitId: 4,
      lessonId: 'grammar_verbs_2',
      starTier: 3,
      type: LessonExerciseType.dialogBlank,
      jlptType: ExamQuestionType.contextVocab,
      skill: LessonSkill.vocab,
      dialogTurns: [
        DialogTurn(
          speaker: 'Mochi',
          isMochi: true,
          textJp: 'すみません、この かんじ の よみかた を（　　）ください。',
          romaji: 'sumimasen, kono kanji no yomikata o (  ) kudasai.',
        ),
        DialogTurn(
          speaker: 'Sensei',
          textJp: 'はい、これ は「えき」と よみます よ。',
          romaji: 'hai, kore wa "eki" to yomimasu yo.',
        ),
      ],
      options: [
        LessonChoiceOption.jp(text: '教えて', romaji: 'oshiete'),
        LessonChoiceOption.jp(text: '乗って', romaji: 'notte'),
        LessonChoiceOption.jp(text: '作って', romaji: 'tsukutte'),
        LessonChoiceOption.jp(text: '泳いで', romaji: 'oyoide'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Meminta guru memberi tahu cara baca memakai 教えて ください.',
        en: 'Asking a teacher to tell you a reading uses 教えて ください.',
      ),
      needsReview: true,
    ),
    // 6. chooseMeaning
    LessonExercise(
      id: 'u4_v2_s3_q6',
      unitId: 4,
      lessonId: 'grammar_verbs_2',
      starTier: 3,
      type: LessonExerciseType.chooseMeaning,
      jlptType: ExamQuestionType.paraphrase,
      skill: LessonSkill.vocab,
      promptJp: '使います',
      promptRomaji: 'tsukaimasu',
      options: [
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Menggunakan / Memakai', en: 'Use'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Membuat', en: 'Make'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Naik kereta', en: 'Board a train'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Mengajar', en: 'Teach'),
        ),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: '使います (つかいます) berarti menggunakan.',
        en: '使います (つかいます) means to use.',
      ),
      needsReview: true,
    ),
    // 7. fillBlank (vocab)
    LessonExercise(
      id: 'u4_v2_s3_q7',
      unitId: 4,
      lessonId: 'grammar_verbs_2',
      starTier: 3,
      type: LessonExerciseType.fillBlank,
      jlptType: ExamQuestionType.contextVocab,
      skill: LessonSkill.vocab,
      promptJp: 'たなかせんせい に にほんご を（　　）。',
      promptRomaji: 'tanakasensei ni nihongo o (  ).',
      options: [
        LessonChoiceOption.jp(text: '習って います', romaji: 'naratte imasu'),
        LessonChoiceOption.jp(text: '乗って います', romaji: 'notte imasu'),
        LessonChoiceOption.jp(text: '泳いで います', romaji: 'oyoide imasu'),
        LessonChoiceOption.jp(text: '立って います', romaji: 'tatte imasu'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Belajar bahasa Jepang dari guru Tanaka menggunakan 習って います.',
        en: 'Learning Japanese from Teacher Tanaka uses 習って います.',
      ),
      needsReview: true,
    ),
    // 8. wordBank (★ slot)
    LessonExercise(
      id: 'u4_v2_s3_q8',
      unitId: 4,
      lessonId: 'grammar_verbs_2',
      starTier: 3,
      type: LessonExerciseType.wordBank,
      jlptType: ExamQuestionType.sentenceStar,
      skill: LessonSkill.grammar,
      wordBank: WordBankConfig(
        promptMeaning: BilingualText(
          id: 'Sekarang saya sedang membaca buku.',
          en: 'Right now I am reading a book.',
        ),
        suffixJp: '。',
        starSlotIndex: 2,
        correctSequence: [
          WordBankToken(id: 't1', surfaceJp: 'いま', romaji: 'ima'),
          WordBankToken(id: 't2', surfaceJp: '本 を', romaji: 'hon o'),
          WordBankToken(id: 't3', surfaceJp: '読んで', romaji: 'yonde'),
          WordBankToken(id: 't4', surfaceJp: 'います', romaji: 'imasu'),
        ],
        distractors: [
          WordBankToken(id: 'd1', surfaceJp: '読みました', romaji: 'yomimashita'),
        ],
      ),
      explanation: BilingualText(
        id: 'Susunan tepat: いま 本 を 読んで います (★ = 読んで).',
        en: 'Correct order: いま 本 を 読んで います (★ = 読んで).',
      ),
      needsReview: true,
    ),
    // 9. miniReading
    LessonExercise(
      id: 'u4_v2_s3_q9',
      unitId: 4,
      lessonId: 'grammar_verbs_2',
      starTier: 3,
      type: LessonExerciseType.miniReading,
      jlptType: ExamQuestionType.shortReading,
      skill: LessonSkill.reading,
      readingPassage: MiniReadingPassage(
        titleJp: 'りょうり の れんしゅう',
        bodyJp: 'わたし は 毎週 日ようび に はは に りょうり を 習って います。今日 は カレー を 作りました。',
      ),
      promptText: BilingualText(
        id: 'Dari siapa penulis belajar memasak setiap Minggu?',
        en: 'From whom does the writer learn cooking every Sunday?',
      ),
      options: [
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Dari ibu (はは)', en: 'From mother (はは)'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Dari guru (せんせい)', en: 'From a teacher (せんせい)'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Dari teman (友だち)', en: 'From a friend (友だち)'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Dari ayah (ちち)', en: 'From father (ちち)'),
        ),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Teks menyatakan はは に りょうり を 習って います (belajar memasak dari ibu).',
        en: 'The text states はは に りょうり を 習って います (learning cooking from mother).',
      ),
      needsReview: true,
    ),
    // 10. infoReading
    LessonExercise(
      id: 'u4_v2_s3_q10',
      unitId: 4,
      lessonId: 'grammar_verbs_2',
      starTier: 3,
      type: LessonExerciseType.infoReading,
      jlptType: ExamQuestionType.infoRetrieval,
      skill: LessonSkill.reading,
      infoTable: ExamInfoTable(
        headingJp: 'りょうり クラス',
        rows: [
          ExamInfoRow(labelJp: 'A クラス（カレー）', valueJp: '火ようび 10:00'),
          ExamInfoRow(labelJp: 'B クラス（ケーキ）', valueJp: '木ようび 14:00'),
          ExamInfoRow(labelJp: 'C クラス（パン）', valueJp: '土ようび 10:00'),
        ],
      ),
      promptText: BilingualText(
        id: 'Kelas mana yang membuat kue (ケーキ)?',
        en: 'Which class makes cake (ケーキ)?',
      ),
      options: [
        LessonChoiceOption.jp(text: 'B クラス（木ようび 14:00）'),
        LessonChoiceOption.jp(text: 'A クラス（火ようび 10:00）'),
        LessonChoiceOption.jp(text: 'C クラス（土ようび 10:00）'),
        LessonChoiceOption.jp(text: 'D クラス（日ようび 14:00）'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Pada tabel, B クラス（ケーキ） diadakan pada 木ようび 14:00.',
        en: 'In the table, B クラス (ケーキ) is held on 木ようび at 14:00.',
      ),
      needsReview: true,
    ),
  ],
);
