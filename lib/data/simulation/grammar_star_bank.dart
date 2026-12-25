import 'simulation_models.dart';

/// Part 2 — Sentence Composition with `★` (文の文法2 / Mondai 2) bank for JLPT N5.
///
/// Target bank size: 10 questions (2x exam quota of 5).
/// Each item has a single grammatically unambiguous 4-slot order; the examinee
/// selects the option that belongs in the `★` slot (`starSentence.starSlotIndex`).
const List<ExamQuestion> grammarStarBank = [
  ExamQuestion(
    id: 'n5_st_01',
    section: ExamSectionId.grammarReading,
    type: ExamQuestionType.sentenceStar,
    stemJp: 'わたしは　＿　＿　★　＿　いちばん　すきです。',
    starSentence: ExamStarSentence(
      prefixJp: 'わたしは　',
      suffixJp: '　いちばん　すきです。',
      starSlotIndex: 2,
    ),
    options: ['にほんの', 'りょうり', 'のなかで', 'すしが'],
    correctAnswerIndex: 2,
    explanationId:
        'Urutan yang benar: わたしは [にほんの] [りょうり] [★のなかで] [すしが] いちばん すきです。',
    explanationEn:
        'Correct order: わたしは [にほんの] [りょうり] [★のなかで] [すしが] いちばん すきです。',
    topicTag: 'star_ichiban',
    needsReview: true,
  ),
  ExamQuestion(
    id: 'n5_st_02',
    section: ExamSectionId.grammarReading,
    type: ExamQuestionType.sentenceStar,
    stemJp: 'きのう　デパートで　＿　＿　★　＿　かいました。',
    starSentence: ExamStarSentence(
      prefixJp: 'きのう　デパートで　',
      suffixJp: '　かいました。',
      starSlotIndex: 2,
    ),
    options: ['ははの', 'たんじょうびに', 'あげる', 'はなを'],
    correctAnswerIndex: 2,
    explanationId:
        'Urutan yang benar: きのう デパートで [ははの] [たんじょうびに] [★あげる] [はなを] かいました。',
    explanationEn:
        'Correct order: きのう デパートで [ははの] [たんじょうびに] [★あげる] [はなを] かいました。',
    topicTag: 'star_modifier',
    needsReview: true,
  ),
  ExamQuestion(
    id: 'n5_st_03',
    section: ExamSectionId.grammarReading,
    type: ExamQuestionType.sentenceStar,
    stemJp: 'ひこうきは　＿　★　＿　＿　です。',
    starSentence: ExamStarSentence(
      prefixJp: 'ひこうきは　',
      suffixJp: '　です。',
      starSlotIndex: 1,
    ),
    options: ['でんしゃ', 'より', 'ずっと', 'はやい'],
    correctAnswerIndex: 1,
    explanationId:
        'Urutan yang benar: ひこうきは [でんしゃ] [★より] [ずっと] [はやい] です。',
    explanationEn:
        'Correct order: ひこうきは [でんしゃ] [★より] [ずっと] [はやい] です。',
    topicTag: 'star_comparison',
    needsReview: true,
  ),
  ExamQuestion(
    id: 'n5_st_04',
    section: ExamSectionId.grammarReading,
    type: ExamQuestionType.sentenceStar,
    stemJp: 'この　＿　＿　★　＿　いけません。',
    starSentence: ExamStarSentence(
      prefixJp: 'この　',
      suffixJp: '　いけません。',
      starSlotIndex: 2,
    ),
    options: ['へやで', 'しゃしんを', 'とって', 'は'],
    correctAnswerIndex: 2,
    explanationId:
        'Urutan yang benar: この [へやで] [しゃしんを] [★とって] [は] いけません。',
    explanationEn:
        'Correct order: この [へやで] [しゃしんを] [★とって] [は] いけません。',
    topicTag: 'star_tewa_ikenai',
    needsReview: true,
  ),
  ExamQuestion(
    id: 'n5_st_05',
    section: ExamSectionId.grammarReading,
    type: ExamQuestionType.sentenceStar,
    stemJp: 'ここで　＿　★　＿　＿　いいですか。',
    starSentence: ExamStarSentence(
      prefixJp: 'ここで　',
      suffixJp: '　いいですか。',
      starSlotIndex: 1,
    ),
    options: ['わたしの', 'なまえを', 'かいて', 'も'],
    correctAnswerIndex: 1,
    explanationId:
        'Urutan yang benar: ここで [わたしの] [★なまえを] [かいて] [も] いいですか。',
    explanationEn:
        'Correct order: ここで [わたしの] [★なまえを] [かいて] [も] いいですか。',
    topicTag: 'star_temo_ii',
    needsReview: true,
  ),
  ExamQuestion(
    id: 'n5_st_06',
    section: ExamSectionId.grammarReading,
    type: ExamQuestionType.sentenceStar,
    stemJp: 'わたしは　＿　＿　★　＿　すきです。',
    starSentence: ExamStarSentence(
      prefixJp: 'わたしは　',
      suffixJp: '　すきです。',
      starSlotIndex: 2,
    ),
    options: ['おんがくを', 'きく', 'こと', 'が'],
    correctAnswerIndex: 2,
    explanationId:
        'Urutan yang benar: わたしは [おんがくを] [きく] [★こと] [が] すきです。',
    explanationEn:
        'Correct order: わたしは [おんがくを] [きく] [★こと] [が] すきです。',
    topicTag: 'star_koto_ga_suki',
    needsReview: true,
  ),
  ExamQuestion(
    id: 'n5_st_07',
    section: ExamSectionId.grammarReading,
    type: ExamQuestionType.sentenceStar,
    stemJp: 'にほんへ　＿　★　＿　＿　べんきょうしました。',
    starSentence: ExamStarSentence(
      prefixJp: 'にほんへ　',
      suffixJp: '　べんきょうしました。',
      starSlotIndex: 1,
    ),
    options: ['くる', 'まえに', 'ひらがな', 'を'],
    correctAnswerIndex: 1,
    explanationId:
        'Urutan yang benar: にほんへ [くる] [★まえに] [ひらがな] [を] べんきょうしました。',
    explanationEn:
        'Correct order: にほんへ [くる] [★まえに] [ひらがな] [を] べんきょうしました。',
    topicTag: 'star_mae_ni',
    needsReview: true,
  ),
  ExamQuestion(
    id: 'n5_st_08',
    section: ExamSectionId.grammarReading,
    type: ExamQuestionType.sentenceStar,
    stemJp: 'にちようびは　ほんを　＿　＿　★　＿　します。',
    starSentence: ExamStarSentence(
      prefixJp: 'にちようびは　ほんを　',
      suffixJp: '　します。',
      starSlotIndex: 2,
    ),
    options: ['よんだり', 'へやの', 'そうじを', 'したり'],
    correctAnswerIndex: 2,
    explanationId:
        'Urutan yang benar: にちようびは ほんを [よんだり] [へやの] [★そうじを] [したり] します。',
    explanationEn:
        'Correct order: にちようびは ほんを [よんだり] [へやの] [★そうじを] [したり] します。',
    topicTag: 'star_tari_tari',
    needsReview: true,
  ),
  ExamQuestion(
    id: 'n5_st_09',
    section: ExamSectionId.grammarReading,
    type: ExamQuestionType.sentenceStar,
    stemJp: 'この　みせの　＿　＿　★　＿　おいしいです。',
    starSentence: ExamStarSentence(
      prefixJp: 'この　みせの　',
      suffixJp: '　おいしいです。',
      starSlotIndex: 2,
    ),
    options: ['ケーキは', 'やすく', 'て', 'とても'],
    correctAnswerIndex: 2,
    explanationId:
        'Urutan yang benar: この みせの [ケーキは] [やすく] [★て] [とても] おいしいです。',
    explanationEn:
        'Correct order: この みせの [ケーキは] [やすく] [★て] [とても] おいしいです。',
    topicTag: 'star_adj_kute',
    needsReview: true,
  ),
  ExamQuestion(
    id: 'n5_st_10',
    section: ExamSectionId.grammarReading,
    type: ExamQuestionType.sentenceStar,
    stemJp: 'あそこに　＿　＿　★　＿　せんせいです。',
    starSentence: ExamStarSentence(
      prefixJp: 'あそこに　',
      suffixJp: '　せんせいです。',
      starSlotIndex: 2,
    ),
    options: ['たって', 'いる', 'ひとは', 'わたしの'],
    correctAnswerIndex: 2,
    explanationId:
        'Urutan yang benar: あそこに [たって] [いる] [★ひとは] [わたしの] せんせいです。',
    explanationEn:
        'Correct order: あそこに [たって] [いる] [★ひとは] [わたしの] せんせいです。',
    topicTag: 'star_te_iru_modifier',
    needsReview: true,
  ),
];
