import 'package:flutter/foundation.dart';
import 'lesson_banks_bootstrap.dart';
import 'lesson_models.dart';

/// Central registry and resolver for MIRAIku structured lessons and Unit Quizzes.
///
/// Honors two strict guarantees:
/// 1. Existing Kana lessons (`hiragana_1..4`, `katakana_1..4`) are untouched and
///    bypass the new repository so legacy Kana practice remains unchanged.
/// 2. Items marked `needsReview == true` are served **only** when
///    [includeNeedsReview] is `true` (defaults to [kDebugMode]) until approved.
class LessonRepository {
  LessonRepository._();

  static const Set<String> untouchedKanaLessonIds = <String>{
    'hiragana_1',
    'hiragana_2',
    'hiragana_3',
    'hiragana_4',
    'katakana_1',
    'katakana_2',
    'katakana_3',
    'katakana_4',
  };

  static final Map<String, LessonDefinition> _lessonsById = {};
  static final Map<String, UnitQuizDefinition> _unitQuizzesById = {};
  static bool _bootstrapped = false;

  /// Hook populated with [registerAllLessonBanks] by default.
  static VoidCallback? bootstrapDefaultBanks = registerAllLessonBanks;

  static void _ensureBootstrapped() {
    if (_bootstrapped) return;
    _bootstrapped = true;
    bootstrapDefaultBanks?.call();
  }

  static bool isUntouchedKanaLesson(String difficulty) =>
      untouchedKanaLessonIds.contains(difficulty);

  static void registerLesson(LessonDefinition definition) {
    _lessonsById[definition.lessonId] = definition;
  }

  static void registerUnitQuiz(UnitQuizDefinition definition) {
    _unitQuizzesById[definition.quizId] = definition;
  }

  @visibleForTesting
  static void clearRegistryForTest() {
    _lessonsById.clear();
    _unitQuizzesById.clear();
    _bootstrapped = true;
  }

  @visibleForTesting
  static void resetBootstrapForTest() {
    _lessonsById.clear();
    _unitQuizzesById.clear();
    _bootstrapped = false;
  }

  static List<LessonDefinition> get registeredLessons {
    _ensureBootstrapped();
    return List.unmodifiable(_lessonsById.values);
  }

  static List<UnitQuizDefinition> get registeredUnitQuizzes {
    _ensureBootstrapped();
    return List.unmodifiable(_unitQuizzesById.values);
  }

  /// Resolves the ordered [LessonExercise] list for [lessonId] and [currentStars].
  ///
  /// Returns `null` if:
  /// - [lessonId] is an untouched Kana lesson,
  /// - [lessonId] is not yet migrated to the structured lesson engine, or
  /// - [includeNeedsReview] is `false` (release mode) and all graded items in
  ///   the target session are still flagged `needsReview == true`.
  static List<LessonExercise>? resolveLessonExercises(
    String lessonId, {
    required int currentStars,
    int? overrideStarTier,
    bool includeNeedsReview = kDebugMode,
  }) {
    if (isUntouchedKanaLesson(lessonId)) return null;
    _ensureBootstrapped();

    final LessonDefinition? lesson = _lessonsById[lessonId];
    if (lesson == null || lesson.starSessions.isEmpty) return null;

    final LessonStarSession session = lesson.sessionForCurrentStars(
      currentStars,
      overrideTier: overrideStarTier,
    );

    final List<LessonExercise> eligible = session.exercises
        .where((e) => includeNeedsReview || !e.needsReview)
        .toList();

    final bool hasGraded = eligible.any((e) => e.isGraded);
    if (!hasGraded) return null;

    return eligible;
  }

  /// Resolves a [UnitQuizDefinition] for [quizId] (`u1_test`..`u4_test`) when
  /// at least [UnitQuizDefinition.targetQuestionCount] eligible questions are
  /// available under [includeNeedsReview].
  static UnitQuizDefinition? resolveUnitQuiz(
    String quizId, {
    bool includeNeedsReview = kDebugMode,
  }) {
    _ensureBootstrapped();
    final UnitQuizDefinition? quiz = _unitQuizzesById[quizId];
    if (quiz == null) return null;

    final eligibleQuestions = quiz.questions
        .where((q) => includeNeedsReview || !q.needsReview)
        .toList();

    if (eligibleQuestions.length < quiz.targetQuestionCount) {
      return null;
    }

    return UnitQuizDefinition(
      unitId: quiz.unitId,
      quizId: quiz.quizId,
      progressKey: quiz.progressKey,
      title: quiz.title,
      targetQuestionCount: quiz.targetQuestionCount,
      passages: quiz.passages,
      questions: eligibleQuestions,
    );
  }
}
