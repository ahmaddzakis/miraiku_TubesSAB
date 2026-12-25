import '../../simulation/simulation_models.dart';
import '../lesson_models.dart';

/// Pilot Unit 1 Quiz (`u1_test`, `u1_test_stars`).
///
/// 10 mixed JLPT-N5-format questions purely covering Unit 1 material
/// (Hiragana greetings, basic numbers 1–1000, beginner time expressions)
/// — untimed, instant feedback, zero Unit 4 verb leakage, marked `needsReview: true`.
const UnitQuizDefinition unit1QuizDefinition = UnitQuizDefinition(
  unitId: 1,
  quizId: 'u1_test',
  progressKey: 'u1_test_stars',
  title: BilingualText(
    id: 'Kuis Unit 1',
    en: 'Unit 1 Quiz',
  ),
  targetQuestionCount: 10,
  passages: {
    'u1_q_p_short': ExamPassage(
      id: 'u1_q_p_short',
      type: ExamPassageType.shortReading,
      titleJp: 'あさ の あいさつ',
      bodyJp:
          'いま ごぜん 八時 です。けん は いえ を でます。「いってきます！」と いいました。がっこう で せんせい に「おはようございます」と いいます。',
      needsReview: true,
    ),
    'u1_q_p_info': ExamPassage(
      id: 'u1_q_p_info',
      type: ExamPassageType.infoRetrieval,
      titleJp: 'にほんご クラス',
      bodyJp: 'にほんご クラス の じかん です。',
      infoTable: ExamInfoTable(
        headingJp: 'クラス の じかん',
        rows: [
          ExamInfoRow(labelJp: 'クラス A', valueJp: 'ごぜん 9:00 - 10:30'),
          ExamInfoRow(labelJp: 'クラス B', valueJp: 'ごご 1:30 - 3:00'),
        ],
      ),
      needsReview: true,
    ),
  },
  questions: [
    // 1. Kanji Reading (Numbers/Time)
    ExamQuestion(
      id: 'u1_quiz_1',
      section: ExamSectionId.vocab,
      type: ExamQuestionType.kanjiReading,
      stemJp: 'いま 四時 です。',
      targetWordJp: '四時',
      options: ['よじ', 'よんじ', 'しじ', 'くじ'],
      correctAnswerIndex: 0,
      explanationId: '四時 (jam 4) dibaca よじ.',
      explanationEn: '四時 (4 o\'clock) is read よじ.',
      topicTag: 'unit1_time',
      needsReview: true,
    ),
    // 2. Kanji Reading (Numbers)
    ExamQuestion(
      id: 'u1_quiz_2',
      section: ExamSectionId.vocab,
      type: ExamQuestionType.kanjiReading,
      stemJp: 'わたし の へや は 八ばん です。',
      targetWordJp: '八',
      options: ['はち', 'ろく', 'なな', 'きゅう'],
      correctAnswerIndex: 0,
      explanationId: 'Kanji 八 dibaca はち (delapan).',
      explanationEn: 'Kanji 八 is read はち (eight).',
      topicTag: 'unit1_numbers',
      needsReview: true,
    ),
    // 3. Orthography (Basic Kanji)
    ExamQuestion(
      id: 'u1_quiz_3',
      section: ExamSectionId.vocab,
      type: ExamQuestionType.orthography,
      stemJp: 'いま くじ はん です。',
      targetWordJp: 'くじ はん',
      options: ['九時半', '七時半', '四時半', '十時半'],
      correctAnswerIndex: 0,
      explanationId: 'くじ はん (jam 9:30) ditulis 九時半.',
      explanationEn: 'くじ はん (9:30) is written 九時半.',
      topicTag: 'unit1_time',
      needsReview: true,
    ),
    // 4. Context Vocab (Greetings)
    ExamQuestion(
      id: 'u1_quiz_4',
      section: ExamSectionId.vocab,
      type: ExamQuestionType.contextVocab,
      stemJp: 'ごはん を たべる まえ に、「（　　）」と いいます。',
      options: ['いただきます', 'ごちそうさまでした', 'おやすみなさい', 'おかえりなさい'],
      correctAnswerIndex: 0,
      explanationId: 'Sebelum makan (たべる まえ に), ucapkan いただきます.',
      explanationEn: 'Before eating (たべる まえ に), say いただきます.',
      topicTag: 'unit1_greetings',
      needsReview: true,
    ),
    // 5. Context Vocab (Greetings reply)
    ExamQuestion(
      id: 'u1_quiz_5',
      section: ExamSectionId.vocab,
      type: ExamQuestionType.contextVocab,
      stemJp: 'A「ただいま！」  B「（　　）。」',
      options: ['おかえりなさい', 'いってきます', 'さようなら', 'はじめまして'],
      correctAnswerIndex: 0,
      explanationId: 'Balasan tetap untuk ただいま adalah おかえりなさい.',
      explanationEn: 'The standard reply to ただいま is おかえりなさい.',
      topicTag: 'unit1_greetings',
      needsReview: true,
    ),
    // 6. Paraphrase (Greetings/Numbers)
    ExamQuestion(
      id: 'u1_quiz_6',
      section: ExamSectionId.vocab,
      type: ExamQuestionType.paraphrase,
      stemJp: 'この パン は 二百えん です。',
      targetWordJp: '二百えん',
      options: ['200えん', '20えん', '12えん', '2000えん'],
      correctAnswerIndex: 0,
      explanationId: '二 (2) + 百 (100) = 200 yen.',
      explanationEn: '二 (2) + 百 (100) = 200 yen.',
      topicTag: 'unit1_numbers',
      needsReview: true,
    ),
    // 7. Grammar Form (Question word for time/price)
    ExamQuestion(
      id: 'u1_quiz_7',
      section: ExamSectionId.grammarReading,
      type: ExamQuestionType.grammarForm,
      stemJp: 'すみません、いま （　　）ですか。 — ごご 三時 です。',
      options: ['なんじ', 'いくら', 'だれ', 'おはよう'],
      correctAnswerIndex: 0,
      explanationId: 'Untuk menanyakan jam (ごご 三時), gunakan なんじ.',
      explanationEn: 'To ask the time (ごご 三時), use なんじ.',
      topicTag: 'unit1_time',
      needsReview: true,
    ),
    // 8. Sentence Star (Mondai ★)
    ExamQuestion(
      id: 'u1_quiz_8',
      section: ExamSectionId.grammarReading,
      type: ExamQuestionType.sentenceStar,
      stemJp: 'はじめまして。＿ ＿ ★ ＿。',
      starSentence: ExamStarSentence(
        prefixJp: 'はじめまして。',
        suffixJp: '。',
        starSlotIndex: 2,
      ),
      options: ['わたし', 'は', 'もち', 'です'],
      correctAnswerIndex: 2,
      explanationId: 'Susunan tepat: わたし は もち です (posisi ★ = もち).',
      explanationEn: 'Correct order: わたし は もち です (★ slot = もち).',
      topicTag: 'unit1_greetings',
      needsReview: true,
    ),
    // 9. Short Reading (Unit 1 passage)
    ExamQuestion(
      id: 'u1_quiz_9',
      section: ExamSectionId.grammarReading,
      type: ExamQuestionType.shortReading,
      passageId: 'u1_q_p_short',
      passageOrder: 1,
      stemJp: 'けん は がっこう で せんせい に なん と いいますか。',
      options: ['おはようございます', 'おやすみなさい', 'ただいま', 'ごちそうさまでした'],
      correctAnswerIndex: 0,
      explanationId: 'Di teks tertulis せんせい に「おはようございます」と いいます.',
      explanationEn: 'The text states せんせい に「おはようございます」と いいます.',
      topicTag: 'unit1_reading',
      needsReview: true,
    ),
    // 10. Info Retrieval (Unit 1 schedule)
    ExamQuestion(
      id: 'u1_quiz_10',
      section: ExamSectionId.grammarReading,
      type: ExamQuestionType.infoRetrieval,
      passageId: 'u1_q_p_info',
      passageOrder: 1,
      stemJp: 'クラス B は なんじ から ですか。',
      options: ['ごご 1:30', 'ごぜん 9:00', 'ごぜん 10:30', 'ごご 3:00'],
      correctAnswerIndex: 0,
      explanationId: 'Pada jadwal, クラス B mulai pukul ごご 1:30.',
      explanationEn: 'According to the schedule, クラス B starts at ごご 1:30.',
      topicTag: 'unit1_info',
      needsReview: true,
    ),
  ],
);
