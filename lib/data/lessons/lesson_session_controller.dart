import 'dart:math';
import 'package:flutter/foundation.dart';
import 'lesson_models.dart';

/// Lifecycle phase of the active step in a lesson or Unit Quiz session.
enum LessonStepPhase {
  answering,
  feedback,
  completed,
}

/// Result snapshot produced when checking or skipping a graded step.
class LessonFeedbackSnapshot {
  final String exerciseId;
  final bool isCorrect;
  final bool wasSkipped;
  final bool shouldDeductHeart;
  final bool queuedForRetry;
  final BilingualText? explanation;
  final String Function(String langCode) _correctAnswerBuilder;

  const LessonFeedbackSnapshot({
    required this.exerciseId,
    required this.isCorrect,
    required this.wasSkipped,
    required this.shouldDeductHeart,
    required this.queuedForRetry,
    required this.explanation,
    required String Function(String langCode) correctAnswerBuilder,
  }) : _correctAnswerBuilder = correctAnswerBuilder;

  String correctAnswerForLang(String langCode) =>
      _correctAnswerBuilder(langCode);
}

/// Materialized exercise step with shuffled options / word chips / pair columns.
class MaterializedLessonStep {
  final LessonExercise exercise;
  final bool isRetry;
  final List<LessonChoiceOption> displayedOptions;
  final int? displayedCorrectOptionIndex;
  final List<WordBankToken> displayedWordPool;
  final List<MatchPairItem> leftMatchItems;
  final List<MatchPairItem> rightMatchItems;

  const MaterializedLessonStep({
    required this.exercise,
    required this.isRetry,
    this.displayedOptions = const [],
    this.displayedCorrectOptionIndex,
    this.displayedWordPool = const [],
    this.leftMatchItems = const [],
    this.rightMatchItems = const [],
  });
}

/// Reactive session engine driving scaffolded MIRAIku lessons (Units 1–4).
///
/// Enforces:
/// - Authored scaffolding order (intro/grammar cards before practice; never shuffled).
/// - Tap-only interaction state for all 11 exercise types.
/// - `"Lompati"` (Skip): counts as wrong without deducting a heart, shows answer + explanation.
/// - Wrong answer: signals 1 heart deduction, shows answer + 1-line explanation.
/// - Maximum 1 retry at the end of the lesson for wrong or skipped items.
class LessonSessionController extends ChangeNotifier {
  final bool isReplay;
  final Random _random;
  final List<MaterializedLessonStep> _queue = [];
  final Set<String> _retriedExerciseIds = <String>{};
  final List<VocabIntroItem> _learnedVocab = [];

  late final int _originalGradedCount;
  late final int _initialQueueLength;

  int _currentIndex = 0;
  int _completedSteps = 0;
  double _maxProgress = 0.0;

  int _score = 0;
  int _firstTryCorrectCount = 0;
  int _totalGradedAttempts = 0;
  int _totalCorrectAttempts = 0;

  LessonStepPhase _phase = LessonStepPhase.answering;
  LessonFeedbackSnapshot? _lastFeedback;

  // --- Active Step Selection State ---
  int? _selectedOptionIndex;
  final List<WordBankToken> _selectedWordTokens = [];
  String? _pendingLeftMatchId;
  String? _pendingRightMatchId;
  final Map<String, String> _linkedPairs = {};

  LessonSessionController({
    required List<LessonExercise> exercises,
    this.isReplay = false,
    Random? random,
  })  : assert(exercises.isNotEmpty, 'Lesson exercises cannot be empty'),
        _random = random ?? Random() {
    final Set<String> seenVocabKeys = <String>{};
    int gradedCount = 0;

    for (final exercise in exercises) {
      if (exercise.isGraded) {
        gradedCount++;
      }
      if (exercise.type == LessonExerciseType.introCard &&
          exercise.introItems != null) {
        for (final item in exercise.introItems!) {
          final String dedupKey = '${item.kanji ?? ''}|${item.kana}';
          if (seenVocabKeys.add(dedupKey)) {
            _learnedVocab.add(item);
          }
        }
      }
      _queue.add(_materialize(exercise, isRetry: false));
    }

    _originalGradedCount = gradedCount;
    _initialQueueLength = _queue.length;
  }

  // --- Getters ---
  LessonStepPhase get phase => _phase;
  bool get isCompleted => _phase == LessonStepPhase.completed;
  int get currentIndex => _currentIndex;
  int get totalSteps => _queue.length;
  int get initialStepCount => _initialQueueLength;
  int get originalGradedCount => _originalGradedCount;
  int get score => _score;
  int get firstTryCorrectCount => _firstTryCorrectCount;
  int get totalGradedAttempts => _totalGradedAttempts;
  int get totalCorrectAttempts => _totalCorrectAttempts;
  int get retriedCount => _retriedExerciseIds.length;

  /// Smooth monotonic progress `[0.0 .. 1.0]` that never regresses when retry
  /// items are queued at the end.
  double get progress {
    if (_phase == LessonStepPhase.completed) return 1.0;
    if (_queue.isEmpty) return 0.0;
    final double raw = (_completedSteps / _queue.length).clamp(0.0, 1.0);
    return raw > _maxProgress ? raw : _maxProgress;
  }

  /// Preserves existing MIRAIku XP rule (`!isReplay ? score * 25 : 0`).
  int get xpEarned => isReplay ? 0 : _score * 25;

  /// Overall attempt accuracy percentage (`0..100`).
  int get accuracyPercent {
    if (_totalGradedAttempts == 0) return 100;
    return ((_totalCorrectAttempts / _totalGradedAttempts) * 100)
        .round()
        .clamp(0, 100);
  }

  List<VocabIntroItem> get learnedVocab => List.unmodifiable(_learnedVocab);

  MaterializedLessonStep get currentStep => _queue[_currentIndex];
  LessonExercise get currentExercise => currentStep.exercise;
  LessonFeedbackSnapshot? get lastFeedback => _lastFeedback;

  int? get selectedOptionIndex => _selectedOptionIndex;
  List<WordBankToken> get selectedWordTokens =>
      List.unmodifiable(_selectedWordTokens);
  String? get pendingLeftMatchId => _pendingLeftMatchId;
  String? get pendingRightMatchId => _pendingRightMatchId;
  Map<String, String> get linkedPairs => Map.unmodifiable(_linkedPairs);

  bool isWordTokenSelected(String tokenId) =>
      _selectedWordTokens.any((t) => t.id == tokenId);

  bool get canSkip =>
      _phase == LessonStepPhase.answering && currentExercise.isGraded;

  bool get canCheck {
    if (_phase != LessonStepPhase.answering) return false;
    final exercise = currentExercise;
    if (!exercise.isGraded) return true;

    if (exercise.type.usesFourOptions) {
      return _selectedOptionIndex != null;
    }

    switch (exercise.type) {
      case LessonExerciseType.wordBank:
        final config = exercise.wordBank;
        if (config == null) return false;
        if (config.hasStarSlot) {
          return _selectedWordTokens.length == config.correctSequence.length;
        }
        return _selectedWordTokens.isNotEmpty;
      case LessonExerciseType.matchPairs:
        return currentStep.leftMatchItems.isNotEmpty &&
            _linkedPairs.length == currentStep.leftMatchItems.length;
      default:
        return false;
    }
  }

  // --- User Selection Mutations ---
  void selectOption(int index) {
    if (_phase != LessonStepPhase.answering) return;
    if (!currentExercise.type.usesFourOptions) return;
    if (index < 0 || index >= currentStep.displayedOptions.length) return;
    if (_selectedOptionIndex == index) return;
    _selectedOptionIndex = index;
    notifyListeners();
  }

  void tapWordPoolToken(WordBankToken token) {
    if (_phase != LessonStepPhase.answering) return;
    if (currentExercise.type != LessonExerciseType.wordBank) return;
    final existingIdx = _selectedWordTokens.indexWhere((t) => t.id == token.id);
    if (existingIdx >= 0) {
      _selectedWordTokens.removeAt(existingIdx);
      notifyListeners();
      return;
    }
    final config = currentExercise.wordBank;
    if (config != null &&
        config.hasStarSlot &&
        _selectedWordTokens.length >= config.correctSequence.length) {
      return;
    }
    _selectedWordTokens.add(token);
    notifyListeners();
  }

  void removeSelectedWordTokenAt(int index) {
    if (_phase != LessonStepPhase.answering) return;
    if (index < 0 || index >= _selectedWordTokens.length) return;
    _selectedWordTokens.removeAt(index);
    notifyListeners();
  }

  void tapLeftMatchItem(String leftId) {
    if (_phase != LessonStepPhase.answering) return;
    if (currentExercise.type != LessonExerciseType.matchPairs) return;

    if (_linkedPairs.containsKey(leftId)) {
      _linkedPairs.remove(leftId);
      _pendingLeftMatchId = null;
      notifyListeners();
      return;
    }

    if (_pendingRightMatchId != null) {
      _removeExistingLinkToRight(_pendingRightMatchId!);
      _linkedPairs[leftId] = _pendingRightMatchId!;
      _pendingLeftMatchId = null;
      _pendingRightMatchId = null;
      notifyListeners();
      return;
    }

    _pendingLeftMatchId = (_pendingLeftMatchId == leftId) ? null : leftId;
    notifyListeners();
  }

  void tapRightMatchItem(String rightId) {
    if (_phase != LessonStepPhase.answering) return;
    if (currentExercise.type != LessonExerciseType.matchPairs) return;

    final String? linkedLeft = _findLinkedLeftForRight(rightId);
    if (linkedLeft != null && _pendingLeftMatchId == null) {
      _linkedPairs.remove(linkedLeft);
      _pendingRightMatchId = null;
      notifyListeners();
      return;
    }

    if (_pendingLeftMatchId != null) {
      _removeExistingLinkToRight(rightId);
      _linkedPairs[_pendingLeftMatchId!] = rightId;
      _pendingLeftMatchId = null;
      _pendingRightMatchId = null;
      notifyListeners();
      return;
    }

    _pendingRightMatchId = (_pendingRightMatchId == rightId) ? null : rightId;
    notifyListeners();
  }

  // --- Grading, Skip & Progression ---

  /// Advances ungraded intro/tip steps directly, or evaluates the active
  /// graded exercise and transitions to [LessonStepPhase.feedback].
  LessonFeedbackSnapshot? submitOrAdvance() {
    if (_phase != LessonStepPhase.answering) return null;

    if (!currentExercise.isGraded) {
      _advanceToNextStep();
      return null;
    }

    if (!canCheck) return null;

    final bool isCorrect = _evaluateCurrentSelection();
    return _finalizeGradedAttempt(
      isCorrect: isCorrect,
      wasSkipped: false,
    );
  }

  /// Skips the current graded item (`Lompati`): counts as wrong, does NOT
  /// deduct a heart, reveals the correct answer + explanation, and queues
  /// 1 retry at the end if not already retried.
  LessonFeedbackSnapshot? skipCurrent() {
    if (!canSkip) return null;
    return _finalizeGradedAttempt(
      isCorrect: false,
      wasSkipped: true,
    );
  }

  /// Continues from [LessonStepPhase.feedback] to the next step or completion.
  void continueAfterFeedback() {
    if (_phase != LessonStepPhase.feedback) return;
    _advanceToNextStep();
  }

  LessonFeedbackSnapshot _finalizeGradedAttempt({
    required bool isCorrect,
    required bool wasSkipped,
  }) {
    final step = currentStep;
    final exercise = step.exercise;

    _totalGradedAttempts++;
    if (isCorrect) {
      _totalCorrectAttempts++;
      _score = (_score + 1).clamp(0, _originalGradedCount);
      if (!step.isRetry) {
        _firstTryCorrectCount++;
      }
    }

    bool queuedRetry = false;
    if (!isCorrect && !_retriedExerciseIds.contains(exercise.id)) {
      _retriedExerciseIds.add(exercise.id);
      _queue.add(_materialize(exercise, isRetry: true));
      queuedRetry = true;
    }

    final snapshot = LessonFeedbackSnapshot(
      exerciseId: exercise.id,
      isCorrect: isCorrect,
      wasSkipped: wasSkipped,
      shouldDeductHeart: !isCorrect && !wasSkipped,
      queuedForRetry: queuedRetry,
      explanation: exercise.explanation,
      correctAnswerBuilder: (langCode) =>
          _formatCorrectAnswer(step, langCode),
    );

    _lastFeedback = snapshot;
    _phase = LessonStepPhase.feedback;
    notifyListeners();
    return snapshot;
  }

  void _advanceToNextStep() {
    _completedSteps++;
    final double candidateProgress =
        (_completedSteps / _queue.length).clamp(0.0, 1.0);
    if (candidateProgress > _maxProgress) {
      _maxProgress = candidateProgress;
    }

    _clearStepSelection();

    if (_currentIndex < _queue.length - 1) {
      _currentIndex++;
      _phase = LessonStepPhase.answering;
    } else {
      _phase = LessonStepPhase.completed;
      _maxProgress = 1.0;
    }
    notifyListeners();
  }

  void _clearStepSelection() {
    _selectedOptionIndex = null;
    _selectedWordTokens.clear();
    _pendingLeftMatchId = null;
    _pendingRightMatchId = null;
    _linkedPairs.clear();
    _lastFeedback = null;
  }

  bool _evaluateCurrentSelection() {
    final step = currentStep;
    final exercise = step.exercise;

    if (exercise.type.usesFourOptions) {
      return _selectedOptionIndex != null &&
          _selectedOptionIndex == step.displayedCorrectOptionIndex;
    }

    switch (exercise.type) {
      case LessonExerciseType.wordBank:
        final config = exercise.wordBank!;
        final String userJoined =
            _selectedWordTokens.map((t) => t.surfaceJp).join();
        return userJoined == config.canonicalJoinedAnswer;
      case LessonExerciseType.matchPairs:
        if (_linkedPairs.length != step.leftMatchItems.length) return false;
        for (final entry in _linkedPairs.entries) {
          if (entry.key != entry.value) return false;
        }
        return true;
      default:
        return false;
    }
  }

  String _formatCorrectAnswer(MaterializedLessonStep step, String langCode) {
    final exercise = step.exercise;
    if (exercise.type.usesFourOptions) {
      final int idx = step.displayedCorrectOptionIndex ?? 0;
      if (idx >= 0 && idx < step.displayedOptions.length) {
        return step.displayedOptions[idx].displayText(langCode);
      }
      return '';
    }

    switch (exercise.type) {
      case LessonExerciseType.wordBank:
        final config = exercise.wordBank!;
        final String fullSentence = [
          if (config.prefixJp != null) config.prefixJp!,
          ...config.correctSequence.map((t) => t.surfaceJp),
          if (config.suffixJp != null) config.suffixJp!,
        ].join(' ');
        if (config.hasStarSlot) {
          final int starIdx = config.starSlotIndex!;
          final String starWord = config.correctSequence[starIdx].surfaceJp;
          return '$fullSentence (★ = $starWord)';
        }
        return fullSentence;
      case LessonExerciseType.matchPairs:
        return step.leftMatchItems
            .map((p) => '${p.leftJp} = ${p.rightDisplayText(langCode)}')
            .join(' · ');
      default:
        return '';
    }
  }

  MaterializedLessonStep _materialize(
    LessonExercise exercise, {
    required bool isRetry,
  }) {
    if (exercise.type.usesFourOptions && exercise.options != null) {
      final List<int> order =
          List<int>.generate(exercise.options!.length, (i) => i)
            ..shuffle(_random);
      final List<LessonChoiceOption> shuffled = [
        for (final idx in order) exercise.options![idx],
      ];
      final int mappedCorrect =
          order.indexOf(exercise.correctOptionIndex ?? 0);
      return MaterializedLessonStep(
        exercise: exercise,
        isRetry: isRetry,
        displayedOptions: shuffled,
        displayedCorrectOptionIndex: mappedCorrect >= 0 ? mappedCorrect : 0,
      );
    }

    if (exercise.type == LessonExerciseType.wordBank &&
        exercise.wordBank != null) {
      final List<WordBankToken> pool = [
        ...exercise.wordBank!.correctSequence,
        ...exercise.wordBank!.distractors,
      ]..shuffle(_random);
      return MaterializedLessonStep(
        exercise: exercise,
        isRetry: isRetry,
        displayedWordPool: pool,
      );
    }

    if (exercise.type == LessonExerciseType.matchPairs &&
        exercise.matchPairs != null) {
      final List<MatchPairItem> left = List<MatchPairItem>.from(
        exercise.matchPairs!,
      );
      final List<MatchPairItem> right = List<MatchPairItem>.from(
        exercise.matchPairs!,
      )..shuffle(_random);
      if (right.length > 1 && _hasIdenticalPairOrder(left, right)) {
        final first = right.removeAt(0);
        right.add(first);
      }
      return MaterializedLessonStep(
        exercise: exercise,
        isRetry: isRetry,
        leftMatchItems: left,
        rightMatchItems: right,
      );
    }

    return MaterializedLessonStep(
      exercise: exercise,
      isRetry: isRetry,
    );
  }

  bool _hasIdenticalPairOrder(
    List<MatchPairItem> left,
    List<MatchPairItem> right,
  ) {
    if (left.length != right.length) return false;
    for (int i = 0; i < left.length; i++) {
      if (left[i].id != right[i].id) return false;
    }
    return true;
  }

  String? _findLinkedLeftForRight(String rightId) {
    for (final entry in _linkedPairs.entries) {
      if (entry.value == rightId) return entry.key;
    }
    return null;
  }

  void _removeExistingLinkToRight(String rightId) {
    final String? existingLeft = _findLinkedLeftForRight(rightId);
    if (existingLeft != null) {
      _linkedPairs.remove(existingLeft);
    }
  }
}
