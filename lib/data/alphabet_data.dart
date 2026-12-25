class AlphabetData {
  // ==========================================
  // 📚 1. HIRAGANA
  // ==========================================

  // 46 Karakter Dasar (Gojuon)
  static const List<Map<String, String>> hiraBasic = [
    {'jp': 'あ', 'ro': 'A'}, {'jp': 'い', 'ro': 'I'}, {'jp': 'う', 'ro': 'U'}, {'jp': 'え', 'ro': 'E'}, {'jp': 'お', 'ro': 'O'},
    {'jp': 'か', 'ro': 'KA'}, {'jp': 'き', 'ro': 'KI'}, {'jp': 'く', 'ro': 'KU'}, {'jp': 'け', 'ro': 'KE'}, {'jp': 'こ', 'ro': 'KO'},
    {'jp': 'さ', 'ro': 'SA'}, {'jp': 'し', 'ro': 'SHI'}, {'jp': 'す', 'ro': 'SU'}, {'jp': 'せ', 'ro': 'SE'}, {'jp': 'そ', 'ro': 'SO'},
    {'jp': 'た', 'ro': 'TA'}, {'jp': 'ち', 'ro': 'CHI'}, {'jp': 'つ', 'ro': 'TSU'}, {'jp': 'て', 'ro': 'TE'}, {'jp': 'と', 'ro': 'TO'},
    {'jp': 'な', 'ro': 'NA'}, {'jp': 'に', 'ro': 'NI'}, {'jp': 'ぬ', 'ro': 'NU'}, {'jp': 'ね', 'ro': 'NE'}, {'jp': 'の', 'ro': 'NO'},
    {'jp': 'は', 'ro': 'HA'}, {'jp': 'ひ', 'ro': 'HI'}, {'jp': 'ふ', 'ro': 'FU'}, {'jp': 'へ', 'ro': 'HE'}, {'jp': 'ほ', 'ro': 'HO'},
    {'jp': 'ま', 'ro': 'MA'}, {'jp': 'み', 'ro': 'MI'}, {'jp': 'む', 'ro': 'MU'}, {'jp': 'め', 'ro': 'ME'}, {'jp': 'も', 'ro': 'MO'},
    {'jp': 'や', 'ro': 'YA'}, {'jp': 'ゆ', 'ro': 'YU'}, {'jp': 'よ', 'ro': 'YO'},
    {'jp': 'ら', 'ro': 'RA'}, {'jp': 'り', 'ro': 'RI'}, {'jp': 'る', 'ro': 'RU'}, {'jp': 'れ', 'ro': 'RE'}, {'jp': 'ろ', 'ro': 'RO'},
    {'jp': 'わ', 'ro': 'WA'}, {'jp': 'を', 'ro': 'WO'},
    {'jp': 'ん', 'ro': 'N'},
  ];

  // Dakuon (Tanda Kutip / Voiced)
  static const List<Map<String, String>> hiraDakuon = [
    {'jp': 'が', 'ro': 'GA'}, {'jp': 'ぎ', 'ro': 'GI'}, {'jp': 'ぐ', 'ro': 'GU'}, {'jp': 'げ', 'ro': 'GE'}, {'jp': 'ご', 'ro': 'GO'},
    {'jp': 'ざ', 'ro': 'ZA'}, {'jp': 'じ', 'ro': 'JI'}, {'jp': 'ず', 'ro': 'ZU'}, {'jp': 'ぜ', 'ro': 'ZE'}, {'jp': 'ぞ', 'ro': 'ZO'},
    {'jp': 'だ', 'ro': 'DA'}, {'jp': 'ぢ', 'ro': 'JI'}, {'jp': 'づ', 'ro': 'ZU'}, {'jp': 'で', 'ro': 'DE'}, {'jp': 'ど', 'ro': 'DO'},
    {'jp': 'ば', 'ro': 'BA'}, {'jp': 'び', 'ro': 'BI'}, {'jp': 'ぶ', 'ro': 'BU'}, {'jp': 'べ', 'ro': 'BE'}, {'jp': 'ぼ', 'ro': 'BO'},
  ];

  // Handakuon (Tanda Bulat / Semi-Voiced)
  static const List<Map<String, String>> hiraHandakuon = [
    {'jp': 'ぱ', 'ro': 'PA'}, {'jp': 'ぴ', 'ro': 'PI'}, {'jp': 'ぷ', 'ro': 'PU'}, {'jp': 'ぺ', 'ro': 'PE'}, {'jp': 'ぽ', 'ro': 'PO'},
  ];

  // Yoon (Gabungan ya, yu, yo kecil)
  static const List<Map<String, String>> hiraYoon = [
    {'jp': 'きゃ', 'ro': 'KYA'}, {'jp': 'きゅ', 'ro': 'KYU'}, {'jp': 'きょ', 'ro': 'KYO'},
    {'jp': 'しゃ', 'ro': 'SHA'}, {'jp': 'しゅ', 'ro': 'SHU'}, {'jp': 'しょ', 'ro': 'SHO'},
    {'jp': 'ちゃ', 'ro': 'CHA'}, {'jp': 'ちゅ', 'ro': 'CHU'}, {'jp': 'ちょ', 'ro': 'CHO'},
    {'jp': 'にゃ', 'ro': 'NYA'}, {'jp': 'にゅ', 'ro': 'NYU'}, {'jp': 'にょ', 'ro': 'NYO'},
    {'jp': 'ひゃ', 'ro': 'HYA'}, {'jp': 'ひゅ', 'ro': 'HYU'}, {'jp': 'ひょ', 'ro': 'HYO'},
    {'jp': 'みゃ', 'ro': 'MYA'}, {'jp': 'みゅ', 'ro': 'MYU'}, {'jp': 'みょ', 'ro': 'MYO'},
    {'jp': 'りゃ', 'ro': 'RYA'}, {'jp': 'りゅ', 'ro': 'RYU'}, {'jp': 'りょ', 'ro': 'RYO'},
    {'jp': 'ぎゃ', 'ro': 'GYA'}, {'jp': 'ぎゅ', 'ro': 'GYU'}, {'jp': 'ぎょ', 'ro': 'GYO'},
    {'jp': 'じゃ', 'ro': 'JA'},  {'jp': 'じゅ', 'ro': 'JU'},  {'jp': 'じょ', 'ro': 'JO'},
    {'jp': 'びゃ', 'ro': 'BYA'}, {'jp': 'びゅ', 'ro': 'BYU'}, {'jp': 'びょ', 'ro': 'BYO'},
    {'jp': 'ぴゃ', 'ro': 'PYA'}, {'jp': 'ぴゅ', 'ro': 'PYU'}, {'jp': 'ぴょ', 'ro': 'PYO'},
  ];

  // ==========================================
  // 📚 2. KATAKANA
  // ==========================================

  // 46 Karakter Dasar (Gojuon)
  static const List<Map<String, String>> kataBasic = [
    {'jp': 'ア', 'ro': 'A'}, {'jp': 'イ', 'ro': 'I'}, {'jp': 'ウ', 'ro': 'U'}, {'jp': 'エ', 'ro': 'E'}, {'jp': 'オ', 'ro': 'O'},
    {'jp': 'カ', 'ro': 'KA'}, {'jp': 'キ', 'ro': 'KI'}, {'jp': 'ク', 'ro': 'KU'}, {'jp': 'ケ', 'ro': 'KE'}, {'jp': 'コ', 'ro': 'KO'},
    {'jp': 'サ', 'ro': 'SA'}, {'jp': 'シ', 'ro': 'SHI'}, {'jp': 'ス', 'ro': 'SU'}, {'jp': 'セ', 'ro': 'SE'}, {'jp': 'ソ', 'ro': 'SO'},
    {'jp': 'タ', 'ro': 'TA'}, {'jp': 'チ', 'ro': 'CHI'}, {'jp': 'ツ', 'ro': 'TSU'}, {'jp': 'テ', 'ro': 'TE'}, {'jp': 'ト', 'ro': 'TO'},
    {'jp': 'ナ', 'ro': 'NA'}, {'jp': 'ニ', 'ro': 'NI'}, {'jp': 'ヌ', 'ro': 'NU'}, {'jp': 'ネ', 'ro': 'NE'}, {'jp': 'ノ', 'ro': 'NO'},
    {'jp': 'ハ', 'ro': 'HA'}, {'jp': 'ヒ', 'ro': 'HI'}, {'jp': 'フ', 'ro': 'FU'}, {'jp': 'ヘ', 'ro': 'HE'}, {'jp': 'ホ', 'ro': 'HO'},
    {'jp': 'マ', 'ro': 'MA'}, {'jp': 'ミ', 'ro': 'MI'}, {'jp': 'ム', 'ro': 'MU'}, {'jp': 'メ', 'ro': 'ME'}, {'jp': 'モ', 'ro': 'MO'},
    {'jp': 'ヤ', 'ro': 'YA'}, {'jp': 'ユ', 'ro': 'YU'}, {'jp': 'ヨ', 'ro': 'YO'},
    {'jp': 'ラ', 'ro': 'RA'}, {'jp': 'リ', 'ro': 'RI'}, {'jp': 'ル', 'ro': 'RU'}, {'jp': 'レ', 'ro': 'RE'}, {'jp': 'ロ', 'ro': 'RO'},
    {'jp': 'ワ', 'ro': 'WA'}, {'jp': 'ヲ', 'ro': 'WO'},
    {'jp': 'ン', 'ro': 'N'},
  ];

  // Dakuon (Tanda Kutip / Voiced)
  static const List<Map<String, String>> kataDakuon = [
    {'jp': 'ガ', 'ro': 'GA'}, {'jp': 'ギ', 'ro': 'GI'}, {'jp': 'グ', 'ro': 'GU'}, {'jp': 'ゲ', 'ro': 'GE'}, {'jp': 'ゴ', 'ro': 'GO'},
    {'jp': 'ザ', 'ro': 'ZA'}, {'jp': 'ジ', 'ro': 'JI'}, {'jp': 'ズ', 'ro': 'ZU'}, {'jp': 'ゼ', 'ro': 'ZE'}, {'jp': 'ゾ', 'ro': 'ZO'},
    {'jp': 'ダ', 'ro': 'DA'}, {'jp': 'ヂ', 'ro': 'JI'}, {'jp': 'ヅ', 'ro': 'ZU'}, {'jp': 'デ', 'ro': 'DE'}, {'jp': 'ド', 'ro': 'DO'},
    {'jp': 'バ', 'ro': 'BA'}, {'jp': 'ビ', 'ro': 'BI'}, {'jp': 'ブ', 'ro': 'BU'}, {'jp': 'ベ', 'ro': 'BE'}, {'jp': 'ボ', 'ro': 'BO'},
  ];

  // Handakuon (Tanda Bulat / Semi-Voiced)
  static const List<Map<String, String>> kataHandakuon = [
    {'jp': 'パ', 'ro': 'PA'}, {'jp': 'ピ', 'ro': 'PI'}, {'jp': 'プ', 'ro': 'PU'}, {'jp': 'ペ', 'ro': 'PE'}, {'jp': 'ポ', 'ro': 'PO'},
  ];

  // Yoon (Gabungan ya, yu, yo kecil)
  static const List<Map<String, String>> kataYoon = [
    {'jp': 'キャ', 'ro': 'KYA'}, {'jp': 'キュ', 'ro': 'KYU'}, {'jp': 'キョ', 'ro': 'KYO'},
    {'jp': 'シャ', 'ro': 'SHA'}, {'jp': 'シュ', 'ro': 'SHU'}, {'jp': 'ショ', 'ro': 'SHO'},
    {'jp': 'チャ', 'ro': 'CHA'}, {'jp': 'チュ', 'ro': 'CHU'}, {'jp': 'チョ', 'ro': 'CHO'},
    {'jp': 'ニャ', 'ro': 'NYA'}, {'jp': 'ニュ', 'ro': 'NYU'}, {'jp': 'ニョ', 'ro': 'NYO'},
    {'jp': 'ヒャ', 'ro': 'HYA'}, {'jp': 'ヒュ', 'ro': 'HYU'}, {'jp': 'ヒョ', 'ro': 'HYO'},
    {'jp': 'ミャ', 'ro': 'MYA'}, {'jp': 'ミュ', 'ro': 'MYU'}, {'jp': 'ミョ', 'ro': 'MYO'},
    {'jp': 'リャ', 'ro': 'RYA'}, {'jp': 'リュ', 'ro': 'RYU'}, {'jp': 'リョ', 'ro': 'RYO'},
    {'jp': 'ギャ', 'ro': 'GYA'}, {'jp': 'ギュ', 'ro': 'GYU'}, {'jp': 'ギョ', 'ro': 'GYO'},
    {'jp': 'ジャ', 'ro': 'JA'},  {'jp': 'ジュ', 'ro': 'JU'},  {'jp': 'ジョ', 'ro': 'JO'},
    {'jp': 'ビャ', 'ro': 'BYA'}, {'jp': 'ビュ', 'ro': 'BYU'}, {'jp': 'ビョ', 'ro': 'BYO'},
    {'jp': 'ピャ', 'ro': 'PYA'}, {'jp': 'ピュ', 'ro': 'PYU'}, {'jp': 'ピョ', 'ro': 'PYO'},
  ];

  // ==========================================
  // 📚 3. KANJI (BASIC N5)
  // ==========================================

  // Numbers 1-10
  static const List<Map<String, String>> kanjiNumbers = [
    {'jp': '一', 'furi': 'いち', 'ro': 'ICHI', 'en': 'One', 'id': 'Satu'},
    {'jp': '二', 'furi': 'に', 'ro': 'NI', 'en': 'Two', 'id': 'Dua'},
    {'jp': '三', 'furi': 'さん', 'ro': 'SAN', 'en': 'Three', 'id': 'Tiga'},
    {'jp': '四', 'furi': 'よん', 'ro': 'YON', 'en': 'Four', 'id': 'Empat'},
    {'jp': '五', 'furi': 'ご', 'ro': 'GO', 'en': 'Five', 'id': 'Lima'},
    {'jp': '六', 'furi': 'ろく', 'ro': 'ROKU', 'en': 'Six', 'id': 'Enam'},
    {'jp': '七', 'furi': 'なな', 'ro': 'NANA', 'en': 'Seven', 'id': 'Tujuh'},
    {'jp': '八', 'furi': 'はち', 'ro': 'HACHI', 'en': 'Eight', 'id': 'Delapan'},
    {'jp': '九', 'furi': 'きゅう', 'ro': 'KYUU', 'en': 'Nine', 'id': 'Sembilan'},
    {'jp': '十', 'furi': 'じゅう', 'ro': 'JUU', 'en': 'Ten', 'id': 'Sepuluh'},
  ];

  // Nature & Elements
  static const List<Map<String, String>> kanjiNature = [
    {'jp': '日', 'furi': 'ひ', 'ro': 'HI', 'en': 'Sun/Day', 'id': 'Matahari/Hari'},
    {'jp': '月', 'furi': 'つき', 'ro': 'TSUKI', 'en': 'Moon/Month', 'id': 'Bulan'},
    {'jp': '火', 'furi': 'ひ', 'ro': 'HI', 'en': 'Fire', 'id': 'Api'},
    {'jp': '水', 'furi': 'みず', 'ro': 'MIZU', 'en': 'Water', 'id': 'Air'},
    {'jp': '木', 'furi': 'き', 'ro': 'KI', 'en': 'Tree', 'id': 'Pohon'},
    {'jp': '金', 'furi': 'かね', 'ro': 'KANE', 'en': 'Gold/Money', 'id': 'Emas/Uang'},
    {'jp': '土', 'furi': 'つち', 'ro': 'TSUCHI', 'en': 'Soil/Earth', 'id': 'Tanah'},
    {'jp': '山', 'furi': 'やま', 'ro': 'YAMA', 'en': 'Mountain', 'id': 'Gunung'},
    {'jp': '川', 'furi': 'かわ', 'ro': 'KAWA', 'en': 'River', 'id': 'Sungai'},
    {'jp': '田', 'furi': 'た', 'ro': 'TA', 'en': 'Rice Field', 'id': 'Sawah'},
  ];

  // People & Directions
  static const List<Map<String, String>> kanjiPeople = [
    {'jp': '人', 'furi': 'ひと', 'ro': 'HITO', 'en': 'Person', 'id': 'Orang'},
    {'jp': '子', 'furi': 'こ', 'ro': 'KO', 'en': 'Child', 'id': 'Anak'},
    {'jp': '女', 'furi': 'おんな', 'ro': 'ONNA', 'en': 'Woman', 'id': 'Wanita'},
    {'jp': '男', 'furi': 'おとこ', 'ro': 'OTOKO', 'en': 'Man', 'id': 'Pria'},
    {'jp': '上', 'furi': 'うえ', 'ro': 'UE', 'en': 'Up', 'id': 'Atas'},
    {'jp': '下', 'furi': 'した', 'ro': 'SHITA', 'en': 'Down', 'id': 'Bawah'},
    {'jp': '左', 'furi': 'ひだり', 'ro': 'HIDARI', 'en': 'Left', 'id': 'Kiri'},
    {'jp': '右', 'furi': 'みぎ', 'ro': 'MIGI', 'en': 'Right', 'id': 'Kanan'},
  ];

  // Time & Dates
  static const List<Map<String, String>> kanjiTime = [
    {'jp': '年', 'furi': 'とし', 'ro': 'TOSHI', 'en': 'Year', 'id': 'Tahun'},
    {'jp': '今', 'furi': 'いま', 'ro': 'IMA', 'en': 'Now', 'id': 'Sekarang'},
    {'jp': '時', 'furi': 'とき', 'ro': 'TOKI', 'en': 'Time/Hour', 'id': 'Waktu/Jam'},
    {'jp': '分', 'furi': 'ふん', 'ro': 'FUN', 'en': 'Minute', 'id': 'Menit'},
    {'jp': '午', 'furi': 'ご', 'ro': 'GO', 'en': 'Noon', 'id': 'Siang'},
    {'jp': '前', 'furi': 'まえ', 'ro': 'MAE', 'en': 'Before/Front', 'id': 'Depan/Sebelum'},
    {'jp': '後', 'furi': 'あと', 'ro': 'ATO', 'en': 'After/Back', 'id': 'Belakang/Sesudah'},
    {'jp': '先', 'furi': 'さき', 'ro': 'SAKI', 'en': 'Previous/Ahead', 'id': 'Dulu/Depan'},
    {'jp': '来', 'furi': 'くる', 'ro': 'KURU', 'en': 'To Come', 'id': 'Datang'},
    {'jp': '行', 'furi': 'いく', 'ro': 'IKU', 'en': 'To Go', 'id': 'Pergi'},
  ];

  // Body Parts & Size
  static const List<Map<String, String>> kanjiBody = [
    {'jp': '目', 'furi': 'め', 'ro': 'ME', 'en': 'Eye', 'id': 'Mata'},
    {'jp': '耳', 'furi': 'みみ', 'ro': 'MIMI', 'en': 'Ear', 'id': 'Telinga'},
    {'jp': '口', 'furi': 'くち', 'ro': 'KUCHI', 'en': 'Mouth', 'id': 'Mulut'},
    {'jp': '手', 'furi': 'て', 'ro': 'TE', 'en': 'Hand', 'id': 'Tangan'},
    {'jp': '足', 'furi': 'あし', 'ro': 'ASHI', 'en': 'Leg/Foot', 'id': 'Kaki'},
    {'jp': '大', 'furi': 'おお', 'ro': 'OO', 'en': 'Big', 'id': 'Besar'},
    {'jp': '小', 'furi': 'ちい', 'ro': 'CHII', 'en': 'Small', 'id': 'Kecil'},
    {'jp': '中', 'furi': 'なか', 'ro': 'NAKA', 'en': 'Middle/Inside', 'id': 'Tengah/Dalam'},
    {'jp': '外', 'furi': 'そと', 'ro': 'SOTO', 'en': 'Outside', 'id': 'Luar'},
    {'jp': '高', 'furi': 'たか', 'ro': 'TAKA', 'en': 'High/Expensive', 'id': 'Tinggi/Mahal'},
  ];

  // Verbs & Actions
  static const List<Map<String, String>> kanjiVerbs = [
    {'jp': '見', 'furi': 'み', 'ro': 'MI', 'en': 'To See', 'id': 'Melihat'},
    {'jp': '聞', 'furi': 'き', 'ro': 'KI', 'en': 'To Hear', 'id': 'Mendengar'},
    {'jp': '言', 'furi': 'い', 'ro': 'I', 'en': 'To Say', 'id': 'Berkata'},
    {'jp': '読', 'furi': 'よ', 'ro': 'YO', 'en': 'To Read', 'id': 'Membaca'},
    {'jp': '書', 'furi': 'か', 'ro': 'KA', 'en': 'To Write', 'id': 'Menulis'},
    {'jp': '食', 'furi': 'た', 'ro': 'TA', 'en': 'To Eat', 'id': 'Makan'},
    {'jp': '飲', 'furi': 'の', 'ro': 'NO', 'en': 'To Drink', 'id': 'Minum'},
    {'jp': '買', 'furi': 'か', 'ro': 'KA', 'en': 'To Buy', 'id': 'Membeli'},
    {'jp': '立', 'furi': 'た', 'ro': 'TA', 'en': 'To Stand', 'id': 'Berdiri'},
    {'jp': '休', 'furi': 'やす', 'ro': 'YASU', 'en': 'To Rest', 'id': 'Istirahat'},
  ];

  // Places & Education
  static const List<Map<String, String>> kanjiPlaces = [
    {'jp': '学', 'furi': 'がく', 'ro': 'GAKU', 'en': 'Study/Learning', 'id': 'Belajar'},
    {'jp': '校', 'furi': 'こう', 'ro': 'KOU', 'en': 'School', 'id': 'Sekolah'},
    {'jp': '生', 'furi': 'せい', 'ro': 'SEI', 'en': 'Life/Student', 'id': 'Hidup/Siswa'},
    {'jp': '本', 'furi': 'ほん', 'ro': 'HON', 'en': 'Book/Origin', 'id': 'Buku/Asal'},
    {'jp': '名', 'furi': 'な', 'ro': 'NA', 'en': 'Name', 'id': 'Nama'},
    {'jp': '語', 'furi': 'ご', 'ro': 'GO', 'en': 'Language', 'id': 'Bahasa'},
    {'jp': '国', 'furi': 'くに', 'ro': 'KUNI', 'en': 'Country', 'id': 'Negara'},
    {'jp': '社', 'furi': 'しゃ', 'ro': 'SHA', 'en': 'Company', 'id': 'Perusahaan'},
    {'jp': '店', 'furi': 'みせ', 'ro': 'MISE', 'en': 'Shop', 'id': 'Toko'},
    {'jp': '駅', 'furi': 'えき', 'ro': 'EKI', 'en': 'Station', 'id': 'Stasiun'},
  ];
}
