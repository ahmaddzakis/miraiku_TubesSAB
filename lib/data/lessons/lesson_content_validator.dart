import '../simulation/simulation_models.dart';
import 'lesson_models.dart';

/// Deterministic schema and pedagogical validator for MIRAIku Units 1–4
/// lessons and Unit Quizzes.
class LessonContentValidator {
  const LessonContentValidator._();

  /// Maximum new vocabulary items allowed across `intro_card` steps in a
  /// single lesson star session.
  static const int maxIntroItemsPerSession = 5;

  /// Required graded exercise count range per lesson star session.
  static const int minGradedExercisesPerSession = 10;
  static const int maxGradedExercisesPerSession = 12;

  /// Returns a list of human-readable validation errors (empty when valid).
  static List<String> validateLesson(LessonDefinition lesson) {
    final List<String> errors = [];

    if (lesson.lessonId.trim().isEmpty) {
      errors.add('Lesson has empty lessonId.');
    }
    if (lesson.progressKey.trim().isEmpty) {
      errors.add('Lesson ${lesson.lessonId}: empty progressKey.');
    }
    if (!lesson.title.isValid) {
      errors.add('Lesson ${lesson.lessonId}: title must have non-empty id/en.');
    }
    if (lesson.starSessions.isEmpty) {
      errors.add('Lesson ${lesson.lessonId}: starSessions cannot be empty.');
      return errors;
    }

    final Set<String> seenExerciseIds = <String>{};
    final Set<int> seenTiers = <int>{};

    for (final session in lesson.starSessions) {
      if (!seenTiers.add(session.starTier)) {
        errors.add(
          'Lesson ${lesson.lessonId}: duplicate starTier ${session.starTier}.',
        );
      }

      int gradedCount = 0;
      int introVocabCount = 0;
      LessonExerciseType? lastGradedType;
      int consecutiveSameType = 0;

      for (final exercise in session.exercises) {
        if (exercise.id.trim().isEmpty) {
          errors.add(
            'Lesson ${lesson.lessonId} tier ${session.starTier}: empty exercise id.',
          );
        } else if (!seenExerciseIds.add(exercise.id)) {
          errors.add('Duplicate exercise id "${exercise.id}".');
        }

        if (exercise.unitId != lesson.unitId) {
          errors.add(
            'Exercise ${exercise.id}: unitId ${exercise.unitId} != lesson.unitId ${lesson.unitId}.',
          );
        }
        if (exercise.lessonId != lesson.lessonId) {
          errors.add(
            'Exercise ${exercise.id}: lessonId "${exercise.lessonId}" != "${lesson.lessonId}".',
          );
        }

        if (exercise.isGraded) {
          gradedCount++;
          if (exercise.type == lastGradedType) {
            consecutiveSameType++;
            if (consecutiveSameType >= 3) {
              errors.add(
                'Lesson ${lesson.lessonId} tier ${session.starTier}: 3+ consecutive "${exercise.type.storageKey}" items around ${exercise.id}.',
              );
            }
          } else {
            lastGradedType = exercise.type;
            consecutiveSameType = 1;
          }
        } else if (exercise.type == LessonExerciseType.introCard &&
            exercise.introItems != null) {
          introVocabCount += exercise.introItems!.length;
        }

        errors.addAll(validateExercise(exercise));
      }

      if (introVocabCount > maxIntroItemsPerSession) {
        errors.add(
          'Lesson ${lesson.lessonId} tier ${session.starTier}: $introVocabCount intro vocab items exceeds max $maxIntroItemsPerSession.',
        );
      }

      if (gradedCount < minGradedExercisesPerSession ||
          gradedCount > maxGradedExercisesPerSession) {
        errors.add(
          'Lesson ${lesson.lessonId} tier ${session.starTier}: gradedCount=$gradedCount must be between $minGradedExercisesPerSession and $maxGradedExercisesPerSession.',
        );
      }
    }

    return errors;
  }

  /// Validates a single [LessonExercise] regardless of session length.
  static List<String> validateExercise(LessonExercise exercise) {
    final List<String> errors = [];
    final String tag = 'Exercise ${exercise.id} (${exercise.type.storageKey})';

    if (!exercise.isGraded) {
      if (exercise.jlptType != null) {
        errors.add('$tag: ungraded intro card must have jlptType == null.');
      }

      if (exercise.type == LessonExerciseType.introCard) {
        final items = exercise.introItems;
        if (items == null || items.isEmpty || items.length > maxIntroItemsPerSession) {
          errors.add(
            '$tag: introItems must contain 1..$maxIntroItemsPerSession items.',
          );
        } else {
          for (final item in items) {
            if (item.kana.trim().isEmpty || item.romaji.trim().isEmpty) {
              errors.add('$tag: VocabIntroItem requires non-empty kana & romaji.');
            }
            if (!item.meaning.isValid) {
              errors.add('$tag: VocabIntroItem "${item.kana}" requires bilingual meaning.');
            }
          }
        }
      } else if (exercise.type == LessonExerciseType.grammarTip) {
        final tip = exercise.grammarTip;
        if (tip == null) {
          errors.add('$tag: missing grammarTip payload.');
        } else {
          if (!tip.title.isValid ||
              !tip.summary.isValid ||
              tip.exampleJp.trim().isEmpty ||
              !tip.exampleMeaning.isValid) {
            errors.add('$tag: grammarTip has empty title, summary, or example.');
          }
        }
      }
      return errors;
    }

    // Graded item checks
    if (exercise.jlptType == null) {
      errors.add('$tag: graded exercise must specify jlptType.');
    }
    if (exercise.explanation == null || !exercise.explanation!.isValid) {
      errors.add('$tag: graded exercise must have bilingual 1-line explanation.');
    }

    if (exercise.type.usesFourOptions) {
      final opts = exercise.options;
      if (opts == null || opts.length != 4) {
        errors.add('$tag: must define exactly 4 options.');
      } else {
        if (exercise.correctOptionIndex == null ||
            exercise.correctOptionIndex! < 0 ||
            exercise.correctOptionIndex! >= 4) {
          errors.add('$tag: correctOptionIndex must be in 0..3.');
        }

        final Set<String> idTexts = <String>{};
        final Set<String> enTexts = <String>{};
        for (final opt in opts) {
          final String idVal = opt.displayText('id').trim();
          final String enVal = opt.displayText('en').trim();
          if (idVal.isEmpty || enVal.isEmpty) {
            errors.add('$tag: option has empty display text.');
          }
          if (!idTexts.add(idVal)) {
            errors.add('$tag: duplicate option in ID locale "$idVal".');
          }
          if (!enTexts.add(enVal)) {
            errors.add('$tag: duplicate option in EN locale "$enVal".');
          }

          if ((exercise.type == LessonExerciseType.kanjiReading ||
                  exercise.type == LessonExerciseType.orthography ||
                  exercise.type == LessonExerciseType.fillBlank ||
                  exercise.type == LessonExerciseType.dialogBlank) &&
              !opt.isJapanese) {
            errors.add(
              '$tag: options for ${exercise.type.storageKey} must use Japanese script (LessonChoiceOption.jp).',
            );
          }
        }
      }
    }

    switch (exercise.type) {
      case LessonExerciseType.chooseMeaning:
        if (exercise.promptJp == null || exercise.promptJp!.trim().isEmpty) {
          errors.add('$tag: chooseMeaning requires non-empty promptJp.');
        }
      case LessonExerciseType.kanjiReading:
        if (exercise.promptJp == null || exercise.promptJp!.trim().isEmpty) {
          errors.add('$tag: kanjiReading requires non-empty promptJp.');
        }
        if ((exercise.promptKana != null &&
                exercise.promptKana!.trim().isNotEmpty) ||
            (exercise.promptRomaji != null &&
                exercise.promptRomaji!.trim().isNotEmpty)) {
          errors.add(
            '$tag: kanjiReading must not populate promptKana or promptRomaji (spoils reading).',
          );
        }
      case LessonExerciseType.orthography:
        final bool hasJpPrompt =
            exercise.promptJp != null && exercise.promptJp!.trim().isNotEmpty;
        final bool hasTextPrompt =
            exercise.promptText != null && exercise.promptText!.isValid;
        if (!hasJpPrompt && !hasTextPrompt) {
          errors.add('$tag: orthography requires promptJp or promptText.');
        }
      case LessonExerciseType.fillBlank:
        if (exercise.promptJp == null ||
            (!exercise.promptJp!.contains('（') &&
                !exercise.promptJp!.contains('＿') &&
                !exercise.promptJp!.contains('___'))) {
          errors.add('$tag: fillBlank promptJp must contain a blank marker.');
        }
      case LessonExerciseType.wordBank:
        final wb = exercise.wordBank;
        if (wb == null) {
          errors.add('$tag: missing wordBank payload.');
        } else {
          if (!wb.promptMeaning.isValid) {
            errors.add('$tag: wordBank requires bilingual promptMeaning.');
          }
          if (wb.correctSequence.length < 2) {
            errors.add('$tag: wordBank correctSequence must have >= 2 tokens.');
          }
          if (wb.starSlotIndex != null &&
              (wb.starSlotIndex! < 0 ||
                  wb.starSlotIndex! >= wb.correctSequence.length)) {
            errors.add('$tag: starSlotIndex out of range.');
          }
          final Set<String> tokenIds = <String>{};
          for (final token in [...wb.correctSequence, ...wb.distractors]) {
            if (token.id.trim().isEmpty || token.surfaceJp.trim().isEmpty) {
              errors.add('$tag: wordBank token has empty id or surfaceJp.');
            }
            if (!tokenIds.add(token.id)) {
              errors.add('$tag: duplicate wordBank token id "${token.id}".');
            }
          }
        }
      case LessonExerciseType.matchPairs:
        final pairs = exercise.matchPairs;
        if (pairs == null || pairs.length < 4 || pairs.length > 5) {
          errors.add('$tag: matchPairs must contain 4..5 pairs.');
        } else {
          final Set<String> ids = <String>{};
          final Set<String> lefts = <String>{};
          final Set<String> rightsId = <String>{};
          final Set<String> rightsEn = <String>{};
          for (final p in pairs) {
            if (!ids.add(p.id)) {
              errors.add('$tag: duplicate matchPair id "${p.id}".');
            }
            if (p.leftJp.trim().isEmpty || !lefts.add(p.leftJp.trim())) {
              errors.add('$tag: empty or duplicate leftJp "${p.leftJp}".');
            }
            final String rId = p.rightDisplayText('id').trim();
            final String rEn = p.rightDisplayText('en').trim();
            if (rId.isEmpty || rEn.isEmpty) {
              errors.add('$tag: matchPair "${p.id}" has empty right text.');
            }
            if (!rightsId.add(rId)) {
              errors.add('$tag: duplicate matchPair right text (ID) "$rId".');
            }
            if (!rightsEn.add(rEn)) {
              errors.add('$tag: duplicate matchPair right text (EN) "$rEn".');
            }
          }
        }
      case LessonExerciseType.dialogBlank:
        final turns = exercise.dialogTurns;
        if (turns == null || turns.length < 2 || turns.length > 3) {
          errors.add('$tag: dialogBlank must contain 2..3 dialogTurns.');
        } else {
          final bool hasBlank = turns.any(
            (t) =>
                t.textJp.contains('（') ||
                t.textJp.contains('＿') ||
                t.textJp.contains('___'),
          );
          if (!hasBlank) {
            errors.add('$tag: dialogBlank must include a blank marker in a turn.');
          }
        }
      case LessonExerciseType.miniReading:
        if (exercise.readingPassage == null ||
            exercise.readingPassage!.bodyJp.trim().isEmpty) {
          errors.add('$tag: miniReading requires non-empty readingPassage.');
        }
        final bool hasQuestion =
            (exercise.promptText != null && exercise.promptText!.isValid) ||
                (exercise.promptJp != null &&
                    exercise.promptJp!.trim().isNotEmpty);
        if (!hasQuestion) {
          errors.add('$tag: miniReading requires a question prompt.');
        }
      case LessonExerciseType.infoReading:
        if (exercise.infoTable == null || exercise.infoTable!.rows.isEmpty) {
          errors.add('$tag: infoReading requires non-empty infoTable.');
        }
        final bool hasInfoQuestion =
            (exercise.promptText != null && exercise.promptText!.isValid) ||
                (exercise.promptJp != null &&
                    exercise.promptJp!.trim().isNotEmpty);
        if (!hasInfoQuestion) {
          errors.add('$tag: infoReading requires a question prompt.');
        }
      case LessonExerciseType.introCard:
      case LessonExerciseType.grammarTip:
        break;
    }

    return errors;
  }

  /// Validates a [UnitQuizDefinition] (10 mixed JLPT-format questions).
  static List<String> validateUnitQuiz(UnitQuizDefinition quiz) {
    final List<String> errors = [];

    if (quiz.quizId.trim().isEmpty) {
      errors.add('UnitQuiz has empty quizId.');
    }
    if (quiz.targetQuestionCount != 10) {
      errors.add(
        'UnitQuiz ${quiz.quizId}: targetQuestionCount must be 10 (got ${quiz.targetQuestionCount}).',
      );
    }
    if (quiz.questions.length < quiz.targetQuestionCount) {
      errors.add(
        'UnitQuiz ${quiz.quizId}: has ${quiz.questions.length} questions, needs >= ${quiz.targetQuestionCount}.',
      );
    }

    final Set<String> seenIds = <String>{};
    for (final q in quiz.questions) {
      if (q.id.trim().isEmpty || !seenIds.add(q.id)) {
        errors.add('UnitQuiz ${quiz.quizId}: empty or duplicate question id "${q.id}".');
      }
      if (q.options.length != 4) {
        errors.add('UnitQuiz question ${q.id}: must have 4 options.');
      } else {
        final Set<String> distinct = q.options.map((o) => o.trim()).toSet();
        if (distinct.length != 4 || distinct.contains('')) {
          errors.add('UnitQuiz question ${q.id}: options must be 4 distinct non-empty strings.');
        }
      }
      if (q.explanationId.trim().isEmpty || q.explanationEn.trim().isEmpty) {
        errors.add('UnitQuiz question ${q.id}: requires bilingual explanationId & explanationEn.');
      }
      if (q.type == ExamQuestionType.sentenceStar && q.starSentence == null) {
        errors.add('UnitQuiz question ${q.id}: sentenceStar requires starSentence.');
      }
      if (q.type.requiresPassage) {
        if (q.passageId == null || !quiz.passages.containsKey(q.passageId)) {
          errors.add(
            'UnitQuiz question ${q.id}: missing passage "${q.passageId}" in quiz.passages.',
          );
        }
      }
    }

    return errors;
  }
}
