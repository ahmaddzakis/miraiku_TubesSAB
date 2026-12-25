import '../../simulation/simulation_models.dart';
import '../lesson_models.dart';

/// Unit 3 Lesson 3: People & Directions (`kanji_people`, `u3_people_stars`).
///
/// Pure JLPT N5 Kanji covering people (Star 1), body parts (Star 2), and
/// directions/positions (`上・下・左・右・中`, Star 3 — directly closing the
/// Tahap A audit gap). All original, `needsReview: true`.
const LessonDefinition unit3KanjiPeopleLesson = LessonDefinition(
  unitId: 3,
  lessonId: 'kanji_people',
  progressKey: 'u3_people_stars',
  title: BilingualText(
    id: 'Orang & Arah',
    en: 'People & Directions',
  ),
  starSessions: [
    _kanjiPeopleStar1,
    _kanjiPeopleStar2,
    _kanjiPeopleStar3,
  ],
);

// =============================================================================
// STAR 1: People & Friends (人, 子, 女, 男, 友)
// =============================================================================
const LessonStarSession _kanjiPeopleStar1 = LessonStarSession(
  starTier: 1,
  exercises: [
    LessonExercise(
      id: 'u3_pe_s1_intro',
      unitId: 3,
      lessonId: 'kanji_people',
      starTier: 1,
      type: LessonExerciseType.introCard,
      skill: LessonSkill.kanji,
      introItems: [
        VocabIntroItem(
          kanji: '人',
          kana: 'ひと / じん',
          romaji: 'hito / jin',
          meaning: BilingualText(id: 'Orang', en: 'Person'),
          exampleJp: 'あの 人 は にほん人 です。',
          exampleRomaji: 'ano hito wa nihonjin desu.',
          exampleMeaning: BilingualText(
            id: 'Orang itu adalah orang Jepang.',
            en: 'That person is Japanese.',
          ),
        ),
        VocabIntroItem(
          kanji: '子',
          kana: 'こ',
          romaji: 'ko',
          meaning: BilingualText(id: 'Anak', en: 'Child'),
        ),
        VocabIntroItem(
          kanji: '女',
          kana: 'おんな',
          romaji: 'onna',
          meaning: BilingualText(id: 'Perempuan / Wanita', en: 'Woman / Female'),
        ),
        VocabIntroItem(
          kanji: '男',
          kana: 'おとこ',
          romaji: 'otoko',
          meaning: BilingualText(id: 'Laki-laki / Pria', en: 'Man / Male'),
        ),
        VocabIntroItem(
          kanji: '友',
          kana: 'とも',
          romaji: 'tomo',
          meaning: BilingualText(id: 'Teman (dalam 友だち)', en: 'Friend (in 友だち)'),
          exampleJp: '友だち と えいが を みます。',
          exampleRomaji: 'tomodachi to eiga o mimasu.',
          exampleMeaning: BilingualText(
            id: 'Menonton film bersama teman.',
            en: 'Watch a movie with a friend.',
          ),
        ),
      ],
      needsReview: true,
    ),
    LessonExercise(
      id: 'u3_pe_s1_tip',
      unitId: 3,
      lessonId: 'kanji_people',
      starTier: 1,
      type: LessonExerciseType.grammarTip,
      skill: LessonSkill.kanji,
      grammarTip: GrammarTipContent(
        title: BilingualText(
          id: 'Bacaan Kanji 人 (ひと vs じん vs にん)',
          en: 'Readings of 人 (ひと vs じん vs にん)',
        ),
        summary: BilingualText(
          id: 'Berdiri sendiri dibaca ひと (女の人 = wanita); setelah negara dibaca じん (日本人); untuk menghitung orang (3+) dibaca にん (三人 = さんにん).',
          en: 'Alone it reads ひと (女の人 = woman); after a country it reads じん (日本人); counting 3+ people reads にん (三人 = さんにん).',
        ),
        exampleJp: 'クラス に 三人 の 友だち が います。',
        exampleRomaji: 'kurasu ni sannin no tomodachi ga imasu.',
        exampleMeaning: BilingualText(
          id: 'Ada tiga orang teman di kelas.',
          en: 'There are three friends in the class.',
        ),
      ),
      needsReview: true,
    ),
    // 1. kanjiReading (男の子)
    LessonExercise(
      id: 'u3_pe_s1_q1',
      unitId: 3,
      lessonId: 'kanji_people',
      starTier: 1,
      type: LessonExerciseType.kanjiReading,
      jlptType: ExamQuestionType.kanjiReading,
      skill: LessonSkill.kanji,
      promptJp: 'こうえん に 男の子 が います。',
      highlightTargetJp: '男の子',
      options: [
        LessonChoiceOption.jp(text: 'おとこのこ'),
        LessonChoiceOption.jp(text: 'おんなのこ'),
        LessonChoiceOption.jp(text: 'おとこのひと'),
        LessonChoiceOption.jp(text: 'こども'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: '男 (おとこ) + の + 子 (こ) = おとこのこ (anak laki-laki).',
        en: '男 (おとこ) + の + 子 (こ) = おとこのこ (boy).',
      ),
      needsReview: true,
    ),
    // 2. chooseMeaning
    LessonExercise(
      id: 'u3_pe_s1_q2',
      unitId: 3,
      lessonId: 'kanji_people',
      starTier: 1,
      type: LessonExerciseType.chooseMeaning,
      jlptType: ExamQuestionType.paraphrase,
      skill: LessonSkill.kanji,
      promptJp: '女の人',
      promptRomaji: 'onna no hito',
      options: [
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Wanita / Perempuan', en: 'Woman'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Pria / Laki-laki', en: 'Man'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Anak laki-laki', en: 'Boy'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Teman', en: 'Friend'),
        ),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: '女の人 (おんな の ひと) adalah ungkapan sopan N5 untuk wanita.',
        en: '女の人 (おんな の ひと) is the standard N5 word for woman.',
      ),
      needsReview: true,
    ),
    // 3. orthography
    LessonExercise(
      id: 'u3_pe_s1_q3',
      unitId: 3,
      lessonId: 'kanji_people',
      starTier: 1,
      type: LessonExerciseType.orthography,
      jlptType: ExamQuestionType.orthography,
      skill: LessonSkill.kanji,
      promptJp: 'ともだち',
      promptText: BilingualText(id: 'Teman (tomodachi)', en: 'Friend (tomodachi)'),
      options: [
        LessonChoiceOption.jp(text: '友だち'),
        LessonChoiceOption.jp(text: '子だち'),
        LessonChoiceOption.jp(text: '人だち'),
        LessonChoiceOption.jp(text: '男だち'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Teman ditulis 友だち dengan kanji 友 (とも).',
        en: 'Friend is written 友だち using kanji 友 (とも).',
      ),
      needsReview: true,
    ),
    // 4. matchPairs
    LessonExercise(
      id: 'u3_pe_s1_q4',
      unitId: 3,
      lessonId: 'kanji_people',
      starTier: 1,
      type: LessonExerciseType.matchPairs,
      jlptType: ExamQuestionType.kanjiReading,
      skill: LessonSkill.kanji,
      matchPairs: [
        MatchPairItem.kanjiReading(id: 'p1', leftJp: '人', readingKana: 'ひと'),
        MatchPairItem.kanjiReading(id: 'p2', leftJp: '子', readingKana: 'こ'),
        MatchPairItem.kanjiReading(id: 'p3', leftJp: '女', readingKana: 'おんな'),
        MatchPairItem.kanjiReading(id: 'p4', leftJp: '男', readingKana: 'おとこ'),
      ],
      explanation: BilingualText(
        id: 'Cocokkan empat kanji dasar tentang orang.',
        en: 'Match the four foundational kanji for people.',
      ),
      needsReview: true,
    ),
    // 5. fillBlank (grammar います vs あります)
    LessonExercise(
      id: 'u3_pe_s1_q5',
      unitId: 3,
      lessonId: 'kanji_people',
      starTier: 1,
      type: LessonExerciseType.fillBlank,
      jlptType: ExamQuestionType.grammarForm,
      skill: LessonSkill.grammar,
      promptJp: 'きょうしつ に 子ども が 五人（　　）。',
      promptRomaji: 'kyoushitsu ni kodomo ga gonin (  ).',
      options: [
        LessonChoiceOption.jp(text: 'います', romaji: 'imasu'),
        LessonChoiceOption.jp(text: 'あります', romaji: 'arimasu'),
        LessonChoiceOption.jp(text: 'いきます', romaji: 'ikimasu'),
        LessonChoiceOption.jp(text: 'します', romaji: 'shimasu'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Untuk keberadaan makhluk hidup (子ども = anak-anak), gunakan います.',
        en: 'For living beings (子ども = children), use います (not あります).',
      ),
      needsReview: true,
    ),
    // 6. kanjiReading (日本人)
    LessonExercise(
      id: 'u3_pe_s1_q6',
      unitId: 3,
      lessonId: 'kanji_people',
      starTier: 1,
      type: LessonExerciseType.kanjiReading,
      jlptType: ExamQuestionType.kanjiReading,
      skill: LessonSkill.kanji,
      promptJp: 'たなかさん は 日本人 です。',
      highlightTargetJp: '日本人',
      options: [
        LessonChoiceOption.jp(text: 'にほんじん'),
        LessonChoiceOption.jp(text: 'にほんひと'),
        LessonChoiceOption.jp(text: 'にほんにん'),
        LessonChoiceOption.jp(text: 'ひほんじん'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: '日本 (にほん) + 人 (じん) = にほんじん (orang Jepang).',
        en: '日本 (にほん) + 人 (じん) = にほんじん (Japanese person).',
      ),
      needsReview: true,
    ),
    // 7. dialogBlank
    LessonExercise(
      id: 'u3_pe_s1_q7',
      unitId: 3,
      lessonId: 'kanji_people',
      starTier: 1,
      type: LessonExerciseType.dialogBlank,
      jlptType: ExamQuestionType.contextVocab,
      skill: LessonSkill.vocab,
      dialogTurns: [
        DialogTurn(
          speaker: 'Mochi',
          isMochi: true,
          textJp: 'あの（　　）は だれ です か。',
          romaji: 'ano (  ) wa dare desu ka.',
        ),
        DialogTurn(
          speaker: 'Yuki',
          textJp: 'わたし の 友だち の さくらさん です。',
          romaji: 'watashi no tomodachi no sakurasan desu.',
        ),
      ],
      options: [
        LessonChoiceOption.jp(text: '女の人', romaji: 'onna no hito'),
        LessonChoiceOption.jp(text: '電車', romaji: 'densha'),
        LessonChoiceOption.jp(text: '天気', romaji: 'tenki'),
        LessonChoiceOption.jp(text: '駅', romaji: 'eki'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'だれ ですか (siapa?) merujuk pada orang, yaitu 女の人 (wanita itu).',
        en: 'だれ ですか (who?) refers to a person: 女の人 (that woman).',
      ),
      needsReview: true,
    ),
    // 8. kanjiReading (三人)
    LessonExercise(
      id: 'u3_pe_s1_q8',
      unitId: 3,
      lessonId: 'kanji_people',
      starTier: 1,
      type: LessonExerciseType.kanjiReading,
      jlptType: ExamQuestionType.kanjiReading,
      skill: LessonSkill.kanji,
      promptJp: 'へや に 友だち が 三人 います。',
      highlightTargetJp: '三人',
      options: [
        LessonChoiceOption.jp(text: 'さんにん'),
        LessonChoiceOption.jp(text: 'さんじん'),
        LessonChoiceOption.jp(text: 'みたり'),
        LessonChoiceOption.jp(text: 'さんひと'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Hitungan 3 orang ditulis 三人 dan dibaca さんにん.',
        en: 'Counting 3 people is written 三人 and read さんにん.',
      ),
      needsReview: true,
    ),
    // 9. wordBank (★ slot)
    LessonExercise(
      id: 'u3_pe_s1_q9',
      unitId: 3,
      lessonId: 'kanji_people',
      starTier: 1,
      type: LessonExerciseType.wordBank,
      jlptType: ExamQuestionType.sentenceStar,
      skill: LessonSkill.grammar,
      wordBank: WordBankConfig(
        promptMeaning: BilingualText(
          id: 'Orang itu adalah teman saya.',
          en: 'That person is my friend.',
        ),
        suffixJp: '。',
        starSlotIndex: 2,
        correctSequence: [
          WordBankToken(id: 't1', surfaceJp: 'あの人', romaji: 'ano hito'),
          WordBankToken(id: 't2', surfaceJp: 'は', romaji: 'wa'),
          WordBankToken(id: 't3', surfaceJp: 'わたし の', romaji: 'watashi no'),
          WordBankToken(id: 't4', surfaceJp: '友だち', romaji: 'tomodachi'),
          WordBankToken(id: 't5', surfaceJp: 'です', romaji: 'desu'),
        ],
        distractors: [
          WordBankToken(id: 'd1', surfaceJp: 'を', romaji: 'o'),
        ],
      ),
      explanation: BilingualText(
        id: 'Susunan tepat: あの人 は わたし の 友だち です (★ = わたし の).',
        en: 'Correct order: あの人 は わたし の 友だち です (★ = わたし の).',
      ),
      needsReview: true,
    ),
    // 10. miniReading
    LessonExercise(
      id: 'u3_pe_s1_q10',
      unitId: 3,
      lessonId: 'kanji_people',
      starTier: 1,
      type: LessonExerciseType.miniReading,
      jlptType: ExamQuestionType.shortReading,
      skill: LessonSkill.reading,
      readingPassage: MiniReadingPassage(
        titleJp: 'わたし の クラス',
        bodyJp: 'わたし の クラス に は 女の人 が 六人、男の人 が 四人 います。みんな やさしい 友だち です。',
      ),
      promptText: BilingualText(
        id: 'Berapa jumlah pria di kelas penulis?',
        en: 'How many men are in the writer\'s class?',
      ),
      options: [
        LessonChoiceOption.jp(text: '四人'),
        LessonChoiceOption.jp(text: '六人'),
        LessonChoiceOption.jp(text: '十人'),
        LessonChoiceOption.jp(text: '三人'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Teks menyatakan 男の人 が 四人 います (ada 4 pria).',
        en: 'The text says 男の人 が 四人 います (there are 4 men).',
      ),
      needsReview: true,
    ),
  ],
);

// =============================================================================
// STAR 2: Body Parts Kanji (目, 口, 耳, 手, 足)
// =============================================================================
const LessonStarSession _kanjiPeopleStar2 = LessonStarSession(
  starTier: 2,
  exercises: [
    LessonExercise(
      id: 'u3_pe_s2_intro',
      unitId: 3,
      lessonId: 'kanji_people',
      starTier: 2,
      type: LessonExerciseType.introCard,
      skill: LessonSkill.kanji,
      introItems: [
        VocabIntroItem(
          kanji: '目',
          kana: 'め',
          romaji: 'me',
          meaning: BilingualText(id: 'Mata', en: 'Eye'),
        ),
        VocabIntroItem(
          kanji: '口',
          kana: 'くち',
          romaji: 'kuchi',
          meaning: BilingualText(id: 'Mulut / Pintu masuk (入口)', en: 'Mouth / Entrance (入口)'),
        ),
        VocabIntroItem(
          kanji: '耳',
          kana: 'みみ',
          romaji: 'mimi',
          meaning: BilingualText(id: 'Telinga', en: 'Ear'),
        ),
        VocabIntroItem(
          kanji: '手',
          kana: 'て',
          romaji: 'te',
          meaning: BilingualText(id: 'Tangan', en: 'Hand'),
          exampleJp: 'ごはん の まえ に 手 を あらいます。',
          exampleRomaji: 'gohan no mae ni te o araimasu.',
          exampleMeaning: BilingualText(
            id: 'Mencuci tangan sebelum makan.',
            en: 'Wash hands before eating.',
          ),
        ),
        VocabIntroItem(
          kanji: '足',
          kana: 'あし',
          romaji: 'ashi',
          meaning: BilingualText(id: 'Kaki', en: 'Foot / Leg'),
        ),
      ],
      needsReview: true,
    ),
    LessonExercise(
      id: 'u3_pe_s2_tip',
      unitId: 3,
      lessonId: 'kanji_people',
      starTier: 2,
      type: LessonExerciseType.grammarTip,
      skill: LessonSkill.kanji,
      grammarTip: GrammarTipContent(
        title: BilingualText(
          id: 'Kanji Tubuh dalam Kata Sehari-hari',
          en: 'Body Kanji in Everyday Compounds',
        ),
        summary: BilingualText(
          id: '口 (mulut) juga berarti pintu akses: 入口 (いりぐち = pintu masuk), 出口 (でぐち = pintu keluar). 手 (tangan) dipakai di 上手 (じょうず = pandai).',
          en: '口 (mouth) also marks gateways: 入口 (いりぐち = entrance), 出口 (でぐち = exit). 手 appears in 上手 (じょうず = skillful).',
        ),
        exampleJp: '駅 の 出口 は あそこ です。',
        exampleRomaji: 'eki no deguchi wa asoko desu.',
        exampleMeaning: BilingualText(
          id: 'Pintu keluar stasiun ada di sana.',
          en: 'The station exit is over there.',
        ),
      ),
      needsReview: true,
    ),
    // 1. kanjiReading (手)
    LessonExercise(
      id: 'u3_pe_s2_q1',
      unitId: 3,
      lessonId: 'kanji_people',
      starTier: 2,
      type: LessonExerciseType.kanjiReading,
      jlptType: ExamQuestionType.kanjiReading,
      skill: LessonSkill.kanji,
      promptJp: 'つめたい 水 で 手 を あらいます。',
      highlightTargetJp: '手',
      options: [
        LessonChoiceOption.jp(text: 'て'),
        LessonChoiceOption.jp(text: 'め'),
        LessonChoiceOption.jp(text: 'くち'),
        LessonChoiceOption.jp(text: 'あし'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: '手 dibaca て (tangan).',
        en: '手 is read て (hand).',
      ),
      needsReview: true,
    ),
    // 2. chooseMeaning
    LessonExercise(
      id: 'u3_pe_s2_q2',
      unitId: 3,
      lessonId: 'kanji_people',
      starTier: 2,
      type: LessonExerciseType.chooseMeaning,
      jlptType: ExamQuestionType.paraphrase,
      skill: LessonSkill.kanji,
      promptJp: '耳',
      promptRomaji: 'mimi',
      options: [
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Telinga', en: 'Ear'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Mata', en: 'Eye'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Mulut', en: 'Mouth'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Kaki', en: 'Foot'),
        ),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: '耳 (みみ) berarti telinga.',
        en: '耳 (みみ) means ear.',
      ),
      needsReview: true,
    ),
    // 3. orthography
    LessonExercise(
      id: 'u3_pe_s2_q3',
      unitId: 3,
      lessonId: 'kanji_people',
      starTier: 2,
      type: LessonExerciseType.orthography,
      jlptType: ExamQuestionType.orthography,
      skill: LessonSkill.kanji,
      promptJp: 'あし',
      promptText: BilingualText(id: 'Kaki (ashi)', en: 'Foot / Leg (ashi)'),
      options: [
        LessonChoiceOption.jp(text: '足'),
        LessonChoiceOption.jp(text: '手'),
        LessonChoiceOption.jp(text: '目'),
        LessonChoiceOption.jp(text: '耳'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Kaki (あし) ditulis dengan kanji 足.',
        en: 'Foot/leg (あし) is written with kanji 足.',
      ),
      needsReview: true,
    ),
    // 4. matchPairs
    LessonExercise(
      id: 'u3_pe_s2_q4',
      unitId: 3,
      lessonId: 'kanji_people',
      starTier: 2,
      type: LessonExerciseType.matchPairs,
      jlptType: ExamQuestionType.kanjiReading,
      skill: LessonSkill.kanji,
      matchPairs: [
        MatchPairItem.kanjiReading(id: 'p1', leftJp: '目', readingKana: 'め'),
        MatchPairItem.kanjiReading(id: 'p2', leftJp: '口', readingKana: 'くち'),
        MatchPairItem.kanjiReading(id: 'p3', leftJp: '耳', readingKana: 'みみ'),
        MatchPairItem.kanjiReading(id: 'p4', leftJp: '手', readingKana: 'て'),
        MatchPairItem.kanjiReading(id: 'p5', leftJp: '足', readingKana: 'あし'),
      ],
      explanation: BilingualText(
        id: 'Lima kanji bagian tubuh yang wajib dihafal untuk JLPT N5.',
        en: 'Five body-part kanji essential for JLPT N5.',
      ),
      needsReview: true,
    ),
    // 5. kanjiReading (出口)
    LessonExercise(
      id: 'u3_pe_s2_q5',
      unitId: 3,
      lessonId: 'kanji_people',
      starTier: 2,
      type: LessonExerciseType.kanjiReading,
      jlptType: ExamQuestionType.kanjiReading,
      skill: LessonSkill.kanji,
      promptJp: '駅 の 出口 は どこ です か。',
      highlightTargetJp: '出口',
      options: [
        LessonChoiceOption.jp(text: 'でぐち'),
        LessonChoiceOption.jp(text: 'いりぐち'),
        LessonChoiceOption.jp(text: 'でくち'),
        LessonChoiceOption.jp(text: 'みみぐち'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: '出口 (pintu keluar) dibaca でぐち dengan perubahan く -> ぐ.',
        en: '出口 (exit) is read でぐち with voicing く -> ぐ.',
      ),
      needsReview: true,
    ),
    // 6. fillBlank (vocab)
    LessonExercise(
      id: 'u3_pe_s2_q6',
      unitId: 3,
      lessonId: 'kanji_people',
      starTier: 2,
      type: LessonExerciseType.fillBlank,
      jlptType: ExamQuestionType.contextVocab,
      skill: LessonSkill.vocab,
      promptJp: 'たくさん あるきました から、（　　）が いたい です。',
      promptRomaji: 'takusan arukimashita kara, (  ) ga itai desu.',
      options: [
        LessonChoiceOption.jp(text: '足', romaji: 'ashi'),
        LessonChoiceOption.jp(text: '耳', romaji: 'mimi'),
        LessonChoiceOption.jp(text: '口', romaji: 'kuchi'),
        LessonChoiceOption.jp(text: '目', romaji: 'me'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Karena banyak berjalan (たくさん あるきました), maka 足 (kaki) terasa sakit.',
        en: 'Because of walking a lot (たくさん あるきました), 足 (feet/legs) hurt.',
      ),
      needsReview: true,
    ),
    // 7. dialogBlank
    LessonExercise(
      id: 'u3_pe_s2_q7',
      unitId: 3,
      lessonId: 'kanji_people',
      starTier: 2,
      type: LessonExerciseType.dialogBlank,
      jlptType: ExamQuestionType.contextVocab,
      skill: LessonSkill.vocab,
      dialogTurns: [
        DialogTurn(
          speaker: 'Mochi',
          isMochi: true,
          textJp: 'すみません、デパート の（　　）は どこ です か。',
          romaji: 'sumimasen, depaato no (  ) wa doko desu ka.',
        ),
        DialogTurn(
          speaker: 'Staff',
          textJp: 'あそこ の ドア から はいって ください。',
          romaji: 'asoko no doa kara haitte kudasai.',
        ),
      ],
      options: [
        LessonChoiceOption.jp(text: '入口', romaji: 'iriguchi'),
        LessonChoiceOption.jp(text: '耳', romaji: 'mimi'),
        LessonChoiceOption.jp(text: '足', romaji: 'ashi'),
        LessonChoiceOption.jp(text: '目', romaji: 'me'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Karena disuruh masuk lewat pintu (はいって ください), yang dicari adalah 入口 (pintu masuk).',
        en: 'Since told to enter through the door (はいって ください), they asked for 入口 (entrance).',
      ),
      needsReview: true,
    ),
    // 8. kanjiReading (目)
    LessonExercise(
      id: 'u3_pe_s2_q8',
      unitId: 3,
      lessonId: 'kanji_people',
      starTier: 2,
      type: LessonExerciseType.kanjiReading,
      jlptType: ExamQuestionType.kanjiReading,
      skill: LessonSkill.kanji,
      promptJp: 'あの ねこ は 目 が おおきい です。',
      highlightTargetJp: '目',
      options: [
        LessonChoiceOption.jp(text: 'め'),
        LessonChoiceOption.jp(text: 'みみ'),
        LessonChoiceOption.jp(text: 'くち'),
        LessonChoiceOption.jp(text: 'て'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: '目 dibaca め (mata).',
        en: '目 is read め (eye).',
      ),
      needsReview: true,
    ),
    // 9. wordBank (★ slot)
    LessonExercise(
      id: 'u3_pe_s2_q9',
      unitId: 3,
      lessonId: 'kanji_people',
      starTier: 2,
      type: LessonExerciseType.wordBank,
      jlptType: ExamQuestionType.sentenceStar,
      skill: LessonSkill.grammar,
      wordBank: WordBankConfig(
        promptMeaning: BilingualText(
          id: 'Saya mencuci tangan sebelum makan.',
          en: 'I wash my hands before eating.',
        ),
        prefixJp: 'ごはん の まえ に ',
        prefixRomaji: 'gohan no mae ni ',
        suffixJp: '。',
        starSlotIndex: 1,
        correctSequence: [
          WordBankToken(id: 't1', surfaceJp: '手', romaji: 'te'),
          WordBankToken(id: 't2', surfaceJp: 'を', romaji: 'o'),
          WordBankToken(id: 't3', surfaceJp: 'あらいます', romaji: 'araimasu'),
        ],
        distractors: [
          WordBankToken(id: 'd1', surfaceJp: 'に', romaji: 'ni'),
        ],
      ),
      explanation: BilingualText(
        id: 'Susunan tepat: ごはん の まえ に 手 を あらいます (★ = を).',
        en: 'Correct order: ごはん の まえ に 手 を あらいます (★ = を).',
      ),
      needsReview: true,
    ),
    // 10. miniReading
    LessonExercise(
      id: 'u3_pe_s2_q10',
      unitId: 3,
      lessonId: 'kanji_people',
      starTier: 2,
      type: LessonExerciseType.miniReading,
      jlptType: ExamQuestionType.shortReading,
      skill: LessonSkill.reading,
      readingPassage: MiniReadingPassage(
        titleJp: 'いぬ の ポチ',
        bodyJp: 'わたし の いぬ は 耳 が おおきい です。毎日 こうえん を はしります から、足 も つよい です。',
      ),
      promptText: BilingualText(
        id: 'Bagian tubuh apa dari anjing Pochi yang besar?',
        en: 'Which body part of Pochi the dog is big?',
      ),
      options: [
        LessonChoiceOption.jp(text: '耳'),
        LessonChoiceOption.jp(text: '目'),
        LessonChoiceOption.jp(text: '口'),
        LessonChoiceOption.jp(text: '手'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Kalimat pertama: 耳 が おおきい です (telinganya besar).',
        en: 'The first sentence states: 耳 が おおきい です (its ears are big).',
      ),
      needsReview: true,
    ),
  ],
);

// =============================================================================
// STAR 3: Directions & Positions Kanji (上, 下, 左, 右, 中)
// =============================================================================
const LessonStarSession _kanjiPeopleStar3 = LessonStarSession(
  starTier: 3,
  exercises: [
    LessonExercise(
      id: 'u3_pe_s3_intro',
      unitId: 3,
      lessonId: 'kanji_people',
      starTier: 3,
      type: LessonExerciseType.introCard,
      skill: LessonSkill.kanji,
      introItems: [
        VocabIntroItem(
          kanji: '上',
          kana: 'うえ',
          romaji: 'ue',
          meaning: BilingualText(id: 'Atas', en: 'Up / On top'),
          exampleJp: 'テーブル の 上 に 本 が あります。',
          exampleRomaji: 'teeburu no ue ni hon ga arimasu.',
          exampleMeaning: BilingualText(
            id: 'Di atas meja ada buku.',
            en: 'There is a book on the table.',
          ),
        ),
        VocabIntroItem(
          kanji: '下',
          kana: 'した',
          romaji: 'shita',
          meaning: BilingualText(id: 'Bawah', en: 'Down / Under'),
        ),
        VocabIntroItem(
          kanji: '左',
          kana: 'ひだり',
          romaji: 'hidari',
          meaning: BilingualText(id: 'Kiri', en: 'Left'),
        ),
        VocabIntroItem(
          kanji: '右',
          kana: 'みぎ',
          romaji: 'migi',
          meaning: BilingualText(id: 'Kanan', en: 'Right'),
        ),
        VocabIntroItem(
          kanji: '中',
          kana: 'なか',
          romaji: 'naka',
          meaning: BilingualText(id: 'Dalam / Tengah', en: 'Inside / Middle'),
          exampleJp: 'かばん の 中 に ペン が あります。',
          exampleRomaji: 'kaban no naka ni pen ga arimasu.',
          exampleMeaning: BilingualText(
            id: 'Di dalam tas ada pena.',
            en: 'There is a pen inside the bag.',
          ),
        ),
      ],
      needsReview: true,
    ),
    LessonExercise(
      id: 'u3_pe_s3_tip',
      unitId: 3,
      lessonId: 'kanji_people',
      starTier: 3,
      type: LessonExerciseType.grammarTip,
      skill: LessonSkill.grammar,
      grammarTip: GrammarTipContent(
        title: BilingualText(
          id: 'Pola Lokasi: [Benda] の [Posisi] に',
          en: 'Location Pattern: [Thing] の [Position] に',
        ),
        summary: BilingualText(
          id: 'Gunakan の sebelum kata posisi (上, 下, 左, 右, 中) lalu に untuk menyatakan letak suatu benda.',
          en: 'Use の before position words (上, 下, 左, 右, 中) followed by に to describe where something is.',
        ),
        exampleJp: 'かばん の 中 に ノート が あります。',
        exampleRomaji: 'kaban no naka ni nooto ga arimasu.',
        exampleMeaning: BilingualText(
          id: 'Di dalam tas ada buku catatan.',
          en: 'There is a notebook inside the bag.',
        ),
      ),
      needsReview: true,
    ),
    // 1. kanjiReading (右)
    LessonExercise(
      id: 'u3_pe_s3_q1',
      unitId: 3,
      lessonId: 'kanji_people',
      starTier: 3,
      type: LessonExerciseType.kanjiReading,
      jlptType: ExamQuestionType.kanjiReading,
      skill: LessonSkill.kanji,
      promptJp: 'トイレ は エレベーター の 右 です。',
      highlightTargetJp: '右',
      options: [
        LessonChoiceOption.jp(text: 'みぎ'),
        LessonChoiceOption.jp(text: 'ひだり'),
        LessonChoiceOption.jp(text: 'うえ'),
        LessonChoiceOption.jp(text: 'した'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: '右 (kanan, memiliki 口 di dalamnya) dibaca みぎ.',
        en: '右 (right, containing 口) is read みぎ.',
      ),
      needsReview: true,
    ),
    // 2. chooseMeaning
    LessonExercise(
      id: 'u3_pe_s3_q2',
      unitId: 3,
      lessonId: 'kanji_people',
      starTier: 3,
      type: LessonExerciseType.chooseMeaning,
      jlptType: ExamQuestionType.paraphrase,
      skill: LessonSkill.kanji,
      promptJp: '左',
      promptRomaji: 'hidari',
      options: [
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Kiri', en: 'Left'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Kanan', en: 'Right'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Atas', en: 'Up / Top'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Dalam', en: 'Inside'),
        ),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: '左 (ひだり, memiliki 工 di dalamnya) berarti kiri.',
        en: '左 (ひだり, containing 工) means left.',
      ),
      needsReview: true,
    ),
    // 3. orthography
    LessonExercise(
      id: 'u3_pe_s3_q3',
      unitId: 3,
      lessonId: 'kanji_people',
      starTier: 3,
      type: LessonExerciseType.orthography,
      jlptType: ExamQuestionType.orthography,
      skill: LessonSkill.kanji,
      promptJp: 'なか',
      promptText: BilingualText(id: 'Dalam (naka)', en: 'Inside (naka)'),
      options: [
        LessonChoiceOption.jp(text: '中'),
        LessonChoiceOption.jp(text: '上'),
        LessonChoiceOption.jp(text: '下'),
        LessonChoiceOption.jp(text: '口'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Dalam/tengah (なか) ditulis 中 (garis vertikal membelah kotak).',
        en: 'Inside/middle (なか) is written 中 (a vertical line through a box).',
      ),
      needsReview: true,
    ),
    // 4. matchPairs
    LessonExercise(
      id: 'u3_pe_s3_q4',
      unitId: 3,
      lessonId: 'kanji_people',
      starTier: 3,
      type: LessonExerciseType.matchPairs,
      jlptType: ExamQuestionType.kanjiReading,
      skill: LessonSkill.kanji,
      matchPairs: [
        MatchPairItem.kanjiReading(id: 'p1', leftJp: '上', readingKana: 'うえ'),
        MatchPairItem.kanjiReading(id: 'p2', leftJp: '下', readingKana: 'した'),
        MatchPairItem.kanjiReading(id: 'p3', leftJp: '左', readingKana: 'ひだり'),
        MatchPairItem.kanjiReading(id: 'p4', leftJp: '右', readingKana: 'みぎ'),
        MatchPairItem.kanjiReading(id: 'p5', leftJp: '中', readingKana: 'なか'),
      ],
      explanation: BilingualText(
        id: 'Lima kanji arah dan posisi inti JLPT N5.',
        en: 'Five core JLPT N5 direction and position kanji.',
      ),
      needsReview: true,
    ),
    // 5. fillBlank (grammar の)
    LessonExercise(
      id: 'u3_pe_s3_q5',
      unitId: 3,
      lessonId: 'kanji_people',
      starTier: 3,
      type: LessonExerciseType.fillBlank,
      jlptType: ExamQuestionType.grammarForm,
      skill: LessonSkill.grammar,
      promptJp: 'テーブル（　　）下 に ねこ が います。',
      promptRomaji: 'teeburu (  ) shita ni neko ga imasu.',
      options: [
        LessonChoiceOption.jp(text: 'の', romaji: 'no'),
        LessonChoiceOption.jp(text: 'を', romaji: 'o'),
        LessonChoiceOption.jp(text: 'へ', romaji: 'e'),
        LessonChoiceOption.jp(text: 'と', romaji: 'to'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Pola posisi selalu memakai の: テーブル の 下 (di bawah meja).',
        en: 'Position expressions always use の: テーブル の 下 (under the table).',
      ),
      needsReview: true,
    ),
    // 6. dialogBlank
    LessonExercise(
      id: 'u3_pe_s3_q6',
      unitId: 3,
      lessonId: 'kanji_people',
      starTier: 3,
      type: LessonExerciseType.dialogBlank,
      jlptType: ExamQuestionType.contextVocab,
      skill: LessonSkill.vocab,
      dialogTurns: [
        DialogTurn(
          speaker: 'Mochi',
          isMochi: true,
          textJp: 'わたし の ペン は どこ です か。',
          romaji: 'watashi no pen wa doko desu ka.',
        ),
        DialogTurn(
          speaker: 'Taro',
          textJp: 'かばん の（　　）に あります よ。',
          romaji: 'kaban no (  ) ni arimasu yo.',
        ),
      ],
      options: [
        LessonChoiceOption.jp(text: '中', romaji: 'naka'),
        LessonChoiceOption.jp(text: '駅', romaji: 'eki'),
        LessonChoiceOption.jp(text: '雨', romaji: 'ame'),
        LessonChoiceOption.jp(text: '火', romaji: 'hi'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Pena berada di dalam tas: かばん の 中 に あります.',
        en: 'The pen is inside the bag: かばん の 中 に あります.',
      ),
      needsReview: true,
    ),
    // 7. kanjiReading (下)
    LessonExercise(
      id: 'u3_pe_s3_q7',
      unitId: 3,
      lessonId: 'kanji_people',
      starTier: 3,
      type: LessonExerciseType.kanjiReading,
      jlptType: ExamQuestionType.kanjiReading,
      skill: LessonSkill.kanji,
      promptJp: 'いす の 下 に かばん が あります。',
      highlightTargetJp: '下',
      options: [
        LessonChoiceOption.jp(text: 'した'),
        LessonChoiceOption.jp(text: 'うえ'),
        LessonChoiceOption.jp(text: 'なか'),
        LessonChoiceOption.jp(text: 'みぎ'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: '下 (bawah) dibaca した.',
        en: '下 (under/below) is read した.',
      ),
      needsReview: true,
    ),
    // 8. fillBlank (vocab direction)
    LessonExercise(
      id: 'u3_pe_s3_q8',
      unitId: 3,
      lessonId: 'kanji_people',
      starTier: 3,
      type: LessonExerciseType.fillBlank,
      jlptType: ExamQuestionType.contextVocab,
      skill: LessonSkill.vocab,
      promptJp: 'つぎ の かど を（　　）へ まがって ください。',
      promptRomaji: 'tsugi no kado o (  ) e magatte kudasai.',
      options: [
        LessonChoiceOption.jp(text: '左', romaji: 'hidari'),
        LessonChoiceOption.jp(text: '中', romaji: 'naka'),
        LessonChoiceOption.jp(text: '花', romaji: 'hana'),
        LessonChoiceOption.jp(text: '雨', romaji: 'ame'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'まがって ください (tolong belok) berpasangan dengan arah 左 (kiri) atau 右 (kanan).',
        en: 'まがって ください (please turn) pairs with direction 左 (left) or 右 (right).',
      ),
      needsReview: true,
    ),
    // 9. wordBank (★ slot)
    LessonExercise(
      id: 'u3_pe_s3_q9',
      unitId: 3,
      lessonId: 'kanji_people',
      starTier: 3,
      type: LessonExerciseType.wordBank,
      jlptType: ExamQuestionType.sentenceStar,
      skill: LessonSkill.grammar,
      wordBank: WordBankConfig(
        promptMeaning: BilingualText(
          id: 'Di atas meja ada kamera.',
          en: 'There is a camera on the table.',
        ),
        suffixJp: '。',
        starSlotIndex: 2,
        correctSequence: [
          WordBankToken(id: 't1', surfaceJp: 'テーブル', romaji: 'teeburu'),
          WordBankToken(id: 't2', surfaceJp: 'の', romaji: 'no'),
          WordBankToken(id: 't3', surfaceJp: '上 に', romaji: 'ue ni'),
          WordBankToken(id: 't4', surfaceJp: 'カメラ が', romaji: 'kamera ga'),
          WordBankToken(id: 't5', surfaceJp: 'あります', romaji: 'arimasu'),
        ],
        distractors: [
          WordBankToken(id: 'd1', surfaceJp: 'います', romaji: 'imasu'),
        ],
      ),
      explanation: BilingualText(
        id: 'Kamera adalah benda mati jadi memakai あります: テーブル の 上 に カメラ が あります (★ = 上 に).',
        en: 'Camera is inanimate so use あります: テーブル の 上 に カメラ が あります (★ = 上 に).',
      ),
      needsReview: true,
    ),
    // 10. miniReading
    LessonExercise(
      id: 'u3_pe_s3_q10',
      unitId: 3,
      lessonId: 'kanji_people',
      starTier: 3,
      type: LessonExerciseType.miniReading,
      jlptType: ExamQuestionType.shortReading,
      skill: LessonSkill.reading,
      readingPassage: MiniReadingPassage(
        titleJp: 'へや の なか',
        bodyJp: 'わたし の へや の テーブル の 上 に カメラ が あります。テーブル の 下 に は しろい ねこ が います。',
      ),
      promptText: BilingualText(
        id: 'Di mana kucing putih itu berada?',
        en: 'Where is the white cat?',
      ),
      options: [
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Di bawah meja', en: 'Under the table'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Di atas meja', en: 'On the table'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Di dalam tas', en: 'Inside the bag'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Di sebelah kanan pintu', en: 'To the right of the door'),
        ),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Kalimat kedua: テーブル の 下 に は しろい ねこ が います (di bawah meja).',
        en: 'The second sentence states: テーブル の 下 に は しろい ねこ が います (under the table).',
      ),
      needsReview: true,
    ),
  ],
);
