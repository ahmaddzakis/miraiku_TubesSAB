import 'package:flutter_test/flutter_test.dart';
import 'package:miraiku/data/lessons/lesson_content_validator.dart';
import 'package:miraiku/data/lessons/lesson_models.dart';
import 'package:miraiku/data/lessons/lesson_repository.dart';
import 'package:miraiku/data/lessons/unit1/unit1_greetings_lesson.dart';
import 'package:miraiku/data/lessons/unit1/unit1_numbers_lesson.dart';
import 'package:miraiku/data/lessons/unit1/unit1_quiz.dart';
import 'package:miraiku/data/simulation/simulation_models.dart';

void main() {
  group('Pilot Unit 1 Content Validation', () {
    test('unit1GreetingsLesson passes full schema & pedagogical validation', () {
      final errors = LessonContentValidator.validateLesson(unit1GreetingsLesson);
      expect(errors, isEmpty, reason: errors.join('\n'));
      expect(unit1GreetingsLesson.lessonId, 'greetings');
      expect(unit1GreetingsLesson.progressKey, 'u1_greet_stars');
      expect(unit1GreetingsLesson.starSessions.length, 3);

      // Verify all newly authored items carry needsReview == true and exclude out-of-N5 phrase
      for (final session in unit1GreetingsLesson.starSessions) {
        for (final ex in session.exercises) {
          expect(ex.needsReview, isTrue, reason: '${ex.id} must be needsReview');
          expect(ex.promptJp ?? '', isNot(contains('お世話')));
        }
      }
    });

    test('unit1NumbersLesson passes full schema & pedagogical validation', () {
      final errors = LessonContentValidator.validateLesson(unit1NumbersLesson);
      expect(errors, isEmpty, reason: errors.join('\n'));
      expect(unit1NumbersLesson.lessonId, 'numbers');
      expect(unit1NumbersLesson.progressKey, 'u1_num_stars');
      expect(unit1NumbersLesson.starSessions.length, 3);

      // Verify Star 3 teaches real N5 time expressions (時 / 半 / ごぜん / ごご)
      final star3Intro = unit1NumbersLesson.starSessions[2].exercises.first;
      expect(star3Intro.type, LessonExerciseType.introCard);
      final introKanji =
          star3Intro.introItems!.map((i) => i.kanji ?? i.kana).toSet();
      expect(introKanji, containsAll(['時', '半', 'いま', 'ごぜん', 'ごご']));

      for (final session in unit1NumbersLesson.starSessions) {
        for (final ex in session.exercises) {
          expect(ex.needsReview, isTrue, reason: '${ex.id} must be needsReview');
        }
      }
    });

    test('unit1QuizDefinition passes validation with 10 mixed Unit 1 JLPT items', () {
      final errors = LessonContentValidator.validateUnitQuiz(unit1QuizDefinition);
      expect(errors, isEmpty, reason: errors.join('\n'));
      expect(unit1QuizDefinition.questions.length, 10);

      // Verify broad JLPT question type coverage (vocab, kanji, grammar, star, reading, info)
      final types = unit1QuizDefinition.questions.map((q) => q.type).toSet();
      expect(
        types,
        containsAll([
          ExamQuestionType.kanjiReading,
          ExamQuestionType.orthography,
          ExamQuestionType.contextVocab,
          ExamQuestionType.paraphrase,
          ExamQuestionType.grammarForm,
          ExamQuestionType.sentenceStar,
          ExamQuestionType.shortReading,
          ExamQuestionType.infoRetrieval,
        ]),
      );

      for (final q in unit1QuizDefinition.questions) {
        expect(q.needsReview, isTrue, reason: '${q.id} must be needsReview');
      }
    });

    test('LessonRepository bootstraps Pilot Unit 1 in debug mode while leaving Hiragana untouched', () {
      LessonRepository.resetBootstrapForTest();

      // Untouched Kana lessons always resolve to null (handled by legacy Kana flow)
      for (final kanaId in const [
        'hiragana_1',
        'hiragana_2',
        'hiragana_3',
        'hiragana_4',
      ]) {
        expect(
          LessonRepository.resolveLessonExercises(
            kanaId,
            currentStars: 0,
            includeNeedsReview: true,
          ),
          isNull,
        );
      }

      // Debug mode resolves Unit 1 greetings, numbers (all 3 stars), and Unit 1 Quiz
      for (int stars = 0; stars < 3; stars++) {
        expect(
          LessonRepository.resolveLessonExercises(
            'greetings',
            currentStars: stars,
            includeNeedsReview: true,
          ),
          isNotNull,
        );
        expect(
          LessonRepository.resolveLessonExercises(
            'numbers',
            currentStars: stars,
            includeNeedsReview: true,
          ),
          isNotNull,
        );
      }
      expect(
        LessonRepository.resolveUnitQuiz('u1_test', includeNeedsReview: true),
        isNotNull,
      );

      // Release mode hides needsReview items until approved
      expect(
        LessonRepository.resolveLessonExercises(
          'greetings',
          currentStars: 0,
          includeNeedsReview: false,
        ),
        isNull,
      );
      expect(
        LessonRepository.resolveUnitQuiz('u1_test', includeNeedsReview: false),
        isNull,
      );
    });
  });
}
