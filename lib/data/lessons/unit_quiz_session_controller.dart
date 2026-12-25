import 'dart:math';
import 'package:flutter/foundation.dart';
import '../simulation/simulation_models.dart';
import 'lesson_models.dart';
import 'lesson_session_controller.dart';

/// Instant feedback snapshot for a single Unit Quiz question.
class UnitQuizFeedbackSnapshot {
  final String questionId;
  final bool isCorrect;
  final bool wasSkipped;
  final bool shouldDeductHeart;
  final int correctOptionIndex;
  final String correctOptionText;
  final BilingualText explanation;

  const UnitQuizFeedbackSnapshot({
    required this.questionId,
    required this.isCorrect,
    required this.wasSkipped,
    required this.shouldDeductHeart,
    required this.correctOptionIndex,
    required this.correctOptionText,
    required this.explanation,
  });
}

/// Session controller for a Unit Quiz (final node of each unit).
///
/// Selects 10 mixed JLPT-format [GeneratedExamQuestion] items from the unit's
/// [UnitQuizDefinition], runs **without a countdown timer**, and provides
/// instant check/skip feedback using the same components as Simulation.
class UnitQuizSessionController extends ChangeNotifier {
  final UnitQuizDefinition definition;
  final bool isReplay;
  final Random _random;

  late final List<GeneratedExamQuestion> _questions;

  int _currentIndex = 0;
  int _score = 0;
  int? _selectedOptionIndex;
  LessonStepPhase _phase = LessonStepPhase.answering;
  UnitQuizFeedbackSnapshot? _lastFeedback;

  UnitQuizSessionController({
    required this.definition,
    bool includeNeedsReview = true,
    this.isReplay = false,
    Random? random,
  }) : _random = random ?? Random() {
    _questions = _selectAndMaterializeQuestions(
      includeNeedsReview: includeNeedsReview,
    );
  }

  // --- Getters ---
  List<GeneratedExamQuestion> get questions => List.unmodifiable(_questions);
  int get totalQuestions => _questions.length;
  int get currentIndex => _currentIndex;
  int get score => _score;
  int? get selectedOptionIndex => _selectedOptionIndex;
  LessonStepPhase get phase => _phase;
  bool get isCompleted => _phase == LessonStepPhase.completed;
  UnitQuizFeedbackSnapshot? get lastFeedback => _lastFeedback;

  GeneratedExamQuestion get currentQuestion => _questions[_currentIndex];

  ExamPassage? get currentPassage {
    final String? pid = currentQuestion.passageId;
    if (pid == null) return null;
    return definition.passages[pid];
  }

  double get progress {
    if (_phase == LessonStepPhase.completed) return 1.0;
    if (_questions.isEmpty) return 0.0;
    return (_currentIndex / _questions.length).clamp(0.0, 1.0);
  }

  int get xpEarned => isReplay ? 0 : _score * 25;

  int get accuracyPercent {
    if (_questions.isEmpty) return 100;
    return ((_score / _questions.length) * 100).round().clamp(0, 100);
  }

  bool get canSkip => _phase == LessonStepPhase.answering;
  bool get canCheck =>
      _phase == LessonStepPhase.answering && _selectedOptionIndex != null;

  // --- Actions ---
  void selectOption(int index) {
    if (_phase != LessonStepPhase.answering) return;
    if (index < 0 || index >= 4) return;
    if (_selectedOptionIndex == index) return;
    _selectedOptionIndex = index;
    notifyListeners();
  }

  UnitQuizFeedbackSnapshot? submitAnswer() {
    if (!canCheck) return null;
    final bool isCorrect =
        _selectedOptionIndex == currentQuestion.correctAnswerIndex;
    return _finalizeQuestion(
      isCorrect: isCorrect,
      wasSkipped: false,
    );
  }

  UnitQuizFeedbackSnapshot? skipCurrent() {
    if (!canSkip) return null;
    return _finalizeQuestion(
      isCorrect: false,
      wasSkipped: true,
    );
  }

  void continueAfterFeedback() {
    if (_phase != LessonStepPhase.feedback) return;
    _selectedOptionIndex = null;
    _lastFeedback = null;

    if (_currentIndex < _questions.length - 1) {
      _currentIndex++;
      _phase = LessonStepPhase.answering;
    } else {
      _phase = LessonStepPhase.completed;
    }
    notifyListeners();
  }

  UnitQuizFeedbackSnapshot _finalizeQuestion({
    required bool isCorrect,
    required bool wasSkipped,
  }) {
    if (isCorrect) {
      _score++;
    }

    final item = currentQuestion;
    final int correctIdx = item.correctAnswerIndex;
    const List<String> labels = ['A', 'B', 'C', 'D'];
    final String correctText =
        '${labels[correctIdx]}. ${item.shuffledOptions[correctIdx]}';

    final snapshot = UnitQuizFeedbackSnapshot(
      questionId: item.id,
      isCorrect: isCorrect,
      wasSkipped: wasSkipped,
      shouldDeductHeart: !isCorrect && !wasSkipped,
      correctOptionIndex: correctIdx,
      correctOptionText: correctText,
      explanation: BilingualText(
        id: item.question.explanationId,
        en: item.question.explanationEn,
      ),
    );

    _lastFeedback = snapshot;
    _phase = LessonStepPhase.feedback;
    notifyListeners();
    return snapshot;
  }

  List<GeneratedExamQuestion> _selectAndMaterializeQuestions({
    required bool includeNeedsReview,
  }) {
    final List<ExamQuestion> filtered = definition.questions
        .where((q) => includeNeedsReview || !q.needsReview)
        .toList();
    final List<ExamQuestion> pool =
        filtered.length >= definition.targetQuestionCount
            ? filtered
            : List<ExamQuestion>.from(definition.questions);

    // Group standalone items and multi-question passage blocks so passage
    // items always stay contiguous and ordered by passageOrder.
    final List<List<ExamQuestion>> blocks = [];
    final Map<String, List<ExamQuestion>> passageGroups = {};

    for (final q in pool) {
      if (q.passageId == null) {
        blocks.add([q]);
      } else {
        passageGroups.putIfAbsent(q.passageId!, () => []).add(q);
      }
    }

    for (final group in passageGroups.values) {
      group.sort((a, b) => a.passageOrder.compareTo(b.passageOrder));
      blocks.add(group);
    }

    // Separate standalone blocks from passage blocks so standalone items appear
    // before reading/info blocks (natural JLPT Part 1 -> Part 2 flow).
    final List<List<ExamQuestion>> standaloneBlocks =
        blocks.where((b) => b.first.passageId == null).toList()
          ..shuffle(_random);
    final List<List<ExamQuestion>> passageBlocks =
        blocks.where((b) => b.first.passageId != null).toList()
          ..shuffle(_random);

    final int target = definition.targetQuestionCount;
    final List<ExamQuestion> chosenPassageItems = [];
    for (final block in passageBlocks) {
      // Reserve room for standalone variety while including passage blocks.
      if (chosenPassageItems.length + block.length <= (target ~/ 2).clamp(2, target)) {
        chosenPassageItems.addAll(block);
      }
    }

    final List<ExamQuestion> chosen = [];
    for (final block in standaloneBlocks) {
      if (chosen.length + chosenPassageItems.length + block.length <= target) {
        chosen.addAll(block);
      }
    }
    chosen.addAll(chosenPassageItems);

    // Top up if needed from any remaining standalone blocks.
    if (chosen.length < target) {
      final Set<String> usedIds = chosen.map((q) => q.id).toSet();
      for (final q in pool) {
        if (chosen.length >= target) break;
        if (usedIds.add(q.id)) {
          chosen.add(q);
        }
      }
    }

    final List<GeneratedExamQuestion> materialized = [];
    for (int i = 0; i < chosen.length; i++) {
      final q = chosen[i];
      final List<int> order = [0, 1, 2, 3]..shuffle(_random);
      final List<String> shuffledOptions = [
        for (final idx in order) q.options[idx],
      ];
      final int mappedCorrect = order.indexOf(q.correctAnswerIndex);

      materialized.add(
        GeneratedExamQuestion(
          question: q,
          shuffledOptions: shuffledOptions,
          correctAnswerIndex: mappedCorrect >= 0 ? mappedCorrect : 0,
          optionOrder: order,
          examIndex: i,
          sectionIndex: i,
        ),
      );
    }

    return materialized;
  }
}
