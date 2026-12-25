import '../../simulation/simulation_models.dart';
import '../lesson_models.dart';

/// Unit 4 Quiz (`u4_test`, `u4_test_stars`).
///
/// 10 mixed JLPT-N5-format questions synthesizing Unit 4 Basic Grammar
/// (particles, verbs, adjectives, polite requests, progressive, sentence ★,
/// short reading, and info retrieval) — untimed, instant feedback,
/// all original, marked `needsReview: true`.
const UnitQuizDefinition unit4QuizDefinition = UnitQuizDefinition(
  unitId: 4,
  quizId: 'u4_test',
  progressKey: 'u4_test_stars',
  title: BilingualText(
    id: 'Kuis Unit 4',
    en: 'Unit 4 Quiz',
  ),
  targetQuestionCount: 10,
  passages: {
    'u4_q_p_short': ExamPassage(
      id: 'u4_q_p_short',
      type: ExamPassageType.shortReading,
      titleJp: 'きのう の いちにち',
      bodyJp:
          'きのう は 天気 が よかった です。わたし は 友だち と バス に 乗って、大きい こうえん へ 行きました。こうえん は とても 静かで、きれいな 花 が たくさん ありました。',
      needsReview: true,
    ),
    'u4_q_p_info': ExamPassage(
      id: 'u4_q_p_info',
      type: ExamPassageType.infoRetrieval,
      titleJp: 'にほんご べんきょうかい',
      bodyJp: 'だれ でも さんか できます。ペン と ノート を もって きて ください。',
      infoTable: ExamInfoTable(
        headingJp: 'べんきょうかい の あんない',
        rows: [
          ExamInfoRow(labelJp: 'ひ', valueJp: '六月 七日（土）'),
          ExamInfoRow(labelJp: 'じかん', valueJp: '10:00 - 12:00'),
          ExamInfoRow(labelJp: 'ばしょ', valueJp: 'としょかん 3かい'),
          ExamInfoRow(labelJp: 'おかね', valueJp: 'むりょう（0円）'),
        ],
      ),
      needsReview: true,
    ),
  },
  questions: [
    // 1. Kanji Reading (Unit 4 verbs/adjectives)
    ExamQuestion(
      id: 'u4_quiz_1',
      section: ExamSectionId.vocab,
      type: ExamQuestionType.kanjiReading,
      stemJp: 'まいあさ しんぶん を 読みます。',
      targetWordJp: '読みます',
      options: ['よみます', 'かきます', 'ききます', 'みます'],
      correctAnswerIndex: 0,
      explanationId: '読みます dibaca よみます (membaca).',
      explanationEn: '読みます is read よみます (read).',
      topicTag: 'unit4_verbs',
      needsReview: true,
    ),
    // 2. Orthography (Adjectives)
    ExamQuestion(
      id: 'u4_quiz_2',
      section: ExamSectionId.vocab,
      type: ExamQuestionType.orthography,
      stemJp: 'この パン は やすい です。',
      targetWordJp: 'やすい',
      options: ['安い', '高い', '古い', '新しい'],
      correctAnswerIndex: 0,
      explanationId: 'やすい (murah) ditulis 安い.',
      explanationEn: 'やすい (inexpensive) is written 安い.',
      topicTag: 'unit4_adjectives',
      needsReview: true,
    ),
    // 3. Grammar Form (Particle で vs に)
    ExamQuestion(
      id: 'u4_quiz_3',
      section: ExamSectionId.grammarReading,
      type: ExamQuestionType.grammarForm,
      stemJp: 'としょかん（　　）にほんご を 勉強します。',
      options: ['で', 'に', 'へ', 'を'],
      correctAnswerIndex: 0,
      explanationId: 'Tempat terjadinya aktivitas (勉強します) menggunakan partikel で.',
      explanationEn: 'The place where an action happens (勉強します) uses particle で.',
      topicTag: 'unit4_particles',
      needsReview: true,
    ),
    // 4. Grammar Form (Particle に with 乗ります)
    ExamQuestion(
      id: 'u4_quiz_4',
      section: ExamSectionId.grammarReading,
      type: ExamQuestionType.grammarForm,
      stemJp: '毎朝 駅 で 電車（　　）乗ります。',
      options: ['に', 'を', 'へ', 'と'],
      correctAnswerIndex: 0,
      explanationId: 'Kata kerja 乗ります (naik kendaraan) berpasangan dengan partikel に.',
      explanationEn: 'The verb 乗ります (board/ride) pairs with particle に.',
      topicTag: 'unit4_particles',
      needsReview: true,
    ),
    // 5. Grammar Form (Polite request 〜てください)
    ExamQuestion(
      id: 'u4_quiz_5',
      section: ExamSectionId.grammarReading,
      type: ExamQuestionType.grammarForm,
      stemJp: 'ここ に なまえ を（　　）ください。',
      options: ['書いて', '書きます', '書いた', '書かない'],
      correctAnswerIndex: 0,
      explanationId: 'Permintaan sopan selalu memakai bentuk て + ください: 書いて ください.',
      explanationEn: 'Polite requests always use て-form + ください: 書いて ください.',
      topicTag: 'unit4_verbs',
      needsReview: true,
    ),
    // 6. Grammar Form (Irregular いい past)
    ExamQuestion(
      id: 'u4_quiz_6',
      section: ExamSectionId.grammarReading,
      type: ExamQuestionType.grammarForm,
      stemJp: 'きのう は 天気 が とても（　　）です。',
      options: ['よかった', 'いかった', 'いいでした', 'よく'],
      correctAnswerIndex: 0,
      explanationId: 'Bentuk lampau いい adalah よかった です.',
      explanationEn: 'The past tense of いい is よかった です.',
      topicTag: 'unit4_adjectives',
      needsReview: true,
    ),
    // 7. Grammar Form (な-adjective modifier きれいな)
    ExamQuestion(
      id: 'u4_quiz_7',
      section: ExamSectionId.grammarReading,
      type: ExamQuestionType.grammarForm,
      stemJp: 'へや に きれい（　　）花 が あります。',
      options: ['な', 'の', 'に', 'で'],
      correctAnswerIndex: 0,
      explanationId: 'きれい adalah kata sifat -な, jadi sebelum kata benda 花 memakai な.',
      explanationEn: 'きれい is a な-adjective, so it takes な before the noun 花.',
      topicTag: 'unit4_adjectives',
      needsReview: true,
    ),
    // 8. Sentence Star (Mondai ★)
    ExamQuestion(
      id: 'u4_quiz_8',
      section: ExamSectionId.grammarReading,
      type: ExamQuestionType.sentenceStar,
      stemJp: 'いま ＿ ＿ ★ ＿ います。',
      starSentence: ExamStarSentence(
        prefixJp: 'いま ',
        suffixJp: ' います。',
        starSlotIndex: 2,
      ),
      options: ['へや で', '本', 'を', '読んで'],
      correctAnswerIndex: 2,
      explanationId: 'Susunan tepat: いま へや で 本 を 読んで います (posisi ★ = を).',
      explanationEn: 'Correct order: いま へや で 本 を 読んで います (★ slot = を).',
      topicTag: 'unit4_star',
      needsReview: true,
    ),
    // 9. Short Reading
    ExamQuestion(
      id: 'u4_quiz_9',
      section: ExamSectionId.grammarReading,
      type: ExamQuestionType.shortReading,
      passageId: 'u4_q_p_short',
      passageOrder: 1,
      stemJp: 'わたし は どうやって こうえん へ 行きましたか。',
      options: ['バス に 乗って', '電車 に 乗って', 'タクシー で', 'あるいて'],
      correctAnswerIndex: 0,
      explanationId: 'Di teks tertulis 友だち と バス に 乗って、大きい こうえん へ 行きました.',
      explanationEn: 'The text states 友だち と バス に 乗って、大きい こうえん へ 行きました.',
      topicTag: 'unit4_reading',
      needsReview: true,
    ),
    // 10. Info Retrieval
    ExamQuestion(
      id: 'u4_quiz_10',
      section: ExamSectionId.grammarReading,
      type: ExamQuestionType.infoRetrieval,
      passageId: 'u4_q_p_info',
      passageOrder: 1,
      stemJp: 'べんきょうかい は いくら ですか。',
      options: ['0円（むりょう）', '100円', '300円', '500円'],
      correctAnswerIndex: 0,
      explanationId: 'Pada baris おかね tertulis むりょう（0円） atau gratis.',
      explanationEn: 'On the おかね row, it says むりょう (0円 / free).',
      topicTag: 'unit4_info',
      needsReview: true,
    ),
  ],
);
