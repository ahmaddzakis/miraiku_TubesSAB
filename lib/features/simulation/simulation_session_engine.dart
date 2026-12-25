import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../../data/simulation/exam_config.dart';
import '../../data/simulation/simulation_models.dart';
import '../../data/simulation/simulation_scorer.dart';

/// Lifecycle phase of an active two-part JLPT N5 written simulation session.
enum ExamSessionPhase {
  /// Part 1: Vocabulary (文字・語彙) — 20-minute deadline timer.
  part1('part1'),

  /// One-way pause screen after Part 1 finishes and before Part 2 begins.
  transition1To2('transition_1_to_2'),

  /// Part 2: Grammar & Reading (文法・読解) — 40-minute deadline timer.
  part2('part2'),

  /// Exam finished (manual submit or Part 2 timeout); ready for grading.
  completed('completed');

  final String storageKey;

  const ExamSessionPhase(this.storageKey);

  static ExamSessionPhase fromStorageKey(String? key) {
    for (final value in ExamSessionPhase.values) {
      if (value.storageKey == key) return value;
    }
    return ExamSessionPhase.part1;
  }
}

/// Snapshot of an in-progress simulation persisted to local storage for
/// uninterrupted resume across backgrounding, screen lock, or app restart.
class ActiveSimulationSession {
  final GeneratedExam exam;
  final ExamSessionPhase phase;

  /// Zero-based question index within the current section (0..24 or 0..34).
  final int currentSectionIndex;

  /// Answers indexed 0..59 matching [GeneratedExam.allQuestions].
  final List<int?> userAnswers;

  /// Zero-based global indices (0..59) flagged as doubtful ("Tandai ragu-ragu").
  final Set<int> flaggedIndices;

  final DateTime startedAtUtc;
  final DateTime section1DeadlineUtc;
  final int? section1ElapsedSeconds;

  final DateTime? section2StartedAtUtc;
  final DateTime? section2DeadlineUtc;
  final int? section2ElapsedSeconds;

  final bool part1AutoSubmittedByTimeout;
  final bool part2AutoSubmittedByTimeout;

  /// Always `true` once the 100 XP entry ticket was spent at exam creation so
  /// resuming never deducts XP a second time.
  final bool ticketAlreadyCharged;

  const ActiveSimulationSession({
    required this.exam,
    required this.phase,
    required this.currentSectionIndex,
    required this.userAnswers,
    required this.flaggedIndices,
    required this.startedAtUtc,
    required this.section1DeadlineUtc,
    this.section1ElapsedSeconds,
    this.section2StartedAtUtc,
    this.section2DeadlineUtc,
    this.section2ElapsedSeconds,
    this.part1AutoSubmittedByTimeout = false,
    this.part2AutoSubmittedByTimeout = false,
    this.ticketAlreadyCharged = true,
  });

  factory ActiveSimulationSession.startNew({
    required GeneratedExam exam,
    required DateTime nowUtc,
    bool ticketAlreadyCharged = true,
  }) {
    final DateTime start = nowUtc.toUtc();
    return ActiveSimulationSession(
      exam: exam,
      phase: ExamSessionPhase.part1,
      currentSectionIndex: 0,
      userAnswers: List<int?>.filled(exam.totalQuestions, null),
      flaggedIndices: const <int>{},
      startedAtUtc: start,
      section1DeadlineUtc: start.add(ExamConfig.part1Vocab.duration),
      ticketAlreadyCharged: ticketAlreadyCharged,
    );
  }

  ExamSectionId get activeSection =>
      phase == ExamSessionPhase.part1
          ? ExamSectionId.vocab
          : ExamSectionId.grammarReading;

  ActiveSimulationSession copyWith({
    ExamSessionPhase? phase,
    int? currentSectionIndex,
    List<int?>? userAnswers,
    Set<int>? flaggedIndices,
    int? section1ElapsedSeconds,
    DateTime? section2StartedAtUtc,
    DateTime? section2DeadlineUtc,
    int? section2ElapsedSeconds,
    bool? part1AutoSubmittedByTimeout,
    bool? part2AutoSubmittedByTimeout,
  }) {
    return ActiveSimulationSession(
      exam: exam,
      phase: phase ?? this.phase,
      currentSectionIndex: currentSectionIndex ?? this.currentSectionIndex,
      userAnswers: userAnswers ?? this.userAnswers,
      flaggedIndices: flaggedIndices ?? this.flaggedIndices,
      startedAtUtc: startedAtUtc,
      section1DeadlineUtc: section1DeadlineUtc,
      section1ElapsedSeconds:
          section1ElapsedSeconds ?? this.section1ElapsedSeconds,
      section2StartedAtUtc: section2StartedAtUtc ?? this.section2StartedAtUtc,
      section2DeadlineUtc: section2DeadlineUtc ?? this.section2DeadlineUtc,
      section2ElapsedSeconds:
          section2ElapsedSeconds ?? this.section2ElapsedSeconds,
      part1AutoSubmittedByTimeout:
          part1AutoSubmittedByTimeout ?? this.part1AutoSubmittedByTimeout,
      part2AutoSubmittedByTimeout:
          part2AutoSubmittedByTimeout ?? this.part2AutoSubmittedByTimeout,
      ticketAlreadyCharged: ticketAlreadyCharged,
    );
  }

  Map<String, dynamic> toJson() => {
        'exam': exam.toJson(),
        'phase': phase.storageKey,
        'current_section_index': currentSectionIndex,
        'user_answers': userAnswers,
        'flagged_indices': (flaggedIndices.toList()..sort()),
        'started_at_utc': startedAtUtc.toUtc().toIso8601String(),
        'section1_deadline_utc': section1DeadlineUtc.toUtc().toIso8601String(),
        if (section1ElapsedSeconds != null)
          'section1_elapsed_seconds': section1ElapsedSeconds,
        if (section2StartedAtUtc != null)
          'section2_started_at_utc':
              section2StartedAtUtc!.toUtc().toIso8601String(),
        if (section2DeadlineUtc != null)
          'section2_deadline_utc':
              section2DeadlineUtc!.toUtc().toIso8601String(),
        if (section2ElapsedSeconds != null)
          'section2_elapsed_seconds': section2ElapsedSeconds,
        'part1_auto_submitted': part1AutoSubmittedByTimeout,
        'part2_auto_submitted': part2AutoSubmittedByTimeout,
        'ticket_already_charged': ticketAlreadyCharged,
      };

  factory ActiveSimulationSession.fromJson(Map<String, dynamic> json) {
    final exam = GeneratedExam.fromJson(
      Map<String, dynamic>.from(json['exam'] as Map),
    );
    final rawAnswers = (json['user_answers'] as List?) ?? const [];
    final List<int?> answers = List<int?>.generate(
      exam.totalQuestions,
      (i) => i < rawAnswers.length && rawAnswers[i] != null
          ? (rawAnswers[i] as num).toInt()
          : null,
    );
    final Set<int> flagged = (json['flagged_indices'] as List?)
            ?.whereType<num>()
            .map((e) => e.toInt())
            .where((i) => i >= 0 && i < exam.totalQuestions)
            .toSet() ??
        <int>{};

    final DateTime started =
        DateTime.tryParse(json['started_at_utc']?.toString() ?? '')?.toUtc() ??
            DateTime.now().toUtc();
    final DateTime s1Deadline =
        DateTime.tryParse(json['section1_deadline_utc']?.toString() ?? '')
                ?.toUtc() ??
            started.add(ExamConfig.part1Vocab.duration);

    final phase = ExamSessionPhase.fromStorageKey(json['phase']?.toString());
    final int maxSectionIdx = phase == ExamSessionPhase.part2
        ? math.max(0, exam.part2Questions.length - 1)
        : math.max(0, exam.part1Questions.length - 1);

    return ActiveSimulationSession(
      exam: exam,
      phase: phase,
      currentSectionIndex:
          ((json['current_section_index'] as num?)?.toInt() ?? 0)
              .clamp(0, maxSectionIdx),
      userAnswers: answers,
      flaggedIndices: flagged,
      startedAtUtc: started,
      section1DeadlineUtc: s1Deadline,
      section1ElapsedSeconds:
          (json['section1_elapsed_seconds'] as num?)?.toInt(),
      section2StartedAtUtc: json['section2_started_at_utc'] != null
          ? DateTime.tryParse(json['section2_started_at_utc'].toString())
              ?.toUtc()
          : null,
      section2DeadlineUtc: json['section2_deadline_utc'] != null
          ? DateTime.tryParse(json['section2_deadline_utc'].toString())
              ?.toUtc()
          : null,
      section2ElapsedSeconds:
          (json['section2_elapsed_seconds'] as num?)?.toInt(),
      part1AutoSubmittedByTimeout: json['part1_auto_submitted'] == true,
      part2AutoSubmittedByTimeout: json['part2_auto_submitted'] == true,
      ticketAlreadyCharged: json['ticket_already_charged'] != false,
    );
  }
}

/// Callback invoked whenever a timed section expires or the exam completes.
enum ExamTransitionEvent {
  part1TimedOut,
  part2TimedOut,
}

/// Stateful controller managing the two-section JLPT N5 simulation lifecycle:
/// - Deadline-based timers (`20m` Part 1 + `40m` Part 2, no leftover rollover).
/// - Strict one-way lock from Part 1 to Part 2.
/// - Per-section free navigation & doubtful-question flagging.
/// - Automatic local persistence callback on every state change & periodic tick.
class SimulationSessionController extends ChangeNotifier {
  ActiveSimulationSession _session;
  final DateTime Function() _now;
  final Future<void> Function(ActiveSimulationSession session)? _onPersist;
  final Future<void> Function()? _onClearPersisted;
  final void Function(ExamTransitionEvent event)? _onTransitionEvent;

  Timer? _ticker;
  int _ticksSincePersist = 0;
  bool _disposed = false;

  SimulationSessionController({
    required ActiveSimulationSession initialSession,
    DateTime Function()? now,
    Future<void> Function(ActiveSimulationSession session)? onPersist,
    Future<void> Function()? onClearPersisted,
    void Function(ExamTransitionEvent event)? onTransitionEvent,
  })  : _session = initialSession,
        _now = now ?? (() => DateTime.now().toUtc()),
        _onPersist = onPersist,
        _onClearPersisted = onClearPersisted,
        _onTransitionEvent = onTransitionEvent;

  ActiveSimulationSession get session => _session;
  GeneratedExam get exam => _session.exam;
  ExamSessionPhase get phase => _session.phase;
  int get currentSectionIndex => _session.currentSectionIndex;
  List<int?> get userAnswers => List.unmodifiable(_session.userAnswers);
  Set<int> get flaggedIndices => Set.unmodifiable(_session.flaggedIndices);

  /// Questions belonging to the active section (`part1` or `part2`).
  List<GeneratedExamQuestion> get currentSectionQuestions {
    if (_session.phase == ExamSessionPhase.part2) {
      return _session.exam.part2Questions;
    }
    return _session.exam.part1Questions;
  }

  /// Currently displayed question inside the active section.
  GeneratedExamQuestion get currentQuestion =>
      currentSectionQuestions[_session.currentSectionIndex];

  /// Active passage for [currentQuestion], or `null` for standalone items.
  ExamPassage? get currentPassage => _session.exam.passageFor(currentQuestion);

  /// Active section deadline in UTC, or `null` during transition/completion.
  DateTime? get activeDeadlineUtc {
    switch (_session.phase) {
      case ExamSessionPhase.part1:
        return _session.section1DeadlineUtc;
      case ExamSessionPhase.part2:
        return _session.section2DeadlineUtc;
      case ExamSessionPhase.transition1To2:
      case ExamSessionPhase.completed:
        return null;
    }
  }

  /// Remaining duration derived strictly from deadline minus current clock
  /// (never drifts when the app is backgrounded or screen-locked).
  Duration get remainingTime {
    final deadline = activeDeadlineUtc;
    if (deadline == null) return Duration.zero;
    final diff = deadline.difference(_now().toUtc());
    return diff.isNegative ? Duration.zero : diff;
  }

  int get remainingSeconds => remainingTime.inSeconds;

  /// Total elapsed seconds spent across both sections (capped per section).
  int get totalElapsedSeconds {
    final int s1 = _session.section1ElapsedSeconds ??
        (_session.phase == ExamSessionPhase.part1
            ? _clampedElapsed(
                _session.startedAtUtc,
                ExamConfig.part1Vocab.durationSeconds,
              )
            : ExamConfig.part1Vocab.durationSeconds);

    final int s2;
    if (_session.section2ElapsedSeconds != null) {
      s2 = _session.section2ElapsedSeconds!;
    } else if (_session.phase == ExamSessionPhase.part2 &&
        _session.section2StartedAtUtc != null) {
      s2 = _clampedElapsed(
        _session.section2StartedAtUtc!,
        ExamConfig.part2GrammarReading.durationSeconds,
      );
    } else {
      s2 = 0;
    }

    return s1 + s2;
  }

  /// Number of unanswered questions in [section].
  int unansweredCountInSection(ExamSectionId section) {
    final questions = _session.exam.questionsForSection(section);
    int count = 0;
    for (final q in questions) {
      if (_session.userAnswers[q.examIndex] == null) count++;
    }
    return count;
  }

  /// Number of answered questions in [section].
  int answeredCountInSection(ExamSectionId section) {
    final questions = _session.exam.questionsForSection(section);
    return questions.length - unansweredCountInSection(section);
  }

  /// Returns whether global index [examIndex] is flagged as doubtful.
  bool isFlagged(int examIndex) => _session.flaggedIndices.contains(examIndex);

  /// Returns zero-based section indices (0..24 or 0..34) flagged in [section].
  Set<int> flaggedSectionIndices(ExamSectionId section) {
    final questions = _session.exam.questionsForSection(section);
    return {
      for (final q in questions)
        if (_session.flaggedIndices.contains(q.examIndex)) q.sectionIndex,
    };
  }

  /// Starts the 1-second UI ticker & immediately reconciles deadlines.
  void startTicker() {
    reconcileClock();
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_disposed) return;
      reconcileClock();
      if (_session.phase == ExamSessionPhase.part1 ||
          _session.phase == ExamSessionPhase.part2) {
        _ticksSincePersist++;
        // Periodic safety persistence every 10 seconds even without taps.
        if (_ticksSincePersist >= 10) {
          _ticksSincePersist = 0;
          _persistAsync();
        }
        notifyListeners();
      }
    });
  }

  /// Checks active deadline against the wall clock (call on app resume & tick).
  ///
  /// Automatically submits Part 1 into `transition1To2` if Part 1 expired, or
  /// auto-submits Part 2 into `completed` if Part 2 expired.
  bool reconcileClock() {
    final DateTime nowUtc = _now().toUtc();

    if (_session.phase == ExamSessionPhase.part1 &&
        !nowUtc.isBefore(_session.section1DeadlineUtc)) {
      _session = _session.copyWith(
        phase: ExamSessionPhase.transition1To2,
        section1ElapsedSeconds: ExamConfig.part1Vocab.durationSeconds,
        part1AutoSubmittedByTimeout: true,
      );
      _persistAsync();
      _onTransitionEvent?.call(ExamTransitionEvent.part1TimedOut);
      notifyListeners();
      return true;
    }

    if (_session.phase == ExamSessionPhase.part2 &&
        _session.section2DeadlineUtc != null &&
        !nowUtc.isBefore(_session.section2DeadlineUtc!)) {
      _session = _session.copyWith(
        phase: ExamSessionPhase.completed,
        section2ElapsedSeconds: ExamConfig.part2GrammarReading.durationSeconds,
        part2AutoSubmittedByTimeout: true,
      );
      _ticker?.cancel();
      _clearPersistedAsync();
      _onTransitionEvent?.call(ExamTransitionEvent.part2TimedOut);
      notifyListeners();
      return true;
    }

    return false;
  }

  /// Records an answer (0..3) for the currently active question.
  void selectAnswer(int optionIndex) {
    if (_session.phase != ExamSessionPhase.part1 &&
        _session.phase != ExamSessionPhase.part2) {
      return;
    }
    if (optionIndex < 0 || optionIndex >= ExamConfig.optionsPerQuestion) return;

    final int globalIndex = currentQuestion.examIndex;
    final List<int?> updated = List<int?>.from(_session.userAnswers);
    updated[globalIndex] = optionIndex;

    _session = _session.copyWith(userAnswers: updated);
    _ticksSincePersist = 0;
    _persistAsync();
    notifyListeners();
  }

  /// Toggles the "Tandai ragu-ragu" flag on the current question (or [sectionIndex]).
  void toggleFlag([int? sectionIndex]) {
    if (_session.phase != ExamSessionPhase.part1 &&
        _session.phase != ExamSessionPhase.part2) {
      return;
    }
    final int idx = sectionIndex ?? _session.currentSectionIndex;
    if (idx < 0 || idx >= currentSectionQuestions.length) return;

    final int globalIndex = currentSectionQuestions[idx].examIndex;
    final Set<int> updated = Set<int>.from(_session.flaggedIndices);
    if (!updated.add(globalIndex)) {
      updated.remove(globalIndex);
    }

    _session = _session.copyWith(flaggedIndices: updated);
    _ticksSincePersist = 0;
    _persistAsync();
    notifyListeners();
  }

  /// Navigates freely within the currently active section only.
  ///
  /// Enforces the one-way section lock: once in Part 2, Part 1 questions are
  /// inaccessible.
  bool goToSectionQuestion(int sectionIndex) {
    if (_session.phase != ExamSessionPhase.part1 &&
        _session.phase != ExamSessionPhase.part2) {
      return false;
    }
    if (sectionIndex < 0 || sectionIndex >= currentSectionQuestions.length) {
      return false;
    }
    if (sectionIndex == _session.currentSectionIndex) return true;

    _session = _session.copyWith(currentSectionIndex: sectionIndex);
    _ticksSincePersist = 0;
    _persistAsync();
    notifyListeners();
    return true;
  }

  bool nextQuestion() => goToSectionQuestion(_session.currentSectionIndex + 1);

  bool previousQuestion() =>
      goToSectionQuestion(_session.currentSectionIndex - 1);

  /// Manually completes Part 1 and locks it before entering the transition screen.
  ///
  /// Unused Part 1 time is discarded (never added to Part 2).
  bool finishPart1() {
    if (_session.phase != ExamSessionPhase.part1) return false;
    final int elapsed = _clampedElapsed(
      _session.startedAtUtc,
      ExamConfig.part1Vocab.durationSeconds,
    );
    _session = _session.copyWith(
      phase: ExamSessionPhase.transition1To2,
      section1ElapsedSeconds: elapsed,
      part1AutoSubmittedByTimeout: false,
    );
    _ticksSincePersist = 0;
    _persistAsync();
    notifyListeners();
    return true;
  }

  /// Starts Part 2 with a brand-new 40-minute deadline from [now].
  ///
  /// Remaining time from Part 1 is strictly NOT carried over.
  bool startPart2() {
    if (_session.phase != ExamSessionPhase.transition1To2) return false;
    final DateTime start2 = _now().toUtc();
    _session = _session.copyWith(
      phase: ExamSessionPhase.part2,
      currentSectionIndex: 0,
      section2StartedAtUtc: start2,
      section2DeadlineUtc: start2.add(ExamConfig.part2GrammarReading.duration),
    );
    _ticksSincePersist = 0;
    _persistAsync();
    notifyListeners();
    return true;
  }

  /// Finishes Part 2 and transitions the session to [ExamSessionPhase.completed].
  ExamScoreSummary finishExam() {
    if (_session.phase != ExamSessionPhase.completed) {
      final int s1 = _session.section1ElapsedSeconds ??
          _clampedElapsed(
            _session.startedAtUtc,
            ExamConfig.part1Vocab.durationSeconds,
          );
      final int s2 = _session.section2StartedAtUtc != null
          ? _clampedElapsed(
              _session.section2StartedAtUtc!,
              ExamConfig.part2GrammarReading.durationSeconds,
            )
          : 0;
      _session = _session.copyWith(
        phase: ExamSessionPhase.completed,
        section1ElapsedSeconds: s1,
        section2ElapsedSeconds: s2,
      );
      _ticker?.cancel();
      _clearPersistedAsync();
      notifyListeners();
    }
    return gradeCurrentAnswers();
  }

  /// Grades current answers against [ExamConfig] using [SimulationScorer].
  ExamScoreSummary gradeCurrentAnswers() {
    return SimulationScorer.grade(
      exam: _session.exam,
      userAnswers: _session.userAnswers,
    );
  }

  int _clampedElapsed(DateTime startedAtUtc, int maxSeconds) {
    final int secs = _now().toUtc().difference(startedAtUtc).inSeconds;
    return secs.clamp(0, maxSeconds);
  }

  void _persistAsync() {
    final callback = _onPersist;
    if (callback != null) {
      unawaited(callback(_session));
    }
  }

  void _clearPersistedAsync() {
    final callback = _onClearPersisted;
    if (callback != null) {
      unawaited(callback());
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _ticker?.cancel();
    super.dispose();
  }
}
