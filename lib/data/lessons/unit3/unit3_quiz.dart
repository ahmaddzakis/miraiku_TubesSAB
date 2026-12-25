import '../../simulation/simulation_models.dart';
import '../lesson_models.dart';

/// Unit 3 Quiz (`u3_test`, `u3_test_stars`).
///
/// 10 mixed JLPT-N5-format questions purely covering Unit 3 Basic Kanji
/// (numbers/money/calendar, nature/weather/transit, people/body/directions) —
/// untimed, instant feedback, all original, marked `needsReview: true`.
const UnitQuizDefinition unit3QuizDefinition = UnitQuizDefinition(
  unitId: 3,
  quizId: 'u3_test',
  progressKey: 'u3_test_stars',
  title: BilingualText(
    id: 'Kuis Unit 3',
    en: 'Unit 3 Quiz',
  ),
  targetQuestionCount: 10,
  passages: {
    'u3_q_p_short': ExamPassage(
      id: 'u3_q_p_short',
      type: ExamPassageType.shortReading,
      titleJp: '来週 の りょこう',
      bodyJp:
          '来週 の 土ようび に、わたし は 友だち 三人 と 山 へ いきます。あさ 七時半 に 駅 の 出口 で あいます。いい 天気 だと いい です ね。',
      needsReview: true,
    ),
    'u3_q_p_info': ExamPassage(
      id: 'u3_q_p_info',
      type: ExamPassageType.infoRetrieval,
      titleJp: 'みせ の あんない',
      bodyJp: '駅 の まえ の ビル の あんない です。',
      infoTable: ExamInfoTable(
        headingJp: 'ビル の なか',
        rows: [
          ExamInfoRow(labelJp: '1かい', valueJp: '花 の みせ・入口'),
          ExamInfoRow(labelJp: '2かい', valueJp: 'レストラン'),
          ExamInfoRow(labelJp: '3かい', valueJp: 'ほんや（エレベーター の 右）'),
        ],
      ),
      needsReview: true,
    ),
  },
  questions: [
    // 1. Kanji Reading (Numbers/Money)
    ExamQuestion(
      id: 'u3_quiz_1',
      section: ExamSectionId.vocab,
      type: ExamQuestionType.kanjiReading,
      stemJp: 'この カバン は 三千円 です。',
      targetWordJp: '三千円',
      options: ['さんぜんえん', 'さんせんえん', 'さんびゃくえん', 'さんまんえん'],
      correctAnswerIndex: 0,
      explanationId: '三千 dibaca さんぜん, sehingga 三千円 = さんぜんえん.',
      explanationEn: '三千 is read さんぜん, so 三千円 = さんぜんえん.',
      topicTag: 'unit3_numbers',
      needsReview: true,
    ),
    // 2. Kanji Reading (Nature/Weather)
    ExamQuestion(
      id: 'u3_quiz_2',
      section: ExamSectionId.vocab,
      type: ExamQuestionType.kanjiReading,
      stemJp: '今日 は いい 天気 です。',
      targetWordJp: '天気',
      options: ['てんき', 'でんき', 'げんき', 'あめき'],
      correctAnswerIndex: 0,
      explanationId: '天気 dibaca てんき (cuaca).',
      explanationEn: '天気 is read てんき (weather).',
      topicTag: 'unit3_nature',
      needsReview: true,
    ),
    // 3. Kanji Reading (Transit)
    ExamQuestion(
      id: 'u3_quiz_3',
      section: ExamSectionId.vocab,
      type: ExamQuestionType.kanjiReading,
      stemJp: '毎日 電車 で がっこう へ いきます。',
      targetWordJp: '電車',
      options: ['でんしゃ', 'てんしゃ', 'でんくるま', 'くるま'],
      correctAnswerIndex: 0,
      explanationId: '電車 dibaca でんしゃ (kereta).',
      explanationEn: '電車 is read でんしゃ (train).',
      topicTag: 'unit3_transit',
      needsReview: true,
    ),
    // 4. Orthography (Directions)
    ExamQuestion(
      id: 'u3_quiz_4',
      section: ExamSectionId.vocab,
      type: ExamQuestionType.orthography,
      stemJp: 'つぎ の かど を ひだり へ まがります。',
      targetWordJp: 'ひだり',
      options: ['左', '右', '上', '下'],
      correctAnswerIndex: 0,
      explanationId: 'ひだり (kiri) ditulis 左.',
      explanationEn: 'ひだり (left) is written 左.',
      topicTag: 'unit3_directions',
      needsReview: true,
    ),
    // 5. Context Vocab (Body/Gateway)
    ExamQuestion(
      id: 'u3_quiz_5',
      section: ExamSectionId.vocab,
      type: ExamQuestionType.contextVocab,
      stemJp: 'ごはん の まえ に、（　　）を きれいに あらいます。',
      options: ['手', '耳', '駅', '山'],
      correctAnswerIndex: 0,
      explanationId: 'Sebelum makan, kita mencuci 手 (tangan).',
      explanationEn: 'Before eating, you wash your 手 (hands).',
      topicTag: 'unit3_body',
      needsReview: true,
    ),
    // 6. Paraphrase (Calendar)
    ExamQuestion(
      id: 'u3_quiz_6',
      section: ExamSectionId.vocab,
      type: ExamQuestionType.paraphrase,
      stemJp: 'テスト は 来週 の 水ようび です。',
      targetWordJp: '来週',
      options: ['つぎ の しゅう', 'まえ の しゅう', 'いま の しゅう', 'まいしゅう'],
      correctAnswerIndex: 0,
      explanationId: '来週 berarti minggu depan (つぎ の しゅう).',
      explanationEn: '来週 means next week (つぎ の しゅう).',
      topicTag: 'unit3_calendar',
      needsReview: true,
    ),
    // 7. Grammar Form (Location の + Position に + います)
    ExamQuestion(
      id: 'u3_quiz_7',
      section: ExamSectionId.grammarReading,
      type: ExamQuestionType.grammarForm,
      stemJp: 'こうえん に 子ども が 三人（　　）。',
      options: ['います', 'あります', 'いきます', 'のみます'],
      correctAnswerIndex: 0,
      explanationId: 'Keberadaan orang/makhluk hidup (子ども) memakai います.',
      explanationEn: 'Existence of people/living beings (子ども) uses います.',
      topicTag: 'unit3_grammar',
      needsReview: true,
    ),
    // 8. Sentence Star (Mondai ★ with Direction Kanji)
    ExamQuestion(
      id: 'u3_quiz_8',
      section: ExamSectionId.grammarReading,
      type: ExamQuestionType.sentenceStar,
      stemJp: 'かばん ＿ ＿ ★ ＿ あります。',
      starSentence: ExamStarSentence(
        prefixJp: 'かばん',
        suffixJp: 'あります。',
        starSlotIndex: 2,
      ),
      options: ['の', '中 に', 'ペン', 'が'],
      correctAnswerIndex: 2,
      explanationId: 'Susunan tepat: かばん の 中 に ペン が あります (posisi ★ = ペン).',
      explanationEn: 'Correct order: かばん の 中 に ペン が あります (★ slot = ペン).',
      topicTag: 'unit3_star',
      needsReview: true,
    ),
    // 9. Short Reading
    ExamQuestion(
      id: 'u3_quiz_9',
      section: ExamSectionId.grammarReading,
      type: ExamQuestionType.shortReading,
      passageId: 'u3_q_p_short',
      passageOrder: 1,
      stemJp: 'みんな は どこ で あいますか。',
      options: ['駅 の 出口', '山 の 上', '川 の ちかく', '花 の みせ'],
      correctAnswerIndex: 0,
      explanationId: 'Di teks tertulis あさ 七時半 に 駅 の 出口 で あいます.',
      explanationEn: 'The text states あさ 七時半 に 駅 の 出口 で あいます.',
      topicTag: 'unit3_reading',
      needsReview: true,
    ),
    // 10. Info Retrieval
    ExamQuestion(
      id: 'u3_quiz_10',
      section: ExamSectionId.grammarReading,
      type: ExamQuestionType.infoRetrieval,
      passageId: 'u3_q_p_info',
      passageOrder: 1,
      stemJp: 'ほんや は どこ に ありますか。',
      options: ['3かい・エレベーター の 右', '1かい・入口', '2かい・レストラン', '3かい・エレベーター の 左'],
      correctAnswerIndex: 0,
      explanationId: 'Pada tabel panduan gedung, ほんや berada di 3かい (エレベーター の 右).',
      explanationEn: 'In the directory, ほんや is on 3かい (to the right of the elevator).',
      topicTag: 'unit3_info',
      needsReview: true,
    ),
  ],
);
