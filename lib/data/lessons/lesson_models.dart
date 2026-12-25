import '../simulation/simulation_models.dart';

/// Localized text pair supporting Indonesian (`id`) and English (`en`).
class BilingualText {
  final String id;
  final String en;

  const BilingualText({
    required this.id,
    required this.en,
  });

  String forLang(String langCode) => langCode == 'id' ? id : en;

  bool get isValid => id.trim().isNotEmpty && en.trim().isNotEmpty;
}

/// Core JLPT N5 language skills tracked across Units 1–4.
enum LessonSkill {
  vocab('vocab'),
  kanji('kanji'),
  grammar('grammar'),
  reading('reading');

  final String storageKey;
  const LessonSkill(this.storageKey);
}

/// Unified exercise types supported by the MIRAIku lesson engine.
///
/// Intro types ([isGraded] == `false`) scaffold new words or grammar rules
/// before practice without affecting score or hearts.
enum LessonExerciseType {
  introCard('intro_card', isGraded: false, usesFourOptions: false),
  grammarTip('grammar_tip', isGraded: false, usesFourOptions: false),
  chooseMeaning('choose_meaning', isGraded: true, usesFourOptions: true),
  kanjiReading('kanji_reading', isGraded: true, usesFourOptions: true),
  orthography('orthography', isGraded: true, usesFourOptions: true),
  fillBlank('fill_blank', isGraded: true, usesFourOptions: true),
  wordBank('word_bank', isGraded: true, usesFourOptions: false),
  matchPairs('match_pairs', isGraded: true, usesFourOptions: false),
  dialogBlank('dialog_blank', isGraded: true, usesFourOptions: true),
  miniReading('mini_reading', isGraded: true, usesFourOptions: true),
  infoReading('info_reading', isGraded: true, usesFourOptions: true);

  final String storageKey;
  final bool isGraded;
  final bool usesFourOptions;

  const LessonExerciseType(
    this.storageKey, {
    required this.isGraded,
    required this.usesFourOptions,
  });
}

/// New vocabulary item introduced on a tap-to-flip [LessonExerciseType.introCard].
///
/// Maximum 5 items per lesson session.
class VocabIntroItem {
  final String? kanji;
  final String kana;
  final String romaji;
  final BilingualText meaning;
  final String? exampleJp;
  final String? exampleRomaji;
  final BilingualText? exampleMeaning;

  const VocabIntroItem({
    this.kanji,
    required this.kana,
    required this.romaji,
    required this.meaning,
    this.exampleJp,
    this.exampleRomaji,
    this.exampleMeaning,
  });

  /// Primary Japanese display label (`kanji` if distinct from `kana`, else `kana`).
  String get primaryScript =>
      (kanji != null && kanji!.trim().isNotEmpty) ? kanji!.trim() : kana;

  bool get hasDistinctKanji =>
      kanji != null && kanji!.trim().isNotEmpty && kanji!.trim() != kana.trim();
}

/// Concise 1–2 sentence grammar note shown before practicing a new pattern.
class GrammarTipContent {
  final BilingualText title;
  final BilingualText summary;
  final String exampleJp;
  final String? exampleRomaji;
  final BilingualText exampleMeaning;

  const GrammarTipContent({
    required this.title,
    required this.summary,
    required this.exampleJp,
    this.exampleRomaji,
    required this.exampleMeaning,
  });
}

/// Single option in a 4-choice lesson exercise.
///
/// Either [textJp] (for Japanese-script choices that remain identical across
/// app languages) OR [meaning] (for choices localized in Indonesian/English)
/// must be provided.
class LessonChoiceOption {
  final String? textJp;
  final String? romaji;
  final BilingualText? meaning;

  const LessonChoiceOption.jp({
    required String text,
    this.romaji,
  })  : textJp = text,
        meaning = null;

  const LessonChoiceOption.meaning({
    required BilingualText text,
  })  : textJp = null,
        romaji = null,
        meaning = text;

  bool get isJapanese => textJp != null && textJp!.trim().isNotEmpty;

  String displayText(String langCode) {
    if (isJapanese) return textJp!;
    return meaning?.forLang(langCode) ?? '';
  }
}

/// Tap-only word chip used in [LessonExerciseType.wordBank].
class WordBankToken {
  final String id;
  final String surfaceJp;
  final String? romaji;

  const WordBankToken({
    required this.id,
    required this.surfaceJp,
    this.romaji,
  });
}

/// Configuration for [LessonExerciseType.wordBank], including optional JLPT
/// `★` slot marker ([starSlotIndex]) to familiarize learners with Mondai ★.
class WordBankConfig {
  final BilingualText promptMeaning;
  final String? prefixJp;
  final String? prefixRomaji;
  final String? suffixJp;
  final String? suffixRomaji;
  final List<WordBankToken> correctSequence;
  final List<WordBankToken> distractors;

  /// Optional 0-based index within [correctSequence] marked with `★`.
  final int? starSlotIndex;

  const WordBankConfig({
    required this.promptMeaning,
    this.prefixJp,
    this.prefixRomaji,
    this.suffixJp,
    this.suffixRomaji,
    required this.correctSequence,
    this.distractors = const [],
    this.starSlotIndex,
  });

  bool get hasStarSlot => starSlotIndex != null;

  String get canonicalJoinedAnswer =>
      correctSequence.map((token) => token.surfaceJp).join();
}

/// Single pair for [LessonExerciseType.matchPairs] (4–5 pairs per screen).
///
/// Supports Word ↔ Meaning ([rightMeaning]) or Kanji ↔ Reading ([rightJp]).
class MatchPairItem {
  final String id;
  final String leftJp;
  final String? leftRomaji;
  final String? rightJp;
  final BilingualText? rightMeaning;

  const MatchPairItem.wordMeaning({
    required this.id,
    required this.leftJp,
    this.leftRomaji,
    required BilingualText meaning,
  })  : rightJp = null,
        rightMeaning = meaning;

  const MatchPairItem.kanjiReading({
    required this.id,
    required this.leftJp,
    required String readingKana,
  })  : leftRomaji = null,
        rightJp = readingKana,
        rightMeaning = null;

  bool get isRightJapanese => rightJp != null && rightJp!.trim().isNotEmpty;

  String rightDisplayText(String langCode) {
    if (isRightJapanese) return rightJp!;
    return rightMeaning?.forLang(langCode) ?? '';
  }
}

/// A single turn in a 2–3 line mini conversation ([LessonExerciseType.dialogBlank]).
class DialogTurn {
  final String speaker;
  final bool isMochi;
  final String textJp;
  final String? romaji;
  final BilingualText? contextHint;

  const DialogTurn({
    required this.speaker,
    this.isMochi = false,
    required this.textJp,
    this.romaji,
    this.contextHint,
  });
}

/// Short 1–3 sentence reading text for [LessonExerciseType.miniReading].
class MiniReadingPassage {
  final String? titleJp;
  final String bodyJp;
  final String? bodyRomaji;

  const MiniReadingPassage({
    this.titleJp,
    required this.bodyJp,
    this.bodyRomaji,
  });
}

/// Single scaffolded or graded item inside a MIRAIku lesson session.
class LessonExercise {
  final String id;
  final int unitId;
  final String lessonId;
  final int starTier;
  final LessonExerciseType type;

  /// Direct JLPT N5 Simulation counterpart (`null` only for ungraded intro cards).
  final ExamQuestionType? jlptType;
  final LessonSkill skill;

  /// Optional custom 1-line instruction overriding the default type prompt.
  final BilingualText? instructionOverride;

  /// Primary Japanese prompt text (word, kanji, or sentence with `（　　）`).
  final String? promptJp;

  /// Optional kana reading companion (never populated on `kanji_reading`).
  final String? promptKana;

  /// Optional romaji companion governed by `RomajiPolicy`.
  final String? promptRomaji;

  /// Optional target substring in [promptJp] to underline/highlight.
  final String? highlightTargetJp;

  /// Optional localized prompt/question (e.g., meaning prompt or reading query).
  final BilingualText? promptText;

  // --- Type-specific payloads ---
  final List<VocabIntroItem>? introItems;
  final GrammarTipContent? grammarTip;
  final List<LessonChoiceOption>? options;
  final int? correctOptionIndex;
  final WordBankConfig? wordBank;
  final List<MatchPairItem>? matchPairs;
  final List<DialogTurn>? dialogTurns;
  final MiniReadingPassage? readingPassage;
  final ExamInfoTable? infoTable;

  /// Concise 1-line feedback explanation in `{id, en}` (required for graded items).
  final BilingualText? explanation;

  /// Marks newly authored items so they are served only in debug mode until approved.
  final bool needsReview;

  const LessonExercise({
    required this.id,
    required this.unitId,
    required this.lessonId,
    this.starTier = 1,
    required this.type,
    this.jlptType,
    required this.skill,
    this.instructionOverride,
    this.promptJp,
    this.promptKana,
    this.promptRomaji,
    this.highlightTargetJp,
    this.promptText,
    this.introItems,
    this.grammarTip,
    this.options,
    this.correctOptionIndex,
    this.wordBank,
    this.matchPairs,
    this.dialogTurns,
    this.readingPassage,
    this.infoTable,
    this.explanation,
    this.needsReview = true,
  });

  bool get isGraded => type.isGraded;
}

/// Ordered sequence of exercises for a single Star tier (`1..3`) of a lesson.
class LessonStarSession {
  final int starTier;
  final List<LessonExercise> exercises;

  const LessonStarSession({
    required this.starTier,
    required this.exercises,
  });
}

/// Complete multi-star lesson node definition mapped to an existing route & progress key.
class LessonDefinition {
  final int unitId;

  /// Matches `ExerciseScreen.difficulty` route ID (e.g., `'greetings'`, `'numbers'`).
  final String lessonId;

  /// Matches `SharedPreferences` & cloud sync progress key (e.g., `'u1_greet_stars'`).
  final String progressKey;

  final BilingualText title;
  final List<LessonStarSession> starSessions;

  const LessonDefinition({
    required this.unitId,
    required this.lessonId,
    required this.progressKey,
    required this.title,
    required this.starSessions,
  });

  /// Resolves the session for the user's current star count (`0, 1, 2 -> tier 1, 2, 3`;
  /// replays at `3` stars use tier `3` or explicit [overrideTier]).
  LessonStarSession sessionForCurrentStars(
    int currentStars, {
    int? overrideTier,
  }) {
    final int targetTier =
        (overrideTier ?? (currentStars < 3 ? currentStars + 1 : 3)).clamp(
          1,
          starSessions.length,
        );
    for (final session in starSessions) {
      if (session.starTier == targetTier) return session;
    }
    return starSessions.last;
  }
}

/// Unit Quiz definition (final node of each unit: 10 mixed JLPT-format items,
/// untimed, instant feedback, sharing Simulation components).
class UnitQuizDefinition {
  final int unitId;

  /// Route ID (e.g., `'u1_test'`, `'u2_test'`, `'u3_test'`, `'u4_test'`).
  final String quizId;

  /// Progress key (e.g., `'u1_test_stars'`).
  final String progressKey;

  final BilingualText title;
  final int targetQuestionCount;
  final Map<String, ExamPassage> passages;
  final List<ExamQuestion> questions;

  const UnitQuizDefinition({
    required this.unitId,
    required this.quizId,
    required this.progressKey,
    required this.title,
    this.targetQuestionCount = 10,
    this.passages = const {},
    required this.questions,
  });
}
