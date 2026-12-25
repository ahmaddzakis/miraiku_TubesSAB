import '../../simulation/simulation_models.dart';
import '../lesson_models.dart';

/// Unit 4 Lesson 1: Basic Particles (`grammar_particles`, `u4_particles_stars`).
///
/// Full JLPT N5 mix including `infoReading` (schedule/notice table),
/// `miniReading`, `wordBank` (`★`), `dialogBlank`, and `fillBlank`.
/// All items are 100% original and marked `needsReview: true`.
const LessonDefinition unit4ParticlesLesson = LessonDefinition(
  unitId: 4,
  lessonId: 'grammar_particles',
  progressKey: 'u4_particles_stars',
  title: BilingualText(
    id: 'Partikel Dasar',
    en: 'Basic Particles',
  ),
  starSessions: [
    _particlesStar1,
    _particlesStar2,
    _particlesStar3,
  ],
);

// =============================================================================
// STAR 1: Topic, Also, Possession, Object, Question (は, も, の, を, か)
// =============================================================================
const LessonStarSession _particlesStar1 = LessonStarSession(
  starTier: 1,
  exercises: [
    LessonExercise(
      id: 'u4_pa_s1_intro',
      unitId: 4,
      lessonId: 'grammar_particles',
      starTier: 1,
      type: LessonExerciseType.introCard,
      skill: LessonSkill.grammar,
      introItems: [
        VocabIntroItem(
          kana: 'は',
          romaji: 'wa',
          meaning: BilingualText(id: 'Penanda topik kalimat', en: 'Topic marker'),
          exampleJp: 'わたし は がくせい です。',
          exampleRomaji: 'watashi wa gakusei desu.',
          exampleMeaning: BilingualText(id: 'Saya adalah pelajar.', en: 'I am a student.'),
        ),
        VocabIntroItem(
          kana: 'も',
          romaji: 'mo',
          meaning: BilingualText(id: 'Juga (menggantikan は/が/を)', en: 'Also / Too (replaces は/が/を)'),
          exampleJp: 'けんさん も がくせい です。',
          exampleRomaji: 'kensan mo gakusei desu.',
          exampleMeaning: BilingualText(id: 'Ken juga pelajar.', en: 'Ken is also a student.'),
        ),
        VocabIntroItem(
          kana: 'の',
          romaji: 'no',
          meaning: BilingualText(id: 'Kepemilikan / penghubung nomina', en: 'Possession / noun connector'),
        ),
        VocabIntroItem(
          kana: 'を',
          romaji: 'o',
          meaning: BilingualText(id: 'Penanda objek langsung', en: 'Direct object marker'),
        ),
        VocabIntroItem(
          kana: 'か',
          romaji: 'ka',
          meaning: BilingualText(id: 'Penanda kalimat tanya (di akhir)', en: 'Question marker (sentence-final)'),
        ),
      ],
      needsReview: true,
    ),
    LessonExercise(
      id: 'u4_pa_s1_tip',
      unitId: 4,
      lessonId: 'grammar_particles',
      starTier: 1,
      type: LessonExerciseType.grammarTip,
      skill: LessonSkill.grammar,
      grammarTip: GrammarTipContent(
        title: BilingualText(
          id: 'Partikel も Menggantikan は',
          en: 'Particle も Replaces は',
        ),
        summary: BilingualText(
          id: 'Saat mengatakan "juga", partikel も langsung menggantikan は — jangan menulis はも bersamaan.',
          en: 'When saying "also", も directly replaces は — never combine はも together.',
        ),
        exampleJp: 'わたし は がくせい です。さくらさん も がくせい です。',
        exampleRomaji: 'watashi wa gakusei desu. sakurasan mo gakusei desu.',
        exampleMeaning: BilingualText(
          id: 'Saya pelajar. Sakura juga pelajar.',
          en: 'I am a student. Sakura is also a student.',
        ),
      ),
      needsReview: true,
    ),
    // 1. fillBlank (grammar も)
    LessonExercise(
      id: 'u4_pa_s1_q1',
      unitId: 4,
      lessonId: 'grammar_particles',
      starTier: 1,
      type: LessonExerciseType.fillBlank,
      jlptType: ExamQuestionType.grammarForm,
      skill: LessonSkill.grammar,
      promptJp: 'わたし は コーヒー が すき です。おちゃ（　　）すき です。',
      promptRomaji: 'watashi wa koohii ga suki desu. ocha (  ) suki desu.',
      options: [
        LessonChoiceOption.jp(text: 'も', romaji: 'mo'),
        LessonChoiceOption.jp(text: 'の', romaji: 'no'),
        LessonChoiceOption.jp(text: 'を', romaji: 'o'),
        LessonChoiceOption.jp(text: 'か', romaji: 'ka'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'も berarti "juga" dan menggantikan が pada おちゃ も すき です.',
        en: 'も means "also" and replaces が in おちゃ も すき です.',
      ),
      needsReview: true,
    ),
    // 2. chooseMeaning
    LessonExercise(
      id: 'u4_pa_s1_q2',
      unitId: 4,
      lessonId: 'grammar_particles',
      starTier: 1,
      type: LessonExerciseType.chooseMeaning,
      jlptType: ExamQuestionType.paraphrase,
      skill: LessonSkill.grammar,
      promptJp: 'にほんご の ほん',
      promptRomaji: 'nihongo no hon',
      options: [
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Buku bahasa Jepang', en: 'Japanese language book'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Membaca buku Jepang', en: 'Read a Japanese book'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Buku juga di Jepang', en: 'Book also in Japan'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Apakah buku Jepang?', en: 'Is it a Japanese book?'),
        ),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Partikel の menghubungkan dua kata benda: にほんご の ほん (buku bahasa Jepang).',
        en: 'Particle の links two nouns: にほんご の ほん (a Japanese book).',
      ),
      needsReview: true,
    ),
    // 3. fillBlank (grammar を)
    LessonExercise(
      id: 'u4_pa_s1_q3',
      unitId: 4,
      lessonId: 'grammar_particles',
      starTier: 1,
      type: LessonExerciseType.fillBlank,
      jlptType: ExamQuestionType.grammarForm,
      skill: LessonSkill.grammar,
      promptJp: 'まいばん しんぶん（　　）よみます。',
      promptRomaji: 'maiban shinbun (  ) yomimasu.',
      options: [
        LessonChoiceOption.jp(text: 'を', romaji: 'o'),
        LessonChoiceOption.jp(text: 'の', romaji: 'no'),
        LessonChoiceOption.jp(text: 'か', romaji: 'ka'),
        LessonChoiceOption.jp(text: 'へ', romaji: 'e'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'しんぶん (koran) adalah objek dari よみます (membaca), memakai を.',
        en: 'しんぶん (newspaper) is the direct object of よみます (read), taking を.',
      ),
      needsReview: true,
    ),
    // 4. matchPairs
    LessonExercise(
      id: 'u4_pa_s1_q4',
      unitId: 4,
      lessonId: 'grammar_particles',
      starTier: 1,
      type: LessonExerciseType.matchPairs,
      jlptType: ExamQuestionType.grammarForm,
      skill: LessonSkill.grammar,
      matchPairs: [
        MatchPairItem.wordMeaning(
          id: 'p1',
          leftJp: 'は',
          leftRomaji: 'wa',
          meaning: BilingualText(id: 'Penanda topik', en: 'Topic marker'),
        ),
        MatchPairItem.wordMeaning(
          id: 'p2',
          leftJp: 'も',
          leftRomaji: 'mo',
          meaning: BilingualText(id: 'Juga', en: 'Also / too'),
        ),
        MatchPairItem.wordMeaning(
          id: 'p3',
          leftJp: 'の',
          leftRomaji: 'no',
          meaning: BilingualText(id: 'Milik / penghubung', en: 'Possession / of'),
        ),
        MatchPairItem.wordMeaning(
          id: 'p4',
          leftJp: 'を',
          leftRomaji: 'o',
          meaning: BilingualText(id: 'Objek langsung', en: 'Direct object'),
        ),
      ],
      explanation: BilingualText(
        id: 'Keempat partikel inti ini muncul di hampir setiap kalimat JLPT N5.',
        en: 'These four core particles appear in nearly every JLPT N5 sentence.',
      ),
      needsReview: true,
    ),
    // 5. dialogBlank
    LessonExercise(
      id: 'u4_pa_s1_q5',
      unitId: 4,
      lessonId: 'grammar_particles',
      starTier: 1,
      type: LessonExerciseType.dialogBlank,
      jlptType: ExamQuestionType.grammarForm,
      skill: LessonSkill.grammar,
      dialogTurns: [
        DialogTurn(
          speaker: 'Mochi',
          isMochi: true,
          textJp: 'これ は せんせい の かばん です（　　）。',
          romaji: 'kore wa sensei no kaban desu (  ).',
        ),
        DialogTurn(
          speaker: 'Ken',
          textJp: 'はい、そう です。',
          romaji: 'hai, sou desu.',
        ),
      ],
      options: [
        LessonChoiceOption.jp(text: 'か', romaji: 'ka'),
        LessonChoiceOption.jp(text: 'を', romaji: 'o'),
        LessonChoiceOption.jp(text: 'の', romaji: 'no'),
        LessonChoiceOption.jp(text: 'も', romaji: 'mo'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Partikel か di akhir kalimat mengubah pernyataan menjadi pertanyaan.',
        en: 'Sentence-final か turns a statement into a question.',
      ),
      needsReview: true,
    ),
    // 6. fillBlank (grammar の)
    LessonExercise(
      id: 'u4_pa_s1_q6',
      unitId: 4,
      lessonId: 'grammar_particles',
      starTier: 1,
      type: LessonExerciseType.fillBlank,
      jlptType: ExamQuestionType.grammarForm,
      skill: LessonSkill.grammar,
      promptJp: 'あの人 は わたし（　　）せんせい です。',
      promptRomaji: 'ano hito wa watashi (  ) sensei desu.',
      options: [
        LessonChoiceOption.jp(text: 'の', romaji: 'no'),
        LessonChoiceOption.jp(text: 'を', romaji: 'o'),
        LessonChoiceOption.jp(text: 'か', romaji: 'ka'),
        LessonChoiceOption.jp(text: 'は', romaji: 'wa'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'わたし の せんせい berarti "guru saya" dengan partikel の.',
        en: 'わたし の せんせい means "my teacher" using particle の.',
      ),
      needsReview: true,
    ),
    // 7. wordBank (★ slot)
    LessonExercise(
      id: 'u4_pa_s1_q7',
      unitId: 4,
      lessonId: 'grammar_particles',
      starTier: 1,
      type: LessonExerciseType.wordBank,
      jlptType: ExamQuestionType.sentenceStar,
      skill: LessonSkill.grammar,
      wordBank: WordBankConfig(
        promptMeaning: BilingualText(
          id: 'Apakah Ken juga pelajar?',
          en: 'Is Ken also a student?',
        ),
        suffixJp: '。',
        starSlotIndex: 1,
        correctSequence: [
          WordBankToken(id: 't1', surfaceJp: 'けんさん', romaji: 'kensan'),
          WordBankToken(id: 't2', surfaceJp: 'も', romaji: 'mo'),
          WordBankToken(id: 't3', surfaceJp: 'がくせい', romaji: 'gakusei'),
          WordBankToken(id: 't4', surfaceJp: 'ですか', romaji: 'desu ka'),
        ],
        distractors: [
          WordBankToken(id: 'd1', surfaceJp: 'は', romaji: 'wa'),
        ],
      ),
      explanation: BilingualText(
        id: 'Susunan tepat: けんさん も がくせい ですか (★ = も).',
        en: 'Correct order: けんさん も がくせい ですか (★ = も).',
      ),
      needsReview: true,
    ),
    // 8. dialogBlank (も)
    LessonExercise(
      id: 'u4_pa_s1_q8',
      unitId: 4,
      lessonId: 'grammar_particles',
      starTier: 1,
      type: LessonExerciseType.dialogBlank,
      jlptType: ExamQuestionType.grammarForm,
      skill: LessonSkill.grammar,
      dialogTurns: [
        DialogTurn(
          speaker: 'Aoi',
          textJp: 'わたし は にほんじん です。',
          romaji: 'watashi wa nihonjin desu.',
        ),
        DialogTurn(
          speaker: 'Mochi',
          isMochi: true,
          textJp: 'わたし（　　）にほんじん です。',
          romaji: 'watashi (  ) nihonjin desu.',
        ),
      ],
      options: [
        LessonChoiceOption.jp(text: 'も', romaji: 'mo'),
        LessonChoiceOption.jp(text: 'を', romaji: 'o'),
        LessonChoiceOption.jp(text: 'の', romaji: 'no'),
        LessonChoiceOption.jp(text: 'か', romaji: 'ka'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Menyatakan hal yang sama ("saya juga") memakai も.',
        en: 'Expressing the same fact ("I am too") uses も.',
      ),
      needsReview: true,
    ),
    // 9. miniReading
    LessonExercise(
      id: 'u4_pa_s1_q9',
      unitId: 4,
      lessonId: 'grammar_particles',
      starTier: 1,
      type: LessonExerciseType.miniReading,
      jlptType: ExamQuestionType.shortReading,
      skill: LessonSkill.reading,
      readingPassage: MiniReadingPassage(
        titleJp: 'あさ の しゅうかん',
        bodyJp: 'わたし は まいあさ パン を たべます。おとうと も パン を たべます。ちち は ごはん を たべます。',
      ),
      promptText: BilingualText(
        id: 'Siapa yang makan nasi setiap pagi?',
        en: 'Who eats rice every morning?',
      ),
      options: [
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Ayah (ちち)', en: 'Father (ちち)'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Penulis (わたし)', en: 'The writer (わたし)'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Adik laki-laki (おとうと)', en: 'Younger brother (おとうと)'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Semua orang', en: 'Everyone'),
        ),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Kalimat terakhir: ちち は ごはん を たべます (ayah makan nasi).',
        en: 'The final sentence says: ちち は ごはん を たべます (father eats rice).',
      ),
      needsReview: true,
    ),
    // 10. infoReading
    LessonExercise(
      id: 'u4_pa_s1_q10',
      unitId: 4,
      lessonId: 'grammar_particles',
      starTier: 1,
      type: LessonExerciseType.infoReading,
      jlptType: ExamQuestionType.infoRetrieval,
      skill: LessonSkill.reading,
      infoTable: ExamInfoTable(
        headingJp: 'としょかん の じかん',
        rows: [
          ExamInfoRow(labelJp: '月ようび〜金ようび', valueJp: '9:00 - 18:00'),
          ExamInfoRow(labelJp: '土ようび', valueJp: '10:00 - 16:00'),
          ExamInfoRow(labelJp: '日ようび', valueJp: 'やすみ'),
        ],
      ),
      promptText: BilingualText(
        id: 'Jam berapa perpustakaan buka pada hari Sabtu?',
        en: 'What are the library hours on Saturday?',
      ),
      options: [
        LessonChoiceOption.jp(text: '10:00 - 16:00'),
        LessonChoiceOption.jp(text: '9:00 - 18:00'),
        LessonChoiceOption.jp(text: 'やすみ'),
        LessonChoiceOption.jp(text: '9:00 - 16:00'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Pada baris 土ようび (Sabtu), tertulis 10:00 - 16:00.',
        en: 'On the 土ようび (Saturday) row, it lists 10:00 - 16:00.',
      ),
      needsReview: true,
    ),
  ],
);

// =============================================================================
// STAR 2: Time, Direction, Place, Range (に, へ, で, から, まで)
// =============================================================================
const LessonStarSession _particlesStar2 = LessonStarSession(
  starTier: 2,
  exercises: [
    LessonExercise(
      id: 'u4_pa_s2_intro',
      unitId: 4,
      lessonId: 'grammar_particles',
      starTier: 2,
      type: LessonExerciseType.introCard,
      skill: LessonSkill.grammar,
      introItems: [
        VocabIntroItem(
          kana: 'に',
          romaji: 'ni',
          meaning: BilingualText(id: 'Pada (waktu) / di (keberadaan)', en: 'At (time) / in (existence)'),
          exampleJp: '七時 に おきます。',
          exampleRomaji: 'shichiji ni okimasu.',
          exampleMeaning: BilingualText(id: 'Bangun pada pukul 7.', en: 'Wake up at 7 o\'clock.'),
        ),
        VocabIntroItem(
          kana: 'へ',
          romaji: 'e',
          meaning: BilingualText(id: 'Ke (arah tujuan)', en: 'Toward / to (direction)'),
        ),
        VocabIntroItem(
          kana: 'で',
          romaji: 'de',
          meaning: BilingualText(id: 'Di (tempat aksi) / dengan (alat)', en: 'At (action place) / by (means)'),
          exampleJp: 'としょかん で 本 を よみます。',
          exampleRomaji: 'toshokan de hon o yomimasu.',
          exampleMeaning: BilingualText(id: 'Membaca buku di perpustakaan.', en: 'Read a book at the library.'),
        ),
        VocabIntroItem(
          kana: 'から',
          romaji: 'kara',
          meaning: BilingualText(id: 'Dari (titik awal waktu/tempat)', en: 'From (starting point)'),
        ),
        VocabIntroItem(
          kana: 'まで',
          romaji: 'made',
          meaning: BilingualText(id: 'Sampai (batas akhir waktu/tempat)', en: 'Until / to (ending point)'),
        ),
      ],
      needsReview: true,
    ),
    LessonExercise(
      id: 'u4_pa_s2_tip',
      unitId: 4,
      lessonId: 'grammar_particles',
      starTier: 2,
      type: LessonExerciseType.grammarTip,
      skill: LessonSkill.grammar,
      grammarTip: GrammarTipContent(
        title: BilingualText(
          id: 'Perbedaan に vs で untuk Lokasi',
          en: 'Difference Between に vs で for Locations',
        ),
        summary: BilingualText(
          id: 'Gunakan に dengan あります/います (keberadaan statis), dan で dengan kata kerja aktivitas (べんきょうします, たべます, よみます).',
          en: 'Use に with あります/います (static existence), and で with action verbs (べんきょうします, たべます, よみます).',
        ),
        exampleJp: 'へや に テーブル が あります。へや で べんきょうします。',
        exampleRomaji: 'heya ni teeburu ga arimasu. heya de benkyoushimasu.',
        exampleMeaning: BilingualText(
          id: 'Ada meja di kamar. Saya belajar di kamar.',
          en: 'There is a table in the room. I study in the room.',
        ),
      ),
      needsReview: true,
    ),
    // 1. fillBlank (に vs で — action location)
    LessonExercise(
      id: 'u4_pa_s2_q1',
      unitId: 4,
      lessonId: 'grammar_particles',
      starTier: 2,
      type: LessonExerciseType.fillBlank,
      jlptType: ExamQuestionType.grammarForm,
      skill: LessonSkill.grammar,
      promptJp: 'としょかん（　　）にほんご を べんきょうします。',
      promptRomaji: 'toshokan (  ) nihongo o benkyoushimasu.',
      options: [
        LessonChoiceOption.jp(text: 'で', romaji: 'de'),
        LessonChoiceOption.jp(text: 'に', romaji: 'ni'),
        LessonChoiceOption.jp(text: 'へ', romaji: 'e'),
        LessonChoiceOption.jp(text: 'を', romaji: 'o'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'べんきょうします adalah aktivitas, sehingga lokasi perpustakaan memakai で.',
        en: 'べんきょうします is an action, so the library location uses で.',
      ),
      needsReview: true,
    ),
    // 2. fillBlank (に — static existence)
    LessonExercise(
      id: 'u4_pa_s2_q2',
      unitId: 4,
      lessonId: 'grammar_particles',
      starTier: 2,
      type: LessonExerciseType.fillBlank,
      jlptType: ExamQuestionType.grammarForm,
      skill: LessonSkill.grammar,
      promptJp: 'えき の まえ（　　）コンビニ が あります。',
      promptRomaji: 'eki no mae (  ) konbini ga arimasu.',
      options: [
        LessonChoiceOption.jp(text: 'に', romaji: 'ni'),
        LessonChoiceOption.jp(text: 'で', romaji: 'de'),
        LessonChoiceOption.jp(text: 'を', romaji: 'o'),
        LessonChoiceOption.jp(text: 'へ', romaji: 'e'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Keberadaan statis (あります) selalu berpasangan dengan partikel に.',
        en: 'Static existence (あります) always pairs with particle に.',
      ),
      needsReview: true,
    ),
    // 3. chooseMeaning
    LessonExercise(
      id: 'u4_pa_s2_q3',
      unitId: 4,
      lessonId: 'grammar_particles',
      starTier: 2,
      type: LessonExerciseType.chooseMeaning,
      jlptType: ExamQuestionType.paraphrase,
      skill: LessonSkill.grammar,
      promptJp: '九時 から 五時 まで',
      promptRomaji: 'kuji kara goji made',
      options: [
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Dari jam 9 sampai jam 5', en: 'From 9 o\'clock until 5 o\'clock'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Jam 9 dan jam 5', en: 'At 9 o\'clock and 5 o\'clock'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Sebelum jam 9 dan jam 5', en: 'Before 9 o\'clock and 5 o\'clock'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Dari jam 5 sampai jam 9', en: 'From 5 o\'clock until 9 o\'clock'),
        ),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'から = dari, まで = sampai: 九時 から 五時 まで (dari jam 9 sampai jam 5).',
        en: 'から = from, まで = until: 九時 から 五時 まで (from 9 to 5).',
      ),
      needsReview: true,
    ),
    // 4. matchPairs
    LessonExercise(
      id: 'u4_pa_s2_q4',
      unitId: 4,
      lessonId: 'grammar_particles',
      starTier: 2,
      type: LessonExerciseType.matchPairs,
      jlptType: ExamQuestionType.grammarForm,
      skill: LessonSkill.grammar,
      matchPairs: [
        MatchPairItem.wordMeaning(
          id: 'p1',
          leftJp: 'に',
          leftRomaji: 'ni',
          meaning: BilingualText(id: 'Pada jam / keberadaan', en: 'At time / existence'),
        ),
        MatchPairItem.wordMeaning(
          id: 'p2',
          leftJp: 'で',
          leftRomaji: 'de',
          meaning: BilingualText(id: 'Tempat aksi / alat', en: 'Action place / means'),
        ),
        MatchPairItem.wordMeaning(
          id: 'p3',
          leftJp: 'から',
          leftRomaji: 'kara',
          meaning: BilingualText(id: 'Dari', en: 'From'),
        ),
        MatchPairItem.wordMeaning(
          id: 'p4',
          leftJp: 'まで',
          leftRomaji: 'made',
          meaning: BilingualText(id: 'Sampai', en: 'Until / to'),
        ),
      ],
      explanation: BilingualText(
        id: 'Memahami fungsi tepat tiap partikel mencegah kesalahan umum JLPT N5.',
        en: 'Knowing each particle\'s exact role prevents common JLPT N5 traps.',
      ),
      needsReview: true,
    ),
    // 5. dialogBlank
    LessonExercise(
      id: 'u4_pa_s2_q5',
      unitId: 4,
      lessonId: 'grammar_particles',
      starTier: 2,
      type: LessonExerciseType.dialogBlank,
      jlptType: ExamQuestionType.grammarForm,
      skill: LessonSkill.grammar,
      dialogTurns: [
        DialogTurn(
          speaker: 'Mochi',
          isMochi: true,
          textJp: 'クラス は なんじ（　　）ですか。',
          romaji: 'kurasu wa nanji (  ) desu ka.',
        ),
        DialogTurn(
          speaker: 'Sensei',
          textJp: 'ごぜん 十時 から です。',
          romaji: 'gozen juuji kara desu.',
        ),
      ],
      options: [
        LessonChoiceOption.jp(text: 'から', romaji: 'kara'),
        LessonChoiceOption.jp(text: 'まで', romaji: 'made'),
        LessonChoiceOption.jp(text: 'を', romaji: 'o'),
        LessonChoiceOption.jp(text: 'で', romaji: 'de'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Karena jawabannya 十時 から です, pertanyaan menanyakan "mulai jam berapa" (なんじ から).',
        en: 'Because the answer is 十時 から です, the question asks "from what time" (なんじ から).',
      ),
      needsReview: true,
    ),
    // 6. fillBlank (means で with tool)
    LessonExercise(
      id: 'u4_pa_s2_q6',
      unitId: 4,
      lessonId: 'grammar_particles',
      starTier: 2,
      type: LessonExerciseType.fillBlank,
      jlptType: ExamQuestionType.grammarForm,
      skill: LessonSkill.grammar,
      promptJp: 'にほんご（　　）てがみ を かきました。',
      promptRomaji: 'nihongo (  ) tegami o kakimashita.',
      options: [
        LessonChoiceOption.jp(text: 'で', romaji: 'de'),
        LessonChoiceOption.jp(text: 'に', romaji: 'ni'),
        LessonChoiceOption.jp(text: 'へ', romaji: 'e'),
        LessonChoiceOption.jp(text: 'を', romaji: 'o'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Bahasa atau alat yang dipakai menulis menggunakan partikel で (にほんご で).',
        en: 'The language or tool used to write takes particle で (にほんご で).',
      ),
      needsReview: true,
    ),
    // 7. wordBank (★ slot)
    LessonExercise(
      id: 'u4_pa_s2_q7',
      unitId: 4,
      lessonId: 'grammar_particles',
      starTier: 2,
      type: LessonExerciseType.wordBank,
      jlptType: ExamQuestionType.sentenceStar,
      skill: LessonSkill.grammar,
      wordBank: WordBankConfig(
        promptMeaning: BilingualText(
          id: 'Dari rumah sampai stasiun memakan waktu 10 menit.',
          en: 'It takes 10 minutes from home to the station.',
        ),
        suffixJp: 'かかります。',
        suffixRomaji: 'kakarimasu.',
        starSlotIndex: 2,
        correctSequence: [
          WordBankToken(id: 't1', surfaceJp: 'いえ から', romaji: 'ie kara'),
          WordBankToken(id: 't2', surfaceJp: '駅 まで', romaji: 'eki made'),
          WordBankToken(id: 't3', surfaceJp: 'あるいて', romaji: 'aruite'),
          WordBankToken(id: 't4', surfaceJp: '十分', romaji: 'juppun'),
        ],
        distractors: [
          WordBankToken(id: 'd1', surfaceJp: 'を', romaji: 'o'),
        ],
      ),
      explanation: BilingualText(
        id: 'Susunan tepat: いえ から 駅 まで あるいて 十分 かかります (★ = あるいて).',
        en: 'Correct order: いえ から 駅 まで あるいて 十分 かかります (★ = あるいて).',
      ),
      needsReview: true,
    ),
    // 8. fillBlank (まで)
    LessonExercise(
      id: 'u4_pa_s2_q8',
      unitId: 4,
      lessonId: 'grammar_particles',
      starTier: 2,
      type: LessonExerciseType.fillBlank,
      jlptType: ExamQuestionType.grammarForm,
      skill: LessonSkill.grammar,
      promptJp: 'しごと は 毎日 九時 から 五時（　　）です。',
      promptRomaji: 'shigoto wa mainichi kuji kara goji (  ) desu.',
      options: [
        LessonChoiceOption.jp(text: 'まで', romaji: 'made'),
        LessonChoiceOption.jp(text: 'から', romaji: 'kara'),
        LessonChoiceOption.jp(text: 'へ', romaji: 'e'),
        LessonChoiceOption.jp(text: 'で', romaji: 'de'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Pasangan tetap rentang waktu adalah 〜から 〜まで (dari ... sampai ...).',
        en: 'The fixed time-range pair is 〜から 〜まで (from ... until ...).',
      ),
      needsReview: true,
    ),
    // 9. miniReading
    LessonExercise(
      id: 'u4_pa_s2_q9',
      unitId: 4,
      lessonId: 'grammar_particles',
      starTier: 2,
      type: LessonExerciseType.miniReading,
      jlptType: ExamQuestionType.shortReading,
      skill: LessonSkill.reading,
      readingPassage: MiniReadingPassage(
        titleJp: 'ゆうき の いちにち',
        bodyJp: 'ゆうきさん は 八時 に いえ を でます。電車 で かいしゃ へ いきます。九時 から 六時 まで はたらきます。',
      ),
      promptText: BilingualText(
        id: 'Sampai jam berapa Yuki bekerja?',
        en: 'Until what time does Yuki work?',
      ),
      options: [
        LessonChoiceOption.jp(text: '六時'),
        LessonChoiceOption.jp(text: '八時'),
        LessonChoiceOption.jp(text: '九時'),
        LessonChoiceOption.jp(text: '五時'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Kalimat ketiga: 九時 から 六時 まで はたらきます (bekerja sampai jam 6).',
        en: 'The third sentence says: 九時 から 六時 まで はたらきます (works until 6).',
      ),
      needsReview: true,
    ),
    // 10. infoReading
    LessonExercise(
      id: 'u4_pa_s2_q10',
      unitId: 4,
      lessonId: 'grammar_particles',
      starTier: 2,
      type: LessonExerciseType.infoReading,
      jlptType: ExamQuestionType.infoRetrieval,
      skill: LessonSkill.reading,
      infoTable: ExamInfoTable(
        headingJp: 'バス の じかん',
        rows: [
          ExamInfoRow(labelJp: 'えき → こうえん', valueJp: '8:15 / 9:15'),
          ExamInfoRow(labelJp: 'えき → ホテル', valueJp: '8:30 / 9:30'),
          ExamInfoRow(labelJp: 'えき → デパート', valueJp: '9:00 / 10:00'),
        ],
      ),
      promptText: BilingualText(
        id: 'Jam berapa bus pertama dari stasiun ke hotel?',
        en: 'What time is the first bus from the station to the hotel?',
      ),
      options: [
        LessonChoiceOption.jp(text: '8:30'),
        LessonChoiceOption.jp(text: '8:15'),
        LessonChoiceOption.jp(text: '9:00'),
        LessonChoiceOption.jp(text: '9:30'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Baris えき → ホテル menunjukkan bus pertama pukul 8:30.',
        en: 'The えき → ホテル row shows the first bus at 8:30.',
      ),
      needsReview: true,
    ),
  ],
);

// =============================================================================
// STAR 3: Subject, Listing & Sentence-Final Nuance (が, と, や, ね, よ)
// =============================================================================
const LessonStarSession _particlesStar3 = LessonStarSession(
  starTier: 3,
  exercises: [
    LessonExercise(
      id: 'u4_pa_s3_intro',
      unitId: 4,
      lessonId: 'grammar_particles',
      starTier: 3,
      type: LessonExerciseType.introCard,
      skill: LessonSkill.grammar,
      introItems: [
        VocabIntroItem(
          kana: 'が',
          romaji: 'ga',
          meaning: BilingualText(id: 'Penanda subjek (dengan すき・わかります・あります)', en: 'Subject marker (with すき・わかります・あります)'),
          exampleJp: 'わたし は にほんご が わかります。',
          exampleRomaji: 'watashi wa nihongo ga wakarimasu.',
          exampleMeaning: BilingualText(id: 'Saya mengerti bahasa Jepang.', en: 'I understand Japanese.'),
        ),
        VocabIntroItem(
          kana: 'と',
          romaji: 'to',
          meaning: BilingualText(id: 'Dan (daftar lengkap) / bersama', en: 'And (exhaustive list) / with'),
        ),
        VocabIntroItem(
          kana: 'や',
          romaji: 'ya',
          meaning: BilingualText(id: 'Dan lain-lain (daftar contoh + など)', en: 'And such (partial list + など)'),
          exampleJp: 'かばん の 中 に 本 や ペン など が あります。',
          exampleRomaji: 'kaban no naka ni hon ya pen nado ga arimasu.',
          exampleMeaning: BilingualText(
            id: 'Di dalam tas ada buku, pena, dan lain-lain.',
            en: 'Inside the bag are books, pens, and so on.',
          ),
        ),
        VocabIntroItem(
          kana: 'ね',
          romaji: 'ne',
          meaning: BilingualText(id: 'Ya, kan? (mencari persetujuan)', en: 'Isn\'t it? (seeking agreement)'),
        ),
        VocabIntroItem(
          kana: 'よ',
          romaji: 'yo',
          meaning: BilingualText(id: 'Lho! (memberi informasi baru)', en: 'You know! (sharing new info)'),
        ),
      ],
      needsReview: true,
    ),
    LessonExercise(
      id: 'u4_pa_s3_tip',
      unitId: 4,
      lessonId: 'grammar_particles',
      starTier: 3,
      type: LessonExerciseType.grammarTip,
      skill: LessonSkill.grammar,
      grammarTip: GrammarTipContent(
        title: BilingualText(
          id: 'Partikel と vs や, dan ね vs よ',
          en: 'Particles と vs や, and ね vs よ',
        ),
        summary: BilingualText(
          id: 'と menyebutkan semua benda, sedangkan や (sering diikuti など) menyebut contoh saja. ね mengajak setuju; よ memberi tahu info baru.',
          en: 'と lists every item, while や (often with など) gives examples. ね seeks agreement; よ informs the listener.',
        ),
        exampleJp: '今日 は あつい です ね。 — ええ、でも あした は すずしい です よ。',
        exampleRomaji: 'kyou wa atsui desu ne. — ee, demo ashita wa suzushii desu yo.',
        exampleMeaning: BilingualText(
          id: 'Hari ini panas ya. — Iya, tapi besok sejuk lho.',
          en: 'It\'s hot today, isn\'t it? — Yes, though tomorrow will be cool, you know.',
        ),
      ),
      needsReview: true,
    ),
    // 1. fillBlank (が with すき)
    LessonExercise(
      id: 'u4_pa_s3_q1',
      unitId: 4,
      lessonId: 'grammar_particles',
      starTier: 3,
      type: LessonExerciseType.fillBlank,
      jlptType: ExamQuestionType.grammarForm,
      skill: LessonSkill.grammar,
      promptJp: 'わたし は おんがく（　　）すき です。',
      promptRomaji: 'watashi wa ongaku (  ) suki desu.',
      options: [
        LessonChoiceOption.jp(text: 'が', romaji: 'ga'),
        LessonChoiceOption.jp(text: 'を', romaji: 'o'),
        LessonChoiceOption.jp(text: 'で', romaji: 'de'),
        LessonChoiceOption.jp(text: 'へ', romaji: 'e'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Kata sifat すき (suka) selalu berpasangan dengan partikel が.',
        en: 'The adjective すき (like) always pairs with particle が.',
      ),
      needsReview: true,
    ),
    // 2. fillBlank (や with など)
    LessonExercise(
      id: 'u4_pa_s3_q2',
      unitId: 4,
      lessonId: 'grammar_particles',
      starTier: 3,
      type: LessonExerciseType.fillBlank,
      jlptType: ExamQuestionType.grammarForm,
      skill: LessonSkill.grammar,
      promptJp: 'スーパー で りんご（　　）パン など を かいました。',
      promptRomaji: 'suupaa de ringo (  ) pan nado o kaimashita.',
      options: [
        LessonChoiceOption.jp(text: 'や', romaji: 'ya'),
        LessonChoiceOption.jp(text: 'を', romaji: 'o'),
        LessonChoiceOption.jp(text: 'で', romaji: 'de'),
        LessonChoiceOption.jp(text: 'へ', romaji: 'e'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'など (dan lain-lain) berpasangan secara alami dengan partikel contoh や.',
        en: 'など (etc.) pairs naturally with the non-exhaustive listing particle や.',
      ),
      needsReview: true,
    ),
    // 3. dialogBlank (ね)
    LessonExercise(
      id: 'u4_pa_s3_q3',
      unitId: 4,
      lessonId: 'grammar_particles',
      starTier: 3,
      type: LessonExerciseType.dialogBlank,
      jlptType: ExamQuestionType.grammarForm,
      skill: LessonSkill.grammar,
      dialogTurns: [
        DialogTurn(
          speaker: 'Mochi',
          isMochi: true,
          textJp: 'この ケーキ、とても おいしい です（　　）。',
          romaji: 'kono keeki, totemo oishii desu (  ).',
        ),
        DialogTurn(
          speaker: 'Hana',
          textJp: 'はい、ほんとう に おいしい です ね。',
          romaji: 'hai, hontou ni oishii desu ne.',
        ),
      ],
      options: [
        LessonChoiceOption.jp(text: 'ね', romaji: 'ne'),
        LessonChoiceOption.jp(text: 'を', romaji: 'o'),
        LessonChoiceOption.jp(text: 'へ', romaji: 'e'),
        LessonChoiceOption.jp(text: 'の', romaji: 'no'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Sama-sama merasakan kue enak dan mencari persetujuan menggunakan ね.',
        en: 'Sharing an impression and inviting agreement uses sentence-final ね.',
      ),
      needsReview: true,
    ),
    // 4. matchPairs
    LessonExercise(
      id: 'u4_pa_s3_q4',
      unitId: 4,
      lessonId: 'grammar_particles',
      starTier: 3,
      type: LessonExerciseType.matchPairs,
      jlptType: ExamQuestionType.grammarForm,
      skill: LessonSkill.grammar,
      matchPairs: [
        MatchPairItem.wordMeaning(
          id: 'p1',
          leftJp: 'が',
          leftRomaji: 'ga',
          meaning: BilingualText(id: 'Subjek (すき・わかる)', en: 'Subject (すき・わかる)'),
        ),
        MatchPairItem.wordMeaning(
          id: 'p2',
          leftJp: 'や',
          leftRomaji: 'ya',
          meaning: BilingualText(id: 'Dan lain-lain (contoh)', en: 'And such (examples)'),
        ),
        MatchPairItem.wordMeaning(
          id: 'p3',
          leftJp: 'ね',
          leftRomaji: 'ne',
          meaning: BilingualText(id: 'Ya kan? (setuju)', en: 'Isn\'t it? (agreement)'),
        ),
        MatchPairItem.wordMeaning(
          id: 'p4',
          leftJp: 'よ',
          leftRomaji: 'yo',
          meaning: BilingualText(id: 'Lho! (info baru)', en: 'You know! (new info)'),
        ),
      ],
      explanation: BilingualText(
        id: 'Partikel akhir ね dan よ membuat percakapan bahasa Jepang terasa alami.',
        en: 'Sentence-final ね and よ make Japanese conversation sound natural.',
      ),
      needsReview: true,
    ),
    // 5. fillBlank (が with わかります)
    LessonExercise(
      id: 'u4_pa_s3_q5',
      unitId: 4,
      lessonId: 'grammar_particles',
      starTier: 3,
      type: LessonExerciseType.fillBlank,
      jlptType: ExamQuestionType.grammarForm,
      skill: LessonSkill.grammar,
      promptJp: 'わたし は ひらがな（　　）すこし わかります。',
      promptRomaji: 'watashi wa hiragana (  ) sukoshi wakarimasu.',
      options: [
        LessonChoiceOption.jp(text: 'が', romaji: 'ga'),
        LessonChoiceOption.jp(text: 'を', romaji: 'o'),
        LessonChoiceOption.jp(text: 'で', romaji: 'de'),
        LessonChoiceOption.jp(text: 'へ', romaji: 'e'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'わかります (mengerti) selalu menggunakan partikel が, bukan を.',
        en: 'わかります (understand) always takes が, never を.',
      ),
      needsReview: true,
    ),
    // 6. dialogBlank (よ)
    LessonExercise(
      id: 'u4_pa_s3_q6',
      unitId: 4,
      lessonId: 'grammar_particles',
      starTier: 3,
      type: LessonExerciseType.dialogBlank,
      jlptType: ExamQuestionType.grammarForm,
      skill: LessonSkill.grammar,
      dialogTurns: [
        DialogTurn(
          speaker: 'Ken',
          textJp: 'この バス は 駅 へ いきます か。',
          romaji: 'kono basu wa eki e ikimasu ka.',
        ),
        DialogTurn(
          speaker: 'Mochi',
          isMochi: true,
          textJp: 'いいえ、いきません。つぎ の バス です（　　）。',
          romaji: 'iie, ikimasen. tsugi no basu desu (  ).',
        ),
      ],
      options: [
        LessonChoiceOption.jp(text: 'よ', romaji: 'yo'),
        LessonChoiceOption.jp(text: 'か', romaji: 'ka'),
        LessonChoiceOption.jp(text: 'を', romaji: 'o'),
        LessonChoiceOption.jp(text: 'の', romaji: 'no'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Memberi tahu informasi baru yang belum diketahui lawan bicara memakai よ.',
        en: 'Telling the listener new information they did not know uses よ.',
      ),
      needsReview: true,
    ),
    // 7. chooseMeaning
    LessonExercise(
      id: 'u4_pa_s3_q7',
      unitId: 4,
      lessonId: 'grammar_particles',
      starTier: 3,
      type: LessonExerciseType.chooseMeaning,
      jlptType: ExamQuestionType.paraphrase,
      skill: LessonSkill.grammar,
      promptJp: '本 や ノート など',
      promptRomaji: 'hon ya nooto nado',
      options: [
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Buku, buku catatan, dan lain-lain', en: 'Books, notebooks, and so on'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Hanya buku dan buku catatan', en: 'Only a book and a notebook'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Buku di dalam buku catatan', en: 'A book inside a notebook'),
        ),
        LessonChoiceOption.meaning(
          text: BilingualText(id: 'Membeli buku tanpa catatan', en: 'Buying books without notebooks'),
        ),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'A や B など berarti "A, B, dan lain-lain".',
        en: 'A や B など means "A, B, and so on".',
      ),
      needsReview: true,
    ),
    // 8. wordBank (★ slot)
    LessonExercise(
      id: 'u4_pa_s3_q8',
      unitId: 4,
      lessonId: 'grammar_particles',
      starTier: 3,
      type: LessonExerciseType.wordBank,
      jlptType: ExamQuestionType.sentenceStar,
      skill: LessonSkill.grammar,
      wordBank: WordBankConfig(
        promptMeaning: BilingualText(
          id: 'Saya mengerti bahasa Jepang sedikit.',
          en: 'I understand a little Japanese.',
        ),
        suffixJp: '。',
        starSlotIndex: 2,
        correctSequence: [
          WordBankToken(id: 't1', surfaceJp: 'わたし は', romaji: 'watashi wa'),
          WordBankToken(id: 't2', surfaceJp: 'にほんご', romaji: 'nihongo'),
          WordBankToken(id: 't3', surfaceJp: 'が', romaji: 'ga'),
          WordBankToken(id: 't4', surfaceJp: 'すこし', romaji: 'sukoshi'),
          WordBankToken(id: 't5', surfaceJp: 'わかります', romaji: 'wakarimasu'),
        ],
        distractors: [
          WordBankToken(id: 'd1', surfaceJp: 'を', romaji: 'o'),
        ],
      ),
      explanation: BilingualText(
        id: 'Susunan tepat: わたし は にほんご が すこし わかります (★ = が).',
        en: 'Correct order: わたし は にほんご が すこし わかります (★ = が).',
      ),
      needsReview: true,
    ),
    // 9. miniReading
    LessonExercise(
      id: 'u4_pa_s3_q9',
      unitId: 4,
      lessonId: 'grammar_particles',
      starTier: 3,
      type: LessonExerciseType.miniReading,
      jlptType: ExamQuestionType.shortReading,
      skill: LessonSkill.reading,
      readingPassage: MiniReadingPassage(
        titleJp: 'かばん の なか',
        bodyJp: 'わたし の かばん の 中 に は、にほんご の 本 や ペン など が あります。カメラ は ありません。',
      ),
      promptText: BilingualText(
        id: 'Benda apa yang TIDAK ada di dalam tas penulis?',
        en: 'Which item is NOT inside the writer\'s bag?',
      ),
      options: [
        LessonChoiceOption.jp(text: 'カメラ'),
        LessonChoiceOption.jp(text: 'にほんご の 本'),
        LessonChoiceOption.jp(text: 'ペン'),
        LessonChoiceOption.jp(text: 'かばん'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Kalimat terakhir: カメラ は ありません (tidak ada kamera).',
        en: 'The final sentence says: カメラ は ありません (there is no camera).',
      ),
      needsReview: true,
    ),
    // 10. infoReading
    LessonExercise(
      id: 'u4_pa_s3_q10',
      unitId: 4,
      lessonId: 'grammar_particles',
      starTier: 3,
      type: LessonExerciseType.infoReading,
      jlptType: ExamQuestionType.infoRetrieval,
      skill: LessonSkill.reading,
      infoTable: ExamInfoTable(
        headingJp: 'にほんご パーティー の おしらせ',
        rows: [
          ExamInfoRow(labelJp: 'ひ', valueJp: '五月 十日（土）'),
          ExamInfoRow(labelJp: 'じかん', valueJp: 'ごご 2:00 - 4:30'),
          ExamInfoRow(labelJp: 'ばしょ', valueJp: 'がっこう の 2かい'),
          ExamInfoRow(labelJp: 'おかね', valueJp: '500円'),
        ],
      ),
      promptText: BilingualText(
        id: 'Di mana pesta bahasa Jepang diadakan?',
        en: 'Where is the Japanese party held?',
      ),
      options: [
        LessonChoiceOption.jp(text: 'がっこう の 2かい'),
        LessonChoiceOption.jp(text: '駅 の まえ'),
        LessonChoiceOption.jp(text: 'ごご 2:00'),
        LessonChoiceOption.jp(text: '五月 十日'),
      ],
      correctOptionIndex: 0,
      explanation: BilingualText(
        id: 'Pada baris ばしょ (tempat), tertulis がっこう の 2かい (lantai 2 sekolah).',
        en: 'On the ばしょ (place) row, it states がっこう の 2かい (2nd floor of school).',
      ),
      needsReview: true,
    ),
  ],
);
