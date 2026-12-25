import 'simulation_models.dart';

/// All passages and structured notices used in JLPT N5 Part 2 (Grammar & Reading).
///
/// Breakdown:
/// - 2 `textGrammar` passages (5 blanks each = 10 questions)
/// - 20 `shortReading` passages (1 question each = 20 questions)
/// - 4 `mediumReading` passages (2 questions each = 8 questions)
/// - 2 `infoRetrieval` structured notices (2 questions each = 4 questions)
const List<ExamPassage> simulationPassagesBank = [
  // =========================================================================
  // TEXT GRAMMAR PASSAGES (2 passages x 5 blanks)
  // =========================================================================
  ExamPassage(
    id: 'p_tg_01',
    type: ExamPassageType.textGrammar,
    titleJp: 'わたしの　にちようび',
    bodyJp:
        'わたしは　にちようびの　あさ、いつも　８じに　おきます。'
        '[ 1 ]　あさごはんを　たべて、じてんしゃ　[ 2 ]　こうえんへ　いきます。'
        'こうえんは　しずかですから、ベンチで　ほんを　よむのが　すきです。'
        'ひるごろ、ちかくの　パンやで　パンを　[ 3 ]。'
        'この　みせの　パンは　やすくて　[ 4 ]　おいしいです。'
        'らいしゅうは　ともだちと　いっしょに　こうえんへ　[ 5 ]。',
    needsReview: true,
  ),
  ExamPassage(
    id: 'p_tg_02',
    type: ExamPassageType.textGrammar,
    titleJp: 'あたらしい　まち',
    bodyJp:
        'わたしは　せんげつ　この　まちに　きました。'
        'えき　[ 1 ]　いえまで　あるいて　５ふんです。'
        'ちかくに　スーパーや　としょかんも　あります。'
        '[ 2 ]、とても　べんりです。'
        'わたしの　へやは　あまり　ひろくないですが、[ 3 ]　きれいです。'
        'いま　まいにち　あたらしい　まちを　さんぽ　[ 4 ]。'
        'らいしゅうは　かぞくに　この　まちの　しゃしんを　[ 5 ]。',
    needsReview: true,
  ),

  // =========================================================================
  // SHORT READING PASSAGES (20 validated existing passages x 1 question)
  // =========================================================================
  ExamPassage(
    id: 'p_sr_01',
    type: ExamPassageType.shortReading,
    bodyJp: 'わたしは　まいあさ　６じに　おきます。それから　コーヒーを　のみます。',
    needsReview: false,
  ),
  ExamPassage(
    id: 'p_sr_02',
    type: ExamPassageType.shortReading,
    bodyJp: 'きのう、デパートへ　いきました。くつを　かいました。シャツも　かいました。',
    needsReview: false,
  ),
  ExamPassage(
    id: 'p_sr_03',
    type: ExamPassageType.shortReading,
    bodyJp: 'わたしの　かぞくは　４にんです。ちちと　ははと　あねが　います。',
    needsReview: false,
  ),
  ExamPassage(
    id: 'p_sr_04',
    type: ExamPassageType.shortReading,
    bodyJp: '今日は　雨ですから、どこへも　行きません。家で　本を　読みます。',
    needsReview: false,
  ),
  ExamPassage(
    id: 'p_sr_05',
    type: ExamPassageType.shortReading,
    bodyJp: '月曜日は　日本語の　テストが　あります。火曜日は　休みです。',
    needsReview: false,
  ),
  ExamPassage(
    id: 'p_sr_06',
    type: ExamPassageType.shortReading,
    bodyJp: 'わたしの　しゅみは　しゃしんを　とることです。日曜日、山へ　行きます。',
    needsReview: false,
  ),
  ExamPassage(
    id: 'p_sr_07',
    type: ExamPassageType.shortReading,
    bodyJp: 'あそこに　白い　犬が　います。名前は　「ポチ」です。とても　かわいいです。',
    needsReview: false,
  ),
  ExamPassage(
    id: 'p_sr_08',
    type: ExamPassageType.shortReading,
    bodyJp: 'この　りょうりは　すこし　からいです。でも、とても　おいしいです。',
    needsReview: false,
  ),
  ExamPassage(
    id: 'p_sr_09',
    type: ExamPassageType.shortReading,
    bodyJp: '去年、日本へ　行きました。京都の　お寺は　とても　きれいでした。',
    needsReview: false,
  ),
  ExamPassage(
    id: 'p_sr_10',
    type: ExamPassageType.shortReading,
    bodyJp: 'わたしの　へやは　あまり　大きくないです。でも、新しいです。',
    needsReview: false,
  ),
  ExamPassage(
    id: 'p_sr_11',
    type: ExamPassageType.shortReading,
    bodyJp: '明日の　パーティーは　６時からです。田中さんも　来ます。',
    needsReview: false,
  ),
  ExamPassage(
    id: 'p_sr_12',
    type: ExamPassageType.shortReading,
    bodyJp: '図書館では　しずかに　してください。飲み物を　飲まないで　ください。',
    needsReview: false,
  ),
  ExamPassage(
    id: 'p_sr_13',
    type: ExamPassageType.shortReading,
    bodyJp: '昨日は　寒かったですから、おふろに　入りました。',
    needsReview: false,
  ),
  ExamPassage(
    id: 'p_sr_14',
    type: ExamPassageType.shortReading,
    bodyJp: '日本には　四季が　あります。私は　春が　いちばん　好きです。',
    needsReview: false,
  ),
  ExamPassage(
    id: 'p_sr_15',
    type: ExamPassageType.shortReading,
    bodyJp: '学校まで　バスで　行きます。３０分くらい　かかります。',
    needsReview: false,
  ),
  ExamPassage(
    id: 'p_sr_16',
    type: ExamPassageType.shortReading,
    bodyJp: '今日は　母の　誕生日です。花を　あげます。',
    needsReview: false,
  ),
  ExamPassage(
    id: 'p_sr_17',
    type: ExamPassageType.shortReading,
    bodyJp: '会社は　９時から　５時までです。土曜日は　休みです。',
    needsReview: false,
  ),
  ExamPassage(
    id: 'p_sr_18',
    type: ExamPassageType.shortReading,
    bodyJp: 'この　赤い　セーターは　５０００円です。青いのは　３０００円です。',
    needsReview: false,
  ),
  ExamPassage(
    id: 'p_sr_19',
    type: ExamPassageType.shortReading,
    bodyJp: '来週　友達と　海へ　行きます。とても　楽しみです。',
    needsReview: false,
  ),
  ExamPassage(
    id: 'p_sr_20',
    type: ExamPassageType.shortReading,
    bodyJp: 'エレベーターの　横に　階段が　あります。トイレは　２階です。',
    needsReview: false,
  ),

  // =========================================================================
  // MEDIUM READING PASSAGES (4 newly authored original N5 passages x 2 questions)
  // =========================================================================
  ExamPassage(
    id: 'p_mr_01',
    type: ExamPassageType.mediumReading,
    titleJp: 'どようびの　さんぽ',
    bodyJp:
        'せんしゅうの　どようび、あねと　みどりこうえんへ　いきました。'
        'てんきが　よかったですから、ふたりで　１じかんぐらい　あるきました。'
        'ひるごはんは　こうえんの　みせで　かうつもりでしたが、その　みせは　やすみでした。'
        'ですから、えきの　ちかくの　ちいさい　カフェで　サンドイッチと　おちゃを　かいました。'
        'とても　おいしかったです。そのあと、３じに　いえへ　かえりました。',
    needsReview: true,
  ),
  ExamPassage(
    id: 'p_mr_02',
    type: ExamPassageType.mediumReading,
    titleJp: 'けんさんの　べんきょう',
    bodyJp:
        'けんさんは　まいにち　にほんごを　べんきょうしています。'
        'げつようびから　きんようびまでは　しごとが　ありますから、あさ　かいしゃへ　いくまえに　いえで　３０ぷん　べんきょうします。'
        'どようびは　としょかんへ　いって、やさしい　にほんごの　ほんを　よみます。'
        'まいしゅう　あたらしい　ことばを　１０こ　おぼえます。'
        'らいねん　きょうとへ　いって、にほんの　ひとと　はなしたいです。',
    needsReview: true,
  ),
  ExamPassage(
    id: 'p_mr_03',
    type: ExamPassageType.mediumReading,
    titleJp: 'アンナさんの　たんじょうび',
    bodyJp:
        'きのうは　ともだちの　アンナさんの　たんじょうびでした。'
        'がっこうが　おわってから、まきさんと　たろうさんは　スーパーへ　いきました。'
        'りんごと　たまごと　ぎゅうにゅうを　かって、まきさんの　いえで　ケーキを　つくりました。'
        'たろうさんは　すきな　おんがくの　CDを　もってきました。'
        'アンナさんは　６じに　きて、「ケーキが　とても　おいしいです」と　いいました。',
    needsReview: true,
  ),
  ExamPassage(
    id: 'p_mr_04',
    type: ExamPassageType.mediumReading,
    titleJp: 'じてんしゃで　がっこうへ',
    bodyJp:
        'ゆきさんは　せんげつまで　まいあさ　バスで　がっこうへ　いっていました。'
        'でも、あさは　みちに　くるまが　おおいですから、４０ぷんぐらい　かかりました。'
        'こんげつ、ゆきさんは　あおい　じてんしゃを　かいました。'
        'いまは　じてんしゃで　２０ぷんで　がっこうへ　いきます。'
        'あめの　ひだけは　いまも　バスに　のります。',
    needsReview: true,
  ),

  // =========================================================================
  // INFORMATION RETRIEVAL NOTICES (2 structured text tables x 2 questions)
  // =========================================================================
  ExamPassage(
    id: 'p_ir_01',
    type: ExamPassageType.infoRetrieval,
    titleJp: 'さくらとしょかん　ごあんない',
    bodyJp: 'つぎの　あんないを　みて、しつもんに　こたえて　ください。',
    infoTable: ExamInfoTable(
      headingJp: 'さくらとしょかん　じかんと　ルール',
      columnHeadersJp: ['ひ・ないよう', 'じかん・せつめい'],
      rows: [
        ExamInfoRow(labelJp: '火ようび〜金ようび', valueJp: '9:00 〜 19:00'),
        ExamInfoRow(labelJp: '土ようび・日ようび', valueJp: '10:00 〜 17:00'),
        ExamInfoRow(labelJp: 'やすみ', valueJp: '月ようび'),
        ExamInfoRow(
          labelJp: 'ほんを　かりる',
          valueJp: 'ひとり　5さつまで（2しゅうかん）',
        ),
      ],
      footerNoteJp: '※ のみものは　1かいの　カフェだけで　のめます。',
    ),
    needsReview: true,
  ),
  ExamPassage(
    id: 'p_ir_02',
    type: ExamPassageType.infoRetrieval,
    titleJp: 'にほんごきょうしつ　クラスあんない',
    bodyJp: 'つぎの　クラスあんないを　みて、しつもんに　こたえて　ください。',
    infoTable: ExamInfoTable(
      headingJp: 'みらいセンター　にほんごクラス',
      subtitleJp: '1かいの　おかねと　じかん',
      columnHeadersJp: ['クラス', 'ようび・じかん', 'おかね'],
      rows: [
        ExamInfoRow(
          labelJp: 'Aクラス（ひらがな）',
          valueJp: '火ようび　10:00〜11:30',
          noteJp: '500えん',
        ),
        ExamInfoRow(
          labelJp: 'Bクラス（かいわ）',
          valueJp: '木ようび　18:30〜20:00',
          noteJp: '800えん',
        ),
        ExamInfoRow(
          labelJp: 'Cクラス（かんじ）',
          valueJp: '土ようび　14:00〜15:30',
          noteJp: '600えん',
        ),
        ExamInfoRow(
          labelJp: 'Dクラス（よみもの）',
          valueJp: '日ようび　10:00〜11:30',
          noteJp: '600えん',
        ),
      ],
      footerNoteJp: '※ はじめての　ひとは　クラスが　はじまる　15ふんまえに　きて　ください。',
    ),
    needsReview: true,
  ),
];
