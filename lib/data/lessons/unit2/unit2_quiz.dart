import '../../simulation/simulation_models.dart';
import '../lesson_models.dart';

/// Unit 2 Quiz (`u2_test`, `u2_test_stars`).
///
/// 10 mixed JLPT-N5-format questions purely covering Unit 2 Katakana loanwords
/// and basic particles (`は`, `の`, `を`, `で`, `へ`, `と`) — untimed, instant
/// feedback, all original, marked `needsReview: true`.
const UnitQuizDefinition unit2QuizDefinition = UnitQuizDefinition(
  unitId: 2,
  quizId: 'u2_test',
  progressKey: 'u2_test_stars',
  title: BilingualText(
    id: 'Kuis Unit 2',
    en: 'Unit 2 Quiz',
  ),
  targetQuestionCount: 10,
  passages: {
    'u2_q_p_short': ExamPassage(
      id: 'u2_q_p_short',
      type: ExamPassageType.shortReading,
      titleJp: 'にちようび の かいもの',
      bodyJp:
          'にちようび に わたし は バス で デパート へ いきました。デパート で あたらしい シャツ と ネクタイ を かいました。そのあと、レストラン で カレー を たべました。',
      needsReview: true,
    ),
    'u2_q_p_info': ExamPassage(
      id: 'u2_q_p_info',
      type: ExamPassageType.infoRetrieval,
      titleJp: 'カフェ の メニュー',
      bodyJp: 'えき の まえ の カフェ の メニュー です。',
      infoTable: ExamInfoTable(
        headingJp: 'メニュー',
        rows: [
          ExamInfoRow(labelJp: 'コーヒー', valueJp: '300えん'),
          ExamInfoRow(labelJp: 'ジュース', valueJp: '250えん'),
          ExamInfoRow(labelJp: 'ケーキ', valueJp: '400えん'),
        ],
      ),
      needsReview: true,
    ),
  },
  questions: [
    // 1. Orthography (Katakana)
    ExamQuestion(
      id: 'u2_quiz_1',
      section: ExamSectionId.vocab,
      type: ExamQuestionType.orthography,
      stemJp: 'へや に てれび が あります。',
      targetWordJp: 'てれび',
      options: ['テレビ', 'テレピ', 'デレビ', 'チレビ'],
      correctAnswerIndex: 0,
      explanationId: 'てれび (televisi) ditulis テレビ dalam Katakana.',
      explanationEn: 'てれび (television) is written テレビ in Katakana.',
      topicTag: 'unit2_katakana',
      needsReview: true,
    ),
    // 2. Orthography (Katakana long vowel)
    ExamQuestion(
      id: 'u2_quiz_2',
      section: ExamSectionId.vocab,
      type: ExamQuestionType.orthography,
      stemJp: 'あさ こーひー を のみます。',
      targetWordJp: 'こーひー',
      options: ['コーヒー', 'コヒー', 'ゴーヒー', 'コーピー'],
      correctAnswerIndex: 0,
      explanationId: 'こーひー (kopi) ditulis コーヒー dengan dua tanda ー.',
      explanationEn: 'こーひー (coffee) is written コーヒー with two ー marks.',
      topicTag: 'unit2_katakana',
      needsReview: true,
    ),
    // 3. Context Vocab (Transport)
    ExamQuestion(
      id: 'u2_quiz_3',
      section: ExamSectionId.vocab,
      type: ExamQuestionType.contextVocab,
      stemJp: 'あめ です から、（　　）で ホテル へ いきます。',
      options: ['タクシー', 'メニュー', 'テーブル', 'ノート'],
      correctAnswerIndex: 0,
      explanationId: 'Saat hujan, transportasi yang digunakan ke hotel adalah タクシー (taksi).',
      explanationEn: 'When it rains, a vehicle to go to the hotel is タクシー (taxi).',
      topicTag: 'unit2_vocab',
      needsReview: true,
    ),
    // 4. Context Vocab (Objects)
    ExamQuestion(
      id: 'u2_quiz_4',
      section: ExamSectionId.vocab,
      type: ExamQuestionType.contextVocab,
      stemJp: 'ペン で（　　）に なまえ を かきます。',
      options: ['ノート', 'ジュース', 'トイレ', 'スポーツ'],
      correctAnswerIndex: 0,
      explanationId: 'Menulis nama dengan pena dilakukan di ノート (buku catatan).',
      explanationEn: 'Writing a name with a pen is done in a ノート (notebook).',
      topicTag: 'unit2_vocab',
      needsReview: true,
    ),
    // 5. Paraphrase (Katakana meaning)
    ExamQuestion(
      id: 'u2_quiz_5',
      section: ExamSectionId.vocab,
      type: ExamQuestionType.paraphrase,
      stemJp: 'スーパー で パン を かいました。',
      targetWordJp: 'スーパー',
      options: ['たべもの を うる おおきい みせ', 'でんしゃ の ばしょ', 'スポーツ の クラス', 'とまる ところ'],
      correctAnswerIndex: 0,
      explanationId: 'スーパー (supermarket) adalah toko besar yang menjual makanan (たべもの を うる おおきい みせ).',
      explanationEn: 'スーパー (supermarket) is a large shop that sells food.',
      topicTag: 'unit2_paraphrase',
      needsReview: true,
    ),
    // 6. Grammar Form (Particle で place of action)
    ExamQuestion(
      id: 'u2_quiz_6',
      section: ExamSectionId.grammarReading,
      type: ExamQuestionType.grammarForm,
      stemJp: 'コンビニ（　　）コーヒー を かいました。',
      options: ['で', 'へ', 'を', 'の'],
      correctAnswerIndex: 0,
      explanationId: 'Lokasi tindakan membeli (かいました) menggunakan partikel で.',
      explanationEn: 'The location of the buying action (かいました) uses particle で.',
      topicTag: 'unit2_particles',
      needsReview: true,
    ),
    // 7. Grammar Form (Particle と companion)
    ExamQuestion(
      id: 'u2_quiz_7',
      section: ExamSectionId.grammarReading,
      type: ExamQuestionType.grammarForm,
      stemJp: 'ともだち（　　）テニス を します。',
      options: ['と', 'を', 'へ', 'の'],
      correctAnswerIndex: 0,
      explanationId: 'Partikel と setelah orang berarti "bersama": ともだち と.',
      explanationEn: 'Particle と after a person means "with": ともだち と.',
      topicTag: 'unit2_particles',
      needsReview: true,
    ),
    // 8. Sentence Star (Mondai ★)
    ExamQuestion(
      id: 'u2_quiz_8',
      section: ExamSectionId.grammarReading,
      type: ExamQuestionType.sentenceStar,
      stemJp: 'これ は ＿ ＿ ★ ＿ です。',
      starSentence: ExamStarSentence(
        prefixJp: 'これ は ',
        suffixJp: ' です。',
        starSlotIndex: 2,
      ),
      options: ['わたし', 'の', 'あたらしい', 'カメラ'],
      correctAnswerIndex: 2,
      explanationId: 'Susunan tepat: これ は わたし の あたらしい カメラ です (posisi ★ = あたらしい).',
      explanationEn: 'Correct order: これ は わたし の あたらしい カメラ です (★ slot = あたらしい).',
      topicTag: 'unit2_star',
      needsReview: true,
    ),
    // 9. Short Reading
    ExamQuestion(
      id: 'u2_quiz_9',
      section: ExamSectionId.grammarReading,
      type: ExamQuestionType.shortReading,
      passageId: 'u2_q_p_short',
      passageOrder: 1,
      stemJp: 'わたし は レストラン で なに を たべましたか。',
      options: ['カレー', 'パン', 'ケーキ', 'コーヒー'],
      correctAnswerIndex: 0,
      explanationId: 'Di teks tertulis レストラン で カレー を たべました.',
      explanationEn: 'The text states レストラン で カレー を たべました.',
      topicTag: 'unit2_reading',
      needsReview: true,
    ),
    // 10. Info Retrieval
    ExamQuestion(
      id: 'u2_quiz_10',
      section: ExamSectionId.grammarReading,
      type: ExamQuestionType.infoRetrieval,
      passageId: 'u2_q_p_info',
      passageOrder: 1,
      stemJp: 'ジュース は いくら ですか。',
      options: ['250えん', '300えん', '400えん', '550えん'],
      correctAnswerIndex: 0,
      explanationId: 'Pada menu, harga ジュース adalah 250えん.',
      explanationEn: 'On the menu, ジュース costs 250えん.',
      topicTag: 'unit2_info',
      needsReview: true,
    ),
  ],
);
