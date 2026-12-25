import 'lesson_models.dart';

/// Visual presentation mode for Romaji transcriptions across Units 1–4.
enum RomajiDisplayMode {
  /// Unit 1 (or when "Show romaji" setting is ON): displayed normally.
  visible,

  /// Unit 2: displayed with reduced emphasis/opacity to encourage kana reading.
  dimmed,

  /// Units 3–4: hidden by default; tapping Japanese text reveals a brief peek.
  tapToPeek,

  /// Unit Quiz (when "Show romaji" setting is OFF) or spoiler-sensitive fields: hidden.
  hidden,
}

/// Centralized gradual Romaji policy so learners transition smoothly toward
/// pure JLPT N5 Japanese script.
class RomajiPolicy {
  const RomajiPolicy._();

  /// Resolves the active [RomajiDisplayMode] for a lesson or Unit Quiz.
  ///
  /// - If [forceShowRomajiSetting] is `true`, romaji is always [RomajiDisplayMode.visible]
  ///   (except where [allowPromptRomaji] / [allowOptionRomaji] blocks direct answer spoilers).
  /// - Otherwise:
  ///   - Unit Quiz: [RomajiDisplayMode.hidden]
  ///   - Unit 1: [RomajiDisplayMode.visible]
  ///   - Unit 2: [RomajiDisplayMode.dimmed]
  ///   - Units 3–4: [RomajiDisplayMode.tapToPeek]
  static RomajiDisplayMode resolve({
    required int unitId,
    required bool isUnitQuiz,
    required bool forceShowRomajiSetting,
  }) {
    if (forceShowRomajiSetting) {
      return RomajiDisplayMode.visible;
    }
    if (isUnitQuiz) {
      return RomajiDisplayMode.hidden;
    }
    if (unitId <= 1) {
      return RomajiDisplayMode.visible;
    }
    if (unitId == 2) {
      return RomajiDisplayMode.dimmed;
    }
    return RomajiDisplayMode.tapToPeek;
  }

  /// Prevents romaji on the prompt from giving away the exact reading tested
  /// by [LessonExerciseType.kanjiReading].
  static bool allowPromptRomaji(LessonExerciseType type) {
    if (type == LessonExerciseType.kanjiReading) {
      return false;
    }
    return true;
  }

  /// Prevents romaji on choice options from spoiling [LessonExerciseType.kanjiReading]
  /// or [LessonExerciseType.orthography] items.
  static bool allowOptionRomaji(LessonExerciseType type) {
    if (type == LessonExerciseType.kanjiReading ||
        type == LessonExerciseType.orthography) {
      return false;
    }
    return true;
  }
}
