import 'lesson_repository.dart';
import 'unit1/unit1_greetings_lesson.dart';
import 'unit1/unit1_numbers_lesson.dart';
import 'unit1/unit1_quiz.dart';
import 'unit2/unit2_katakana_words_lesson.dart';
import 'unit2/unit2_loanwords_lesson.dart';
import 'unit2/unit2_quiz.dart';
import 'unit3/unit3_kanji_nature_lesson.dart';
import 'unit3/unit3_kanji_numbers_lesson.dart';
import 'unit3/unit3_kanji_people_lesson.dart';
import 'unit3/unit3_quiz.dart';
import 'unit4/unit4_adjectives_lesson.dart';
import 'unit4/unit4_particles_lesson.dart';
import 'unit4/unit4_quiz.dart';
import 'unit4/unit4_verbs1_lesson.dart';
import 'unit4/unit4_verbs2_lesson.dart';

/// Registers all migrated structured lessons and Unit Quizzes across Units 1–4
/// with [LessonRepository].
///
/// Kana lessons (`hiragana_1..4`, `katakana_1..4`) are intentionally omitted
/// so their existing practice flows remain untouched.
void registerAllLessonBanks() {
  // Unit 1 (non-kana lessons + Unit 1 Quiz)
  LessonRepository.registerLesson(unit1GreetingsLesson);
  LessonRepository.registerLesson(unit1NumbersLesson);
  LessonRepository.registerUnitQuiz(unit1QuizDefinition);

  // Unit 2 (non-kana lessons + Unit 2 Quiz)
  LessonRepository.registerLesson(unit2KatakanaWordsLesson);
  LessonRepository.registerLesson(unit2LoanwordsLesson);
  LessonRepository.registerUnitQuiz(unit2QuizDefinition);

  // Unit 3 (Basic Kanji + Unit 3 Quiz)
  LessonRepository.registerLesson(unit3KanjiNumbersLesson);
  LessonRepository.registerLesson(unit3KanjiNatureLesson);
  LessonRepository.registerLesson(unit3KanjiPeopleLesson);
  LessonRepository.registerUnitQuiz(unit3QuizDefinition);

  // Unit 4 (Basic Grammar + Unit 4 Quiz)
  LessonRepository.registerLesson(unit4ParticlesLesson);
  LessonRepository.registerLesson(unit4Verbs1Lesson);
  LessonRepository.registerLesson(unit4Verbs2Lesson);
  LessonRepository.registerLesson(unit4AdjectivesLesson);
  LessonRepository.registerUnitQuiz(unit4QuizDefinition);
}
