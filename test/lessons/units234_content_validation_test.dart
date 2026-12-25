import 'package:flutter_test/flutter_test.dart';
import 'package:miraiku/data/lessons/lesson_content_validator.dart';
import 'package:miraiku/data/lessons/lesson_models.dart';
import 'package:miraiku/data/lessons/lesson_repository.dart';
import 'package:miraiku/data/lessons/unit1/unit1_greetings_lesson.dart';
import 'package:miraiku/data/lessons/unit1/unit1_numbers_lesson.dart';
import 'package:miraiku/data/lessons/unit1/unit1_quiz.dart';
import 'package:miraiku/data/lessons/unit2/unit2_katakana_words_lesson.dart';
import 'package:miraiku/data/lessons/unit2/unit2_loanwords_lesson.dart';
import 'package:miraiku/data/lessons/unit2/unit2_quiz.dart';
import 'package:miraiku/data/lessons/unit3/unit3_kanji_nature_lesson.dart';
import 'package:miraiku/data/lessons/unit3/unit3_kanji_numbers_lesson.dart';
import 'package:miraiku/data/lessons/unit3/unit3_kanji_people_lesson.dart';
import 'package:miraiku/data/lessons/unit3/unit3_quiz.dart';
import 'package:miraiku/data/lessons/unit4/unit4_adjectives_lesson.dart';
import 'package:miraiku/data/lessons/unit4/unit4_particles_lesson.dart';
import 'package:miraiku/data/lessons/unit4/unit4_quiz.dart';
import 'package:miraiku/data/lessons/unit4/unit4_verbs1_lesson.dart';
import 'package:miraiku/data/lessons/unit4/unit4_verbs2_lesson.dart';

void main() {
  const allUnits234Lessons = [
    unit2KatakanaWordsLesson,
    unit2LoanwordsLesson,
    unit3KanjiNumbersLesson,
    unit3KanjiNatureLesson,
    unit3KanjiPeopleLesson,
    unit4ParticlesLesson,
    unit4Verbs1Lesson,
    unit4Verbs2Lesson,
    unit4AdjectivesLesson,
  ];

  const allUnits1234Lessons = [
    unit1GreetingsLesson,
    unit1NumbersLesson,
    ...allUnits234Lessons,
  ];

  const allUnits234Quizzes = [
    unit2QuizDefinition,
    unit3QuizDefinition,
    unit4QuizDefinition,
  ];

  const allUnits1234Quizzes = [
    unit1QuizDefinition,
    ...allUnits234Quizzes,
  ];

  group('Units 2–4 Content Validation & Progression', () {
    test('every Unit 2–4 lesson passes LessonContentValidator with 3 stars and needsReview=true', () {
      for (final lesson in allUnits234Lessons) {
        final errors = LessonContentValidator.validateLesson(lesson);
        expect(
          errors,
          isEmpty,
          reason: 'Validation errors in ${lesson.lessonId}: $errors',
        );
        expect(lesson.starSessions.length, 3);
        for (final session in lesson.starSessions) {
          for (final ex in session.exercises) {
            expect(
              ex.needsReview,
              isTrue,
              reason: '${ex.id} must be flagged needsReview=true until approved',
            );
          }
        }
      }
    });

    test('every Unit 2–4 Unit Quiz passes LessonContentValidator with 10 questions and needsReview=true', () {
      for (final quiz in allUnits234Quizzes) {
        final errors = LessonContentValidator.validateUnitQuiz(quiz);
        expect(
          errors,
          isEmpty,
          reason: 'Validation errors in ${quiz.quizId}: $errors',
        );
        expect(quiz.questions.length, 10);
        for (final q in quiz.questions) {
          expect(q.needsReview, isTrue);
        }
        for (final p in quiz.passages.values) {
          expect(p.needsReview, isTrue);
        }
      }
    });

    test('all exercise & quiz question IDs are globally unique across Units 1–4', () {
      final Set<String> exerciseIds = <String>{};
      for (final lesson in allUnits1234Lessons) {
        for (final session in lesson.starSessions) {
          for (final ex in session.exercises) {
            expect(
              exerciseIds.add(ex.id),
              isTrue,
              reason: 'Duplicate exercise ID across units: ${ex.id}',
            );
          }
        }
      }

      final Set<String> quizQuestionIds = <String>{};
      for (final quiz in allUnits1234Quizzes) {
        for (final q in quiz.questions) {
          expect(
            quizQuestionIds.add(q.id),
            isTrue,
            reason: 'Duplicate Unit Quiz question ID: ${q.id}',
          );
        }
      }
    });

    test('Unit 3 includes miniReading and N5 direction kanji (上・下・左・右・中)', () {
      for (final lesson in [
        unit3KanjiNumbersLesson,
        unit3KanjiNatureLesson,
        unit3KanjiPeopleLesson,
      ]) {
        final hasMiniReading = lesson.starSessions.any(
          (s) => s.exercises.any(
            (e) => e.type == LessonExerciseType.miniReading,
          ),
        );
        expect(
          hasMiniReading,
          isTrue,
          reason: '${lesson.lessonId} should include miniReading in Unit 3',
        );
      }

      final peopleStar3Intro = unit3KanjiPeopleLesson.starSessions[2].exercises
          .firstWhere((e) => e.type == LessonExerciseType.introCard);
      final kanjiSet = peopleStar3Intro.introItems!
          .map((item) => item.kanji)
          .whereType<String>()
          .toSet();
      expect(kanjiSet, containsAll(['上', '下', '左', '右', '中']));
    });

    test('Unit 4 includes both miniReading and infoReading across all 4 lessons', () {
      for (final lesson in [
        unit4ParticlesLesson,
        unit4Verbs1Lesson,
        unit4Verbs2Lesson,
        unit4AdjectivesLesson,
      ]) {
        final hasMiniReading = lesson.starSessions.any(
          (s) => s.exercises.any(
            (e) => e.type == LessonExerciseType.miniReading,
          ),
        );
        final hasInfoReading = lesson.starSessions.any(
          (s) => s.exercises.any(
            (e) => e.type == LessonExerciseType.infoReading,
          ),
        );
        expect(hasMiniReading, isTrue, reason: '${lesson.lessonId} missing miniReading');
        expect(hasInfoReading, isTrue, reason: '${lesson.lessonId} missing infoReading');
      }
    });

    test('LessonRepository serves Units 2–4 in debug, hides unreviewed in release, and keeps katakana_1..4 untouched', () {
      LessonRepository.resetBootstrapForTest();

      // Untouched Kana lessons bypass structured repository
      for (final kanaId in [
        'hiragana_1',
        'hiragana_2',
        'hiragana_3',
        'hiragana_4',
        'katakana_1',
        'katakana_2',
        'katakana_3',
        'katakana_4',
      ]) {
        expect(
          LessonRepository.resolveLessonExercises(
            kanaId,
            currentStars: 0,
            includeNeedsReview: true,
          ),
          isNull,
          reason: '$kanaId must remain on legacy Kana flow',
        );
      }

      // Debug mode serves all Unit 2–4 lessons & quizzes
      for (final lesson in allUnits234Lessons) {
        final debugSession = LessonRepository.resolveLessonExercises(
          lesson.lessonId,
          currentStars: 0,
          includeNeedsReview: true,
        );
        expect(debugSession, isNotNull, reason: '${lesson.lessonId} missing in debug');

        final releaseSession = LessonRepository.resolveLessonExercises(
          lesson.lessonId,
          currentStars: 0,
          includeNeedsReview: false,
        );
        expect(releaseSession, isNull, reason: '${lesson.lessonId} leaked into release');
      }

      for (final unitId in [2, 3, 4]) {
        final debugQuiz = LessonRepository.resolveUnitQuiz(
          'u${unitId}_test',
          includeNeedsReview: true,
        );
        expect(debugQuiz, isNotNull);
        expect(debugQuiz!.questions.length, 10);

        final releaseQuiz = LessonRepository.resolveUnitQuiz(
          'u${unitId}_test',
          includeNeedsReview: false,
        );
        expect(releaseQuiz, isNull);
      }
    });
  });
}
