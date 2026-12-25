import '../game_manager.dart';
import '../random_reminder_scheduler.dart';

/// Centralized localization strings for MIRAIku quizzes and UI.
///
/// Decouples translated strings from widgets in accordance with GEMINI.md.
/// Reacts to [globalLanguage] ('id' or 'en').
class AppLocalizations {
  AppLocalizations._();

  static bool get isId => globalLanguage.value == 'id';

  static String tr(String en, String id, [String? langCode]) {
    final code = langCode ?? globalLanguage.value;
    return code == 'id' ? id : en;
  }

  // ==========================================
  // 📝 QUIZ & EXERCISE LOCALIZED STRINGS
  // ==========================================

  /// Standardized prompt for word meaning questions ("arti kata").
  static String wordMeaningQuestion([String? langCode]) => tr(
        'What does this word mean?',
        'Apa arti dari kata ini?',
        langCode,
      );

  /// Standardized prompt for word meaning questions with a hint.
  static String wordMeaningWithHintQuestion(
    String hintEn,
    String hintId, [
    String? langCode,
  ]) =>
      tr(
        'What does this word mean? (Hint: $hintEn)',
        'Apa arti dari kata ini? (Petunjuk: $hintId)',
        langCode,
      );

  /// Standardized prompt for character reading / romaji questions.
  static String characterReadingQuestion([String? langCode]) => tr(
        'What is the reading of this character?',
        'Bagaimana cara baca karakter ini?',
        langCode,
      );

  /// Standardized prompt for choosing the matching character.
  static String chooseCorrectCharacterQuestion([String? langCode]) => tr(
        'Choose the correct character:',
        'Pilih karakter yang tepat:',
        langCode,
      );

  /// Standardized prompt for expression meaning questions.
  static String expressionMeaningQuestion([String? langCode]) => tr(
        'What does this expression mean?',
        'Apa arti dari ungkapan ini?',
        langCode,
      );

  /// Standardized prompt for number meaning questions.
  static String numberMeaningQuestion([String? langCode]) => tr(
        'What does this number mean?',
        'Apa arti dari angka ini?',
        langCode,
      );

  /// Standardized prompt for verb meaning questions.
  static String verbMeaningQuestion([String? langCode]) => tr(
        'What does this verb mean?',
        'Apa arti dari kata kerja ini?',
        langCode,
      );

  /// Standardized prompt for adjective meaning questions.
  static String adjectiveMeaningQuestion([String? langCode]) => tr(
        'What does this adjective mean?',
        'Apa arti dari kata sifat ini?',
        langCode,
      );

  /// Standardized prompt for single Kanji meaning questions.
  static String kanjiMeaningQuestion([String? langCode]) => tr(
        'What does this Kanji character mean?',
        'Apa arti dari karakter Kanji ini?',
        langCode,
      );

  /// Standardized prompt for compound Kanji (Jukugo) meaning questions.
  static String compoundMeaningQuestion([String? langCode]) => tr(
        'What does this compound word mean?',
        'Apa arti dari kata gabungan (Jukugo) ini?',
        langCode,
      );

  /// Standardized prompt for particle function questions.
  static String particleFunctionQuestion([String? langCode]) => tr(
        'What is the function of this particle in a sentence?',
        'Apa fungsi dari partikel ini dalam kalimat?',
        langCode,
      );

  /// Standardized prompt for particle meaning questions.
  static String particleMeaningQuestion([String? langCode]) => tr(
        'What does this particle mean?',
        'Apa arti dari partikel ini?',
        langCode,
      );

  /// Placeholder for the single-choice answer slot in word meaning quizzes.
  static String answerSlotPlaceholder([String? langCode]) => tr(
        'Tap an option below to answer',
        'Ketuk pilihan di bawah untuk mengisi',
        langCode,
      );

  static String checkAnswer([String? langCode]) => tr(
        'CHECK ANSWER',
        'CEK JAWABAN',
        langCode,
      );

  static String continueLabel([String? langCode]) => tr(
        'CONTINUE',
        'LANJUTKAN',
        langCode,
      );

  static String finishLabel([String? langCode]) => tr(
        'FINISH',
        'SELESAI',
        langCode,
      );

  static String excellentLabel([String? langCode]) => tr(
        'Excellent!',
        'Luar Biasa!',
        langCode,
      );

  static String correctAnswerLabel([String? langCode]) => tr(
        'Correct Answer:',
        'Jawaban yang Benar:',
        langCode,
      );

  // ==========================================
  // 🛡️ EXERCISE DIALOG & ACCESSIBILITY STRINGS
  // ==========================================

  static String outOfHearts([String? langCode]) => tr(
        'Out of Hearts!',
        'Nyawa Habis!',
        langCode,
      );

  static String timesUp([String? langCode]) => tr(
        "Time's Up!",
        'Waktu Habis!',
        langCode,
      );

  static String holdOn([String? langCode]) => tr(
        'Hold on!',
        'Tunggu Dulu!',
        langCode,
      );

  static String exitConfirmMessage([String? langCode]) => tr(
        'Are you sure you want to exit? Your progress in this session will be lost!',
        'Yakin ingin keluar? Progres dan jawaban benarmu di sesi ini akan hangus loh!',
        langCode,
      );

  static String cancelLabel([String? langCode]) => tr(
        'CANCEL',
        'BATAL',
        langCode,
      );

  static String exitLabel([String? langCode]) => tr(
        'EXIT',
        'KELUAR',
        langCode,
      );

  static String failureIsNormal([String? langCode]) => tr(
        'Failure is normal!',
        'Gagal Itu Wajar!',
        langCode,
      );

  static String timesUpMessage([String? langCode]) => tr(
        'Your exam time has run out! Restore your hearts and try to finish faster.',
        'Waktu ujianmu telah habis! Ayo pulihkan nyawamu lalu coba selesaikan lebih cepat.',
        langCode,
      );

  static String outOfHeartsMessage([String? langCode]) => tr(
        "Don't give up! Every mistake is a step towards success. Come on, restore your lives and try again!",
        'Jangan menyerah! Setiap kesalahan adalah langkah menuju kesuksesan. Yuk, pulihkan nyawa dan coba lagi!',
        langCode,
      );

  static String needsXpForHeart([String? langCode]) => tr(
        'Needs 150 XP for 1 Heart',
        'Butuh 150 XP untuk 1 Nyawa',
        langCode,
      );

  static String buyHeartLabel([String? langCode]) => tr(
        'BUY HEART (150 XP)',
        'BELI NYAWA (150 XP)',
        langCode,
      );

  static String notEnoughXp([String? langCode]) => tr(
        'Not enough XP!',
        'XP tidak cukup!',
        langCode,
      );

  static String backToMenuLabel([String? langCode]) => tr(
        'BACK TO MENU',
        'KEMBALI KE MENU',
        langCode,
      );

  static String unitTestPassed([String? langCode]) => tr(
        '🏆 Unit Test Passed!',
        '🏆 Unit Test Lulus!',
        langCode,
      );

  static String exerciseFinished([String? langCode]) => tr(
        '🎉 Exercise Finished!',
        '🎉 Latihan Selesai!',
        langCode,
      );

  static String scoreLabel([String? langCode]) => tr(
        'Score',
        'Skor',
        langCode,
      );

  static String exitExerciseSemantics([String? langCode]) => tr(
        'Exit exercise',
        'Keluar latihan',
        langCode,
      );

  static String quizProgressSemantics([String? langCode]) => tr(
        'Quiz progress',
        'Progres kuis',
        langCode,
      );

  static String playAudioSemantics([String? langCode]) => tr(
        'Play pronunciation audio',
        'Putar audio pelafalan',
        langCode,
      );

  // ==========================================
  // 🎓 JLPT N5 SIMULATION SCREEN STRINGS
  // ==========================================

  static String simOfficialStandardBadge([String? langCode]) => tr(
        'JLPT N5 WRITTEN FORMAT',
        'FORMAT TERTULIS JLPT N5',
        langCode,
      );

  static String simHistoryLabel([String? langCode]) => tr(
        'History',
        'Riwayat',
        langCode,
      );

  static String simHistorySemantics([String? langCode]) => tr(
        'Exam history',
        'Riwayat ujian',
        langCode,
      );

  static String simTitle([String? langCode]) => tr(
        'JLPT N5 Mock Exam',
        'Simulasi Ujian JLPT N5',
        langCode,
      );

  static String simHeroDescription([String? langCode]) => tr(
        '60 questions • 60 mins • No Listening.',
        '60 soal • 60 menit • Tanpa Listening.',
        langCode,
      );

  static String simNoListeningNote([String? langCode]) => tr(
        'No Listening section',
        'Tanpa Listening',
        langCode,
      );

  static String simSummaryPillTime([String? langCode]) => tr(
        '60 Mins',
        '60 Menit',
        langCode,
      );

  static String simSummaryPillTarget([String? langCode]) => tr(
        'Target 54/120',
        'Target 54/120',
        langCode,
      );

  static String simSummaryPillParts([String? langCode]) => tr(
        '2 Parts',
        '2 Bagian',
        langCode,
      );

  static String simResumeBannerTitle([String? langCode]) => tr(
        'Unfinished Exam',
        'Ujian Belum Selesai',
        langCode,
      );

  static String simResumeBannerSubtitle([String? langCode]) => tr(
        'Continue your saved session without spending XP again.',
        'Lanjutkan sesi tersimpan tanpa memotong XP lagi.',
        langCode,
      );

  static String simResumeCta([String? langCode]) => tr(
        'RESUME EXAM',
        'LANJUTKAN UJIAN',
        langCode,
      );

  static String simBankNotReadyError([String? langCode]) => tr(
        'Exam question bank is still under review. Your XP was not deducted.',
        'Bank soal ujian masih dalam peninjauan. XP kamu tidak dipotong.',
        langCode,
      );

  static String simBestScoreTitle([String? langCode]) => tr(
        'Your Best Score',
        'Skor Terbaikmu',
        langCode,
      );

  static String simPassTargetBadge([String? langCode]) => tr(
        'Pass Target: 54',
        'Target Lulus: 54',
        langCode,
      );

  static String simPassedBadge([String? langCode]) => tr(
        'PASSED N5',
        'LULUS N5',
        langCode,
      );

  static String simBestScoreSemantics([String? langCode]) => tr(
        'Best simulation score progress',
        'Progres skor terbaik simulasi',
        langCode,
      );

  static String simExamRoomUnlockedTitle([String? langCode]) => tr(
        'Exam Room Unlocked',
        'Ruang Ujian Terbuka',
        langCode,
      );

  static String simUnlockSimulationTitle([String? langCode]) => tr(
        'Unlock JLPT N5 Simulation',
        'Buka Simulasi JLPT N5',
        langCode,
      );

  static String simUnlockRequirementInfo([String? langCode]) => tr(
        'Collect 1,500 XP from daily lessons to unlock.',
        'Kumpulkan 1.500 XP dari latihan harian untuk membuka.',
        langCode,
      );

  static String simXpReadinessLabel([String? langCode]) => tr(
        'XP Readiness',
        'Kesiapan XP',
        langCode,
      );

  static String simUnlockProgressSemantics([String? langCode]) => tr(
        'XP unlock progress',
        'Progres XP pembuka',
        langCode,
      );

  static String simStartButton([String? langCode]) => tr(
        'START SIMULATION',
        'MULAI SIMULASI',
        langCode,
      );

  static String simUnlockButton([String? langCode]) => tr(
        'UNLOCK SIMULATION',
        'BUKA SIMULASI',
        langCode,
      );

  static String simMinXpWarning([String? langCode]) => tr(
        'You need at least 100 XP to start a simulation session.',
        'Kamu membutuhkan minimal 100 XP untuk memulai sesi simulasi.',
        langCode,
      );

  static String simNotEnoughXpToUnlock([String? langCode]) => tr(
        'Not enough XP to unlock the simulation.',
        'XP tidak cukup untuk membuka simulasi.',
        langCode,
      );

  static String simNotEnoughXpToStart([String? langCode]) => tr(
        'Not enough XP to start the exam.',
        'XP tidak cukup untuk memulai ujian.',
        langCode,
      );

  static String simUnlockedSuccessMessage([String? langCode]) => tr(
        'Simulation unlocked! Now you can start the exam for 100 XP.',
        'Simulasi terbuka! Sekarang kamu bisa memulai ujian seharga 100 XP.',
        langCode,
      );

  static String simErrorMessage(Object error, [String? langCode]) => tr(
        'Error: $error',
        'Kesalahan: $error',
        langCode,
      );

  static String simBriefingBadge([String? langCode]) => tr(
        'EXAM BRIEFING',
        'BRIEFING UJIAN',
        langCode,
      );

  static String simReadyToStartTitle([String? langCode]) => tr(
        'Ready to Start?',
        'Siap untuk Mulai?',
        langCode,
      );

  static String simReadyToStartSubtitle([String? langCode]) => tr(
        'Written exam only • No Listening.',
        'Ujian tertulis saja • Tanpa Listening.',
        langCode,
      );

  static String simRuleDurationTitle([String? langCode]) => tr(
        '60 Mins (20 + 40)',
        '60 Menit (20 + 40)',
        langCode,
      );

  static String simRuleDurationSubtitle([String? langCode]) => tr(
        'Two timed parts. Unused Part 1 time does not carry over.',
        'Dua bagian terpisah. Sisa waktu Bagian 1 tidak dipindahkan.',
        langCode,
      );

  static String simRulePassScoreTitle([String? langCode]) => tr(
        'Pass Target: 54 / 120',
        'Target Lulus: 54 / 120',
        langCode,
      );

  static String simRulePassScoreSubtitle([String? langCode]) => tr(
        'Vocabulary 50 + Grammar & Reading 70.',
        'Kosakata 50 + Tata Bahasa & Membaca 70.',
        langCode,
      );

  static String simRuleTicketTitle([String? langCode]) => tr(
        'Entry Ticket: 100 XP',
        'Tiket Masuk: 100 XP',
        langCode,
      );

  static String simRuleTicketSubtitle([String? langCode]) => tr(
        'Deducted once when the exam starts.',
        'Dipotong sekali saat ujian dimulai.',
        langCode,
      );

  static String simStartExamAction([String? langCode]) => tr(
        'START',
        'MULAI',
        langCode,
      );

  static String simModulesSectionTitle([String? langCode]) => tr(
        'Exam Structure',
        'Struktur Ujian',
        langCode,
      );

  static String simSection1Tag([String? langCode]) => tr(
        'PART 1 • 文字・語彙',
        'BAGIAN 1 • 文字・語彙',
        langCode,
      );

  static String simSection2Tag([String? langCode]) => tr(
        'PART 2 • 文法・読解',
        'BAGIAN 2 • 文法・読解',
        langCode,
      );

  static String simModule1Title([String? langCode]) => tr(
        'Vocabulary',
        'Kosakata',
        langCode,
      );

  static String simModule1Points([String? langCode]) => tr(
        '25 Questions • 50 Pts',
        '25 Soal • 50 Poin',
        langCode,
      );

  static String simModuleDuration20([String? langCode]) => tr(
        '20 Mins',
        '20 Menit',
        langCode,
      );

  static String simModuleDuration40([String? langCode]) => tr(
        '40 Mins',
        '40 Menit',
        langCode,
      );

  static String simModule1Description([String? langCode]) => tr(
        'Kanji reading (8), orthography (6), context vocabulary (7), and paraphrases (4).',
        'Bacaan kanji (8), penulisan (6), kosakata konteks (7), dan padanan makna (4).',
        langCode,
      );

  static String simModule1CompactSummary([String? langCode]) => tr(
        '25 Qs • 50 pts — Kanji, vocab, synonyms',
        '25 soal • 50 poin — Kanji, kosakata, padanan',
        langCode,
      );

  static String simModule2Title([String? langCode]) => tr(
        'Grammar & Reading',
        'Tata Bahasa & Membaca',
        langCode,
      );

  static String simModule2Points([String? langCode]) => tr(
        '35 Questions • 70 Pts',
        '35 Soal • 70 Poin',
        langCode,
      );

  static String simModule2Description([String? langCode]) => tr(
        'Grammar form (15), ★ ordering (5), text grammar (5), short/medium passages (8), info lookup (2).',
        'Tata bahasa (15), susun ★ (5), tata bahasa teks (5), bacaan pendek/menengah (8), cari info (2).',
        langCode,
      );

  static String simModule2CompactSummary([String? langCode]) => tr(
        '35 Qs • 70 pts — Grammar & passages',
        '35 soal • 70 poin — Pola kalimat & bacaan',
        langCode,
      );

  static String simGradingSystemTitle([String? langCode]) => tr(
        'Scoring',
        'Penilaian',
        langCode,
      );

  static String simMaxScoreLabel([String? langCode]) => tr(
        'MAX SCORE',
        'SKOR MAKS',
        langCode,
      );

  static String simPassingGradeLabel([String? langCode]) => tr(
        'PASS TARGET',
        'TARGET LULUS',
        langCode,
      );

  static String simPassCriteriaNote([String? langCode]) => tr(
        '2 pts per correct answer, no penalty. Pass ≥ 54/120.',
        '2 poin per jawaban benar, tanpa minus. Lulus ≥ 54/120.',
        langCode,
      );

  static String simStrictRulesTitle([String? langCode]) => tr(
        'Timer & Auto-Save',
        'Waktu & Simpan',
        langCode,
      );

  static String simStrictRulesDescription([String? langCode]) => tr(
        'Timed per part. Progress auto-saves if interrupted.',
        'Timer per bagian. Progres tersimpan otomatis.',
        langCode,
      );

  static String simFormatRuleTitle([String? langCode]) => tr(
        'Exam Format',
        'Format Ujian',
        langCode,
      );

  static String simFormatRuleBody([String? langCode]) => tr(
        'Written exam only, no Listening section.',
        'Ujian tertulis saja, tanpa Listening.',
        langCode,
      );

  static String simCompactFormatBadge([String? langCode]) => tr(
        'JLPT N5',
        'JLPT N5',
        langCode,
      );

  static String simMetricQuestionsLabel([String? langCode]) => tr(
        'Questions',
        'Soal',
        langCode,
      );

  static String simMetricDurationLabel([String? langCode]) => tr(
        'Duration',
        'Durasi',
        langCode,
      );

  static String simMetricPassLabel([String? langCode]) => tr(
        'Pass Target',
        'Target Lulus',
        langCode,
      );

  static String simGuidelinesCardTitle([String? langCode]) => tr(
        'Rules & Pass Criteria',
        'Ketentuan & Syarat Lulus',
        langCode,
      );

  static String simBriefingBalanceNote(int remainingXp, [String? langCode]) =>
      tr(
        'Remaining XP after starting: $remainingXp XP',
        'Sisa XP kamu setelah mulai: $remainingXp XP',
        langCode,
      );

  // ==========================================
  // 📊 SIMULATION HISTORY SCREEN STRINGS
  // ==========================================

  static String simHistoryAppBarTitle([String? langCode]) => tr(
        'EXAM HISTORY',
        'RIWAYAT UJIAN',
        langCode,
      );

  static String simHistoryBackSemantics([String? langCode]) => tr(
        'Back to simulation',
        'Kembali ke simulasi',
        langCode,
      );

  static String simHistorySummaryHeader([String? langCode]) => tr(
        'PERFORMANCE SUMMARY',
        'RINGKASAN PERFORMA',
        langCode,
      );

  static String simHistoryBestScoreLabel([String? langCode]) => tr(
        'BEST SCORE',
        'SKOR TERBAIK',
        langCode,
      );

  static String simHistoryTargetMarkerLabel([String? langCode]) => tr(
        'Target 54',
        'Target 54',
        langCode,
      );

  static String simHistoryTargetMarkerLabelFor(int target, [String? langCode]) =>
      tr(
        'Target $target',
        'Target $target',
        langCode,
      );

  static String simHistoryGapToPass(int points, [String? langCode]) => tr(
        'Need $points more pts',
        'Butuh $points poin lagi',
        langCode,
      );

  static String simHistoryTargetReached([String? langCode]) => tr(
        'Target 54 Reached',
        'Target 54 Tercapai',
        langCode,
      );

  static String simHistoryTargetReachedFor(int target, [String? langCode]) =>
      tr(
        'Target $target Reached',
        'Target $target Tercapai',
        langCode,
      );

  static String simHistoryStatDone([String? langCode]) => tr(
        'Done',
        'Selesai',
        langCode,
      );

  static String simHistoryLevelMastery([String? langCode]) => tr(
        'Mastery',
        'Sangat Mahir',
        langCode,
      );

  static String simHistoryLevelReady([String? langCode]) => tr(
        'Exam Ready',
        'Siap Ujian',
        langCode,
      );

  static String simHistoryLevelPassed([String? langCode]) => tr(
        'Pass Standard',
        'Lulus Standar',
        langCode,
      );

  static String simHistoryLevelAlmost([String? langCode]) => tr(
        'Almost There',
        'Hampir Lulus',
        langCode,
      );

  static String simHistoryLevelPractice([String? langCode]) => tr(
        'Needs Practice',
        'Perlu Latihan',
        langCode,
      );

  static String simHistoryMotivationPassed([String? langCode]) => tr(
        'Great job, you passed! Keep sharpening your skills.',
        'Hebat, kamu sudah lulus! Terus pertahankan performamu.',
        langCode,
      );

  static String simHistoryMotivationAlmost(
    int gap, [
    String? langCode,
    int target = 54,
  ]) =>
      tr(
        'Almost there! Just $gap pts away from target $target.',
        'Selangkah lagi! Butuh $gap poin lagi menuju target $target.',
        langCode,
      );

  static String simHistoryMotivationPractice(
    int gap, [
    String? langCode,
    int target = 54,
  ]) =>
      tr(
        'Keep going! Your target is $target pts ($gap pts to go).',
        'Tetap semangat! Targetmu $target poin (butuh $gap poin lagi).',
        langCode,
      );

  static String simHistoryStartSimulationCta([String? langCode]) => tr(
        'START SIMULATION',
        'MULAI SIMULASI',
        langCode,
      );

  static String simHistoryEmptyTitle([String? langCode]) => tr(
        'No Exam History Yet',
        'Belum Ada Riwayat Ujian',
        langCode,
      );

  static String simHistoryEmptySubtitle([String? langCode]) => tr(
        'Take a JLPT N5 mock exam to track your score progress here.',
        'Mulai simulasi JLPT N5 untuk memantau perkembangan skormu di sini.',
        langCode,
      );

  static String simHistoryGroupToday([String? langCode]) => tr(
        'Today',
        'Hari Ini',
        langCode,
      );

  static String simHistoryGroupYesterday([String? langCode]) => tr(
        'Yesterday',
        'Kemarin',
        langCode,
      );

  static String simHistoryGroupThisWeek([String? langCode]) => tr(
        'This Week',
        'Minggu Ini',
        langCode,
      );

  static String simHistoryGroupEarlier([String? langCode]) => tr(
        'Earlier',
        'Sebelumnya',
        langCode,
      );

  static String simHistoryStatusPassed([String? langCode]) => tr(
        'PASSED',
        'LULUS',
        langCode,
      );

  static String simHistoryStatusNotPassed([String? langCode]) => tr(
        'NOT PASSED',
        'BELUM LULUS',
        langCode,
      );

  static String simHistoryBestSessionBadge([String? langCode]) => tr(
        'Best',
        'Terbaik',
        langCode,
      );

  static String simHistoryLegacyBadge([String? langCode]) => tr(
        'Legacy format',
        'Format lama',
        langCode,
      );

  static String simHistoryPart1BarLabel(
    int points,
    int maxPoints, [
    String? langCode,
  ]) =>
      tr(
        'Vocab $points/$maxPoints',
        'Kosakata $points/$maxPoints',
        langCode,
      );

  static String simHistoryPart2BarLabel(
    int points,
    int maxPoints, [
    String? langCode,
  ]) =>
      tr(
        'Gram/Read $points/$maxPoints',
        'Tata Bhs $points/$maxPoints',
        langCode,
      );

  static String simHistoryLangBarLabel(int points, [String? langCode]) => tr(
        'Lang $points/60',
        'Bhs $points/60',
        langCode,
      );

  static String simHistoryReadBarLabel(int points, [String? langCode]) => tr(
        'Read $points/120',
        'Baca $points/120',
        langCode,
      );

  static String simHistoryTileSemantics(
    int score,
    String status,
    String dateText, [
    String? langCode,
    int maxScore = 120,
  ]) =>
      tr(
        'Exam result: $score out of $maxScore, $status, on $dateText. Tap for details.',
        'Hasil ujian: $score dari $maxScore, $status, pada $dateText. Ketuk untuk detail.',
        langCode,
      );

  // ==========================================
  // 🏅 SIMULATION RESULT / EXAM REPORT STRINGS
  // ==========================================

  static String simResultAppBarTitle([String? langCode]) => tr(
        'EXAM REPORT',
        'RAPOR HASIL UJIAN',
        langCode,
      );

  static String simResultAppBarSubtitle([String? langCode]) => tr(
        'JLPT N5 SIMULATION',
        'SIMULASI JLPT N5',
        langCode,
      );

  static String simResultDisclaimer([String? langCode]) => tr(
        'Simulated score estimate, not an official JLPT score.',
        'Skor simulasi, bukan skor resmi JLPT.',
        langCode,
      );

  static String simResultCloseSemantics([String? langCode]) => tr(
        'Close exam report',
        'Tutup rapor ujian',
        langCode,
      );

  static String simResultStatusPassedBadge([String? langCode]) => tr(
        'Passed • 合格',
        'Lulus • 合格',
        langCode,
      );

  static String simResultStatusNotPassedBadge([String? langCode]) => tr(
        'Not Passed • 不合格',
        'Belum Lulus • 不合格',
        langCode,
      );

  static String simResultGradeBadge(String grade, [String? langCode]) => tr(
        'Grade $grade',
        'Predikat $grade',
        langCode,
      );

  static String simResultGapToPass(int points, [String? langCode]) => tr(
        '$points points to pass',
        'Butuh $points poin lagi untuk lulus',
        langCode,
      );

  static String simResultPassedAboveTarget(int surplus, [String? langCode]) =>
      tr(
        'Passed target by +$surplus pts',
        'Melampaui batas lulus (+$surplus poin)',
        langCode,
      );

  static String simResultPassMarkPill(
    int passTarget,
    int maxScore, [
    String? langCode,
  ]) =>
      tr(
        'Pass mark: $passTarget/$maxScore',
        'Batas lulus: $passTarget/$maxScore',
        langCode,
      );

  static String simResultMotivationTitlePassed([String? langCode]) => tr(
        'Omedetou Gozaimasu!',
        'Omedetou Gozaimasu!',
        langCode,
      );

  static String simResultMotivationTitleNotPassed([String? langCode]) => tr(
        'Ganbatte Kudasai!',
        'Ganbatte Kudasai!',
        langCode,
      );

  static String simResultMotivationBodyPassed([String? langCode]) => tr(
        'Great milestone! Review your answers to master every JLPT N5 topic.',
        'Pencapaian hebat! Tinjau jawabanmu untuk menguasai seluruh materi N5.',
        langCode,
      );

  static String simResultMotivationBodyNotPassed([String? langCode]) => tr(
        'You are getting closer! Review your mistakes and try again.',
        'Semakin dekat ke target! Tinjau pembahasan soal dan coba lagi.',
        langCode,
      );

  static String simResultRingSemantics(
    int score,
    int maxScore,
    String targetStatus, [
    String? langCode,
  ]) =>
      tr(
        'Score $score out of $maxScore, $targetStatus',
        'Skor $score dari $maxScore, $targetStatus',
        langCode,
      );

  static String simResultBreakdownTitle([String? langCode]) => tr(
        'Sectional Score Breakdown',
        'Rincian Skor Per Bagian',
        langCode,
      );

  static String simResultTagStrongest([String? langCode]) => tr(
        'Strongest',
        'Terkuat',
        langCode,
      );

  static String simResultTagNeedsPractice([String? langCode]) => tr(
        'Needs practice',
        'Perlu latihan',
        langCode,
      );

  static String simResultTagBalanced([String? langCode]) => tr(
        'On track',
        'Stabil',
        langCode,
      );

  static String simResultCorrectCount(
    int correct,
    int total, [
    String? langCode,
  ]) =>
      tr(
        '$correct/$total correct',
        '$correct/$total benar',
        langCode,
      );

  static String simResultAccuracyLabel([String? langCode]) => tr(
        'Accuracy',
        'Akurasi',
        langCode,
      );

  static String simResultDurationLabel([String? langCode]) => tr(
        'Time',
        'Durasi',
        langCode,
      );

  static String simResultDurationSubtitle([
    String? langCode,
    int limitMinutes = 60,
  ]) =>
      tr(
        'Of ${limitMinutes}m limit',
        'Dari batas ${limitMinutes}m',
        langCode,
      );

  static String simResultReviewAnswersCta([String? langCode]) => tr(
        'REVIEW ANSWERS',
        'TINJAU JAWABAN',
        langCode,
      );

  // ===========================================================================
  // SIMULATION EXAM & REVIEW SCREENS
  // ===========================================================================

  static String simExamSectionLanguage([String? langCode]) => tr(
        'VOCABULARY',
        'KOSAKATA',
        langCode,
      );

  static String simExamSectionReading([String? langCode]) => tr(
        'GRAMMAR & READING',
        'TATA BAHASA & MEMBACA',
        langCode,
      );

  static String simExamPart1Header([String? langCode]) => tr(
        'Part 1 • Vocabulary',
        'Bagian 1 • Kosakata',
        langCode,
      );

  static String simExamPart2Header([String? langCode]) => tr(
        'Part 2 • Grammar & Reading',
        'Bagian 2 • Tata Bahasa & Membaca',
        langCode,
      );

  static String simQuestionTypeShortLabel(String storageKey, [String? langCode]) {
    switch (storageKey) {
      case 'kanji_reading':
        return tr('Kanji Reading', 'Bacaan Kanji', langCode);
      case 'orthography':
        return tr('Orthography', 'Penulisan', langCode);
      case 'context_vocab':
        return tr('Context Vocab', 'Kosakata Konteks', langCode);
      case 'paraphrase':
        return tr('Paraphrase', 'Padanan Makna', langCode);
      case 'grammar_form':
        return tr('Grammar Form', 'Tata Bahasa', langCode);
      case 'sentence_star':
        return tr('Sentence ★', 'Susun Kalimat ★', langCode);
      case 'text_grammar':
        return tr('Text Grammar', 'Tata Bahasa Teks', langCode);
      case 'short_reading':
        return tr('Short Reading', 'Bacaan Pendek', langCode);
      case 'medium_reading':
        return tr('Medium Reading', 'Bacaan Menengah', langCode);
      case 'info_retrieval':
        return tr('Info Lookup', 'Cari Informasi', langCode);
      default:
        return tr('Question', 'Soal', langCode);
    }
  }

  static String simPassageCardHeader([String? langCode]) => tr(
        'PASSAGE',
        'WACANA',
        langCode,
      );

  static String simInfoCardHeader([String? langCode]) => tr(
        'NOTICE / SCHEDULE',
        'INFO / JADWAL',
        langCode,
      );

  static String simStarInstructionHint([String? langCode]) => tr(
        'Pick the option that fits the ★ slot.',
        'Pilih opsi yang tepat untuk posisi ★.',
        langCode,
      );

  static String simFlagLabel([String? langCode]) => tr(
        'Flag',
        'Ragu',
        langCode,
      );

  static String simFlagToggleSemantics(bool isFlagged, [String? langCode]) =>
      tr(
        isFlagged ? 'Remove doubtful flag' : 'Flag question as doubtful',
        isFlagged ? 'Hapus tanda ragu-ragu' : 'Tandai ragu-ragu',
        langCode,
      );

  static String simTestAppBarTitle([String? langCode]) => tr(
        'EXAM',
        'SIMULASI UJIAN',
        langCode,
      );

  static String simTestExitSemantics([String? langCode]) => tr(
        'Exit exam',
        'Keluar ujian',
        langCode,
      );

  static String simTestTimerSemantics(
    String formattedTime, [
    String? langCode,
  ]) =>
      tr(
        'Remaining time $formattedTime',
        'Sisa waktu $formattedTime',
        langCode,
      );

  static String simTestProgressSemantics([String? langCode]) => tr(
        'Exam progress',
        'Progres ujian',
        langCode,
      );

  static String simTestChipActiveSemantics(int number, [String? langCode]) =>
      tr(
        'Question $number, current',
        'Soal $number, aktif',
        langCode,
      );

  static String simTestChipAnsweredSemantics(int number, [String? langCode]) =>
      tr(
        'Question $number, answered',
        'Soal $number, sudah dijawab',
        langCode,
      );

  static String simTestChipUnansweredSemantics(
    int number, [
    String? langCode,
  ]) =>
      tr(
        'Question $number, unanswered',
        'Soal $number, belum dijawab',
        langCode,
      );

  static String simTestChipFlaggedSuffix([String? langCode]) => tr(
        ', flagged',
        ', ditandai ragu-ragu',
        langCode,
      );

  static String simTestOptionSemantics(
    String letter,
    String text,
    bool selected, [
    String? langCode,
  ]) =>
      tr(
        'Option $letter: $text${selected ? ', selected' : ''}',
        'Pilihan $letter: $text${selected ? ', terpilih' : ''}',
        langCode,
      );

  static String simTestPreviousCta([String? langCode]) => tr(
        'PREVIOUS',
        'SEBELUMNYA',
        langCode,
      );

  static String simTestNextCta([String? langCode]) => tr(
        'NEXT',
        'LANJUT',
        langCode,
      );

  static String simTestNextPart2Cta([String? langCode]) => tr(
        'PART 2',
        'BAGIAN 2',
        langCode,
      );

  static String simTestFinishCta([String? langCode]) => tr(
        'FINISH',
        'SELESAI',
        langCode,
      );

  static String simTestConfirmPart1Title([String? langCode]) => tr(
        'Move to Part 2?',
        'Lanjut ke Bagian 2?',
        langCode,
      );

  static String simTestConfirmPart1AllAnswered([String? langCode]) => tr(
        'All Part 1 questions are answered. Once you continue, you cannot return to Part 1.',
        'Semua soal Bagian 1 sudah dijawab. Setelah lanjut, kamu tidak bisa kembali ke Bagian 1.',
        langCode,
      );

  static String simTestConfirmPart1Unanswered(int count, [String? langCode]) =>
      tr(
        'There are $count unanswered questions in Part 1. You cannot return after continuing.',
        'Masih ada $count soal belum dijawab di Bagian 1. Kamu tidak bisa kembali setelah lanjut.',
        langCode,
      );

  static String simTransitionTitle([String? langCode]) => tr(
        'Part 1 Complete',
        'Bagian 1 Selesai',
        langCode,
      );

  static String simTransitionTimeoutNotice([String? langCode]) => tr(
        'Part 1 time is up. Your answers were submitted automatically.',
        'Waktu Bagian 1 habis. Jawabanmu sudah tersimpan otomatis.',
        langCode,
      );

  static String simTransitionManualNotice([String? langCode]) => tr(
        'Part 1 answers are locked. Take a breath before starting Part 2.',
        'Jawaban Bagian 1 sudah dikunci. Siap melanjutkan ke Bagian 2?',
        langCode,
      );

  static String simTransitionNextPartMeta([String? langCode]) => tr(
        '35 Questions • 40 Mins',
        '35 Soal • 40 Menit',
        langCode,
      );

  static String simTransitionStartPart2Cta([String? langCode]) => tr(
        'START PART 2',
        'MULAI BAGIAN 2',
        langCode,
      );

  static String simPart2TimeoutNotice([String? langCode]) => tr(
        'Part 2 time is up. Your exam was submitted automatically.',
        'Waktu Bagian 2 habis. Ujianmu dikirim otomatis.',
        langCode,
      );

  static String simTestFinishDialogTitle([String? langCode]) => tr(
        'Finish Exam?',
        'Selesaikan Ujian?',
        langCode,
      );

  static String simTestFinishDialogBodyAllAnswered([String? langCode]) => tr(
        'All questions in Part 2 are answered. Submit your exam and view your report?',
        'Semua soal Bagian 2 sudah terjawab. Kirim ujian dan lihat rapor hasilmu?',
        langCode,
      );

  static String simTestFinishDialogBodyUnanswered(
    int count, [
    String? langCode,
  ]) =>
      tr(
        'There are still $count unanswered questions in Part 2. Submit now?',
        'Masih ada $count soal belum dijawab di Bagian 2. Kirim sekarang?',
        langCode,
      );

  static String simTestExitDialogTitle([String? langCode]) => tr(
        'Pause & Exit?',
        'Keluar Sementara?',
        langCode,
      );

  static String simTestExitDialogBody([String? langCode]) => tr(
        'Your answers are saved on this device, but the exam timer keeps running. You can resume while time remains.',
        'Jawabanmu tersimpan di perangkat, tetapi timer ujian tetap berjalan. Kamu bisa lanjutkan selama waktu masih ada.',
        langCode,
      );

  static String simTestCancelCta([String? langCode]) => tr(
        'CANCEL',
        'BATAL',
        langCode,
      );

  static String simTestExitCta([String? langCode]) => tr(
        'EXIT',
        'KELUAR',
        langCode,
      );

  static String simTestQuestionMapLabel([String? langCode]) => tr(
        'Map',
        'Peta',
        langCode,
      );

  static String simTestQuestionMapTitle([String? langCode]) => tr(
        'Question Map',
        'Peta Soal',
        langCode,
      );

  static String simTestQuestionMapSemantics(
    int answered,
    int total, [
    String? langCode,
  ]) =>
      tr(
        'Open question map, $answered of $total answered',
        'Buka peta soal, $answered dari $total terjawab',
        langCode,
      );

  static String simTestLegendAnswered([String? langCode]) => tr(
        'Answered',
        'Terjawab',
        langCode,
      );

  static String simTestLegendUnanswered([String? langCode]) => tr(
        'Unanswered',
        'Belum',
        langCode,
      );

  static String simTestLegendFlagged([String? langCode]) => tr(
        'Flagged',
        'Ragu',
        langCode,
      );

  static String simTransitionPart1Summary(
    int answered,
    int total, [
    String? langCode,
  ]) =>
      tr(
        'Part 1 answered: $answered / $total',
        'Bagian 1 terjawab: $answered / $total',
        langCode,
      );

  static String simReviewAppBarTitle([String? langCode]) => tr(
        'EXAM REVIEW',
        'PEMBAHASAN UJIAN',
        langCode,
      );

  static String simReviewBackSemantics([String? langCode]) => tr(
        'Back',
        'Kembali',
        langCode,
      );

  static String simReviewSectionAll([String? langCode]) => tr(
        'All Parts',
        'Semua Bagian',
        langCode,
      );

  static String simReviewSectionPart1([String? langCode]) => tr(
        'Part 1 (1–25)',
        'Bagian 1 (1–25)',
        langCode,
      );

  static String simReviewSectionPart2([String? langCode]) => tr(
        'Part 2 (26–60)',
        'Bagian 2 (26–60)',
        langCode,
      );

  static String simReviewFilterAll(int count, [String? langCode]) => tr(
        'All ($count)',
        'Semua ($count)',
        langCode,
      );

  static String simReviewFilterWrong(int count, [String? langCode]) => tr(
        'Wrong ($count)',
        'Salah ($count)',
        langCode,
      );

  static String simReviewFilterCorrect(int count, [String? langCode]) => tr(
        'Correct ($count)',
        'Benar ($count)',
        langCode,
      );

  static String simReviewProgressSemantics([String? langCode]) => tr(
        'Review progress',
        'Progres pembahasan',
        langCode,
      );

  static String simReviewPreviousCta([String? langCode]) => tr(
        'PREVIOUS',
        'SEBELUMNYA',
        langCode,
      );

  static String simReviewNextCta([String? langCode]) => tr(
        'NEXT',
        'SELANJUTNYA',
        langCode,
      );

  static String simReviewDoneCta([String? langCode]) => tr(
        'DONE',
        'SELESAI',
        langCode,
      );

  static String simReviewEmptyFilterTitle([String? langCode]) => tr(
        'No questions in this filter',
        'Tidak ada soal pada filter ini',
        langCode,
      );

  static String simReviewShowAllCta([String? langCode]) => tr(
        'SHOW ALL QUESTIONS',
        'TAMPILKAN SEMUA SOAL',
        langCode,
      );

  static String simReviewStatusCorrect([String? langCode]) => tr(
        'CORRECT',
        'BENAR',
        langCode,
      );

  static String simReviewStatusWrong([String? langCode]) => tr(
        'WRONG',
        'SALAH',
        langCode,
      );

  static String simReviewTagYourAnswer([String? langCode]) => tr(
        'YOUR ANSWER',
        'JAWABANMU',
        langCode,
      );

  static String simReviewTagCorrectAnswer([String? langCode]) => tr(
        'CORRECT ANSWER',
        'KUNCI JAWABAN',
        langCode,
      );

  static String simReviewTagYourChoice([String? langCode]) => tr(
        'YOUR CHOICE',
        'PILIHANMU',
        langCode,
      );

  static String simReviewExplanationHeader([String? langCode]) => tr(
        'STUDY NOTE & EXPLANATION',
        'CATATAN & PEMBAHASAN',
        langCode,
      );

  // --- SETTINGS & ACCOUNT MANAGEMENT ---

  static String settingsTitle([String? langCode]) => tr(
        'Settings',
        'Pengaturan',
        langCode,
      );

  static String settingsSectionAccount([String? langCode]) => tr(
        'ACCOUNT',
        'AKUN',
        langCode,
      );

  static String settingsSectionAbout([String? langCode]) => tr(
        'ABOUT',
        'TENTANG',
        langCode,
      );

  static String settingsEditProfileTitle([String? langCode]) => tr(
        'Edit Profile',
        'Edit Profil',
        langCode,
      );

  static String settingsChangePasswordTitle([String? langCode]) => tr(
        'Change Password',
        'Ubah Kata Sandi',
        langCode,
      );

  static String settingsPrivacyPolicyTitle([String? langCode]) => tr(
        'Privacy Policy',
        'Kebijakan Privasi',
        langCode,
      );

  static String settingsTermsOfServiceTitle([String? langCode]) => tr(
        'Terms of Service',
        'Syarat & Ketentuan',
        langCode,
      );

  static String settingsBackSemantics([String? langCode]) => tr(
        'Back',
        'Kembali',
        langCode,
      );

  static String settingsLoadingVersion([String? langCode]) => tr(
        'Loading...',
        'Memuat...',
        langCode,
      );

  static String settingsSelectLanguageTitle([String? langCode]) => tr(
        'Select Language',
        'Pilih Bahasa',
        langCode,
      );

  static String settingsSectionPreferences([String? langCode]) => tr(
        'PREFERENCES',
        'PREFERENSI',
        langCode,
      );

  static String settingsLanguageTitle([String? langCode]) => tr(
        'Language',
        'Bahasa',
        langCode,
      );

  static String settingsSoundEffectsTitle([String? langCode]) => tr(
        'Sound Effects',
        'Efek Suara',
        langCode,
      );

  static String settingsDarkModeTitle([String? langCode]) => tr(
        'Dark Mode',
        'Mode Gelap',
        langCode,
      );

  static String settingsSectionNotifications([String? langCode]) => tr(
        'NOTIFICATIONS',
        'NOTIFIKASI',
        langCode,
      );

  static String settingsDailyReminderTitle([String? langCode]) => tr(
        'Daily Reminder',
        'Pengingat Harian',
        langCode,
      );

  static String settingsReminderTimeTitle([String? langCode]) => tr(
        'Reminder Time',
        'Waktu Pengingat',
        langCode,
      );

  static String settingsAboutAppTitle([String? langCode]) => tr(
        'About',
        'Tentang',
        langCode,
      );

  static String settingsVersionTitle([String? langCode]) => tr(
        'Version',
        'Versi',
        langCode,
      );

  // --- EDIT PROFILE SCREEN ---

  static String editProfileTitle([String? langCode]) => tr(
        'Edit Profile',
        'Edit Profil',
        langCode,
      );

  static String editProfileChangePhotoCta([String? langCode]) => tr(
        'Change Photo',
        'Ganti Foto',
        langCode,
      );

  static String editProfileRemovePhotoCta([String? langCode]) => tr(
        'Remove',
        'Hapus',
        langCode,
      );

  static String editProfileCropPhotoTitle([String? langCode]) => tr(
        'Crop Photo',
        'Potong Foto',
        langCode,
      );

  static String editProfileAvatarSemantics(String name, [String? langCode]) =>
      tr(
        'Profile avatar for $name',
        'Avatar profil untuk $name',
        langCode,
      );

  static String editProfileDisplayNameLabel([String? langCode]) => tr(
        'Display Name',
        'Nama Tampilan',
        langCode,
      );

  static String editProfileDisplayNameHint([String? langCode]) => tr(
        'Enter your display name',
        'Masukkan nama tampilanmu',
        langCode,
      );

  static String editProfileDisplayNameHelper([String? langCode]) => tr(
        '2–30 characters: letters, numbers, spaces, dot (.), hyphen (-), or underscore (_).',
        '2–30 karakter: huruf, angka, spasi, titik (.), tanda hubung (-), atau garis bawah (_).',
        langCode,
      );

  static String editProfileDisplayNameEmpty([String? langCode]) => tr(
        'Display name cannot be empty.',
        'Nama tampilan tidak boleh kosong.',
        langCode,
      );

  static String editProfileDisplayNameTooShort([String? langCode]) => tr(
        'Display name must be at least 2 characters.',
        'Nama tampilan minimal 2 karakter.',
        langCode,
      );

  static String editProfileDisplayNameTooLong([String? langCode]) => tr(
        'Display name can be at most 30 characters.',
        'Nama tampilan maksimal 30 karakter.',
        langCode,
      );

  static String editProfileDisplayNameInvalidChars([String? langCode]) => tr(
        'Use only letters, numbers, spaces, ".", "-", or "_".',
        'Gunakan hanya huruf, angka, spasi, ".", "-", atau "_".',
        langCode,
      );

  static String editProfileDisplayNameNoAlphanumeric([String? langCode]) => tr(
        'Display name must include at least one letter or number.',
        'Nama tampilan harus mengandung minimal satu huruf atau angka.',
        langCode,
      );

  static String editProfileBioLabel([String? langCode]) => tr(
        'Bio (Optional)',
        'Bio (Opsional)',
        langCode,
      );

  static String editProfileBioHint([String? langCode]) => tr(
        'Share your Japanese learning goal',
        'Tulis target belajarmu di sini',
        langCode,
      );

  static String editProfileBioTooLong([String? langCode]) => tr(
        'Bio can be at most 80 characters.',
        'Bio maksimal 80 karakter.',
        langCode,
      );

  static String editProfileEmailLabel([String? langCode]) => tr(
        'Email Address',
        'Alamat Email',
        langCode,
      );

  static String editProfileEmailReadOnlyNote([String? langCode]) => tr(
        'Email cannot be changed here.',
        'Email tidak dapat diubah di sini.',
        langCode,
      );

  static String editProfileEmailUnavailable([String? langCode]) => tr(
        'Developer session (local only)',
        'Sesi pengembang (lokal saja)',
        langCode,
      );

  static String editProfileSaveCta([String? langCode]) => tr(
        'SAVE CHANGES',
        'SIMPAN PERUBAHAN',
        langCode,
      );

  static String editProfileSavedSuccess([String? langCode]) => tr(
        'Profile updated successfully.',
        'Profil berhasil diperbarui.',
        langCode,
      );

  static String editProfileSavedOffline([String? langCode]) => tr(
        'Saved on this device. Changes will sync when you are back online.',
        'Tersimpan di perangkat. Perubahan akan disinkronkan saat online.',
        langCode,
      );

  static String editProfileSaveError([String? langCode]) => tr(
        'Could not save profile changes. Please try again.',
        'Gagal menyimpan perubahan profil. Silakan coba lagi.',
        langCode,
      );

  static String editProfilePhotoUpdated([String? langCode]) => tr(
        'Profile photo updated.',
        'Foto profil berhasil diperbarui.',
        langCode,
      );

  static String editProfilePhotoRemoved([String? langCode]) => tr(
        'Profile photo removed.',
        'Foto profil berhasil dihapus.',
        langCode,
      );

  static String editProfilePhotoOfflineError([String? langCode]) => tr(
        'Internet connection is required to update your profile photo.',
        'Koneksi internet diperlukan untuk mengganti foto profil.',
        langCode,
      );

  static String editProfilePhotoDevError([String? langCode]) => tr(
        'Profile photo upload is unavailable in Developer Quick Login mode.',
        'Unggah foto profil tidak tersedia di mode Developer Quick Login.',
        langCode,
      );

  static String editProfilePhotoUploadError([String? langCode]) => tr(
        'Could not upload photo right now. Please try again.',
        'Gagal mengunggah foto saat ini. Silakan coba lagi.',
        langCode,
      );

  static String editProfilePhotoTimeoutError([String? langCode]) => tr(
        'Upload timed out. Check your connection and try again.',
        'Waktu unggah habis. Periksa koneksimu lalu coba lagi.',
        langCode,
      );

  static String editProfileDiscardTitle([String? langCode]) => tr(
        'Discard Changes?',
        'Buang Perubahan?',
        langCode,
      );

  static String editProfileDiscardBody([String? langCode]) => tr(
        'You have unsaved changes. Leave without saving?',
        'Kamu memiliki perubahan yang belum disimpan. Keluar tanpa menyimpan?',
        langCode,
      );

  static String editProfileKeepEditingCta([String? langCode]) => tr(
        'KEEP EDITING',
        'LANJUT EDIT',
        langCode,
      );

  static String editProfileDiscardCta([String? langCode]) => tr(
        'DISCARD',
        'BUANG',
        langCode,
      );

  // --- CHANGE PASSWORD SCREEN ---

  static String settingsChangePasswordGoogleNote([String? langCode]) => tr(
        'Managed by your Google account',
        'Dikelola oleh akun Google-mu',
        langCode,
      );

  static String settingsChangePasswordExternalNote([String? langCode]) => tr(
        'Unavailable for external login accounts',
        'Tidak tersedia untuk akun login pihak ketiga',
        langCode,
      );

  static String settingsChangePasswordDevNote([String? langCode]) => tr(
        'Unavailable in Developer Quick Login mode',
        'Tidak tersedia di mode Developer Quick Login',
        langCode,
      );

  static String changePassTitle([String? langCode]) => tr(
        'Change Password',
        'Ubah Kata Sandi',
        langCode,
      );

  static String changePassSecurityNote([String? langCode]) => tr(
        'For your security, verify your current password before setting a new one.',
        'Demi keamanan akunmu, verifikasi kata sandi saat ini sebelum membuat kata sandi baru.',
        langCode,
      );

  static String changePassCurrentLabel([String? langCode]) => tr(
        'Current Password',
        'Kata Sandi Saat Ini',
        langCode,
      );

  static String changePassCurrentHint([String? langCode]) => tr(
        'Enter your current password',
        'Masukkan kata sandi saat ini',
        langCode,
      );

  static String changePassNewLabel([String? langCode]) => tr(
        'New Password',
        'Kata Sandi Baru',
        langCode,
      );

  static String changePassNewHint([String? langCode]) => tr(
        'Create a new password',
        'Buat kata sandi baru',
        langCode,
      );

  static String changePassConfirmLabel([String? langCode]) => tr(
        'Confirm New Password',
        'Konfirmasi Kata Sandi Baru',
        langCode,
      );

  static String changePassConfirmHint([String? langCode]) => tr(
        'Re-enter your new password',
        'Masukkan ulang kata sandi baru',
        langCode,
      );

  static String changePassShowPasswordSemantics([String? langCode]) => tr(
        'Show password',
        'Tampilkan kata sandi',
        langCode,
      );

  static String changePassHidePasswordSemantics([String? langCode]) => tr(
        'Hide password',
        'Sembunyikan kata sandi',
        langCode,
      );

  static String changePassRuleMinLength([String? langCode]) => tr(
        'At least 8 characters',
        'Minimal 8 karakter',
        langCode,
      );

  static String changePassRuleHasLetter([String? langCode]) => tr(
        'Contains at least one letter',
        'Mengandung minimal satu huruf',
        langCode,
      );

  static String changePassRuleHasNumber([String? langCode]) => tr(
        'Contains at least one number',
        'Mengandung minimal satu angka',
        langCode,
      );

  static String changePassRuleNoSpacesOrEmoji([String? langCode]) => tr(
        'No spaces or emoji',
        'Tanpa spasi atau emoji',
        langCode,
      );

  static String changePassRuleDifferent([String? langCode]) => tr(
        'Different from current password',
        'Berbeda dari kata sandi saat ini',
        langCode,
      );

  // --- SHARED PASSWORD & EMAIL VALIDATION MESSAGES ---

  static String passwordErrorEmpty([String? langCode]) => tr(
        'Password is required.',
        'Kata sandi wajib diisi.',
        langCode,
      );

  static String passwordErrorNoSpacesOrEmoji([String? langCode]) => tr(
        'Password cannot contain spaces or emoji.',
        'Kata sandi tidak boleh mengandung spasi atau emoji.',
        langCode,
      );

  static String passwordErrorMinLength([String? langCode]) => tr(
        'Password must be at least 8 characters.',
        'Kata sandi minimal 8 karakter.',
        langCode,
      );

  static String passwordErrorNeedsLetter([String? langCode]) => tr(
        'Password must include at least one letter.',
        'Kata sandi wajib mengandung minimal satu huruf.',
        langCode,
      );

  static String passwordErrorNeedsNumber([String? langCode]) => tr(
        'Password must include at least one number.',
        'Kata sandi wajib mengandung minimal satu angka.',
        langCode,
      );

  static String emailErrorEmpty([String? langCode]) => tr(
        'Email is required.',
        'Email wajib diisi.',
        langCode,
      );

  static String emailErrorNoSpacesOrEmoji([String? langCode]) => tr(
        'Email cannot contain spaces or emoji.',
        'Email tidak boleh mengandung spasi atau emoji.',
        langCode,
      );

  static String emailErrorTooLong([String? langCode]) => tr(
        'Email must be 254 characters or fewer.',
        'Email maksimal 254 karakter.',
        langCode,
      );

  static String emailErrorInvalidFormat([String? langCode]) => tr(
        'Enter a valid email address (e.g. name@domain.com).',
        'Masukkan format email yang valid (contoh: nama@domain.com).',
        langCode,
      );

  static String changePassStrengthLabel([String? langCode]) => tr(
        'Password strength',
        'Kekuatan kata sandi',
        langCode,
      );

  static String changePassStrengthWeak([String? langCode]) => tr(
        'Weak',
        'Lemah',
        langCode,
      );

  static String changePassStrengthMedium([String? langCode]) => tr(
        'Fair',
        'Sedang',
        langCode,
      );

  static String changePassStrengthStrong([String? langCode]) => tr(
        'Strong',
        'Kuat',
        langCode,
      );

  static String changePassConfirmMismatch([String? langCode]) => tr(
        'Passwords do not match.',
        'Konfirmasi kata sandi tidak cocok.',
        langCode,
      );

  static String changePassSaveCta([String? langCode]) => tr(
        'SAVE NEW PASSWORD',
        'SIMPAN KATA SANDI BARU',
        langCode,
      );

  static String changePassSuccessTitle([String? langCode]) => tr(
        'Password Updated',
        'Kata Sandi Diperbarui',
        langCode,
      );

  static String changePassSuccessBody([String? langCode]) => tr(
        'Your password has been updated securely.',
        'Kata sandimu berhasil diperbarui dengan aman.',
        langCode,
      );

  static String changePassSuccessDoneCta([String? langCode]) => tr(
        'BACK TO SETTINGS',
        'KEMBALI KE PENGATURAN',
        langCode,
      );

  static String changePassOfflineError([String? langCode]) => tr(
        'You are offline. Connect to the internet to change your password.',
        'Kamu sedang offline. Hubungkan ke internet untuk mengubah kata sandi.',
        langCode,
      );

  static String changePassWrongCurrentError([String? langCode]) => tr(
        'Current password is incorrect. Please check and try again.',
        'Kata sandi saat ini salah. Periksa kembali lalu coba lagi.',
        langCode,
      );

  static String changePassWeakServerError([String? langCode]) => tr(
        'Your new password does not meet server security rules. Please choose a stronger password.',
        'Kata sandi baru belum memenuhi kebijakan keamanan server. Gunakan kombinasi yang lebih kuat.',
        langCode,
      );

  static String changePassSamePasswordError([String? langCode]) => tr(
        'New password must be different from your current password.',
        'Kata sandi baru harus berbeda dari kata sandi saat ini.',
        langCode,
      );

  static String changePassRateLimitError([String? langCode]) => tr(
        'Too many attempts. Please wait a moment and try again.',
        'Terlalu banyak percobaan. Tunggu sebentar lalu coba lagi.',
        langCode,
      );

  static String changePassNetworkError([String? langCode]) => tr(
        'Connection issue occurred. Check your internet and try again.',
        'Terjadi gangguan koneksi. Periksa internetmu lalu coba lagi.',
        langCode,
      );

  static String changePassGenericError([String? langCode]) => tr(
        'Unable to update your password right now. Please try again later.',
        'Belum dapat memperbarui kata sandi saat ini. Silakan coba lagi nanti.',
        langCode,
      );

  static String changePassSessionExpiredTitle([String? langCode]) => tr(
        'Session Expired',
        'Sesi Berakhir',
        langCode,
      );

  static String changePassSessionExpiredBody([String? langCode]) => tr(
        'Your login session has expired. Please sign in again to continue.',
        'Sesi loginmu telah berakhir. Silakan masuk kembali untuk melanjutkan.',
        langCode,
      );

  static String changePassReloginCta([String? langCode]) => tr(
        'SIGN IN AGAIN',
        'MASUK KEMBALI',
        langCode,
      );

  // --- LEGAL DOCUMENT SCREEN ---

  static String legalVersionBadge(String version, [String? langCode]) => tr(
        'Version $version',
        'Versi $version',
        langCode,
      );

  static String legalOfflineBadge([String? langCode]) => tr(
        'Available offline',
        'Tersedia offline',
        langCode,
      );

  static String legalLastUpdatedLabel(String date, [String? langCode]) => tr(
        'Last updated: $date',
        'Terakhir diperbarui: $date',
        langCode,
      );

  static String legalTocTitle([String? langCode]) => tr(
        'TABLE OF CONTENTS',
        'DAFTAR ISI',
        langCode,
      );

  static String legalBackToTopCta([String? langCode]) => tr(
        'BACK TO TOP',
        'KEMBALI KE ATAS',
        langCode,
      );

  static String legalJumpToSectionSemantics(
    int number,
    String title, [
    String? langCode,
  ]) =>
      tr(
        'Jump to section $number: $title',
        'Lompat ke bagian $number: $title',
        langCode,
      );

  // --- DELETE ACCOUNT ---

  static String settingsDeleteAccountTitle([String? langCode]) => tr(
        'Delete Account',
        'Hapus Akun',
        langCode,
      );

  static String settingsDeleteAccountSubtitle([String? langCode]) => tr(
        'Permanently delete your account and learning data',
        'Hapus permanen akun dan seluruh data belajarmu',
        langCode,
      );

  static String settingsDeleteAccountDevNote([String? langCode]) => tr(
        'Unavailable in Developer Quick Login mode',
        'Tidak tersedia pada mode Developer Quick Login',
        langCode,
      );

  static String settingsDeleteAccountSignedOutNote([String? langCode]) => tr(
        'Sign in to manage account deletion',
        'Masuk terlebih dahulu untuk mengelola penghapusan akun',
        langCode,
      );

  static String deleteAccountTitle([String? langCode]) => tr(
        'Delete Account',
        'Hapus Akun',
        langCode,
      );

  static String deleteAccountWarningTitle([String? langCode]) => tr(
        'This action cannot be undone',
        'Tindakan ini tidak dapat dibatalkan',
        langCode,
      );

  static String deleteAccountWarningBody([String? langCode]) => tr(
        'Deleting your account will permanently erase your MIRAIku account and all synced progress.',
        'Menghapus akun akan menghapus akun MIRAIku serta seluruh progres belajar yang tersinkronisasi secara permanen.',
        langCode,
      );

  static String deleteAccountRemovedItemsHeader([String? langCode]) => tr(
        'DATA THAT WILL BE PERMANENTLY REMOVED',
        'DATA YANG AKAN DIHAPUS PERMANEN',
        langCode,
      );

  static List<String> deleteAccountRemovedItems([String? langCode]) {
    final bool isId = (langCode ?? globalLanguage.value) == 'id';
    return isId
        ? const [
            'Kredensial akun, nama tampilan, bio, foto profil, dan koleksi avatar Mochi.',
            'Seluruh poin XP, nyawa (hearts), streak, Streak Shield, riwayat klaim Omikuji, dan pencapaian.',
            'Progres Unit 1–4, penguasaan Hiragana/Katakana/Kanji, dan riwayat simulasi JLPT N5.',
            'Posisi dan entri akunmu pada Peringkat Global (Leaderboard).',
          ]
        : const [
            'Account credentials, display name, bio, profile photo, and Mochi avatar collection.',
            'All XP points, hearts, streaks, Streak Shields, Daily Omikuji claim history, and achievements.',
            'Unit 1–4 progress, Hiragana/Katakana/Kanji mastery, and JLPT N5 simulation history.',
            'Your entry and ranking on the Global Leaderboard.',
          ];
  }

  static String deleteAccountActiveAccountLabel([String? langCode]) => tr(
        'Account to be deleted',
        'Akun yang akan dihapus',
        langCode,
      );

  static String deleteAccountPasswordLabel([String? langCode]) => tr(
        'Confirm Your Password',
        'Konfirmasi Kata Sandimu',
        langCode,
      );

  static String deleteAccountPasswordHint([String? langCode]) => tr(
        'Enter your current password',
        'Masukkan kata sandi saat ini',
        langCode,
      );

  static String deleteAccountGoogleReauthNote([String? langCode]) => tr(
        'This account is linked with Google. When you tap delete, you will be asked to re-verify your Google account.',
        'Akun ini terhubung dengan Google. Saat menekan tombol hapus, kamu akan diminta memverifikasi ulang akun Google-mu.',
        langCode,
      );

  static String deleteAccountGoogleMismatchError([String? langCode]) => tr(
        'The selected Google account does not match the currently signed-in account.',
        'Akun Google yang dipilih berbeda dengan akun yang sedang aktif.',
        langCode,
      );

  /// Fixed lowercase confirmation keyword (`delete`) across all languages.
  static String deleteAccountKeyword([String? langCode]) => 'delete';

  static String deleteAccountConfirmInputLabel(
    String keyword, [
    String? langCode,
  ]) =>
      tr(
        'Type "$keyword" to confirm',
        'Ketik "$keyword" untuk konfirmasi',
        langCode,
      );

  static String deleteAccountConfirmInputHint(
    String keyword, [
    String? langCode,
  ]) =>
      tr(
        'Type $keyword here',
        'Ketik $keyword di sini',
        langCode,
      );

  static String deleteAccountLowercaseHint([String? langCode]) => tr(
        'Type in lowercase: delete',
        'Ketik dengan huruf kecil: delete',
        langCode,
      );

  static String deleteAccountPrimaryCta([String? langCode]) => tr(
        'DELETE ACCOUNT PERMANENTLY',
        'HAPUS AKUN SECARA PERMANEN',
        langCode,
      );

  static String deleteAccountSuccessSnackbar([String? langCode]) => tr(
        'Your account has been deleted. Thank you for learning with MIRAIku.',
        'Akunmu telah dihapus. Terima kasih sudah belajar bersama MIRAIku.',
        langCode,
      );

  static String deleteAccountOfflineError([String? langCode]) => tr(
        'You are offline. Connect to the internet to delete your account.',
        'Kamu sedang offline. Hubungkan ke internet untuk menghapus akun.',
        langCode,
      );

  static String deleteAccountGenericError([String? langCode]) => tr(
        'Unable to delete your account right now. Please try again later.',
        'Belum dapat menghapus akun saat ini. Silakan coba lagi nanti.',
        langCode,
      );

  // --- COLLECTIBLE AVATARS & AVATAR GALLERY ---

  static String editProfileChangeAvatarCta([String? langCode]) => tr(
        'Change Avatar',
        'Ganti Avatar',
        langCode,
      );

  static String editProfileAvatarSubtitle([String? langCode]) => tr(
        'Tap to choose or unlock a Mochi avatar',
        'Ketuk untuk memilih atau membuka avatar Mochi',
        langCode,
      );

  static String avatarGalleryTitle([String? langCode]) => tr(
        'Avatar Gallery',
        'Galeri Avatar',
        langCode,
      );

  static String avatarGallerySubtitle([String? langCode]) => tr(
        'Collect Mochi avatars with your XP',
        'Koleksi avatar Mochi dengan XP-mu',
        langCode,
      );

  static String avatarGalleryUseInitials([String? langCode]) => tr(
        'Use initials',
        'Gunakan inisial',
        langCode,
      );

  static String avatarGalleryUsingInitials([String? langCode]) => tr(
        'Using initials',
        'Memakai inisial',
        langCode,
      );

  static String avatarGalleryFreeLabel([String? langCode]) => tr(
        'Free',
        'Gratis',
        langCode,
      );

  static String avatarGalleryClaimCta([String? langCode]) => tr(
        'Claim',
        'Klaim',
        langCode,
      );

  static String avatarGalleryUseCta([String? langCode]) => tr(
        'Use',
        'Pakai',
        langCode,
      );

  static String avatarGalleryInUseLabel([String? langCode]) => tr(
        'In Use',
        'Dipakai',
        langCode,
      );

  static String avatarGalleryNeedMoreXp(int diff, [String? langCode]) => tr(
        'Need $diff more XP',
        'Butuh $diff XP lagi',
        langCode,
      );

  static String avatarGalleryLoadingBalance([String? langCode]) => tr(
        'Loading XP...',
        'Memuat XP...',
        langCode,
      );

  static String avatarGalleryMiraiLockedCta([String? langCode]) => tr(
        'Finish Unit 1–4',
        'Tamatkan Unit 1–4',
        langCode,
      );

  static String avatarGalleryMiraiUnlockRequirement([String? langCode]) => tr(
        'Complete all 4 Learning Path units & claim the Mirai Achievement',
        'Tamatkan seluruh 4 Unit Learning Path & klaim Pencapaian Mirai',
        langCode,
      );

  static String avatarErrorMiraiNotCompleted([String? langCode]) => tr(
        'Complete all 4 Learning Path units first to unlock this Mirai avatar.',
        'Selesaikan seluruh 4 Unit Learning Path terlebih dahulu untuk membuka avatar Mirai ini.',
        langCode,
      );

  static String avatarGalleryOfflineBanner([String? langCode]) => tr(
        'You are offline. Connect to the internet to claim or unlock new avatars.',
        'Kamu sedang offline. Hubungkan ke internet untuk klaim atau membuka avatar baru.',
        langCode,
      );

  static String avatarGalleryCloseCta([String? langCode]) => tr(
        'CLOSE',
        'TUTUP',
        langCode,
      );

  static String avatarConfirmTitle([String? langCode]) => tr(
        'Confirmation',
        'Konfirmasi',
        langCode,
      );

  static String avatarConfirmBuyBody(
    String name,
    int price, [
    String? langCode,
  ]) =>
      tr(
        'Buy $name for $price XP?',
        'Beli $name dengan $price XP?',
        langCode,
      );

  static String avatarConfirmRemainingXp(int remaining, [String? langCode]) =>
      tr(
        'Remaining XP after purchase: $remaining XP',
        'Sisa XP setelah pembelian: $remaining XP',
        langCode,
      );

  static String avatarConfirmCancelCta([String? langCode]) => tr(
        'CANCEL',
        'BATAL',
        langCode,
      );

  static String avatarConfirmSureCta([String? langCode]) => tr(
        'SURE',
        'YAKIN',
        langCode,
      );

  static String avatarClaimSuccessSnackbar([String? langCode]) => tr(
        'Avatar claimed successfully!',
        'Avatar berhasil diklaim!',
        langCode,
      );

  static String avatarPurchaseSuccessTitle([String? langCode]) => tr(
        'Avatar Unlocked!',
        'Avatar Terbuka!',
        langCode,
      );

  static String avatarPurchaseSuccessBody(String name, [String? langCode]) =>
      tr(
        '$name has been added to your collection. Would you like to use it now?',
        '$name sudah masuk koleksimu. Ingin langsung memakainya sekarang?',
        langCode,
      );

  static String avatarPurchaseSuccessSnackbar(
    String name, [
    String? langCode,
  ]) =>
      tr(
        '$name unlocked successfully!',
        '$name berhasil dibuka!',
        langCode,
      );

  static String avatarUseNowCta([String? langCode]) => tr(
        'USE NOW',
        'PAKAI SEKARANG',
        langCode,
      );

  static String avatarLaterCta([String? langCode]) => tr(
        'LATER',
        'NANTI',
        langCode,
      );

  static String avatarTierLabel(String tierName, [String? langCode]) {
    switch (tierName.trim().toLowerCase()) {
      case 'common':
        return tr('Common', 'Umum', langCode);
      case 'rare':
        return tr('Rare', 'Langka', langCode);
      case 'epic':
        return tr('Epic', 'Epik', langCode);
      case 'mirai':
        // "Mirai" is the brand name and highest rarity tier; never translated.
        return 'Mirai';
      default:
        return tr('Common', 'Umum', langCode);
    }
  }

  static String avatarErrorInsufficientXp(int diff, [String? langCode]) => tr(
        'Need $diff more XP to unlock this avatar.',
        'Butuh $diff XP lagi untuk membuka avatar ini.',
        langCode,
      );

  static String avatarErrorAlreadyOwned([String? langCode]) => tr(
        'You already own this avatar.',
        'Avatar ini sudah kamu miliki.',
        langCode,
      );

  static String avatarErrorNotOwned([String? langCode]) => tr(
        'Unlock this avatar first before using it.',
        'Buka avatar ini terlebih dahulu sebelum memakainya.',
        langCode,
      );

  static String avatarErrorOffline([String? langCode]) => tr(
        'Internet connection is required to claim or unlock avatars.',
        'Koneksi internet diperlukan untuk klaim atau membuka avatar.',
        langCode,
      );

  static String avatarErrorSessionExpired([String? langCode]) => tr(
        'Your session has expired. Please sign in again.',
        'Sesi loginmu berakhir. Silakan masuk kembali.',
        langCode,
      );

  static String avatarErrorDevSession([String? langCode]) => tr(
        'Sign in with an account to claim or purchase avatars.',
        'Masuk dengan akun untuk mengklaim atau membeli avatar.',
        langCode,
      );

  static String avatarErrorNetwork([String? langCode]) => tr(
        'Connection issue occurred. Check your internet and try again.',
        'Terjadi gangguan koneksi. Periksa internetmu lalu coba lagi.',
        langCode,
      );

  static String avatarErrorServer([String? langCode]) => tr(
        'Something went wrong. Please try again.',
        'Terjadi kesalahan, coba lagi.',
        langCode,
      );

  static String avatarErrorGeneric([String? langCode]) => tr(
        'Something went wrong. Please try again.',
        'Terjadi kesalahan, coba lagi.',
        langCode,
      );

  static String avatarPreviewSemantics(String name, [String? langCode]) => tr(
        'Preview $name avatar',
        'Pratinjau avatar $name',
        langCode,
      );

  static String avatarCardSemantics(
    String name,
    String tier,
    String status, [
    String? langCode,
  ]) =>
      tr(
        '$name, $tier tier, $status',
        '$name, tingkat $tier, $status',
        langCode,
      );

  // ==========================================
  // 🎡 DAILY OMIKUJI WHEEL STRINGS
  // ==========================================

  static String omikujiCardTitle([String? langCode]) => tr(
        'Daily Omikuji',
        'Omikuji Harian',
        langCode,
      );

  static String omikujiSpinTheWheelCta([String? langCode]) => tr(
        'Spin the Wheel',
        'Putar Roda',
        langCode,
      );

  static String omikujiResetsInCountdown(
    String hhMmSs, [
    String? langCode,
  ]) =>
      tr(
        'Resets in $hhMmSs',
        'Reset dalam $hhMmSs',
        langCode,
      );

  static String omikujiResetCountdownSemantics([String? langCode]) => tr(
        'Already claimed today. Resets at midnight UTC.',
        'Sudah diklaim hari ini. Reset pada tengah malam UTC.',
        langCode,
      );

  static String omikujiWheelTitle([String? langCode]) => tr(
        'Omikuji Wheel',
        'Roda Omikuji',
        langCode,
      );

  static String omikujiSpinButton([String? langCode]) => tr(
        'SPIN',
        'PUTAR',
        langCode,
      );

  static String omikujiOddsInfoButton([String? langCode]) => tr(
        'Odds',
        'Info peluang',
        langCode,
      );

  static String omikujiOddsDialogTitle([String? langCode]) => tr(
        'Rewards',
        'Hadiah',
        langCode,
      );

  static String omikujiOddsCloseCta([String? langCode]) => tr(
        'Close',
        'Tutup',
        langCode,
      );

  static String omikujiTierMeaning(String tierCode, [String? langCode]) {
    switch (tierCode.trim().toLowerCase()) {
      case 'daikichi':
        return tr('Great Blessing', 'Keberuntungan Besar', langCode);
      case 'chukichi':
        return tr('Middle Blessing', 'Keberuntungan Menengah', langCode);
      case 'shokichi':
        return tr('Small Blessing', 'Keberuntungan Kecil', langCode);
      case 'suekichi':
      default:
        return tr('Future Blessing', 'Keberuntungan Mendatang', langCode);
    }
  }

  static String omikujiResultTitle([String? langCode]) => tr(
        'Today\'s Fortune',
        'Keberuntungan Hari Ini',
        langCode,
      );

  static String omikujiResultDaikichiBadge([String? langCode]) => tr(
        'GREATEST BLESSING!',
        'KEBERUNTUNGAN TERBAIK!',
        langCode,
      );

  static String omikujiResultClaimCta([String? langCode]) => tr(
        'CLAIM',
        'KLAIM',
        langCode,
      );

  static String omikujiResultDoneCta([String? langCode]) => tr(
        'DONE',
        'SELESAI',
        langCode,
      );

  static String omikujiResultSemantics(
    String kanji,
    int xp, [
    String? langCode,
  ]) =>
      tr(
        'Result: $kanji, $xp XP',
        'Hasil: $kanji, $xp XP',
        langCode,
      );

  static String omikujiWheelSemantics([String? langCode]) => tr(
        'Daily Omikuji 8-slice fortune wheel',
        'Roda keberuntungan Omikuji Harian 8 irisan',
        langCode,
      );

  static String omikujiCloseSemantics([String? langCode]) => tr(
        'Close wheel',
        'Tutup roda',
        langCode,
      );

  static String omikujiErrorOffline([String? langCode]) => tr(
        'Internet connection is required to spin the Daily Omikuji wheel.',
        'Koneksi internet diperlukan untuk memutar Roda Omikuji Harian.',
        langCode,
      );

  static String omikujiErrorSessionExpired([String? langCode]) => tr(
        'Your session has expired. Please sign in again.',
        'Sesi loginmu berakhir. Silakan masuk kembali.',
        langCode,
      );

  static String omikujiErrorNetwork([String? langCode]) => tr(
        'Connection interrupted. Please try again — your daily spin is still available.',
        'Koneksi terganggu. Silakan coba lagi — jatah putaran harianmu tetap aman.',
        langCode,
      );

  static String omikujiErrorServer([String? langCode]) => tr(
        'Something went wrong. Please try again.',
        'Terjadi kesalahan, coba lagi.',
        langCode,
      );

  static String omikujiAlreadyClaimedToday([String? langCode]) => tr(
        'Today\'s Omikuji has already been claimed. Come back tomorrow!',
        'Omikuji hari ini sudah diklaim. Kembali lagi besok!',
        langCode,
      );

  // ==========================================
  // 🎌 AUTH SCREEN (LOGIN, SIGN UP, FORGOT PASSWORD, EMAIL VERIFICATION)
  // ==========================================

  static String authGreetingLoginJp() => 'おかえりなさい';
  static String authGreetingLoginRomaji() => 'Okaerinasai';

  static String authGreetingSignUpJp() => 'はじめまして';
  static String authGreetingSignUpRomaji() => 'Hajimemashite';

  static String authGreetingCombined(String jp, String romaji) =>
      '$jp • $romaji';

  static String authHankoKanji() => '未来';

  static String authToggleLanguageSemantics([String? langCode]) => tr(
        'Switch language (ID / EN)',
        'Ganti bahasa (ID / EN)',
        langCode,
      );

  static String authToggleThemeSemantics([String? langCode]) => tr(
        'Toggle light or dark theme',
        'Ganti tema terang atau gelap',
        langCode,
      );

  static String authTabSignIn([String? langCode]) => tr(
        'Sign In',
        'Masuk',
        langCode,
      );

  static String authTabSignUp([String? langCode]) => tr(
        'Sign Up',
        'Daftar',
        langCode,
      );

  static String authLoginTitle([String? langCode]) => tr(
        'Welcome Back',
        'Selamat Datang Kembali',
        langCode,
      );

  static String authLoginSubtitle([String? langCode]) => tr(
        'Sign in to continue your JLPT N5 journey.',
        'Masuk untuk melanjutkan perjalanan belajar JLPT N5-mu.',
        langCode,
      );

  static String authSignUpTitle([String? langCode]) => tr(
        'Create Your Account',
        'Buat Akunmu',
        langCode,
      );

  static String authSignUpSubtitle([String? langCode]) => tr(
        'Begin your Japanese learning adventure with Mochi.',
        'Mulai petualangan belajar bahasa Jepang bersama Mochi.',
        langCode,
      );

  static String authDisplayNameLabel([String? langCode]) => tr(
        'Display Name',
        'Nama Tampilan',
        langCode,
      );

  static String authDisplayNameHint([String? langCode]) => tr(
        'e.g. Ahmad Dzaki',
        'contoh: Ahmad Dzaki',
        langCode,
      );

  static String authEmailLabel([String? langCode]) => tr(
        'Email',
        'Email',
        langCode,
      );

  static String authEmailHint([String? langCode]) => tr(
        'name@example.com',
        'nama@contoh.com',
        langCode,
      );

  static String authPasswordLabel([String? langCode]) => tr(
        'Password',
        'Kata Sandi',
        langCode,
      );

  static String authLoginPasswordHint([String? langCode]) => tr(
        'Enter your password',
        'Masukkan kata sandimu',
        langCode,
      );

  static String authSignUpPasswordHint([String? langCode]) => tr(
        'Create a password (min. 8 characters)',
        'Buat kata sandi (min. 8 karakter)',
        langCode,
      );

  static String authConfirmPasswordLabel([String? langCode]) => tr(
        'Confirm Password',
        'Konfirmasi Kata Sandi',
        langCode,
      );

  static String authConfirmPasswordHint([String? langCode]) => tr(
        'Re-enter your password',
        'Masukkan ulang kata sandimu',
        langCode,
      );

  static String authConfirmPasswordEmpty([String? langCode]) => tr(
        'Please confirm your password.',
        'Konfirmasi kata sandi wajib diisi.',
        langCode,
      );

  static String authForgotPasswordLink([String? langCode]) => tr(
        'Forgot password?',
        'Lupa kata sandi?',
        langCode,
      );

  static String authSignInCta([String? langCode]) => tr(
        'Sign In',
        'Masuk',
        langCode,
      );

  static String authSignUpCta([String? langCode]) => tr(
        'Create Account',
        'Daftar Akun',
        langCode,
      );

  static String authOrDivider([String? langCode]) => tr(
        'or',
        'atau',
        langCode,
      );

  static String authContinueWithGoogle([String? langCode]) => tr(
        'Continue with Google',
        'Lanjutkan dengan Google',
        langCode,
      );

  static String authDevQuickLogin([String? langCode]) => tr(
        'Developer Quick Login',
        'Login Cepat Developer',
        langCode,
      );

  static String authLegalPrefix([String? langCode]) => tr(
        'I agree to the ',
        'Saya menyetujui ',
        langCode,
      );

  static String authLegalTermsLink([String? langCode]) => tr(
        'Terms & Conditions',
        'Syarat & Ketentuan',
        langCode,
      );

  static String authLegalConnector([String? langCode]) => tr(
        ' and ',
        ' dan ',
        langCode,
      );

  static String authLegalPrivacyLink([String? langCode]) => tr(
        'Privacy Policy',
        'Kebijakan Privasi',
        langCode,
      );

  static String authLegalConsentSemantics([String? langCode]) => tr(
        'Agree to Terms and Conditions and Privacy Policy',
        'Setujui Syarat dan Ketentuan serta Kebijakan Privasi',
        langCode,
      );

  static String authLegalRequiredError([String? langCode]) => tr(
        'Please agree to the Terms & Conditions and Privacy Policy to continue.',
        'Harap setujui Syarat & Ketentuan dan Kebijakan Privasi untuk melanjutkan.',
        langCode,
      );

  // --- AUTH ERRORS & RATE LIMITING ---

  static String authErrorInvalidCredentials([String? langCode]) => tr(
        'Invalid email or password.',
        'Email atau kata sandi salah.',
        langCode,
      );

  static String authErrorOffline([String? langCode]) => tr(
        'You appear to be offline. Please check your internet connection.',
        'Kamu sedang offline. Periksa koneksi internetmu.',
        langCode,
      );

  static String authErrorNetworkTimeout([String? langCode]) => tr(
        'Connection timed out. Please check your internet and try again.',
        'Waktu koneksi habis. Periksa internetmu lalu coba lagi.',
        langCode,
      );

  static String authErrorRateLimited([String? langCode]) => tr(
        'Too many attempts. Please wait a moment before trying again.',
        'Terlalu banyak percobaan. Tunggu sebentar sebelum mencoba lagi.',
        langCode,
      );

  static String authCooldownButtonLabel(int seconds, [String? langCode]) => tr(
        'Try again in ${seconds}s',
        'Coba lagi dalam ${seconds}d',
        langCode,
      );

  static String authCooldownBanner(int seconds, [String? langCode]) => tr(
        'Too many failed attempts. Please wait $seconds seconds before trying again.',
        'Terlalu banyak percobaan gagal. Silakan tunggu $seconds detik sebelum mencoba lagi.',
        langCode,
      );

  static String authErrorEmailNotVerified([String? langCode]) => tr(
        'Your email is not verified yet. Please check your inbox or resend the verification email.',
        'Emailmu belum terverifikasi. Silakan cek kotak masuk atau kirim ulang email verifikasi.',
        langCode,
      );

  static String authErrorGeneric([String? langCode]) => tr(
        'Unable to complete your request right now. Please try again.',
        'Belum dapat memproses permintaanmu saat ini. Silakan coba lagi.',
        langCode,
      );

  static String authErrorGoogleFailed([String? langCode]) => tr(
        'Google Sign-In could not be completed. Please check your connection and try again.',
        'Gagal masuk dengan Google. Periksa koneksi internetmu lalu coba lagi.',
        langCode,
      );

  static String authPopupNotFoundMessage([String? langCode]) => tr(
        'Account not registered. Please sign up.',
        'Akun belum terdaftar. Silakan daftar.',
        langCode,
      );

  static String authPopupNotFoundSignUpCta([String? langCode]) => tr(
        'Sign up',
        'Daftar',
        langCode,
      );

  static String authPopupWrongPasswordMessage([String? langCode]) => tr(
        'Incorrect password.',
        'Sandi salah.',
        langCode,
      );

  static String authPopupTryAgainCta([String? langCode]) => tr(
        'Try again',
        'Coba lagi',
        langCode,
      );

  static String authPopupGoogleOnlyMessage([String? langCode]) => tr(
        'This account uses Google sign-in. Please continue with Google.',
        'Akun ini terdaftar lewat Google. Gunakan Lanjutkan dengan Google.',
        langCode,
      );

  static String authPopupCloseCta([String? langCode]) => tr(
        'Close',
        'Tutup',
        langCode,
      );

  static String authAccountExistsMessage([String? langCode]) => tr(
        'Email already registered. Please sign in.',
        'Email sudah terdaftar. Silakan masuk.',
        langCode,
      );

  static String authAccountExistsCancelCta([String? langCode]) => tr(
        'Cancel',
        'Batal',
        langCode,
      );

  static String authAccountExistsSignInCta([String? langCode]) => tr(
        'Sign in',
        'Masuk',
        langCode,
      );

  // --- EMAIL VERIFICATION ("CHECK YOUR EMAIL") CARD ---

  static String authVerifyEmailTitle([String? langCode]) => tr(
        'Check Your Email',
        'Cek Emailmu',
        langCode,
      );

  static String authVerifyEmailBody(String maskedEmail, [String? langCode]) =>
      tr(
        'We sent a verification link to $maskedEmail. Open the link to activate your account, then sign in.',
        'Kami telah mengirim tautan verifikasi ke $maskedEmail. Buka tautan tersebut untuk mengaktifkan akunmu, lalu masuk.',
        langCode,
      );

  static String authVerifyEmailResendCta([String? langCode]) => tr(
        'Resend Verification Email',
        'Kirim Ulang Email Verifikasi',
        langCode,
      );

  static String authVerifyEmailResendCooldown(
    int seconds, [
    String? langCode,
  ]) =>
      tr(
        'Resend available in ${seconds}s',
        'Kirim ulang dalam ${seconds}d',
        langCode,
      );

  static String authVerifyEmailResentSnackbar([String? langCode]) => tr(
        'Verification email sent again. Please check your inbox or spam folder.',
        'Email verifikasi telah dikirim ulang. Periksa kotak masuk atau folder spam.',
        langCode,
      );

  static String authVerifyEmailBackToSignInCta([String? langCode]) => tr(
        'Back to Sign In',
        'Kembali ke Masuk',
        langCode,
      );

  // --- FORGOT PASSWORD SHEET ---

  static String authForgotSheetTitle([String? langCode]) => tr(
        'Reset Password',
        'Atur Ulang Kata Sandi',
        langCode,
      );

  static String authForgotSheetSubtitle([String? langCode]) => tr(
        'Enter your account email and we will send you a password reset link.',
        'Masukkan email akunmu dan kami akan mengirimkan tautan atur ulang kata sandi.',
        langCode,
      );

  static String authForgotSendLinkCta([String? langCode]) => tr(
        'Send Reset Link',
        'Kirim Tautan Reset',
        langCode,
      );

  static String authForgotSentTitle([String? langCode]) => tr(
        'Check Your Inbox',
        'Periksa Kotak Masukmu',
        langCode,
      );

  static String authForgotSentNeutralBody([String? langCode]) => tr(
        'If that email is registered, a password reset link has been sent. Please check your inbox and spam folder.',
        'Jika email terdaftar, tautan reset telah dikirim. Silakan periksa kotak masuk atau folder spam emailmu.',
        langCode,
      );

  static String authForgotResendCta([String? langCode]) => tr(
        'Resend Reset Link',
        'Kirim Ulang Tautan',
        langCode,
      );

  static String authForgotDoneCta([String? langCode]) => tr(
        'Back to Sign In',
        'Kembali ke Masuk',
        langCode,
      );

  static String authDefaultNewLearnerName([String? langCode]) => tr(
        'New Learner',
        'Pelajar Baru',
        langCode,
      );

  static String authDefaultNewLearnerBio([String? langCode]) => tr(
        'こんにちは !!!',
        'こんにちは !!!',
        langCode,
      );

  // ==========================================
  // 🔔 RANDOM STUDY REMINDERS (ID & EN)
  // ==========================================

  static String settingsRandomRemindersTitle([String? langCode]) => tr(
        'Random Reminders',
        'Pengingat Acak',
        langCode,
      );

  static String settingsRandomRemindersSubtitle([String? langCode]) => tr(
        'At most 1 notification a day.',
        'Maksimal 1 notifikasi per hari.',
        langCode,
      );

  static String settingsRandomRemindersSemantics(
    bool isOn, [
    String? langCode,
  ]) =>
      tr(
        'Random Reminders, at most 1 notification a day, ${isOn ? 'on' : 'off'}',
        'Pengingat Acak, maksimal 1 notifikasi per hari, ${isOn ? 'aktif' : 'nonaktif'}',
        langCode,
      );

  static String settingsDailyReminderSemantics(
    bool isOn, [
    String? langCode,
  ]) =>
      tr(
        'Daily Reminder, ${isOn ? 'on' : 'off'}',
        'Pengingat Harian, ${isOn ? 'aktif' : 'nonaktif'}',
        langCode,
      );

  static String randomReminderChannelName([String? langCode]) => tr(
        'Study Reminders',
        'Pengingat Belajar',
        langCode,
      );

  static String randomReminderChannelDescription([String? langCode]) => tr(
        'Random daily reminders to encourage short study sessions.',
        'Pengingat belajar harian acak untuk mengajak latihan singkat.',
        langCode,
      );

  static String notificationPermissionDeniedGuide([String? langCode]) => tr(
        'Notification permission is off. You can enable notifications in your device system settings anytime.',
        'Izin notifikasi belum aktif. Kamu bisa mengaktifkan notifikasi di pengaturan sistem perangkatmu kapan saja.',
        langCode,
      );

  static String randomReminderDebugTestTitle([String? langCode]) => tr(
        'Test Random Reminder (10s - Debug)',
        'Uji Pengingat Acak (10d - Debug)',
        langCode,
      );

  static String randomReminderDebugTestSubtitle([String? langCode]) => tr(
        'Schedules a random study reminder in 10 seconds',
        'Menjadwalkan pengingat belajar acak dalam 10 detik',
        langCode,
      );

  static String randomReminderDebugTestScheduledSnackbar([String? langCode]) =>
      tr(
        'Debug random reminder scheduled in 10 seconds.',
        'Pengingat acak debug dijadwalkan dalam 10 detik.',
        langCode,
      );

  /// 1. 頑張ろう!
  static String randomReminderTitle1([String? langCode]) => tr(
        '頑張ろう! Time to study',
        '頑張ろう! Waktunya belajar',
        langCode,
      );

  static String randomReminderBody1([String? langCode]) => tr(
        'Spare 5 minutes today for one short lesson.',
        'Luangkan 5 menit hari ini untuk satu pelajaran singkat.',
        langCode,
      );

  /// 2. Streak
  static String randomReminderTitle2([String? langCode]) => tr(
        'Keep your streak going',
        'Jaga streak-mu',
        langCode,
      );

  static String randomReminderBody2([String? langCode]) => tr(
        'One short lesson is enough to keep your streak alive.',
        'Satu pelajaran singkat cukup untuk menjaga streak tetap menyala.',
        langCode,
      );

  /// 3. Vocabulary
  static String randomReminderTitle3([String? langCode]) => tr(
        'New words await',
        'Kosakata baru menunggu',
        langCode,
      );

  static String randomReminderBody3([String? langCode]) => tr(
        'Learn a few N5 words today, starting with the easiest.',
        'Pelajari beberapa kata N5 hari ini, mulai dari yang paling mudah.',
        langCode,
      );

  /// 4. Memory quiz
  static String randomReminderTitle4([String? langCode]) => tr(
        'Test your memory',
        'Uji ingatanmu',
        langCode,
      );

  static String randomReminderBody4([String? langCode]) => tr(
        'A quick quiz strengthens what you have learned.',
        'Satu kuis cepat bisa memperkuat apa yang sudah kamu pelajari.',
        langCode,
      );

  /// 5. 少しずつ (Little by little)
  static String randomReminderTitle5([String? langCode]) => tr(
        '少しずつ • Little by little',
        '少しずつ • Sedikit demi sedikit',
        langCode,
      );

  static String randomReminderBody5([String? langCode]) => tr(
        'Consistency every day is the key to mastering Japanese.',
        'Konsisten setiap hari adalah kunci menguasai bahasa Jepang.',
        langCode,
      );

  /// Resolves one of the 5 localized random study reminder messages (`0..4`)
  /// without requiring a [BuildContext].
  static RandomReminderMessage randomReminderMessage(
    int index, [
    String? langCode,
  ]) {
    final int safeIndex = index.clamp(0, 4);
    return switch (safeIndex) {
      0 => RandomReminderMessage(
          index: 0,
          title: randomReminderTitle1(langCode),
          body: randomReminderBody1(langCode),
        ),
      1 => RandomReminderMessage(
          index: 1,
          title: randomReminderTitle2(langCode),
          body: randomReminderBody2(langCode),
        ),
      2 => RandomReminderMessage(
          index: 2,
          title: randomReminderTitle3(langCode),
          body: randomReminderBody3(langCode),
        ),
      3 => RandomReminderMessage(
          index: 3,
          title: randomReminderTitle4(langCode),
          body: randomReminderBody4(langCode),
        ),
      _ => RandomReminderMessage(
          index: 4,
          title: randomReminderTitle5(langCode),
          body: randomReminderBody5(langCode),
        ),
    };
  }

  // ==========================================
  // ✍️ KANA & KANJI STROKE PRACTICE SHEET
  // ==========================================

  static String kanaStrokeTitle([String? langCode]) => tr(
        'Learn Strokes',
        'Pelajari Coretan',
        langCode,
      );

  static String kanaStrokeHowToDraw([String? langCode]) => tr(
        'HOW TO DRAW',
        'CARA MENULIS',
        langCode,
      );

  static String kanaStrokePractice([String? langCode]) => tr(
        'Practice',
        'Latihan',
        langCode,
      );

  static String kanaStrokeGuide([String? langCode]) => tr(
        'Guide',
        'Panduan',
        langCode,
      );

  static String kanaStrokeUndo([String? langCode]) => tr(
        'Undo',
        'Urungkan',
        langCode,
      );

  static String kanaStrokeClear([String? langCode]) => tr(
        'Clear',
        'Hapus',
        langCode,
      );

  static String kanaStrokeWriteHere([String? langCode]) => tr(
        'Draw inside the box',
        'Tulis di dalam kotak',
        langCode,
      );

  static String kanaStrokePrev([String? langCode]) => tr(
        'Previous',
        'Sebelumnya',
        langCode,
      );

  static String kanaStrokeNext([String? langCode]) => tr(
        'Next',
        'Berikutnya',
        langCode,
      );

  static String kanaStrokeDone([String? langCode]) => tr(
        'Done',
        'Selesai',
        langCode,
      );

  static String kanaStrokeCloseSemantics([String? langCode]) => tr(
        'Close stroke practice',
        'Tutup latihan coretan',
        langCode,
      );

  static String kanaStrokeCanvasSemantics(
    String character, [
    String? langCode,
  ]) =>
      tr(
        'Drawing practice canvas for $character',
        'Kanvas latihan menulis untuk $character',
        langCode,
      );

  // ==========================================
  // 📚 UNITS 1–4 LESSON ENGINE & ROMAJI SETTING
  // ==========================================

  static String settingsShowRomajiTitle([String? langCode]) => tr(
        'Show romaji',
        'Tampilkan romaji',
        langCode,
      );

  static String settingsShowRomajiSubtitle([String? langCode]) => tr(
        'Always display romaji across Units 1–4 and Unit Quizzes',
        'Selalu tampilkan romaji di Unit 1–4 dan Kuis Unit',
        langCode,
      );

  static String settingsShowRomajiSemantics(bool isOn, [String? langCode]) =>
      tr(
        'Show romaji, ${isOn ? 'on' : 'off'}',
        'Tampilkan romaji, ${isOn ? 'aktif' : 'nonaktif'}',
        langCode,
      );

  static String lessonTypeBadge(String storageKey, [String? langCode]) {
    switch (storageKey) {
      case 'intro_card':
        return tr('NEW VOCABULARY', 'KOSAKATA BARU', langCode);
      case 'grammar_tip':
        return tr('GRAMMAR TIP', 'TIPS TATA BAHASA', langCode);
      case 'choose_meaning':
        return tr('CHOOSE MEANING', 'PILIH ARTI', langCode);
      case 'kanji_reading':
        return tr('KANJI READING', 'BACAAN KANJI', langCode);
      case 'orthography':
        return tr('WRITING', 'PENULISAN', langCode);
      case 'fill_blank':
        return tr('FILL THE BLANK', 'LENGKAPI KALIMAT', langCode);
      case 'word_bank':
        return tr('BUILD SENTENCE', 'SUSUN KALIMAT', langCode);
      case 'match_pairs':
        return tr('MATCH PAIRS', 'COCOKKAN PASANGAN', langCode);
      case 'dialog_blank':
        return tr('MINI DIALOGUE', 'DIALOG SINGKAT', langCode);
      case 'mini_reading':
        return tr('MINI READING', 'BACAAN SINGKAT', langCode);
      case 'info_reading':
        return tr('INFO LOOKUP', 'BACA INFO', langCode);
      default:
        return tr('PRACTICE', 'LATIHAN', langCode);
    }
  }

  static String lessonTypeInstruction(
    String storageKey, {
    bool hasStarSlot = false,
    String? langCode,
  }) {
    switch (storageKey) {
      case 'intro_card':
        return tr(
          'Tap the card to flip and remember each new word.',
          'Ketuk kartu untuk membalik dan pahami setiap kata baru.',
          langCode,
        );
      case 'grammar_tip':
        return tr(
          'Read this short pattern before practicing.',
          'Baca pola singkat ini sebelum mulai berlatih.',
          langCode,
        );
      case 'choose_meaning':
        return tr(
          'Choose the correct meaning.',
          'Pilih arti yang paling tepat.',
          langCode,
        );
      case 'kanji_reading':
        return tr(
          'Choose the correct hiragana reading.',
          'Pilih bacaan hiragana yang tepat.',
          langCode,
        );
      case 'orthography':
        return tr(
          'Choose the correct Japanese writing.',
          'Pilih penulisan bahasa Jepang yang tepat.',
          langCode,
        );
      case 'fill_blank':
        return tr(
          'Choose the word that completes the sentence.',
          'Pilih kata yang tepat untuk melengkapi kalimat.',
          langCode,
        );
      case 'word_bank':
        return hasStarSlot
            ? tr(
                'Arrange the words in order and notice the ★ slot.',
                'Susun kata dengan urutan tepat dan perhatikan posisi ★.',
                langCode,
              )
            : tr(
                'Tap the words in the right order.',
                'Ketuk kata-kata sesuai urutan yang tepat.',
                langCode,
              );
      case 'match_pairs':
        return tr(
          'Tap one item on the left, then its match on the right.',
          'Ketuk satu kata di kiri, lalu pasangannya di kanan.',
          langCode,
        );
      case 'dialog_blank':
        return tr(
          'Complete the short conversation.',
          'Lengkapi percakapan singkat berikut.',
          langCode,
        );
      case 'mini_reading':
        return tr(
          'Read the short text and answer the question.',
          'Baca teks singkat ini lalu jawab pertanyaannya.',
          langCode,
        );
      case 'info_reading':
        return tr(
          'Check the schedule or notice and pick the right answer.',
          'Perhatikan jadwal atau info lalu pilih jawaban yang tepat.',
          langCode,
        );
      default:
        return tr(
          'Choose the correct answer.',
          'Pilih jawaban yang tepat.',
          langCode,
        );
    }
  }

  static String lessonRetryBadge([String? langCode]) => tr(
        'RETRY',
        'COBA LAGI',
        langCode,
      );

  static String lessonTapToFlipHint([String? langCode]) => tr(
        'Tap card to flip',
        'Ketuk kartu untuk membalik',
        langCode,
      );

  static String lessonTapToPeekRomajiHint([String? langCode]) => tr(
        'Tap Japanese text to peek romaji',
        'Ketuk teks Jepang untuk intip romaji',
        langCode,
      );

  static String lessonIntroCardCounter(int current, int total, [String? langCode]) =>
      tr(
        'Word $current of $total',
        'Kata $current dari $total',
        langCode,
      );

  static String lessonIntroExampleLabel([String? langCode]) => tr(
        'EXAMPLE',
        'CONTOH',
        langCode,
      );

  static String lessonWordBankPlaceholder([String? langCode]) => tr(
        'Tap words below to build the sentence',
        'Ketuk kata di bawah untuk menyusun kalimat',
        langCode,
      );

  static String lessonWordBankStarHint([String? langCode]) => tr(
        '★ marks the JLPT key position',
        '★ menandai posisi kunci seperti di Simulasi JLPT',
        langCode,
      );

  static String lessonWordBankPoolHeader([String? langCode]) => tr(
        'WORD BANK',
        'PILIHAN KATA',
        langCode,
      );

  static String lessonMatchPairsProgress(
    int matched,
    int total, [
    String? langCode,
  ]) =>
      tr(
        '$matched / $total paired',
        '$matched / $total dipasangkan',
        langCode,
      );

  static String lessonReadingCardHeader([String? langCode]) => tr(
        'SHORT TEXT',
        'TEKS SINGKAT',
        langCode,
      );

  static String lessonSkipCta([String? langCode]) => tr(
        'SKIP',
        'LOMPATI',
        langCode,
      );

  static String lessonCheckCta([String? langCode]) => tr(
        'CHECK',
        'PERIKSA',
        langCode,
      );

  static String lessonGotItCta([String? langCode]) => tr(
        'GOT IT',
        'MENGERTI',
        langCode,
      );

  static String lessonContinueCta([String? langCode]) => tr(
        'CONTINUE',
        'LANJUT',
        langCode,
      );

  static String lessonFeedbackCorrectTitle([String? langCode]) => tr(
        'Spot on!',
        'Tepat sekali!',
        langCode,
      );

  static String lessonFeedbackWrongTitle([String? langCode]) => tr(
        'Not quite yet',
        'Belum tepat',
        langCode,
      );

  static String lessonFeedbackSkippedTitle([String? langCode]) => tr(
        'Skipped (No heart lost)',
        'Dilompati (Nyawa tetap aman)',
        langCode,
      );

  static String lessonFeedbackCorrectAnswerLabel([String? langCode]) => tr(
        'Correct answer',
        'Jawaban benar',
        langCode,
      );

  static String lessonFeedbackRetryNote([String? langCode]) => tr(
        'We will practice this item once more at the end.',
        'Soal ini akan diulang 1 kali di akhir sesi.',
        langCode,
      );

  static String lessonSummaryTitle([String? langCode]) => tr(
        'Lesson Complete!',
        'Pelajaran Selesai!',
        langCode,
      );

  static String lessonSummaryQuizTitle([String? langCode]) => tr(
        'Unit Quiz Complete!',
        'Kuis Unit Selesai!',
        langCode,
      );

  static String lessonSummaryAccuracyLabel([String? langCode]) => tr(
        'Accuracy',
        'Akurasi',
        langCode,
      );

  static String lessonSummaryStreakLabel([String? langCode]) => tr(
        'Streak',
        'Streak',
        langCode,
      );

  static String lessonSummaryNewWordsTitle([String? langCode]) => tr(
        'NEW WORDS LEARNED',
        'KATA BARU DIPELAJARI',
        langCode,
      );

  static String unitQuizNodeLabel([String? langCode]) => tr(
        'Unit Quiz',
        'Kuis Unit',
        langCode,
      );

  static String unitQuizBadgeLabel([String? langCode]) => tr(
        'UNIT QUIZ • NO TIMER',
        'KUIS UNIT • TANPA TIMER',
        langCode,
      );

  static String devAllUnitsUnlockedBadge([String? langCode]) => tr(
        'DEVELOPER MODE • ALL UNITS UNLOCKED',
        'MODE DEVELOPER • SEMUA UNIT TERBUKA',
        langCode,
      );

  static String devAllUnitsUnlockedNote([String? langCode]) => tr(
        'All Unit 1–4 lessons, stars, and unit quizzes are unlocked for preview. Kana lessons keep their original flow.',
        'Semua pelajaran Unit 1–4, bintang 1–3, dan kuis unit terbuka untuk pratinjau. Pelajaran Kana tetap memakai alur asli.',
        langCode,
      );

  static String devSelectStarHint([String? langCode]) => tr(
        'Preview Star Tier',
        'Pilih Bintang Pratinjau',
        langCode,
      );

  static String devStarChipLabel(int starNumber, [String? langCode]) => tr(
        'Star $starNumber',
        'Bintang $starNumber',
        langCode,
      );

  // ==========================================
  // 🧭 TOP STATUS BAR & STAT POP-UP STRINGS
  // ==========================================

  static String topBarStreakSemantics(int streak, [String? langCode]) => tr(
        'Learning streak: $streak days',
        'Runtutan belajar: $streak hari',
        langCode,
      );

  static String topBarHeartsSemantics(
    int hearts,
    int maxHearts, [
    String? langCode,
  ]) =>
      tr(
        'Hearts: $hearts of $maxHearts',
        'Nyawa: $hearts dari $maxHearts',
        langCode,
      );

  static String topBarXpSemantics(int xp, [String? langCode]) => tr(
        'Experience points: $xp XP',
        'Poin pengalaman: $xp XP',
        langCode,
      );

  static String topBarCloseSemantics([String? langCode]) => tr(
        'Close popup',
        'Tutup popup',
        langCode,
      );

  static String topBarStreakTitle([String? langCode]) => tr(
        'Learning Streak',
        'Runtutan Belajar',
        langCode,
      );

  static String topBarStreakDays(int days, [String? langCode]) => tr(
        days == 1 ? '1 Day' : '$days Days',
        '$days Hari',
        langCode,
      );

  static String topBarStreakSubtitle([String? langCode]) => tr(
        'Practice daily to keep your streak alive.',
        'Belajar setiap hari agar streak tidak reset.',
        langCode,
      );

  static String topBarStreakShieldTitle([String? langCode]) => tr(
        'Streak Shield',
        'Perisai Streak',
        langCode,
      );

  static String topBarStreakShieldHint([String? langCode]) => tr(
        'Auto-protects your streak if you miss a day.',
        'Melindungi streak otomatis jika terlewat 1 hari.',
        langCode,
      );

  static String topBarStreakBonusTitle([String? langCode]) => tr(
        'Daily Bonus',
        'Bonus Harian',
        langCode,
      );

  static String topBarStreakBonusHint([String? langCode]) => tr(
        'Claim 50 XP daily & weekly rewards in Profile.',
        'Klaim 50 XP harian & hadiah mingguan di Profil.',
        langCode,
      );

  static String topBarHeartsTitle([String? langCode]) => tr(
        'Hearts',
        'Nyawa',
        langCode,
      );

  static String topBarHeartsStatusFull([String? langCode]) => tr(
        'Full • Ready to learn',
        'Penuh • Siap belajar',
        langCode,
      );

  static String topBarHeartsNextRecovery(
    String timerText, [
    String? langCode,
  ]) =>
      tr(
        'Next +1 in $timerText',
        'Pulih +1 dalam $timerText',
        langCode,
      );

  static String topBarHeartsRule([String? langCode]) => tr(
        'Wrong quiz answers cost 1 heart. Auto-recovers +1 every 20 mins.',
        'Salah di kuis mengurangi 1 nyawa. Pulih otomatis +1 tiap 20 menit.',
        langCode,
      );

  static String topBarHeartsFullCta([String? langCode]) => tr(
        'HEARTS FULL',
        'NYAWA PENUH',
        langCode,
      );

  static String topBarHeartsNeedXpCta(int cost, [String? langCode]) => tr(
        'NEED $cost XP',
        'BUTUH $cost XP',
        langCode,
      );

  static String topBarHeartsRefillCta([String? langCode]) => tr(
        'REFILL +1 HEART',
        'ISI +1 NYAWA',
        langCode,
      );

  static String topBarHeartsConfirmPrompt(int cost, [String? langCode]) => tr(
        'Exchange $cost XP for +1 heart?',
        'Tukar $cost XP untuk +1 nyawa?',
        langCode,
      );

  static String topBarHeartsConfirmRemaining(
    int remainingXp, [
    String? langCode,
  ]) =>
      tr(
        'Remaining balance: $remainingXp XP',
        'Sisa saldo: $remainingXp XP',
        langCode,
      );

  static String topBarHeartsConfirmAction([String? langCode]) => tr(
        'EXCHANGE',
        'TUKAR',
        langCode,
      );

  static String topBarCancelAction([String? langCode]) => tr(
        'CANCEL',
        'BATAL',
        langCode,
      );

  static String topBarXpTitle([String? langCode]) => tr(
        'Experience Points',
        'Poin Pengalaman',
        langCode,
      );

  static String topBarXpEarnTitle([String? langCode]) => tr(
        'How to earn',
        'Cara dapat',
        langCode,
      );

  static String topBarXpEarnBody([String? langCode]) => tr(
        '+25 XP per correct practice question & daily bonuses.',
        '+25 XP tiap jawaban latihan benar & bonus harian.',
        langCode,
      );

  static String topBarXpUseTitle([String? langCode]) => tr(
        'What it unlocks',
        'Kegunaan',
        langCode,
      );

  static String topBarXpUseBody([String? langCode]) => tr(
        'Refill hearts, unlock Avatars, and JLPT N5 Simulation.',
        'Isi nyawa, buka Avatar, dan Simulasi JLPT N5.',
        langCode,
      );
}
