import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'exam_config.dart';
import 'simulation_models.dart';

/// Thrown when the eligible question bank cannot satisfy [ExamConfig] quotas.
class ExamBankInsufficientException implements Exception {
  final ExamQuestionType questionType;
  final int requiredCount;
  final int availableCount;
  final bool includeUnreviewed;

  const ExamBankInsufficientException({
    required this.questionType,
    required this.requiredCount,
    required this.availableCount,
    required this.includeUnreviewed,
  });

  @override
  String toString() =>
      'ExamBankInsufficientException('
      'type: ${questionType.storageKey}, '
      'required: $requiredCount, '
      'available: $availableCount, '
      'includeUnreviewed: $includeUnreviewed)';
}

/// Pure, testable generator that assembles a 60-question JLPT N5 mock exam
/// strictly following [ExamConfig] quotas, passage grouping, option shuffling,
/// and anti-repeat selection.
class SimulationExamGenerator {
  final math.Random _random;
  final DateTime Function() _now;

  SimulationExamGenerator({
    math.Random? random,
    DateTime Function()? now,
  })  : _random = random ?? math.Random(),
        _now = now ?? (() => DateTime.now().toUtc());

  /// Generates a complete [GeneratedExam] from [questionBank] and [passages].
  ///
  /// - [includeUnreviewed] defaults to [kDebugMode] so newly authored questions
  ///   flagged with `needsReview: true` are only served in debug builds until
  ///   explicitly approved.
  /// - [recentQuestionIds] lists question IDs from recent attempts; unseen
  ///   questions and unseen passages are strictly prioritized before falling
  ///   back to previously seen items.
  GeneratedExam generate({
    required List<ExamQuestion> questionBank,
    required List<ExamPassage> passages,
    Set<String> recentQuestionIds = const {},
    bool? includeUnreviewed,
  }) {
    final bool allowUnreviewed = includeUnreviewed ?? kDebugMode;
    final DateTime timestamp = _now().toUtc();

    final Map<String, ExamPassage> eligiblePassages = {
      for (final passage in passages)
        if (allowUnreviewed || !passage.needsReview) passage.id: passage,
    };

    final List<ExamQuestion> eligibleQuestions = questionBank.where((q) {
      if (!allowUnreviewed && q.needsReview) return false;
      if (q.options.length != ExamConfig.optionsPerQuestion) return false;
      if (q.correctAnswerIndex < 0 ||
          q.correctAnswerIndex >= ExamConfig.optionsPerQuestion) {
        return false;
      }
      if (q.type.requiresPassage) {
        final pid = q.passageId;
        if (pid == null || !eligiblePassages.containsKey(pid)) return false;
      }
      return true;
    }).toList(growable: false);

    final Set<String> usedQuestionIds = <String>{};
    final Set<String> usedPassageIds = <String>{};
    final Map<String, ExamPassage> selectedPassages = <String, ExamPassage>{};

    final List<ExamQuestion> selectedPart1 = _selectSectionQuestions(
      sectionConfig: ExamConfig.part1Vocab,
      eligibleQuestions: eligibleQuestions,
      eligiblePassages: eligiblePassages,
      recentQuestionIds: recentQuestionIds,
      usedQuestionIds: usedQuestionIds,
      usedPassageIds: usedPassageIds,
      selectedPassages: selectedPassages,
      includeUnreviewed: allowUnreviewed,
    );

    final List<ExamQuestion> selectedPart2 = _selectSectionQuestions(
      sectionConfig: ExamConfig.part2GrammarReading,
      eligibleQuestions: eligibleQuestions,
      eligiblePassages: eligiblePassages,
      recentQuestionIds: recentQuestionIds,
      usedQuestionIds: usedQuestionIds,
      usedPassageIds: usedPassageIds,
      selectedPassages: selectedPassages,
      includeUnreviewed: allowUnreviewed,
    );

    int globalIndex = 0;
    final List<GeneratedExamQuestion> materializedPart1 = [
      for (int i = 0; i < selectedPart1.length; i++)
        _materializeQuestion(
          selectedPart1[i],
          examIndex: globalIndex++,
          sectionIndex: i,
        ),
    ];

    final List<GeneratedExamQuestion> materializedPart2 = [
      for (int i = 0; i < selectedPart2.length; i++)
        _materializeQuestion(
          selectedPart2[i],
          examIndex: globalIndex++,
          sectionIndex: i,
        ),
    ];

    final String examId =
        'jlpt_n5_${timestamp.millisecondsSinceEpoch}_${_random.nextInt(100000)}';

    return GeneratedExam(
      examId: examId,
      formatVersion: ExamConfig.currentFormatVersion,
      part1Questions: List.unmodifiable(materializedPart1),
      part2Questions: List.unmodifiable(materializedPart2),
      passagesById: Map.unmodifiable(selectedPassages),
      createdAtUtc: timestamp,
    );
  }

  List<ExamQuestion> _selectSectionQuestions({
    required ExamSectionConfig sectionConfig,
    required List<ExamQuestion> eligibleQuestions,
    required Map<String, ExamPassage> eligiblePassages,
    required Set<String> recentQuestionIds,
    required Set<String> usedQuestionIds,
    required Set<String> usedPassageIds,
    required Map<String, ExamPassage> selectedPassages,
    required bool includeUnreviewed,
  }) {
    final List<ExamQuestion> result = <ExamQuestion>[];

    for (final quota in sectionConfig.quotas) {
      if (quota.isGroupedPassage) {
        final List<ExamQuestion> picked = _selectPassageGroupQuestions(
          quota: quota,
          eligibleQuestions: eligibleQuestions,
          eligiblePassages: eligiblePassages,
          recentQuestionIds: recentQuestionIds,
          usedQuestionIds: usedQuestionIds,
          usedPassageIds: usedPassageIds,
          selectedPassages: selectedPassages,
          includeUnreviewed: includeUnreviewed,
        );
        result.addAll(picked);
      } else {
        final List<ExamQuestion> picked = _selectStandaloneQuestions(
          quota: quota,
          eligibleQuestions: eligibleQuestions,
          recentQuestionIds: recentQuestionIds,
          usedQuestionIds: usedQuestionIds,
          includeUnreviewed: includeUnreviewed,
        );
        result.addAll(picked);
      }
    }

    return result;
  }

  List<ExamQuestion> _selectStandaloneQuestions({
    required ExamTypeQuota quota,
    required List<ExamQuestion> eligibleQuestions,
    required Set<String> recentQuestionIds,
    required Set<String> usedQuestionIds,
    required bool includeUnreviewed,
  }) {
    final List<ExamQuestion> candidates = eligibleQuestions
        .where(
          (q) => q.type == quota.type && !usedQuestionIds.contains(q.id),
        )
        .toList();

    if (candidates.length < quota.questionCount) {
      throw ExamBankInsufficientException(
        questionType: quota.type,
        requiredCount: quota.questionCount,
        availableCount: candidates.length,
        includeUnreviewed: includeUnreviewed,
      );
    }

    final List<ExamQuestion> unseen = <ExamQuestion>[];
    final List<ExamQuestion> seen = <ExamQuestion>[];
    for (final candidate in candidates) {
      if (recentQuestionIds.contains(candidate.id)) {
        seen.add(candidate);
      } else {
        unseen.add(candidate);
      }
    }

    unseen.shuffle(_random);
    seen.shuffle(_random);

    final List<ExamQuestion> picked = <ExamQuestion>[
      ...unseen.take(quota.questionCount),
    ];
    if (picked.length < quota.questionCount) {
      picked.addAll(seen.take(quota.questionCount - picked.length));
    }

    for (final q in picked) {
      usedQuestionIds.add(q.id);
    }
    return picked;
  }

  List<ExamQuestion> _selectPassageGroupQuestions({
    required ExamTypeQuota quota,
    required List<ExamQuestion> eligibleQuestions,
    required Map<String, ExamPassage> eligiblePassages,
    required Set<String> recentQuestionIds,
    required Set<String> usedQuestionIds,
    required Set<String> usedPassageIds,
    required Map<String, ExamPassage> selectedPassages,
    required bool includeUnreviewed,
  }) {
    // Group all eligible questions of this type by passageId.
    final Map<String, List<ExamQuestion>> groupedByPassage = {};
    for (final q in eligibleQuestions) {
      if (q.type != quota.type) continue;
      final pid = q.passageId;
      if (pid == null || usedPassageIds.contains(pid)) continue;
      if (usedQuestionIds.contains(q.id)) continue;
      groupedByPassage.putIfAbsent(pid, () => <ExamQuestion>[]).add(q);
    }

    // Keep only complete passage groups whose exact size matches the quota
    // and sort their sub-questions deterministically by passageOrder.
    final List<_PassageCandidate> validGroups = <_PassageCandidate>[];
    groupedByPassage.forEach((passageId, questions) {
      if (questions.length != quota.questionsPerGroup) return;
      final passage = eligiblePassages[passageId];
      if (passage == null) return;

      final List<ExamQuestion> ordered = List<ExamQuestion>.from(questions)
        ..sort((a, b) {
          final orderCmp = a.passageOrder.compareTo(b.passageOrder);
          return orderCmp != 0 ? orderCmp : a.id.compareTo(b.id);
        });

      final int recentOverlap =
          ordered.where((q) => recentQuestionIds.contains(q.id)).length;
      validGroups.add(
        _PassageCandidate(
          passage: passage,
          questions: ordered,
          recentOverlap: recentOverlap,
        ),
      );
    });

    if (validGroups.length < quota.groupCount) {
      throw ExamBankInsufficientException(
        questionType: quota.type,
        requiredCount: quota.questionCount,
        availableCount: validGroups.length * quota.questionsPerGroup,
        includeUnreviewed: includeUnreviewed,
      );
    }

    // Shuffle first so ties with identical overlap are randomized, then sort
    // stably by ascending recentOverlap (0 overlap = completely unseen passage).
    validGroups.shuffle(_random);
    validGroups.sort((a, b) => a.recentOverlap.compareTo(b.recentOverlap));

    final List<_PassageCandidate> chosenGroups =
        validGroups.take(quota.groupCount).toList();

    final List<ExamQuestion> picked = <ExamQuestion>[];
    for (final group in chosenGroups) {
      usedPassageIds.add(group.passage.id);
      selectedPassages[group.passage.id] = group.passage;
      for (final q in group.questions) {
        usedQuestionIds.add(q.id);
        picked.add(q);
      }
    }

    return picked;
  }

  GeneratedExamQuestion _materializeQuestion(
    ExamQuestion question, {
    required int examIndex,
    required int sectionIndex,
  }) {
    final List<int> order = List<int>.generate(
      ExamConfig.optionsPerQuestion,
      (index) => index,
    )..shuffle(_random);

    final List<String> shuffledOptions = [
      for (final originalIndex in order) question.options[originalIndex],
    ];
    final int newCorrectIndex = order.indexOf(question.correctAnswerIndex);

    return GeneratedExamQuestion(
      question: question,
      shuffledOptions: List.unmodifiable(shuffledOptions),
      correctAnswerIndex: newCorrectIndex,
      optionOrder: List.unmodifiable(order),
      examIndex: examIndex,
      sectionIndex: sectionIndex,
    );
  }
}

class _PassageCandidate {
  final ExamPassage passage;
  final List<ExamQuestion> questions;
  final int recentOverlap;

  const _PassageCandidate({
    required this.passage,
    required this.questions,
    required this.recentOverlap,
  });
}
